# Envoie sur GitHub les skills personnels de ce PC et la liste de ses plugins.
# A lancer dans PowerShell (clic droit > Executer avec PowerShell), a chaque nouveau skill installe.
# Le depot est PUBLIC : le script ecarte les skills qui semblent contenir des secrets
# et te montre la liste avant d'envoyer quoi que ce soit.

$ErrorActionPreference = "Stop"
$repo = "https://github.com/hazharul/mes-skills-claude.git"
$claudeDir = Join-Path $HOME ".claude"
$skillsDir = Join-Path $claudeDir "skills"
$work = Join-Path $env:TEMP "mes-skills-claude"

foreach ($cmd in "git", "claude") {
    if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) { Write-Host "Il manque '$cmd'. Installe-le puis relance." -ForegroundColor Red; exit 1 }
}

# Skills a ne jamais publier : dangereux (ralph) ou doublons deja retires.
$exclus = @("synced", "ralph", "algo-mfg-doe", "algo-mfg-fmea", "exploratory-data-analysis")

# Motifs de secrets : cles d'API, jetons, mots de passe, cles privees.
$secrets = 'sk-[A-Za-z0-9_-]{20,}|ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|xox[abp]-[A-Za-z0-9-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|(password|mot de passe|passwd)\s*[:=]\s*\S{4,}'

Write-Host "1. Recuperation du depot GitHub" -ForegroundColor Cyan
if (Test-Path $work) { Remove-Item $work -Recurse -Force }
git clone -q --depth 1 $repo $work
$dest = Join-Path $work "skills"

Write-Host "2. Recherche des skills personnels absents de GitHub" -ForegroundColor Cyan
$aPublier = @(); $ecartes = @()
if (Test-Path $skillsDir) {
    foreach ($d in Get-ChildItem $skillsDir -Directory) {
        if ($exclus -contains $d.Name) { continue }
        if (-not (Test-Path (Join-Path $d.FullName "SKILL.md"))) { continue }
        if (Test-Path (Join-Path $dest $d.Name)) { continue }
        $hit = Get-ChildItem $d.FullName -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Length -lt 2MB -and $_.FullName -notmatch '\\(\.git|node_modules)\\' } |
            Select-String -Pattern $secrets -List -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($hit) { $ecartes += "$($d.Name)  ($($hit.Filename))" } else { $aPublier += $d }
    }
}

Write-Host "3. Liste des plugins installes sur ce PC" -ForegroundColor Cyan
$installed = Join-Path $claudeDir "plugins\installed_plugins.json"
$known = Join-Path $claudeDir "plugins\known_marketplaces.json"
$externes = @()
if ((Test-Path $installed) -and (Test-Path $known)) {
    $markets = Get-Content $known -Raw -Encoding UTF8 | ConvertFrom-Json
    $plugins = (Get-Content $installed -Raw -Encoding UTF8 | ConvertFrom-Json).plugins
    foreach ($p in $plugins.PSObject.Properties.Name) {
        $parts = $p.Split("@"); $name = $parts[0]; $market = $parts[-1]
        if ($market -eq "mes-skills-claude" -or $market -eq "builtin") { continue }
        $m = $markets.$market
        if (-not $m) { continue }
        $src = $m.source
        $where = $null
        if ($src.source -eq "github") { $where = $src.repo }
        elseif ($src.source -eq "git" -or $src.source -eq "url") { $where = $src.url }
        if (-not $where) { continue }   # marketplaces locales : impossibles a reinstaller ailleurs
        $externes += [pscustomobject]@{ plugin = $name; marketplace = $market; source = $where }
    }
}
$externesPath = Join-Path $work "plugins-externes.json"
$ancien = if (Test-Path $externesPath) { Get-Content $externesPath -Raw -Encoding UTF8 } else { "" }
$nouveau = ConvertTo-Json @($externes | Sort-Object plugin, marketplace) -Depth 3

Write-Host ""
Write-Host "Skills a publier : $($aPublier.Count)" -ForegroundColor Green
$aPublier | ForEach-Object { Write-Host "   + $($_.Name)" }
if ($ecartes.Count) {
    Write-Host "Skills ecartes (secret possible, a verifier a la main) : $($ecartes.Count)" -ForegroundColor Yellow
    $ecartes | ForEach-Object { Write-Host "   ! $_" }
}
Write-Host "Plugins externes recenses : $($externes.Count)" -ForegroundColor Green
Write-Host ""
if ($aPublier.Count -eq 0 -and $ancien.Trim() -eq $nouveau.Trim()) { Write-Host "Rien de nouveau a envoyer." -ForegroundColor Green; exit 0 }

$ok = Read-Host "Le depot est PUBLIC. Publier ces skills sur GitHub ? (o/n)"
if ($ok -ne "o") { Write-Host "Annule, rien n'a ete envoye."; exit 0 }

foreach ($d in $aPublier) {
    $to = Join-Path $dest $d.Name
    Copy-Item $d.FullName $to -Recurse
    Get-ChildItem $to -Recurse -Force -Directory -Include ".git", "node_modules", "__pycache__" | Remove-Item -Recurse -Force
    Get-ChildItem $to -Recurse -Force -File -Include ".env", ".env.*" | Remove-Item -Force
}
Set-Content -Path $externesPath -Value $nouveau -Encoding UTF8

Write-Host "4. Envoi sur GitHub (une fenetre de connexion GitHub peut s'ouvrir)" -ForegroundColor Cyan
Push-Location $work
git add -A
git -c user.name="hazharul" -c user.email="hazharul@users.noreply.github.com" commit -q -m "Ajout de $($aPublier.Count) skills et de la liste des plugins depuis $env:COMPUTERNAME"
git push -q origin main
Pop-Location

Write-Host ""
Write-Host "Termine. Les skills sont sur GitHub. Ils seront analyses avec SkillSpector et ajoutes a ta page." -ForegroundColor Green
Write-Host "Sur tes autres PC : claude plugin update mes-skills@mes-skills-claude" -ForegroundColor Green
