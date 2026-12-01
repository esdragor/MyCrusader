# next_decision.ps1 : prochain numero de decision libre (remplace le compteur "Prochain numero" de GDD.md). Lecture seule. ASCII seulement.
# Usage : powershell -ExecutionPolicy Bypass -File <copie>\Tools\AutoJourney\next_decision.ps1 [-Root C:\Users\baudo\Documents\MyCrusader]
# Lit GDD.md, Docs\GDD\**\*.md et Docs\Sujets\**\*.md SUR LE DISQUE dans chaque worktree du depot (donc aussi ce qui n'est pas encore commite), et le commit de main ;
# rend le plus grand numero D (3 ou 4 chiffres) + 1. Les lignes "Prochain num..." sont ignorees (celle de l'historique dit encore D214).
# Les branches qui ne sont dans aucun worktree ne sont pas lues. Seule la session principale attribue un numero (agent_rules.md, regle 4).
# Sortie : "D967" seul ; code 0. Aucun numero trouve ou git en echec : "ERREUR ...", code 2. Test : next_decision_test.ps1.
param([string]$Root = 'C:\Users\baudo\Documents\MyCrusader')
$ErrorActionPreference = 'Continue'
$script:max = 0
function Read-Numbers([string[]]$Lines) {
  foreach ($l in $Lines) {
    if (-not $l -or $l -match 'Prochain num') { continue }
    foreach ($m in [regex]::Matches($l, '\bD(\d{3,4})\b')) { $n = [int]$m.Groups[1].Value; if ($n -gt $script:max) { $script:max = $n } }
  }
}
$trees = @(& git.exe -C $Root worktree list --porcelain 2>$null | Where-Object { $_ -like 'worktree *' } | ForEach-Object { $_.Substring(9) })
if ($trees.Count -eq 0) { Write-Output "ERREUR : aucun worktree lu dans $Root (pas un depot git ?)"; exit 2 }
foreach ($t in $trees) {
  $files = @()
  if (Test-Path -LiteralPath "$t/GDD.md") { $files += "$t/GDD.md" }
  foreach ($d in 'Docs/GDD', 'Docs/Sujets') {
    if (Test-Path -LiteralPath "$t/$d") { $files += @(Get-ChildItem -LiteralPath "$t/$d" -Recurse -Filter '*.md' -File | ForEach-Object { $_.FullName }) }
  }
  foreach ($f in $files) { Read-Numbers ([IO.File]::ReadAllLines($f)) }
}
Read-Numbers @(& git.exe -C $Root grep -hE 'D[0-9]{3,4}' main -- GDD.md Docs/GDD Docs/Sujets 2>$null)
if ($script:max -eq 0) { Write-Output "ERREUR : aucun numero de decision trouve dans $Root"; exit 2 }
Write-Output ('D{0}' -f ($script:max + 1))
exit 0
