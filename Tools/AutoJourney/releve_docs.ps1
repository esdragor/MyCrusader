# releve_docs.ps1 (GLORFINDEL-1801, prio:16 "couts en tokens" partie 2) : choisit les documents du releve 7b (suivi vs code).
# Mesure du 2026-12-11 : le releve 7b relu sur tous les documents touches par la seance = 585k tokens ; seuls comptent les documents de sujet qui ont
# GAGNE des lignes `- [x] {prio:` (une tache cochee, c'est une affirmation a verifier contre le code) depuis le commit du debut.
# Usage : powershell -NoProfile -ExecutionPolicy Bypass -File <ce fichier> -Since <commit du debut> [-Root <copie principale>] [-Groups <n, au plus 7>]
# Lit `git diff -U0 <Since>` (commits ET copie de travail) sur Docs\GDD et Docs\Sujets (*.md) plus les fichiers neufs non suivis ; une ligne [x] retiree
# et rajoutee avec le meme texte dans le meme document (deplacement) ne compte pas. Aucune ecriture.
# Sortie : une ligne `<document> : <N> (prio:a, b)` par document, puis `TOTAL <d> documents, <n> lignes`, ou `RIEN` ; avec -Groups, des lignes
# `GROUPE <k> : <doc1>, <doc2>` (repartition en tourniquet) a donner aux agents du releve (brief_releve_suivi.md). Code 0 ; code 2 : -Since absent ou inconnu.
# ASCII seulement.
param(
  [string] $Since = '',
  [string] $Root = '',
  [int] $Groups = 0
)
$ErrorActionPreference = 'Continue'
if (-not $Root) { $Root = 'C:\Users\baudo\Documents\MyCrusader' }
$Root = $Root.TrimEnd('\')
function Git-Lines([string[]] $GitArgs) { return @(& git.exe -C $Root -c core.quotepath=false @GitArgs 2>$null | ForEach-Object { "$_" }) }
if (-not $Since) { Write-Output 'FAIL releve_docs : -Since <commit du debut> est obligatoire'; exit 2 }
$null = Git-Lines @('rev-parse', '--verify', '--quiet', "$Since^{commit}")
if ($LASTEXITCODE -ne 0) { Write-Output "FAIL releve_docs : -Since '$Since' inconnu dans $Root"; exit 2 }

$scope = @('Docs/GDD', 'Docs/Sujets')
$doneRx = '^\s*- \[x\] \{prio:(\d+)'
$added = @{}    # chemin -> liste de lignes [x] ajoutees (texte)
$removed = @{}  # chemin -> liste de lignes [x] retirees (texte)
$cur = ''
foreach ($l in (Git-Lines (@('diff', '-U0', '--no-color', '--no-renames', $Since, '--') + $scope))) {
  if ($l -match '^\+\+\+ b/(.+)$') { $cur = $Matches[1]; continue }
  if ($l -match '^\+\+\+ /dev/null') { $cur = ''; continue }
  if ($l -match '^--- ') { continue }
  if (-not $cur -or $cur -notmatch '\.md$') { continue }
  if ($l.Length -gt 1 -and $l[0] -eq '+' -and $l.Substring(1) -match $doneRx) {
    if (-not $added.ContainsKey($cur)) { $added[$cur] = New-Object System.Collections.ArrayList }
    [void] $added[$cur].Add($l.Substring(1).TrimEnd())
  } elseif ($l.Length -gt 1 -and $l[0] -eq '-' -and $l.Substring(1) -match $doneRx) {
    if (-not $removed.ContainsKey($cur)) { $removed[$cur] = New-Object System.Collections.ArrayList }
    [void] $removed[$cur].Add($l.Substring(1).TrimEnd())
  }
}
# fichiers neufs non suivis : toutes leurs lignes [x] sont neuves
foreach ($f in (Git-Lines (@('ls-files', '--others', '--exclude-standard', '--') + $scope))) {
  if ($f -notmatch '\.md$') { continue }
  $p = Join-Path $Root ($f -replace '/', '\')
  if (-not (Test-Path -LiteralPath $p)) { continue }
  foreach ($t in (Get-Content -LiteralPath $p -Encoding UTF8)) {
    if ($t -match $doneRx) {
      if (-not $added.ContainsKey($f)) { $added[$f] = New-Object System.Collections.ArrayList }
      [void] $added[$f].Add($t.TrimEnd())
    }
  }
}
$result = @()
foreach ($path in ($added.Keys | Sort-Object)) {
  $pool = New-Object System.Collections.ArrayList
  if ($removed.ContainsKey($path)) { $pool.AddRange(@($removed[$path])) }
  $fresh = @()
  foreach ($t in $added[$path]) {
    $i = $pool.IndexOf($t)
    if ($i -ge 0) { $pool.RemoveAt($i) } else { $fresh += $t }
  }
  if ($fresh.Count -gt 0) {
    $prios = @($fresh | ForEach-Object { if ($_ -match $doneRx) { $Matches[1] } })
    $result += [pscustomobject]@{ Path = $path; N = $fresh.Count; Prios = ($prios -join ', ') }
  }
}
if ($result.Count -eq 0) { Write-Output 'RIEN'; exit 0 }
foreach ($e in $result) { Write-Output ("{0} : {1} (prio:{2})" -f $e.Path, $e.N, $e.Prios) }
Write-Output ("TOTAL {0} documents, {1} lignes" -f $result.Count, (($result | Measure-Object -Property N -Sum).Sum))
if ($Groups -gt 0) {
  $g = [Math]::Min([Math]::Min($Groups, 7), $result.Count)
  $buckets = @(for ($k = 0; $k -lt $g; $k++) { , (New-Object System.Collections.ArrayList) })
  for ($i = 0; $i -lt $result.Count; $i++) { [void] $buckets[$i % $g].Add($result[$i].Path) }
  for ($k = 0; $k -lt $g; $k++) { Write-Output ("GROUPE {0} : {1}" -f ($k + 1), ($buckets[$k] -join ', ')) }
}
exit 0
