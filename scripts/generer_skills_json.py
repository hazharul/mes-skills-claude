"""Construit le skills.json de la page « Mes skills Claude » à partir de ce qui est installé.

Usage : python3 -I generer_skills_json.py ANCIEN.json SORTIE.json [DOSSIER_RAPPORTS]

- Source de vérité : les plugins installés (dont mes-skills, issu de GitHub) et les skills du compte claude.ai.
- Les fiches existantes (titre, catégorie, résumé, score) sont reprises de ANCIEN.json.
- Les nouveaux skills reçoivent "aRelire": true (titre et résumé en français à écrire).
- Les fiches d'ANCIEN.json introuvables sont gardées avec "github": false.
- DOSSIER_RAPPORTS : rapports SkillSpector nommés <nom-du-skill>.json (facultatif).
"""
import datetime
import json
import os
import re
import sys

HOME = os.path.expanduser("~")
PLUGINS = os.path.join(HOME, ".claude", "plugins")
SYNCED = os.path.join(HOME, ".claude", "skills", "synced")
MON_PLUGIN = "mes-skills"


def frontmatter(path):
    text = open(path, encoding="utf-8", errors="replace").read()
    m = re.match(r"---\s*\n(.*?)\n---", text, re.S)
    head = m.group(1) if m else ""
    name = re.search(r"^name:\s*(.+)$", head, re.M)
    desc = re.search(r"^description:\s*(>-?|\|-?)?\s*(.*?)(?=^\w[\w-]*:|\Z)", head, re.S | re.M)
    name = name.group(1).strip().strip("\"'") if name else None
    desc = " ".join(desc.group(2).split()).strip("\"'") if desc else ""
    return name, desc


def skills_in(folder):
    if not os.path.isdir(folder):
        return
    for d in sorted(os.listdir(folder)):
        f = os.path.join(folder, d, "SKILL.md")
        if os.path.isfile(f):
            name, desc = frontmatter(f)
            yield d, (name or d), desc


def installed():
    data = json.load(open(os.path.join(PLUGINS, "installed_plugins.json")))
    for key, entries in data.get("plugins", {}).items():
        plugin, _, market = key.partition("@")
        if market == "builtin" or not entries:
            continue
        root = entries[0].get("installPath", "")
        for folder, name, desc in skills_in(os.path.join(root, "skills")):
            yield plugin, folder, desc
    if os.path.isdir(SYNCED):
        for sub in sorted(os.listdir(SYNCED)):
            for folder, name, desc in skills_in(os.path.join(SYNCED, sub)):
                yield "anthropic-skills", folder, desc


def score(reports, name):
    if not reports:
        return None, ""
    f = os.path.join(reports, name + ".json")
    if not os.path.isfile(f):
        return None, ""
    r = json.load(open(f))["risk_assessment"]
    return r["score"], r["recommendation"]


def main():
    ancien_path, sortie = sys.argv[1], sys.argv[2]
    reports = sys.argv[3] if len(sys.argv) > 3 else None
    ancien = json.load(open(ancien_path, encoding="utf-8")) if os.path.isfile(ancien_path) else {"skills": []}
    old = {s["id"]: s for s in ancien.get("skills", [])}
    today = datetime.date.today().isoformat()
    out, seen, renamed = [], set(), {}

    for plugin, name, desc in installed():
        sid = f"{plugin}:{name}"
        if sid in seen:
            continue
        seen.add(sid)
        prev = old.get(sid)
        if prev is None and plugin == MON_PLUGIN:
            # fiches d'avant le passage sur GitHub : skill personnel ou pack ismax
            for old_id in (name, "ismax-skills-fr:" + name):
                if old_id in old:
                    prev = old[old_id]
                    renamed[old_id] = sid
                    break
        raw = desc[:400] + ("…" if len(desc) > 400 else "")
        if prev is not None:
            e = dict(prev)
            e.update(id=sid, command="/" + sid, raw=raw or prev.get("raw", ""), github=True)
            if plugin == MON_PLUGIN:
                e["source"] = "github"
        else:
            sc, reco = score(reports, name)
            e = dict(id=sid, title=name.replace("-", " ").capitalize(), cat="aclasser",
                     summary=(desc.split(". ")[0][:160] if desc else ""), command="/" + sid,
                     source={MON_PLUGIN: "github", "anthropic-skills": "compte-claude"}.get(plugin, plugin), raw=raw, added=today,
                     dupOf="", dupWhy="", secScore=sc, secReco=reco, github=True, aRelire=True)
        if e.get("secScore") is None:
            sc, reco = score(reports, name)
            if sc is not None:
                e["secScore"], e["secReco"] = sc, reco
        out.append(e)

    for sid, prev in old.items():
        if sid in seen or sid in renamed:
            continue
        if sid in ("context7", "playwright"):  # connecteurs MCP fournis par mes-skills
            out.append(dict(prev, github=True, source="github"))
            continue
        out.append(dict(prev, github=False))

    for e in out:
        if e.get("dupOf") in renamed:
            e["dupOf"] = renamed[e["dupOf"]]

    res = {
        "updated": datetime.datetime.now().strftime("%Y-%m-%dT%H:%M"),
        "repo": "https://github.com/hazharul/mes-skills-claude",
        "skills": out,
    }
    json.dump(res, open(sortie, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(f"{len(out)} fiches, {sum(1 for e in out if e.get('aRelire'))} à relire, "
          f"{sum(1 for e in out if e.get('github') is False)} hors GitHub")


if __name__ == "__main__":
    main()
