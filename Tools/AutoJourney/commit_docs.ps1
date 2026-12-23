# commit_docs.ps1 (L9-5) : commite les SEULS docs de la copie principale (Auto_Journey*.md, EtapeDefini.md, Retours\*, Placeholders*.txt/md, *InProgress.md suivis, Docs\SessionEnd.txt), jamais du code.
# A lancer par la session avant CHAQUE Launch et Merge : des docs non commites de la copie principale ont bloque l'avance rapide deux fois.
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier> [-Root C:\Users\baudo\Documents\MyCrusader] [-Message "Docs: ..."] [-DryRun]
# Sortie : la liste des fichiers, puis "commit <sha> : n fichier(s)" ou "rien a committer" ; code 0 ; code 2 si -Root n'est pas un depot git.
# Ne touche ni au code modifie ni aux autres fichiers deja indexes (git commit -- <chemins> ne prend que ces chemins).
# L14-12 (2026-11-14) : -Only "a,b,..." (chemins relatifs a -Root, \ ou /, separes par des virgules : -File passe "a,b" en une seule chaine)
# commite CES docs seuls (une archive de l'agent de docs avait embarque Auto_Journey_Jour.md et des fiches E d'autres sessions) ; un chemin hors
# de la liste des docs = refus (code 3, aucun commit) ; un *InProgress.md neuf NOMME est accepte. Test : commit_docs_test.ps1.
# L29-8 (2026-11-26, SAURON-1126m) : -Lines "<texte>||<texte>" (textes litteraux separes par ||, valable avec -Only d'UN SEUL fichier deja suivi) ne
# commite que les BLOCS modifies (git diff -U0 HEAD) dont une ligne ajoutee ou retiree contient un de ces textes : les lignes des autres sessions restent
# modifiees dans l'arbre, hors du commit (index temporaire : read-tree HEAD + apply --cached du patch filtre + commit-tree + update-ref, puis reset du
# chemin). Aucun texte trouve = code 5, plusieurs fichiers / fichier non suivi = code 4, aucun commit. Sans -Lines : comportement inchange.
# Un commit qui emporte EtapeDefini.md lance d'abord eol_check.ps1 -Root <Root> -Fix (arbre en CRLF, jamais de fins de ligne melees ni de LF).
# Documents de sujet (2026-12-01) : + Docs\GDD\**, Docs\Sujets\** (pas GDD.md, commite par son nom). Avant de commiter (hors -DryRun, et hors -Only
# sans document de sujet, file ni EtapeDefini), make_tracking.ps1 regenere les blocs ; s'il echoue : code 6, aucun commit. Avec -Only, les fichiers
# generes non nommes restent modifies (le prochain commit_docs les prend). Test : tracking_tools_test.ps1.
# Octet NUL (2026-12-02, GALADRIEL-1750) : un doc qui contient un octet NUL (fichier corrompu) est refuse : code 7, aucun commit, le fichier est nomme.
# Rapports d'agents (2026-12-19, SAURON-1801, axe 8) : -Only accepte Docs\Rapports\<nom>.md|.txt (a plat, nomme ; ni sous-dossier ni .log ni code) : INTEG-1230 etait bloquee par ENONCE-GALADRIEL-1145.txt et GALADRIEL-1145.md (refus code 3). Jamais balayes sans -Only.
# Code 9 (2026-12-21, FARAMIR-1840, prio:338) : git add ou git commit a echoue, ou HEAD inchange apres le commit : message ERREUR, jamais "commit <sha>" sur l'ancien HEAD.
# L'ancien chemin d'un renommage (git mv) dans -Only est accepte : il n'est pas ajoute (deja indexe en suppression) mais il est commite avec le nouveau.
param(
  [string]$Root ='C:\Users\baudo\Documents\MyCrusader',
  [string]$Message = '',
  [string[]]$Only = @(),
  [Alias('Lines')][string[]]$LineTexts = @(),
  [switch]$DryRun
)
$ErrorActionPreference = 'Continue'
$inside = (& git.exe -C $Root rev-parse --is-inside-work-tree 2>$null | Out-String).Trim()
if ($inside -ne 'true') { Write-Output "ERREUR : $Root n'est pas un depot git"; exit 2 }
# L10-tool (2026-11-11) : + Placeholders*.txt/md, *InProgress.md SUIVIS (un *InProgress.md neuf non suivi reste hors du commit), Docs/SessionEnd.txt (meme liste que $mdocOk de session_gate -Phase Merge)
$Specs = @(':(glob)Auto_Journey*.md', 'EtapeDefini.md', 'Retours', ':(glob)Placeholders*.txt', ':(glob)Placeholders*.md', ':(glob)*InProgress.md', 'Docs/SessionEnd.txt', ':(glob)Docs/GDD/**/*.md', ':(glob)Docs/Sujets/**/*.md')
$UntrackedSkip = '(^|/)[^/]*InProgress\.md$'
$Only = @($Only | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().Replace('\', '/') } | Where-Object { $_ })
$LineTexts = @($LineTexts | ForEach-Object { $_ -split '\|\|' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($LineTexts.Count -gt 0 -and $Only.Count -ne 1) { Write-Output 'ERREUR : -Lines demande -Only avec UN SEUL fichier'; exit 4 }
if ($Only.Count -gt 0) {
  $DocRe = '^(Auto_Journey[^/]*\.md|EtapeDefini\.md|Retours/.+|Placeholders[^/]*\.(txt|md)|[^/]*InProgress\.md|Docs/SessionEnd\.txt|Docs/Archive/([^/.][^/]*/)*[^/]+\.(md|txt)|Docs/Priorite_[^/]+\.md|Docs/Rapports/[^/.][^/]*\.(md|txt)|Docs/(GDD|Sujets)/.+\.md)$'   # = $Specs + Docs/Priorite_*.md (survey des priorites, nomme seulement ; SAURON-1124si) + Docs/Rapports/<nom>.md|.txt (rapports et enonces d'agents, nommes, a plat ; SAURON-1801, INTEG-1230)
  $bad = @($Only | Where-Object { $_ -notmatch $DocRe })
  if ($bad.Count -gt 0) { Write-Output ("ERREUR : -Only hors des docs (jamais du code ni un autre fichier) : " + ($bad -join ', ')); exit 3 }
  $Specs = @($Only | ForEach-Object { ':(literal)' + $_ })
  $UntrackedSkip = '^$never'
}
if (-not $DryRun -and ($Only.Count -eq 0 -or @($Only | Where-Object { $_ -match '^(Docs/(GDD|Sujets)/|EtapeDefini\.md$|Auto_Journey_File\.md$)' }).Count -gt 0)) {
  $gen = (& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'make_tracking.ps1') -Root $Root 2>&1 | Out-String).Trim()
  if ($LASTEXITCODE -ne 0) { Write-Output $gen; Write-Output 'ERREUR : generation du suivi en echec, rien commite'; exit 6 }
  if ($gen -match 'ecrit : [A-Z]') { Write-Output $gen }
}
# 2026-12-23 : .gitignore ignore tout Docs/Rapports/ ; avec -Only, un chemin NOMME et ignore compte comme neuf (status --ignored : "!! " lu "?? ", ls-files sans
# --exclude-standard, git add -f). Sans -Only rien ne change : un fichier ignore n'est jamais balaye. Test : commit_docs_test.ps1 (cas "Docs/Rapports/ ignore").
$IgnArgs = @(); if ($Only.Count -gt 0) { $IgnArgs = @('--ignored=matching') }   # tableau, jamais @var d'une chaine seule (PS 5.1 la decoupe en caracteres)
$lines = @(& git.exe -C $Root -c core.quotepath=false status --porcelain -uall $IgnArgs -- @Specs 2>$null | Where-Object { $_ } | ForEach-Object { if ($_ -like '!! *') { '?? ' + $_.Substring(3) } else { $_ } } | Where-Object { -not ($_ -match '^\?\? ' -and $_.Substring(3).Trim('"') -match $UntrackedSkip) })
if ($lines.Count -eq 0) { Write-Output 'rien a committer (aucun doc modifie)'; exit 0 }
foreach ($l in $lines) { Write-Output ("  " + $l) }
# Lecon du 2026-11-30 (GALADRIEL-1750) : un doc qui contient un octet NUL (ecriture UTF-16 ou binaire, fichier corrompu) n'est jamais commite : code 7, aucun commit
$nulFiles = @()
foreach ($l in $lines) {
  $rel = $l.Substring(3).Trim()
  if ($rel -match ' -> ') { $rel = ($rel -split ' -> ')[-1] }
  $rel = $rel.Trim('"')
  $abs = Join-Path $Root ($rel.Replace('/', '\'))
  if (Test-Path -LiteralPath $abs -PathType Leaf) {
    if ([Array]::IndexOf([IO.File]::ReadAllBytes($abs), [byte]0) -ge 0) { $nulFiles += $rel }
  }
}
if ($nulFiles.Count -gt 0) { Write-Output ('ERREUR : octet NUL dans ' + ($nulFiles -join ', ') + ' : rien commite (fichier corrompu : le reecrire en UTF-8)'); exit 7 }
# 2026-12-10 (PENDING-1508) : le 0a du 2026-12-09 avait archive des fiches Q jamais presentees. Une fiche Q AJOUTEE ou DEPLACEE sous
# Docs/Archive/Retours_*/ sans ligne Reponse (pending_answers.ps1 -Files) est refusee : code 8, aucun commit. Test : pending_answers_test.ps1.
$arcQ = @($lines | Where-Object { $_.Substring(0, 2) -match '[AR?]' } | ForEach-Object { $r = $_.Substring(3).Trim(); if ($r -match ' -> ') { $r = ($r -split ' -> ')[-1] }; $r.Trim('"') } | Where-Object { $_ -match '^Docs/Archive/Retours_[^/]+/(.+/)?Q-[^/]+\.md$' })
if ($arcQ.Count -gt 0) {
  $paOut = (& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'pending_answers.ps1') -Root $Root -Files ($arcQ -join ',') 2>&1 | Out-String).Trim()
  if ($LASTEXITCODE -ne 0) { Write-Output $paOut; Write-Output 'ERREUR : fiche Q archivee sans Reponse : rien commite (poser la question a l''utilisateur, ou garder la fiche dans Retours\)'; exit 8 }
}
if ($DryRun) { Write-Output ("DryRun : {0} fichier(s) seraient commites" -f $lines.Count); exit 0 }
# L29-8 : EtapeDefini.md passe par eol_check -Fix avant tout add (un LF seul y est reparti dans un commit de docs)
if (@($lines | Where-Object { $_ -match '(^|[ /])EtapeDefini\.md$' }).Count -gt 0) { & (Join-Path $PSScriptRoot 'eol_check.ps1') -Root $Root -Fix | Out-Null }
if ($LineTexts.Count -gt 0) {
  $f = $Only[0]
  & git.exe -C $Root cat-file -e ("HEAD:" + $f) 2>$null
  if ($LASTEXITCODE -ne 0) { Write-Output ("ERREUR : -Lines demande un fichier deja suivi (absent de HEAD) : " + $f); exit 4 }
  $latin = [Text.Encoding]::GetEncoding(28591)   # octets 1 pour 1 : le patch garde ses octets UTF-8 intacts
  $needles = @($LineTexts | ForEach-Object { $latin.GetString([Text.Encoding]::UTF8.GetBytes($_)) })
  $stamp = [guid]::NewGuid().ToString('N').Substring(0, 8)
  $patchFile = Join-Path ([IO.Path]::GetTempPath()) ("commit_docs_$stamp.patch")
  $idxFile = Join-Path ([IO.Path]::GetTempPath()) ("commit_docs_$stamp.index")
  & git.exe -C $Root -c core.quotepath=false diff -U0 --no-color --no-renames "--output=$patchFile" HEAD -- $f 2>$null
  $raw = if (Test-Path $patchFile) { $latin.GetString([IO.File]::ReadAllBytes($patchFile)) } else { '' }
  $head = New-Object System.Collections.Generic.List[string]; $hunks = New-Object System.Collections.Generic.List[object]; $cur = $null
  foreach ($l in ($raw -split "`n")) {
    if ($l -like '@@ *') { $cur = New-Object System.Collections.Generic.List[string]; $hunks.Add($cur) }
    if ($null -ne $cur) { $cur.Add($l) } else { $head.Add($l) }
  }
  $keep = @($hunks | Where-Object {
    $hit = $false
    foreach ($hl in ($_ | Select-Object -Skip 1)) { if ($hl -match '^[+-]') { $txt = $hl.Substring(1); foreach ($nd in $needles) { if ($txt.Contains($nd)) { $hit = $true } } } }
    $hit
  })
  if ($keep.Count -eq 0) { Remove-Item $patchFile -ErrorAction SilentlyContinue; Write-Output ('ERREUR : aucun bloc modifie de ' + $f + ' ne contient un texte de -Lines : rien commite'); exit 5 }
  $body = (@($head | Where-Object { $_ -ne '' }) + @($keep | ForEach-Object { $_ }) | Where-Object { $_ -ne '' }) -join "`n"
  [IO.File]::WriteAllBytes($patchFile, $latin.GetBytes($body + "`n"))
  $oldIdx = $env:GIT_INDEX_FILE
  try {
    $env:GIT_INDEX_FILE = $idxFile
    & git.exe -C $Root read-tree HEAD 2>&1 | Out-Null
    $ap = & git.exe -C $Root apply --cached --unidiff-zero $patchFile 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { Write-Output ("ERREUR : git apply du patch filtre a echoue : " + $ap.Trim()); exit 5 }
    $tree = (& git.exe -C $Root write-tree 2>$null | Out-String).Trim()
  } finally { if ($null -eq $oldIdx) { Remove-Item Env:GIT_INDEX_FILE -ErrorAction SilentlyContinue } else { $env:GIT_INDEX_FILE = $oldIdx }; Remove-Item $idxFile -ErrorAction SilentlyContinue }
  $parent = (& git.exe -C $Root rev-parse HEAD 2>$null | Out-String).Trim()
  if (-not $Message) { $Message = 'Docs: session docs ' + (Get-Date -Format 'yyyy-MM-dd HH:mm') }
  $newSha = (& git.exe -C $Root commit-tree $tree -p $parent -m $Message 2>$null | Out-String).Trim()
  & git.exe -C $Root update-ref HEAD $newSha $parent 2>&1 | Out-Null
  & git.exe -C $Root reset -q HEAD -- $f 2>&1 | Out-Null   # l'index du chemin suit le nouveau HEAD ; l'arbre garde les lignes des autres sessions
  Remove-Item $patchFile -ErrorAction SilentlyContinue
  Write-Output ('commit {0} : 1 fichier(s), {1} bloc(s) sur {2} (-Lines)' -f (& git.exe -C $Root rev-parse --short HEAD 2>$null | Out-String).Trim(), $keep.Count, $hunks.Count)
  exit 0
}
# Chemins EXPLICITES (un dossier comme pathspec de "git commit --" omet les fichiers SUPPRIMES : bug L9-5 trouve par commit_docs_test)
$tracked = @(& git.exe -C $Root -c core.quotepath=false diff --name-only --no-renames HEAD -- @Specs 2>$null | Where-Object { $_ })
$ExclArgs = @('--exclude-standard'); if ($Only.Count -gt 0) { $ExclArgs = @() }   # -Only : chemins nommes, meme ignores (2026-12-23)
$new = @(& git.exe -C $Root -c core.quotepath=false ls-files --others $ExclArgs -- @Specs 2>$null | Where-Object { $_ -and $_ -notmatch $UntrackedSkip })
$paths = @($tracked + $new | Sort-Object -Unique)
if ($paths.Count -eq 0) { Write-Output 'rien a committer (aucun chemin de doc)'; exit 0 }
# 2026-12-21 (FARAMIR-1840, prio:338) : l'ANCIEN chemin d'un git mv (absent de l'arbre ET de l'index, suppression deja indexee) fait echouer "git add -A -- <chemins>"
# en bloc ("fatal: pathspec ... did not match") : rien n'etait ajoute, "git commit -- <chemins>" refusait alors le fichier non suivi, et le code de sortie etait jete : la
# ligne "commit <sha>" annoncait l'ancien HEAD. Ces chemins sont retires de l'add (ils restent dans le commit), et un echec de add / commit ou un HEAD inchange = code 9.
$addable = @($paths | Where-Object { (Test-Path -LiteralPath (Join-Path $Root $_.Replace('/', '\'))) -or (@(& git.exe -C $Root ls-files -- (':(literal)' + $_) 2>$null | Where-Object { $_ }).Count -gt 0) })
if ($addable.Count -gt 0) {
  $ForceArgs = @(); if ($Only.Count -gt 0) { $ForceArgs = @('-f') }   # -Only : un rapport nomme sous Docs/Rapports/ (ignore) s'ajoute quand meme (2026-12-23)
  $addOut = (& git.exe -C $Root add -A $ForceArgs -- @addable 2>&1 | Out-String).Trim()
  if ($LASTEXITCODE -ne 0) { Write-Output $addOut; Write-Output 'ERREUR : git add a echoue, rien commite'; exit 9 }
}
if (-not $Message) { $Message = 'Docs: session docs ' + (Get-Date -Format 'yyyy-MM-dd HH:mm') }
$headBefore = (& git.exe -C $Root rev-parse HEAD 2>$null | Out-String).Trim()
$commitOut = (& git.exe -C $Root commit -q -m $Message -- @paths 2>&1 | Out-String).Trim()
$commitCode = $LASTEXITCODE
$headAfter = (& git.exe -C $Root rev-parse HEAD 2>$null | Out-String).Trim()
if ($commitCode -ne 0 -or $headAfter -eq $headBefore) {
  if ($commitOut) { Write-Output $commitOut }
  Write-Output ("ERREUR : git commit a echoue (code {0}, HEAD {1}) : rien commite, les fichiers restent modifies" -f $commitCode, $(if ($headAfter -eq $headBefore) { 'inchange' } else { 'change' }))
  exit 9
}
$sha = (& git.exe -C $Root rev-parse --short HEAD 2>$null | Out-String).Trim()
Write-Output ("commit {0} : {1} fichier(s)" -f $sha, $lines.Count)
exit 0
