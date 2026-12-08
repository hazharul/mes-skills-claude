# Installe tous mes skills et plugins sur ce PC. A relancer pour mettre a jour.
# Il faut Claude Code et Git (et Node.js pour Playwright).

$ErrorActionPreference = "Continue"

Write-Host "1. Plugin mes-skills" -ForegroundColor Cyan
claude plugin marketplace add hazharul/mes-skills-claude
claude plugin marketplace update mes-skills-claude
claude plugin install mes-skills@mes-skills-claude
claude plugin update mes-skills@mes-skills-claude

Write-Host "2. Plugins externes" -ForegroundColor Cyan
$liste = Join-Path $HOME ".claude\plugins\marketplaces\mes-skills-claude\plugins-externes.json"
if (Test-Path $liste) {
    $plugins = Get-Content $liste -Raw -Encoding UTF8 | ConvertFrom-Json
    $faits = @{}
    foreach ($p in $plugins) {
        if (-not $faits.ContainsKey($p.marketplace)) {
            claude plugin marketplace add $p.source
            $faits[$p.marketplace] = $true
        }
        claude plugin install "$($p.plugin)@$($p.marketplace)"
    }
} else { Write-Host "   aucune liste de plugins externes pour l'instant" }

Write-Host "Termine. Redemarre Claude pour charger les skills." -ForegroundColor Green
