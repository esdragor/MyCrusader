# batch_report.ps1 (AXE 2 du budget de la principale, ELROND-0932b) : relance par LOT, pas par fin d'agent.
# Lit les rapports Docs\Rapports\<AGENT>.md de N agents et rend UNE ligne de bilan : la session principale ne lit que cette ligne.
# Un agent est fini quand son rapport porte les 13 champs d'agent_rules.md ; sinon la ligne nomme les champs manquants ou sans rapport.
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier> -Agents "A-0932a,B-0932a" [-ReportDir <dossier>]
# Sortie : `BILAN LOT <finis>/<N> finis (<AGENT> 13/13 AFTER_COMMIT <ligne> ; <AGENT> 11/13 manque <champs> ; <AGENT> sans rapport)` ; code 0 si tous finis, sinon 1.
param(
  [Parameter(Mandatory = $true)][string]$Agents,
  [string]$ReportDir = 'C:\Users\baudo\Documents\MyCrusader\Docs\Rapports',
  [switch]$MarkRead
)
$ErrorActionPreference = 'Continue'
$nv = 'NON V' + [char]0xC9 + 'RIFI' + [char]0xC9
$fields = @('APPELS_DECLARES', 'HEURE_DEBUT', 'PREMIER_BUILD', 'TEST_ROUGE', 'COMMITS', 'TESTS', 'ESSAIS', 'QUESTIONS', 'FAIT', $nv, 'PROCESSUS_DETACHES', 'ANOMALIES_PROCESSUS', 'GIT_STATUS_PRINCIPALE')
$ids = @($Agents -split '[,; ]+' | Where-Object { $_.Trim() })
$done = 0
$parts = New-Object System.Collections.Generic.List[string]
foreach ($id in $ids) {
  $file = Join-Path $ReportDir ($id + '.md')
  if (-not (Test-Path -LiteralPath $file)) { $parts.Add("$id sans rapport"); continue }
  $lines = @(Get-Content -LiteralPath $file -Encoding UTF8)
  $missing = New-Object System.Collections.Generic.List[string]
  foreach ($f in $fields) {
    $acc = [string][char]0xC9
    $pat = '^\s*[*_`-]*\s*' + ([regex]::Escape($f).Replace($acc, ('[E' + $acc + ']'))) + '\b'
    if (-not @($lines | Where-Object { $_ -match $pat }).Count) { $missing.Add($f.Replace($acc, 'E')) }
  }
  $n = $fields.Count - $missing.Count
  $txt = "$id $n/$($fields.Count)"
  if ($missing.Count) { $txt += ' manque ' + ($missing -join ',') } else { $done++ }
  $ac = @($lines | Where-Object { $_ -match '^\s*AFTER_COMMIT\s*:' } | Select-Object -Last 1)
  if ($ac.Count) { $v = (([string]$ac[0]) -replace '^\s*AFTER_COMMIT\s*:\s*', '').Trim(); if ($v.Length -gt 60) { $v = $v.Substring(0, 60) }; $txt += ' AFTER_COMMIT ' + $v }
  $parts.Add($txt)
}
Write-Output ('BILAN LOT {0}/{1} finis ({2})' -f $done, $ids.Count, ($parts -join ' ; '))
exit $(if ($done -eq $ids.Count -and $ids.Count -gt 0) { 0 } else { 1 })
