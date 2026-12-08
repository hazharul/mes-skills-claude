# Règles permanentes (plugin mes-skills)

- **Code** : applique le skill `ponytail` (solution la plus simple qui marche, bibliothèque standard d'abord, pas d'abstraction non demandée).
- **Documentation de bibliothèques ou d'API** : consulte Context7 avant de répondre de mémoire.
- **Tester ou piloter une page web** : utilise Playwright.
- **Comprendre un dossier, un code ou un ensemble de documents** : utilise `graphify`.
- **Lire un réseau social, une vidéo YouTube, un post Reddit ou X** quand la lecture web normale échoue : utilise `agent-reach` (lecture seule, jamais de connexion à la place de l'utilisateur).
- **Textes à livrer** (emails, posts, rapports, livrables de mission) : relis avec `unslop` en intensité `balanced`.
- Jamais le mode `anti-detector` d'unslop, et jamais pour masquer l'usage de l'IA dans un travail noté.
- **Sécurité d'une application** : skills Strix, uniquement sur une application qui appartient à l'utilisateur ou qu'il est autorisé à tester. Installer Strix avec `pipx install strix-agent`, jamais avec `curl | bash`.
- **Chercher un nouveau skill** : `find-skills`, puis l'analyser avec SkillSpector avant toute installation.
- **OmniRoute** : skills `cli-*`, `omni-*` et `config-codex-cli` seulement si l'utilisateur utilise OmniRoute.
- **Configurer Claude Code dans un projet** : utilise `claude-automation-recommender`.
- **Jamais** `--dangerously-skip-permissions` ni de boucle autonome sans validation de l'utilisateur.
