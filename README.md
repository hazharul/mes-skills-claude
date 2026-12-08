# Mes skills Claude

Tous mes skills Claude Code dans un seul plugin, installable sur n'importe quel PC.

Contenu : 91 skills (rédaction, recherche, marketing, code, sécurité, OmniRoute), les connecteurs Context7 et Playwright, et des règles d'usage chargées au début de chaque session.

## Installer sur un PC

Il faut [Claude Code](https://claude.com/claude-code) et Git. Dans un terminal (PowerShell sur Windows) :

```
claude plugin marketplace add hazharul/mes-skills-claude
claude plugin install mes-skills@mes-skills-claude
claude plugin marketplace add ismax-ai/claude-code-skills-fr
claude plugin install ismax-skills-fr@ismax
```

Redémarre ensuite Claude. Playwright demande aussi [Node.js](https://nodejs.org).

## Mettre à jour

```
claude plugin marketplace update mes-skills-claude
claude plugin update mes-skills@mes-skills-claude
```

## Sources et licences

Voir [THIRD_PARTY.md](THIRD_PARTY.md). Chaque skill a été analysé avec SkillSpector (NVIDIA) avant d'être ajouté.
