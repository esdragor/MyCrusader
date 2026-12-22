# batch_report.ps1 (AXE 2 du budget de la principale, ELROND-0932b) : relance par LOT, pas par fin d'agent.
# Lit les rapports Docs\Rapports\<AGENT>.md de N agents et rend UNE ligne de bilan : la session principale ne lit que cette ligne.
# Un agent est fini quand son rapport porte les 15 champs d'agent_rules.md (13 d'origine + DIAGNOSTICS_AS + EDITS_REFUSES, obligatoires depuis prio:288 / D1096 ; TEST_ROUGE_VU facultatif) ; sinon la ligne nomme les champs manquants ou sans rapport.
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier> -Agents "A-0932a,B-0932a" [-ReportDir <dossier>]
# -FromJour <Auto_Journey_Jour.md> [-Match <regex>] (AXE 2, veilleur) : la liste des agents vient de la colonne Agent du tableau du releve (sans doublon), filtree par -Match (ex. '-1435[a-z]$') ; releve absent = BILAN LOT 0/0, code 1. Combinable avec -Agents.
# -MarkRead (AXE 1, renvois) : un rapport complet deja rendu une fois (marque dans <ReportDir>\.lu) est annonce `<AGENT> 13/13 deja lu` sans detail ; un rapport partiel ou change est rendu en entier.
# Sortie : `BILAN LOT <finis>/<N> finis (<AGENT> 15/15 AFTER_COMMIT <ligne> ; <AGENT> 13/15 manque <champs> ; <AGENT> sans rapport)` ; code 0 si tous finis, sinon 1.
param(
  [string]$Agents = '',
  [string]$FromJour = '',
  [string]$Match = '',
  [string]$ReportDir = 'C:\Users\baudo\Documents\MyCrusader\Docs\Rapports',
  [switch]$MarkRead
)
$ErrorActionPreference = 'Continue'
$nv = 'NON V' + [char]0xC9 + 'RIFI' + [char]0xC9
$fields = @('APPELS_DECLARES', 'HEURE_DEBUT', 'PREMIER_BUILD', 'TEST_ROUGE', 'COMMITS', 'TESTS', 'ESSAIS', 'QUESTIONS', 'FAIT', $nv, 'PROCESSUS_DETACHES', 'ANOMALIES_PROCESSUS', 'GIT_STATUS_PRINCIPALE', 'DIAGNOSTICS_AS', 'EDITS_REFUSES')
$ids = @($Agents -split '[,; ]+' | Where-Object { $_.Trim() })
if ($FromJour) {
  # AXE 2 veilleur : la liste vient du tableau `| Agent | ... |` de Auto_Journey_Jour.md (1re colonne, sans doublon, ordre du tableau), filtree par -Match ; releve absent = 0 agent.
  $fromTable = New-Object System.Collections.Generic.List[string]
  if (Test-Path -LiteralPath $FromJour) {
    $inTable = $false
    foreach ($ln in @(Get-Content -LiteralPath $FromJour -Encoding UTF8)) {
      if ($ln -match '^\s*\|\s*Agent\s*\|') { $inTable = $true; continue }
      if ($inTable -and $ln -notmatch '^\s*\|') { $inTable = $false; continue }
      if (-not $inTable -or $ln -match '^\s*\|\s*[-: ]+\|') { continue }
      $cell = (($ln.Trim().Trim('|') -split '\|')[0]).Trim()
      if ($cell -and $cell -notin $fromTable -and (-not $Match -or $cell -match $Match)) { $fromTable.Add($cell) }
    }
  }
  $ids = @($ids + $fromTable | Select-Object -Unique)
}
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
  $seen = $false
  if ($missing.Count) { $txt += ' manque ' + ($missing -join ',') } else {
    $done++
    if ($MarkRead) {
      # un rapport complet n'est rendu en detail qu'une fois : sa marque (hash) est dans <ReportDir>\.lu\<AGENT>.txt
      $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash
      $mark = Join-Path (Join-Path $ReportDir '.lu') ($id + '.txt')
      if ((Test-Path -LiteralPath $mark) -and (([IO.File]::ReadAllText($mark)).Trim() -eq $hash)) { $seen = $true; $txt += ' deja lu' }
      else { New-Item -ItemType Directory -Path (Split-Path -Parent $mark) -Force | Out-Null; [IO.File]::WriteAllText($mark, $hash) }
    }
  }
  $ac = @($lines | Where-Object { $_ -match '^\s*AFTER_COMMIT\s*:' } | Select-Object -Last 1)
  if ($ac.Count -and -not $seen) { $v = (([string]$ac[0]) -replace '^\s*AFTER_COMMIT\s*:\s*', '').Trim(); if ($v.Length -gt 60) { $v = $v.Substring(0, 60) }; $txt += ' AFTER_COMMIT ' + $v }
  $parts.Add($txt)
}
Write-Output ('BILAN LOT {0}/{1} finis ({2})' -f $done, $ids.Count, ($parts -join ' ; '))
exit $(if ($done -eq $ids.Count -and $ids.Count -gt 0) { 0 } else { 1 })
