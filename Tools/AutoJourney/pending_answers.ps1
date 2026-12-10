# pending_answers.ps1 (2026-12-10, PENDING-1508) : ce qui attend une reponse de l'utilisateur, une ligne par element. Lecture seule.
# Constat du 2026-12-10 : le nettoyage 0a du 2026-12-09 a archive trois fiches Q SANS ligne Reponse (jamais presentees), et des lignes [?] de la
# file citaient des fiches supprimees depuis le 2026-11-07 ; ni status.ps1 ni session_gate.ps1 ne le voyaient.
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier> [-Root <copie principale>] [-Strict] [-Files "a,b"]
# Sortie (une ligne par element) :
#   [?] prio:N wt:X fiche <nom> : dans Retours\ | ARCHIVEE (<chemin>) | ARCHIVEE REPONDUE (<chemin>) | INTROUVABLE   -> <document source>   (ligne [?] d'Auto_Journey_File.md)
#   [?] prio:N wt:X SANS FICHE : <debut de la ligne> -> <document source>
#   SANS REPONSE Retours\<fiche>             (Retours\Q-*.md et E-*.md sans ligne Reponse)
#   ARCHIVEE SANS REPONSE Docs/Archive/Retours_*/Q-*.md
#   puis une ligne de bilan "pending_answers : ...".
# Reponse = une ligne qui commence par Reponse (accent permis, gras ou non, "(utilisateur, date)" permis) suivie de ':' et d'un texte, ou d'une ligne
#   non vide juste apres ; "(a remplir ...)" et "Reponse attendue" ne comptent pas.
#   NON COMPILE <doc>:<ligne> agent:<X> date:<d> [ANCIEN] : <ligne>   (lots non compiles, voir (d) plus bas)
# Code : 0 ; -Strict : 1 si une ligne [?] cite une fiche INTROUVABLE ou une fiche archivee REPONDUE (ligne restee [?]), si une ligne [?] n'a
#   aucune fiche (toute question a sa fiche dans Retours\), si une fiche Q archivee n'a pas de Reponse ou si un lot NON COMPILE a plus de 24 h
#   (session_gate -Phase Close).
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
$nQ = 0; $nMissing = 0; $nNoFiche = 0; $nStale = 0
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
      if ($hit.Count -and (Test-Answered (Read-Text $hit[0].FullName))) { $where = 'ARCHIVEE REPONDUE (' + (Rel $hit[0].FullName) + ') : ligne restee [?], a mettre a jour'; $nStale++ }
      elseif ($hit.Count) { $where = 'ARCHIVEE (' + (Rel $hit[0].FullName) + ')' } else { $where = 'INTROUVABLE (ni Retours\ ni Docs\Archive\Retours_*)'; $nMissing++ }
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
# (d) 2026-12-10 (demande de l'utilisateur) : lots NON COMPILE. Lignes de suivi = sections '## Avancement' / '## Taches' des documents de Docs\GDD
# et Docs\Sujets (les sources ; le Journal est de l'historique) + lignes MANUELLES d'EtapeDefini.md et d'Auto_Journey_File.md (hors bloc GENERE,
# copie des sources). Seule une mention d'ETAT compte : 'NON COMPILE' (casse et accents libres, pluriel permis) en element de liste (apres '(' ',' ';',
# 'C++' / 'lot' permis entre deux) et suivi de ')' ',' ';' ':' ou fin de ligne, ou suivi de ' :' ; une tache qui CITE des 'lots NON COMPILE' n'est
# pas un lot. Date du lot (suite du 2026-12-10, faux positif Fortifications.md:73) = git blame de la ligne (date d'auteur) ; ligne non commitee ou
# fichier non suivi = date de derniere modification du fichier ; seulement a defaut, la derniere date 'AAAA-MM-JJ [HH:mm]' ecrite avant la mention ;
# sans date = ANCIEN.
# -Strict : un lot de plus de 24 h = echec (compiler et tester, ou declarer le lot abandonne, au plus tard a la cloture suivante).
$inv = [Globalization.CultureInfo]::InvariantCulture
$nowAt = Get-Date
if ($Now) { $nowAt = [datetime]::ParseExact($Now, 'yyyy-MM-dd HH:mm', $inv) }
$ncRe = '(?i)((?<=[(,;]\s*(?:(?:C\+\+|lot)\s*,?\s*)*)NON COMPILES?(?=\s*(?:[),;:]|$))|NON COMPILES?(?=\s+:))'
$dateRe = '(20\d\d-\d\d-\d\d)(?:[ T](\d{1,2}):(\d)([0-9x]))?'
$agentRe = '(?<![A-Za-z0-9])[A-Z][A-Z0-9]+(?:-[A-Z][A-Z0-9]*)*-\d{3,4}[a-z]{0,3}(?![A-Za-z0-9])'
function Get-NcLine([string]$Rel, [int]$No, [string]$Line, [string]$Abs) {
  $flat = $Line.Replace([string][char]0xE9, 'e').Replace([string][char]0xC9, 'E')
  $m = [regex]::Match($flat, $ncRe)
  if (-not $m.Success) { return $null }
  $at = $null; $dTxt = 'sans date'
  # suite du 2026-12-10 : 1) git blame (date d'auteur de la ligne) ; 2) ligne non commitee / fichier non suivi : date du fichier ; 3) le texte
  $bl = @(& git.exe -C $Root blame --porcelain -L "$No,$No" -- $Rel 2>$null)
  if ($LASTEXITCODE -eq 0 -and $bl.Count -and $bl[0] -notmatch '^0{40} ') {
    $bt = @($bl | Where-Object { $_ -like 'author-time *' } | Select-Object -First 1)
    if ($bt.Count) { $at = [DateTimeOffset]::FromUnixTimeSeconds([int64]$bt[0].Substring(12).Trim()).LocalDateTime; $dTxt = $at.ToString('yyyy-MM-dd HH:mm') + ' (git)' }
  }
  if ($null -eq $at -and $Abs) { try { $at = (Get-Item -LiteralPath $Abs -ErrorAction Stop).LastWriteTime; $dTxt = $at.ToString('yyyy-MM-dd HH:mm') + ' (fichier)' } catch { $at = $null } }
  $ds = @([regex]::Matches($flat, $dateRe))
  $d = @($ds | Where-Object { $_.Index -lt $m.Index } | Select-Object -Last 1)
  if (-not $d.Count) { $d = @($ds | Select-Object -First 1) }
  if ($null -eq $at -and $d.Count) {
    $g = $d[0].Groups; $dTxt = $d[0].Value + ' (texte)'
    $hm = if ($g[2].Success) { '{0:00}:{1}{2}' -f [int]$g[2].Value, $g[3].Value, ($g[4].Value -replace 'x', '0') } else { '00:00' }
    $tmpAt = [datetime]::MinValue
    if ([datetime]::TryParseExact($g[1].Value + ' ' + $hm, 'yyyy-MM-dd HH:mm', $inv, [Globalization.DateTimeStyles]::None, [ref]$tmpAt)) { $at = $tmpAt }
  }
  $ag = [regex]::Match($Line, $agentRe)
  $old = ($null -eq $at) -or (($nowAt - $at).TotalHours -gt 24)
  $ext = $Line.Trim(); if ($ext.Length -gt 90) { $ext = $ext.Substring(0, 90) + '...' }
  [pscustomobject]@{ Old = $old; Text = ("NON COMPILE {0}:{1} agent:{2} date:{3}{4} : {5}" -f $Rel, $No, $(if ($ag.Success) { $ag.Value } else { '?' }), $dTxt, $(if ($old) { ' ANCIEN (> 24 h ou sans date)' } else { '' }), $ext) }
}
$ncAll = New-Object System.Collections.Generic.List[object]
foreach ($top in 'EtapeDefini.md', 'Auto_Journey_File.md') {
  $ls = @((Read-Text (Join-Path $Root $top)) -split "`r?`n"); $inGen = $false
  for ($i = 0; $i -lt $ls.Count; $i++) {
    if ($ls[$i] -match '^<!-- GENERE debut') { $inGen = $true; continue }
    if ($ls[$i] -match '^<!-- GENERE fin') { $inGen = $false; continue }
    if ($inGen) { continue }
    $r = Get-NcLine $top ($i + 1) $ls[$i] (Join-Path $Root $top); if ($r) { $ncAll.Add($r) }
  }
}
foreach ($sub in 'Docs\GDD', 'Docs\Sujets') {
  foreach ($doc in @(Get-ChildItem (Join-Path $Root $sub) -Recurse -File -Filter '*.md' -ErrorAction SilentlyContinue | Sort-Object FullName)) {
    $ls = @((Read-Text $doc.FullName) -split "`r?`n"); $inSec = $false
    for ($i = 0; $i -lt $ls.Count; $i++) {
      if ($ls[$i] -match '^#{1,2}\s') { $inSec = ($ls[$i] -match '^##\s+(Avancement|T\S*ches)\s*$'); continue }
      if (-not $inSec) { continue }
      $r = Get-NcLine (Rel $doc.FullName) ($i + 1) $ls[$i] $doc.FullName; if ($r) { $ncAll.Add($r) }
    }
  }
}
foreach ($r in $ncAll) { Write-Output $r.Text }
$nNc = $ncAll.Count; $nNcOld = @($ncAll | Where-Object { $_.Old }).Count
Write-Output ("pending_answers : {0} ligne(s) [?] ({1} fiche(s) introuvable(s), {2} sans fiche, {3} fiche(s) archivee(s) repondue(s)) ; {4} fiche(s) Retours\ sans Reponse ; {5} fiche(s) Q archivee(s) sans Reponse ; {6} lot(s) NON COMPILE ({7} de plus de 24 h)" -f $nQ, $nMissing, $nNoFiche, $nStale, $nOpen, $nArc, $nNc, $nNcOld)
if ($Strict -and ($nMissing -gt 0 -or $nNoFiche -gt 0 -or $nStale -gt 0 -or $nArc -gt 0 -or $nNcOld -gt 0)) {
  Write-Output ("STRICT FAIL : lignes [?] : {0} fiche(s) introuvable(s), {1} sans fiche, {2} fiche(s) archivee(s) deja repondue(s) ; {3} fiche(s) Q archivee(s) sans Reponse ; {4} lot(s) NON COMPILE de plus de 24 h : une question a sa fiche dans Retours\ (sinon [ ] / [B]) ; une ligne repondue quitte [?] ; compiler et tester le lot, ou le declarer abandonne" -f $nMissing, $nNoFiche, $nStale, $nArc, $nNcOld)
  exit 1
}
exit 0
