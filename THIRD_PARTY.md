# Sources et licences

| Skills | Source | Licence |
|---|---|---|
| 21 skills ECC (article-writing, market-research, council…) | github.com/affaan-m/everything-claude-code | MIT |
| ponytail, ponytail-* | github.com/DietrichGebert/ponytail | MIT |
| unslop, unslop-* | github.com/MohamedAbdallah-14/unslop | MIT |
| claude-automation-recommender | github.com/anthropics/claude-plugins-official (claude-code-setup) | Apache-2.0 |
| graphify et 114 skills du pack ismax-skills-fr 1.2.1 (sans `ralph`) | github.com/ismax-ai/claude-code-skills-fr | MIT |
| agent-reach | github.com/Panniantong/Agent-Reach | MIT |
| find-skills | github.com/vercel-labs/skills | MIT |
| Skills Strix (penetration-testing-with-strix…) | github.com/usestrix/strix | Apache-2.0 |
| Skills OmniRoute (cli-*, omni-*, config-codex-cli) | github.com/cheaper-inference/OmniRoute | MIT |

Modifications : dans les skills Strix, l'installation `curl -sSL https://strix.ai/install | bash` a été remplacée par `pipx install strix-agent`. Pour agent-reach, la version anglaise du skill est utilisée.

Le skill `ralph` du pack ismax est volontairement exclu : il lance Claude en boucle infinie avec `--dangerously-skip-permissions`.
