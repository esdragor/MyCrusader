# pending_answers.ps1 (2026-12-10, PENDING-1508) : ce qui attend une reponse de l'utilisateur, une ligne par element. Lecture seule.
# Constat du 2026-12-10 : le nettoyage 0a du 2026-12-09 a archive trois fiches Q SANS ligne Reponse (jamais presentees), et des lignes [?] de la
# file citaient des fiches supprimees depuis le 2026-11-07 ; ni status.ps1 ni session_gate.ps1 ne le voyaient.
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier> [-Root <copie principale>] [-Strict] [-Files "a,b"]
# Sortie (une ligne par element) :
#   [?] prio:N wt:X fiche <nom> : dans Retours\ | ARCHIVEE (<chemin>) | INTROUVABLE   -> <document source>   (ligne [?] d'Auto_Journey_File.md)
#   [?] prio:N wt:X SANS FICHE : <debut de la ligne> -> <document source>
#   SANS REPONSE Retours\<fiche>             (Retours\Q-*.md et E-*.md sans ligne Reponse)
#   ARCHIVEE SANS REPONSE Docs/Archive/Retours_*/Q-*.md
#   puis une ligne de bilan "pending_answers : ...".
# Reponse = une ligne qui commence par Reponse / Réponse (gras ou non, "(utilisateur, date)" permis) suivie de ':' et d'un texte, ou d'une ligne
#   non vide juste apres ; "(a remplir ...)" et "Reponse attendue" ne comptent pas.
# Code : 0 ; -Strict : 1 si une ligne [?] cite une fiche INTROUVABLE ou si une fiche Q archivee n'a pas de Reponse (session_gate -Phase Close).
# -Files "a,b" (chemins relatifs a -Root ou absolus) : controle seulement ces fiches Q-*.md (les autres sont ignorees) ; code 1 si l'une n'a pas
#   de Reponse (commit_docs.ps1 refuse ainsi d'archiver une fiche Q sans Reponse). Test : pending_answers_test.ps1.
param(
  [string]$Root = 'C:\Users\baudo\Documents\MyCrusader',
  [string[]]$Files = @(),
  [switch]$Strict,
  [string]$Now = ''        # (d) heure de reference 'yyyy-MM-dd HH:mm' (tests) ; defaut : l'horloge
)
$ErrorActionPreference = 'Continue'
$utf8 = New-Object Text.UTF8Encoding($false)
function Read-Text([string]$Path) { try { [IO.File]::ReadAllText($Path, $utf8) } catch { '' } }
function Test-Answered([string]$Text) {
  $ls = @($Text -split "`r?`n")
  for ($i = 0; $i -lt $ls.Count; $i++) {
    if ($ls[$i] -notmatch '(?i)^\s*[*_]*R(e|\u00e9|\u00c9)ponse\b(?!\s+attendue)[^:]*:[*_]*\s*(.*)$') { continue }
    $v = $Matches[2].Trim()
    if (-not $v) { for ($j = $i + 1; $j -lt $ls.Count; $j++) { if ($ls[$j].Trim()) { $v = $ls[$j].Trim(); if ($v -match '^#') { $v = '' }; break } } }
    if ($v -and $v -notmatch '(?i)^[\(\[]?\s*(a|\u00e0)\s+(remplir|compl(e|\u00e9)ter)' -and $v -notmatch '^(\.\.\.|_+|\u2026)$') { return $true }
  }
  return $false
}
$Files = @($Files | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($Files.Count -gt 0) {
  $bad = 0
  foreach ($f in $Files) {
    if ((Split-Path $f -Leaf) -notmatch '^Q-.+\.md$') { continue }
    $p = if ([IO.Path]::IsPathRooted($f)) { $f } else { Join-Path $Root ($f.Replace('/', '\')) }
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { continue }
    if (-not (Test-Answered (Read-Text $p))) { $bad++; Write-Output ("SANS REPONSE {0} : fiche Q sans ligne 'Reponse:' (la poser a l'utilisateur, jamais l'archiver sans reponse)" -f $f) }
  }
  exit $(if ($bad) { 1 } else { 0 })
}
$retDir = Join-Path $Root 'Retours'
$arcDir = Join-Path $Root 'Docs\Archive'
$arcFiles = @(Get-ChildItem $arcDir -Directory -Filter 'Retours_*' -ErrorAction SilentlyContinue | ForEach-Object { Get-ChildItem $_.FullName -Recurse -File -Filter '*.md' -ErrorAction SilentlyContinue })
function Rel([string]$Path) { $Path.Substring($Root.TrimEnd('\').Length + 1).Replace('\', '/') }
$nQ = 0; $nMissing = 0; $nNoFiche = 0
foreach ($l in @((Read-Text (Join-Path $Root 'Auto_Journey_File.md')) -split "`r?`n" | Where-Object { $_ -match '^\s*- \[\?\]' })) {
  $nQ++
  $tag = if ($l -match '\{prio:(\d+)\s+wt:([^}\s]+)\}') { "prio:$($Matches[1]) wt:$($Matches[2])" } else { 'prio:? wt:?' }
  $src = if ($l -match '->\s*(\S+\.md)\s*$') { $Matches[1] } else { '?' }
  $names = @([regex]::Matches($l, '(?<![A-Za-z0-9_-])(Q|E|BUG)-[A-Za-z0-9_.-]*[A-Za-z0-9_]\.md') | ForEach-Object { $_.Value } | Select-Object -Unique)
  if ($names.Count -eq 0) {
    $nNoFiche++
    $body = ($l -replace '^\s*- \[\?\]\s*(\{[^}]*\}\s*)?', '' -replace '\s*->\s*\S+\.md\s*$', '')
    if ($body.Length -gt 70) { $body = $body.Substring(0, 70) + '...' }
    Write-Output ("[?] {0} SANS FICHE : {1} -> {2}" -f $tag, $body, $src); continue
  }
  foreach ($n in $names) {
    if (Test-Path -LiteralPath (Join-Path $retDir $n) -PathType Leaf) { $where = 'dans Retours\' }
    else {
      $hit = @($arcFiles | Where-Object { $_.Name -eq $n } | Select-Object -First 1)
      if ($hit.Count) { $where = 'ARCHIVEE (' + (Rel $hit[0].FullName) + ')' } else { $where = 'INTROUVABLE (ni Retours\ ni Docs\Archive\Retours_*)'; $nMissing++ }
    }
    Write-Output ("[?] {0} fiche {1} : {2} -> {3}" -f $tag, $n, $where, $src)
  }
}
$nOpen = 0
foreach ($f in @(Get-ChildItem $retDir -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(Q|E)-.+\.md$' } | Sort-Object Name)) {
  if (-not (Test-Answered (Read-Text $f.FullName))) { $nOpen++; Write-Output ("SANS REPONSE Retours\{0}" -f $f.Name) }
}
$nArc = 0
foreach ($f in @($arcFiles | Where-Object { $_.Name -match '^Q-.+\.md$' } | Sort-Object FullName)) {
  if (-not (Test-Answered (Read-Text $f.FullName))) { $nArc++; Write-Output ("ARCHIVEE SANS REPONSE {0}" -f (Rel $f.FullName)) }
}
Write-Output ("pending_answers : {0} ligne(s) [?] ({1} fiche(s) introuvable(s), {2} sans fiche) ; {3} fiche(s) Retours\ sans Reponse ; {4} fiche(s) Q archivee(s) sans Reponse" -f $nQ, $nMissing, $nNoFiche, $nOpen, $nArc)
if ($Strict -and ($nMissing -gt 0 -or $nArc -gt 0)) {
  Write-Output ("STRICT FAIL : {0} fiche(s) citee(s) par une ligne [?] introuvable(s), {1} fiche(s) Q archivee(s) sans Reponse : poser la question a l'utilisateur (ou repasser la ligne en [ ] / [B] si ce n'est pas une question)" -f $nMissing, $nArc)
  exit 1
}
exit 0
