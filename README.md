# Mes skills Claude

Tous mes skills Claude Code dans un seul plugin, installable sur n'importe quel PC.

Contenu : environ 200 skills (rédaction, recherche, marketing, code, sécurité, pack ismax en français), les connecteurs Context7 et Playwright, des règles d'usage chargées au début de chaque session, et la liste de mes autres plugins (`plugins-externes.json`).

La page « Mes skills Claude » sur claude.ai est mise à jour chaque jour à partir de ce dépôt.

## Installer ou mettre à jour sur un PC Windows

Il faut [Claude Code](https://claude.com/claude-code), Git et [Node.js](https://nodejs.org) (pour Playwright). Dans PowerShell :

```
irm https://raw.githubusercontent.com/hazharul/mes-skills-claude/main/scripts/installer-sur-ce-pc.ps1 -OutFile $env:TEMP\installer.ps1; powershell -ExecutionPolicy Bypass -File $env:TEMP\installer.ps1
```

Ou à la main :

```
claude plugin marketplace add hazharul/mes-skills-claude
claude plugin install mes-skills@mes-skills-claude
```

Redémarre ensuite Claude.

## Envoyer les skills d'un PC sur GitHub

Après avoir installé un nouveau skill sur un PC, lance `scripts/publier-depuis-mon-pc.ps1`. Il ajoute au dépôt les skills absents, écarte ceux qui semblent contenir un secret, et met à jour la liste des plugins. Le dépôt est public : relis la liste avant de confirmer.

## Sources et licences

Procédure complète en PDF : [docs/Procedure-mes-skills-Claude.pdf](docs/Procedure-mes-skills-Claude.pdf).

Voir [THIRD_PARTY.md](THIRD_PARTY.md). Chaque skill est analysé avec SkillSpector (NVIDIA).
