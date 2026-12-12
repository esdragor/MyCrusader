# verify_tip.ps1 (ARWEN-1255, prio:16 "couts en tokens") : verification SEULE d'un tip (build + quick_check) par script, appele par le chef, au lieu d'un agent
# de verification (mesure du 2026-12-11 : ~8,5 M tokens de sous-agents, dont des agents qui ne faisaient que lancer un build et lire une ligne).
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier> -Tip <branche ou sha> -Root <worktree LIBRE, propre> [-AfterScript <ps1>]
# Deroule : refuse un worktree aux fichiers suivis modifies ; `git checkout --detach <tip>` ; after_commit.ps1 <Root> (build.ps1 -LiveCoding=0 -Wait puis quick_check
# -Parts tests DU worktree, un appel bloquant, sortie complete dans Docs\Rapports\AFTER-*.txt) ; remet la branche (ou le sha) de depart quoi qu'il arrive.
# Sortie : UNE ligne `PASS tip <sha9> : <ligne d'after_commit>` (code 0) ou `FAIL tip <sha9> : <cause>` (code 1). Aucune lecture de sortie complete par le chef.
# -AfterScript est reserve au test (verify_tip_test.ps1). ASCII seulement.
param(
  [string] $Tip = '',
  [string] $Root = '',
  [string] $AfterScript = ''
)
$ErrorActionPreference = 'Continue'
if (-not $AfterScript) { $AfterScript = Join-Path $PSScriptRoot 'after_commit.ps1' }
function Git-Text([string[]] $GitArgs) { return ((& git.exe -C $Root @GitArgs 2>&1 | Out-String).Trim()) }
function Stop-Fail([string] $Sha, [string] $Why) { Write-Output ("FAIL tip $Sha : " + (($Why -replace '\s+', ' ').Trim())); exit 1 }
if (-not $Tip -or -not $Root) { Write-Output 'FAIL tip ? : -Tip et -Root sont obligatoires'; exit 1 }
$Root = $Root.TrimEnd('\')
if ((Git-Text @('rev-parse', '--is-inside-work-tree')) -ne 'true') { Stop-Fail '?' "$Root n'est pas un depot git" }
$sha = Git-Text @('rev-parse', '--verify', '--quiet', "$Tip^{commit}")
if ($LASTEXITCODE -ne 0 -or $sha -notmatch '^[0-9a-f]{40}$') { Stop-Fail $Tip "tip inconnu dans $Root" }
$short = $sha.Substring(0, 9)
$dirty = @((Git-Text @('status', '--short', '--untracked-files=no')) -split "`n" | Where-Object { $_.Trim() })
if ($dirty.Count -gt 0) { Stop-Fail $short ("worktree $Root a des fichiers suivis modifies, aucun checkout : " + (($dirty | Select-Object -First 3) -join ' ; ')) }
if (-not (Test-Path -LiteralPath $AfterScript)) { Stop-Fail $short "after_commit introuvable : $AfterScript" }
$startBranch = Git-Text @('branch', '--show-current')
$startRef = if ($startBranch) { $startBranch } else { Git-Text @('rev-parse', 'HEAD') }
$co = Git-Text @('checkout', '--detach', '--quiet', $sha)
if ($LASTEXITCODE -ne 0) { Stop-Fail $short "checkout --detach refuse : $co" }
$line = ''; $code = 1
try {
  $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $AfterScript $Root 2>&1 | ForEach-Object { "$_" } | Where-Object { $_.Trim() })
  $code = $LASTEXITCODE
  $line = if ($out.Count) { $out[-1].Trim() } else { 'no output from after_commit' }
} finally {
  $back = Git-Text @('checkout', '--quiet', $startRef)
  if ($LASTEXITCODE -ne 0) { Write-Output "WARN tip : retour a $startRef refuse : $back" }
}
if ($code -eq 0 -and $line -match '^PASS') { Write-Output "PASS tip $short : $line"; exit 0 }
Stop-Fail $short $(if ($line -match '^FAIL') { $line -replace '^FAIL\s*', '' } else { "code $code : $line" })
