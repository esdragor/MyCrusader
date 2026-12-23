# commit_docs_test.ps1 : test d'effet de commit_docs.ps1 (L9-5). Aucun C++, aucun editeur ; travaille sur un VRAI depot git jetable dans %TEMP%.
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier>   (une ligne PASS/FAIL par cas, code 1 s'il y a un FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'commit_docs.ps1'
$Gate = Join-Path $Here 'session_gate.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
function Git { param([string]$Repo) & git.exe -C $Repo @args 2>&1 }   # git.exe : a bare "git" would call this function again (names are case-insensitive)
function Put([string]$Repo, [string]$Rel, [string]$Text) {
  $p = Join-Path $Repo $Rel
  $d = Split-Path $p -Parent
  if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
  [IO.File]::WriteAllText($p, $Text)
}
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('commitdocs-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$Repo = Join-Path $Tmp 'main'
New-Item -ItemType Directory -Path $Repo -Force | Out-Null
Git $Repo init -q | Out-Null
Git $Repo config user.name 'Test' | Out-Null
Git $Repo config user.email 'test@example.com' | Out-Null
Git $Repo config core.autocrlf false | Out-Null
Put $Repo 'Auto_Journey_Jour.md' 'v1'
Put $Repo 'Auto_Journey_File.md' 'v1'
Put $Repo 'EtapeDefini.md' 'v1'
Put $Repo 'Retours/E-old.md' 'v1'
Put $Repo 'Retours/E-keep.md' 'v1'
Put $Repo 'Source/x.cpp' 'int x;'
Put $Repo 'other.md' 'v1'
Put $Repo 'Placeholders.txt' 'v1'
Put $Repo 'PlaceholdersInProgress.md' 'v1'
Put $Repo 'FooInProgress.md' 'v1'
Put $Repo 'Docs/SessionEnd.txt' 'v1'
Put $Repo 'Docs/Archive/OldInProgress.md' 'v1'
Put $Repo 'Docs/Priorite_X.md' 'v1'
Put $Repo 'Docs/Autre.md' 'v1'
Git $Repo add -A | Out-Null
Git $Repo commit -q -m 'init' | Out-Null
$Head0 = (Git $Repo rev-parse HEAD | Out-String).Trim()

Check (Test-Path $Tool) 'commit_docs.ps1 existe'
if (-not (Test-Path $Tool)) { Write-Output "commit_docs_test : $Fails FAIL"; exit 1 }

# Etat de depart : docs modifies / supprimes / nouveaux + du CODE modifie + un fichier hors docs deja indexe
Put $Repo 'Auto_Journey_Jour.md' 'v2'
Put $Repo 'EtapeDefini.md' 'v2'
Remove-Item (Join-Path $Repo 'Retours/E-old.md')
Put $Repo 'Retours/E-new.md' 'v1'
Put $Repo 'Source/x.cpp' 'int x; int y;'
Put $Repo 'other.md' 'v2'
Git $Repo add other.md | Out-Null
# L10-tool (2026-11-11) : Placeholders*, *InProgress.md SUIVIS, Docs/SessionEnd.txt sont aussi des docs ; un *InProgress.md NON suivi ou Docs/Archive/ ne le sont pas
Put $Repo 'Placeholders.txt' 'v2'
Put $Repo 'PlaceholdersInProgress.md' 'v2'
Put $Repo 'FooInProgress.md' 'v2'
Put $Repo 'Docs/SessionEnd.txt' 'v2'
Put $Repo 'Docs/Archive/OldInProgress.md' 'v2'
Put $Repo 'NewInProgress.md' 'v1'

# --- DryRun : liste, ne committe pas
$dry = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -DryRun | Out-String
$codeDry = $LASTEXITCODE
Check ($codeDry -eq 0 -and $dry -match 'Auto_Journey_Jour\.md' -and $dry -match 'E-new\.md' -and $dry -match 'E-old\.md' -and $dry -match 'Placeholders\.txt' -and $dry -match 'PlaceholdersInProgress\.md' -and $dry -match 'FooInProgress\.md' -and $dry -match 'SessionEnd\.txt') 'DryRun: liste les docs (modifie, nouveau, supprime, Placeholders, *InProgress.md suivi, SessionEnd.txt)' "code=$codeDry out=$dry"
Check ($dry -notmatch 'x\.cpp' -and $dry -notmatch 'other\.md' -and $dry -notmatch 'NewInProgress' -and $dry -notmatch 'OldInProgress') 'DryRun: ne liste ni le code ni les fichiers hors docs' $dry
Check ((Git $Repo rev-parse HEAD | Out-String).Trim() -eq $Head0) 'DryRun: aucun commit cree'

# --- Vrai passage
$out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo | Out-String
$code = $LASTEXITCODE
$Head1 = (Git $Repo rev-parse HEAD | Out-String).Trim()
Check ($code -eq 0 -and $Head1 -ne $Head0) 'commit cree (code 0, HEAD avance)' "code=$code out=$out"
Check ((Git $Repo rev-list --count "$Head0..HEAD" | Out-String).Trim() -eq '1') 'exactement 1 commit'
$files = @(Git $Repo show --name-only --no-renames --format= HEAD | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
$expect = @('Auto_Journey_Jour.md', 'EtapeDefini.md', 'Retours/E-new.md', 'Retours/E-old.md', 'Placeholders.txt', 'PlaceholdersInProgress.md', 'FooInProgress.md', 'Docs/SessionEnd.txt') | Sort-Object
Check ((($files | Sort-Object) -join '|') -eq ($expect -join '|')) 'le commit contient EXACTEMENT les docs (y compris la suppression et le nouveau Retours)' ($files -join ', ')
$st = @(Git $Repo status --short | ForEach-Object { "$_" })
Check (($st | Where-Object { $_ -match 'Source/x\.cpp' }).Count -eq 1 -and ($st | Where-Object { $_ -match '^ M Source/x\.cpp' }).Count -eq 1) 'le code modifie reste NON commite' ($st -join ' ; ')
Check (($st | Where-Object { $_ -match '^M  other\.md' }).Count -eq 1) 'un fichier hors docs deja indexe reste indexe, hors du commit' ($st -join ' ; ')
$msg = (Git $Repo log -1 --format=%B | Out-String)
Check ($msg -match '^Docs' -and $msg -notmatch 'Co-Authored-By') 'message en anglais commencant par Docs, sans Co-Authored-By' $msg
Check (-not (Git $Repo status --short -- Auto_Journey_Jour.md EtapeDefini.md Retours Placeholders.txt PlaceholdersInProgress.md FooInProgress.md Docs/SessionEnd.txt | Out-String).Trim()) 'plus aucun doc en attente'
Check ((@($st | Where-Object { $_ -match '^\?\? NewInProgress\.md' }).Count -eq 1) -and (@($st | Where-Object { $_ -match '^ M Docs/Archive/OldInProgress\.md' }).Count -eq 1)) 'un *InProgress.md NON suivi et Docs/Archive/ restent hors du commit' ($st -join ' ; ')

# --- Rien a committer : pas de commit, code 0
$out2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo | Out-String
$code2 = $LASTEXITCODE
Check ($code2 -eq 0 -and (Git $Repo rev-parse HEAD | Out-String).Trim() -eq $Head1 -and $out2 -match 'rien') 'rien a committer: code 0, pas de commit, message "rien"' "code=$code2 out=$out2"

# --- -Message explicite
Put $Repo 'Auto_Journey_File.md' 'v2'
$out3 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Message 'Docs: custom text' | Out-String
Check ((Git $Repo log -1 --format=%s | Out-String).Trim() -eq 'Docs: custom text') '-Message est utilise tel quel' $out3

# --- L14-12 (2026-11-14) : -Only <fichiers> commite CES docs seuls (une archive de l'agent de docs avait embarque Auto_Journey_Jour.md et des fiches E
# en cours d'edition par la recette). Avec -File, "a,b" arrive en une seule chaine : la liste est separee par des virgules ; \ ou / acceptes.
Put $Repo 'EtapeDefini.md' 'v3'
Put $Repo 'Auto_Journey_Jour.md' 'v3'
Put $Repo 'Retours/E-new.md' 'v2'
Remove-Item (Join-Path $Repo 'Retours/E-keep.md')
$HeadO = (Git $Repo rev-parse HEAD | Out-String).Trim()
$o1 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'EtapeDefini.md' -DryRun | Out-String
Check ($LASTEXITCODE -eq 0 -and $o1 -match 'EtapeDefini\.md' -and $o1 -notmatch 'Auto_Journey_Jour' -and $o1 -notmatch 'E-new' -and (Git $Repo rev-parse HEAD | Out-String).Trim() -eq $HeadO) '-Only -DryRun: liste le seul fichier nomme, aucun commit' $o1
$o2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'EtapeDefini.md,Retours\E-new.md,Retours/E-keep.md' -Message 'Docs: only' | Out-String
$c2 = $LASTEXITCODE
$f2 = @(Git $Repo show --name-only --no-renames --format= HEAD | ForEach-Object { "$_".Trim() } | Where-Object { $_ } | Sort-Object)
Check ($c2 -eq 0 -and (Git $Repo rev-list --count "$HeadO..HEAD" | Out-String).Trim() -eq '1' -and ($f2 -join '|') -eq 'EtapeDefini.md|Retours/E-keep.md|Retours/E-new.md') '-Only: le commit contient EXACTEMENT les fichiers nommes (modifie, \ ou /, suppression)' "code=$c2 files=$($f2 -join ', ') out=$o2"
$st2 = (Git $Repo status --short | Out-String)
Check ($st2 -match '(?m)^ M Auto_Journey_Jour\.md' -and $st2 -match '(?m)^ M Source/x\.cpp') '-Only: un doc modifie NON nomme (autre session) reste hors du commit' $st2
$HeadO2 = (Git $Repo rev-parse HEAD | Out-String).Trim()
$o3 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'Source/x.cpp' | Out-String
$c3 = $LASTEXITCODE
Check ($c3 -ne 0 -and (Git $Repo rev-parse HEAD | Out-String).Trim() -eq $HeadO2 -and $o3 -match 'x\.cpp') '-Only d''un fichier hors docs (code): refuse, code non nul, aucun commit' "code=$c3 out=$o3"
$o4 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'EtapeDefini.md' | Out-String
Check ($LASTEXITCODE -eq 0 -and $o4 -match 'rien' -and (Git $Repo rev-parse HEAD | Out-String).Trim() -eq $HeadO2) '-Only d''un doc inchange: rien a committer, code 0' $o4
Git $Repo checkout -q -- Auto_Journey_Jour.md | Out-Null

# --- 2026-11-24 (SAURON-1124si) : un survey Docs\Priorite_*.md est un doc de suivi ; -Only doit le commiter, mais pas un autre Docs\*.md
Put $Repo 'Docs/Priorite_X.md' 'v2'
Put $Repo 'Docs/Autre.md' 'v2'
$HeadP = (Git $Repo rev-parse HEAD | Out-String).Trim()
$o5 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'Docs\Priorite_X.md' -Message 'Docs: priorite' | Out-String
$c5 = $LASTEXITCODE
$f5 = @(Git $Repo show --name-only --no-renames --format= HEAD | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
Check ($c5 -eq 0 -and (Git $Repo rev-list --count "$HeadP..HEAD" | Out-String).Trim() -eq '1' -and ($f5 -join '|') -eq 'Docs/Priorite_X.md') '-Only Docs\Priorite_X.md: commite exactement ce survey' "code=$c5 files=$($f5 -join ', ') out=$o5"
$HeadP2 = (Git $Repo rev-parse HEAD | Out-String).Trim()
$o6 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'Docs/Autre.md' | Out-String
Check ($LASTEXITCODE -eq 3 -and (Git $Repo rev-parse HEAD | Out-String).Trim() -eq $HeadP2) '-Only Docs/Autre.md (hors Priorite_*): refuse code 3, aucun commit' $o6
Git $Repo checkout -q -- Docs/Autre.md Docs/Priorite_X.md | Out-Null   # l'etat du depot jetable sert encore aux cas session_gate ci-dessous

# --- 2026-12-01 (accord de l'utilisateur) : une fiche rangee par git mv dans un sous-dossier de Docs/Archive/ est commitee par -Only ; rien d'autre n'est ouvert
Put $Repo 'Retours/Q-mv.md' "v1`r`nReponse: A"   # 2026-12-10 : une fiche Q archivee porte sa Reponse (sinon commit_docs refuse, code 8)
Git $Repo add -- Retours/Q-mv.md | Out-Null
Git $Repo commit -q -m 'mv setup' -- Retours/Q-mv.md | Out-Null
New-Item -ItemType Directory -Force (Join-Path $Repo 'Docs/Archive/Retours_X') | Out-Null
Git $Repo mv Retours/Q-mv.md Docs/Archive/Retours_X/Q-mv.md | Out-Null
$HeadM = (Git $Repo rev-parse HEAD | Out-String).Trim()
$o7 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'Retours/Q-mv.md,Docs/Archive/Retours_X/Q-mv.md' -Message 'Docs: archive' | Out-String
$c7 = $LASTEXITCODE
$f7 = @(Git $Repo show --name-only --no-renames --format= HEAD | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
Check ($c7 -eq 0 -and (Git $Repo rev-list --count "$HeadM..HEAD" | Out-String).Trim() -eq '1' -and ($f7 -join '|') -eq 'Docs/Archive/Retours_X/Q-mv.md|Retours/Q-mv.md') '-Only: un git mv vers un sous-dossier de Docs/Archive/ est commite (les deux chemins, rien d''autre)' "code=$c7 files=$($f7 -join ', ') out=$o7"
$HeadM2 = (Git $Repo rev-parse HEAD | Out-String).Trim()
foreach ($badPath in 'Docs/Archive/Retours_X/x.cpp', 'Docs/Archive/../Autre.md') {
  $o8 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only $badPath | Out-String
  Check ($LASTEXITCODE -eq 3 -and (Git $Repo rev-parse HEAD | Out-String).Trim() -eq $HeadM2) "-Only $badPath : toujours refuse code 3, aucun commit" $o8
}

# --- 2026-12-19 (SAURON-1801, axe 8) : INTEG-1230 etait bloquee par ENONCE-GALADRIEL-1145.txt et GALADRIEL-1145.md (Docs\Rapports\, non commites) et
# commit_docs.ps1 les refusait (code 3). -Only accepte maintenant les rapports et enonces des agents de la seance : Docs/Rapports/<nom>.md|.txt, NOMMES
# (jamais balayes sans -Only), a plat (ni sous-dossier ni '..'), jamais du code ni un journal.
Put $Repo 'Docs/Rapports/SAURON-1801.md' "rapport`r`n"
Put $Repo 'Docs/Rapports/ENONCE-SAURON-1801.txt' "enonce`r`n"
$HeadR = (Git $Repo rev-parse HEAD | Out-String).Trim()
$o9 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'Docs\Rapports\SAURON-1801.md,Docs/Rapports/ENONCE-SAURON-1801.txt' -Message 'Docs: rapports' | Out-String
$c9 = $LASTEXITCODE
$f9 = @(Git $Repo show --name-only --no-renames --format= HEAD | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
Check ($c9 -eq 0 -and (Git $Repo rev-list --count "$HeadR..HEAD" | Out-String).Trim() -eq '1' -and ($f9 -join '|') -eq 'Docs/Rapports/ENONCE-SAURON-1801.txt|Docs/Rapports/SAURON-1801.md') '-Only Docs\Rapports\*.md|.txt (neufs, nommes): commites en un commit, rien d''autre' "code=$c9 files=$($f9 -join ', ') out=$o9"
Put $Repo 'Docs/Rapports/SAURON-1801.md' "rapport v2`r`n"
Put $Repo 'Docs/Rapports/AUTRE-1801.md' "autre agent`r`n"
$HeadR2 = (Git $Repo rev-parse HEAD | Out-String).Trim()
$o10 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'Docs/Rapports/SAURON-1801.md' -Message 'Docs: rapport v2' | Out-String
$c10 = $LASTEXITCODE
$f10 = @(Git $Repo show --name-only --no-renames --format= HEAD | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
Check ($c10 -eq 0 -and (Git $Repo rev-list --count "$HeadR2..HEAD" | Out-String).Trim() -eq '1' -and ($f10 -join '|') -eq 'Docs/Rapports/SAURON-1801.md' -and (Git $Repo status --short -- Docs/Rapports/AUTRE-1801.md | Out-String) -match '\?\? Docs/Rapports/AUTRE-1801\.md') '-Only Docs\Rapports\ : un rapport modifie est commite seul, le rapport nomme par personne d''autre reste non commite' "code=$c10 files=$($f10 -join ', ') out=$o10"
$HeadR3 = (Git $Repo rev-parse HEAD | Out-String).Trim()
foreach ($badRap in 'Docs/Rapports/x.cpp', 'Docs/Rapports/x.ps1', 'Docs/Rapports/.lu/x.md', 'Docs/Rapports/sous/x.md', 'Docs/Rapports/../Autre.md', 'Docs/Rapports/') {
  $o11 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only $badRap | Out-String
  Check ($LASTEXITCODE -eq 3 -and (Git $Repo rev-parse HEAD | Out-String).Trim() -eq $HeadR3) "-Only $badRap : refuse code 3, aucun commit" $o11
}
Remove-Item -LiteralPath (Join-Path $Repo 'Docs/Rapports/AUTRE-1801.md') -Force -ErrorAction SilentlyContinue

# --- 2026-12-23 : .gitignore ignore tout Docs/Rapports/ (~3 900 journaux d'agents remplissaient git status). Un rapport NOMME par -Only reste commite
# (git add -f) ; un rapport ignore non nomme n'est jamais emporte ; un rapport deja suivi et modifie se commite comme avant.
Put $Repo '.gitignore' "Docs/Rapports/`n"
Git $Repo add .gitignore | Out-Null
Git $Repo commit -q -m 'ignore reports' -- .gitignore | Out-Null
Put $Repo 'Docs/Rapports/IGN-2312.md' "rapport ignore`r`n"
Put $Repo 'Docs/Rapports/ENONCE-IGN-2312.txt' "enonce ignore`r`n"
Put $Repo 'Docs/Rapports/IGN-AUTRE.md' "autre agent, ignore`r`n"
Put $Repo 'Docs/Rapports/SAURON-1801.md' "rapport v3 (suivi)`r`n"
$HeadI = (Git $Repo rev-parse HEAD | Out-String).Trim()
$oI0 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'Docs/Rapports/IGN-2312.md,Docs/Rapports/ENONCE-IGN-2312.txt,Docs/Rapports/SAURON-1801.md' -DryRun | Out-String
Check ($LASTEXITCODE -eq 0 -and $oI0 -match 'IGN-2312\.md' -and $oI0 -match 'ENONCE-IGN-2312\.txt' -and $oI0 -match 'DryRun : 3 fichier') 'Docs/Rapports/ ignore : -Only -DryRun liste les rapports nommes ignores' $oI0
$oI = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'Docs/Rapports/IGN-2312.md,Docs/Rapports/ENONCE-IGN-2312.txt,Docs/Rapports/SAURON-1801.md' -Message 'Docs: rapports ignores' | Out-String
$cI = $LASTEXITCODE
$fI = @(Git $Repo show --name-only --format= HEAD | Where-Object { $_ } | Sort-Object)
Check ($cI -eq 0 -and (Git $Repo rev-list --count "$HeadI..HEAD" | Out-String).Trim() -eq '1' -and ($fI -join '|') -eq 'Docs/Rapports/ENONCE-IGN-2312.txt|Docs/Rapports/IGN-2312.md|Docs/Rapports/SAURON-1801.md') 'Docs/Rapports/ ignore : -Only commite les rapports nommes (git add -f) et le rapport suivi modifie, un seul commit' ("code=$cI files=" + ($fI -join '|') + " out=$oI")
Check (@(Git $Repo ls-files -- Docs/Rapports/IGN-AUTRE.md | Where-Object { $_ }).Count -eq 0 -and (Test-Path (Join-Path $Repo 'Docs/Rapports/IGN-AUTRE.md'))) 'Docs/Rapports/ ignore : un rapport ignore non nomme reste hors du commit, sur le disque'
$oI2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Message 'Docs: sans -Only' | Out-String
Check (@(Git $Repo ls-files -- Docs/Rapports/IGN-AUTRE.md | Where-Object { $_ }).Count -eq 0) 'Docs/Rapports/ ignore : sans -Only, aucun rapport ignore n''est balaye' $oI2
Remove-Item -LiteralPath (Join-Path $Repo 'Docs/Rapports/IGN-AUTRE.md') -Force -ErrorAction SilentlyContinue
Git $Repo rm -q .gitignore | Out-Null
Git $Repo commit -q -m 'unignore reports' -- .gitignore | Out-Null

# --- L29-8 (2026-11-26, SAURON-1126m) : des commits de docs emportaient les lignes d'autres sessions (EtapeDefini.md, Auto_Journey_Jour.md) et
# EtapeDefini.md est reparti avec des fins de ligne melees. -Lines "<texte>||<texte>" (avec -Only d'UN fichier) ne commite que les blocs modifies qui
# portent un de ces textes ; le reste reste modifie dans l'arbre. EtapeDefini.md passe par eol_check.ps1 -Fix avant l'add (arbre en CRLF, blob en LF).
Put $Repo '.gitattributes' "* text=auto eol=crlf`n"
Git $Repo add .gitattributes | Out-Null
Git $Repo commit -q -m 'attributes' -- .gitattributes | Out-Null
Put $Repo 'EtapeDefini.md' "head`r`nmine: v1`r`nmiddle`r`nother: v1`r`nend`r`n"
Git $Repo add EtapeDefini.md | Out-Null
Git $Repo commit -q -m 'etape base' -- EtapeDefini.md | Out-Null
Put $Repo 'EtapeDefini.md' "head`r`nmine: v2 SAURON`r`nmiddle`r`nother: v2 AUTRE-SESSION`r`nend`r`n"
$HeadL = (Git $Repo rev-parse HEAD | Out-String).Trim()
$oL = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'EtapeDefini.md' -Lines 'mine: v2 SAURON' -Message 'Docs: my line' | Out-String
$cL = $LASTEXITCODE
$blobL = (Git $Repo show 'HEAD:EtapeDefini.md' | Out-String)
Check ($cL -eq 0 -and (Git $Repo rev-list --count "$HeadL..HEAD" | Out-String).Trim() -eq '1') '-Lines: un commit cree' "code=$cL out=$oL"
Check ($blobL -match 'mine: v2 SAURON' -and $blobL -match 'other: v1' -and $blobL -notmatch 'AUTRE-SESSION') '-Lines: le commit contient MA ligne et PAS celle de l''autre session (git show HEAD:EtapeDefini.md)' $blobL
$wtL = [IO.File]::ReadAllText((Join-Path $Repo 'EtapeDefini.md'))
Check ($wtL -match 'AUTRE-SESSION' -and (Git $Repo status --short -- EtapeDefini.md | Out-String) -match '^ M EtapeDefini\.md') '-Lines: la ligne de l''autre session reste dans l''arbre, non commitee' $wtL
$HeadL2 = (Git $Repo rev-parse HEAD | Out-String).Trim()
$oL2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'EtapeDefini.md,Auto_Journey_File.md' -Lines 'x' | Out-String
Check ($LASTEXITCODE -ne 0 -and (Git $Repo rev-parse HEAD | Out-String).Trim() -eq $HeadL2) '-Lines avec deux fichiers: refuse, code non nul, aucun commit' $oL2
$oL3 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'EtapeDefini.md' -Lines 'texte qui n existe nulle part' | Out-String
Check ($LASTEXITCODE -ne 0 -and (Git $Repo rev-parse HEAD | Out-String).Trim() -eq $HeadL2) '-Lines dont aucun texte n''est trouve: refuse, code non nul, aucun commit' $oL3
Git $Repo checkout -q -- EtapeDefini.md | Out-Null

# cas B : EtapeDefini.md a fins de ligne MELEES dans l'arbre (LF seul au milieu) : apres commit_docs, l'arbre est en CRLF partout et le blob sans CR
Put $Repo 'EtapeDefini.md' "head`r`nmine: v3 EOL`nmiddle`r`nother: v1`nend`r`n"
$oB = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'EtapeDefini.md' -Message 'Docs: eol' | Out-String
$cB = $LASTEXITCODE
$blobB = (Git $Repo show 'HEAD:EtapeDefini.md' | Out-String)
$sizeB = [int](Git $Repo cat-file -s 'HEAD:EtapeDefini.md' | Out-String).Trim()   # octets du blob (Out-String ajoute des CR aux lignes, il ne peut pas les compter)
$eolB = (Git $Repo ls-files --eol -- EtapeDefini.md | Out-String)
Check ($cB -eq 0 -and $blobB -match 'mine: v3 EOL' -and $sizeB -eq "head`nmine: v3 EOL`nmiddle`nother: v1`nend`n".Length) 'EtapeDefini.md a fins melees: commite, blob en LF sans aucun CR' "out=$oB size=$sizeB blob=$blobB"
Check ($eolB -match 'w/crlf' -and $eolB -notmatch 'w/(mixed|lf)') 'EtapeDefini.md a fins melees: arbre remis en CRLF (eol_check -Fix avant l''add)' $eolB
Check (-not (Git $Repo diff --stat -- EtapeDefini.md | Out-String).Trim()) 'EtapeDefini.md a fins melees: aucun diff restant sur le fichier' (Git $Repo diff --stat -- EtapeDefini.md | Out-String)

# --- Lecon PROPOSEE du 2026-11-30 (GALADRIEL-1750) : un doc qui contient un octet NUL (fichier corrompu : ecriture UTF-16 ou binaire) est REFUSE, code 7,
# aucun commit, le fichier est nomme ; les autres docs partent au passage suivant, une fois le fichier retire.
[IO.File]::WriteAllBytes((Join-Path $Repo 'Retours/E-nul.md'), [byte[]](97, 98, 99, 0, 100, 101, 102))
Put $Repo 'Auto_Journey_File.md' 'v4 nul-test'
$HeadN = (Git $Repo rev-parse HEAD | Out-String).Trim()
$oN1 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo | Out-String
$cN1 = $LASTEXITCODE
Check ($cN1 -eq 7 -and (Git $Repo rev-parse HEAD | Out-String).Trim() -eq $HeadN -and $oN1 -match 'E-nul\.md') 'un doc avec un octet NUL: refuse code 7, aucun commit, le fichier est nomme' "code=$cN1 out=$oN1"
$oN2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'Retours/E-nul.md,Auto_Journey_File.md' | Out-String
Check ($LASTEXITCODE -eq 7 -and (Git $Repo rev-parse HEAD | Out-String).Trim() -eq $HeadN) '-Only avec un doc NUL: refuse code 7, aucun commit (meme le doc sain nomme avec lui)' $oN2
Remove-Item (Join-Path $Repo 'Retours/E-nul.md')
$oN3 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Message 'Docs: after nul' | Out-String
$fN3 = @(Git $Repo show --name-only --no-renames --format= HEAD | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
Check ($LASTEXITCODE -eq 0 -and (Git $Repo rev-parse HEAD | Out-String).Trim() -ne $HeadN -and ($fN3 -contains 'Auto_Journey_File.md') -and -not ($fN3 -contains 'Retours/E-nul.md')) 'le fichier NUL retire: le doc sain est commite (code 0)' "files=$($fN3 -join ', ') out=$oN3"

# --- prio:338 (FARAMIR-1840) : -Only annoncait "commit <sha> : N fichier(s)" (le HEAD EXISTANT) sans rien commiter quand la liste contenait l'ANCIEN chemin d'un
# renommage (git mv, suppression deja indexee) : "git add -A -- <ancien chemin>" fait "fatal: pathspec ... did not match" et n'ajoute RIEN, donc le fichier non suivi
# n'est pas indexe, "git commit -- <chemins>" echoue ("did not match any file(s) known to git") ; code de sortie et erreurs etaient jetes (Out-Null).
New-Item -ItemType Directory -Path (Join-Path $Repo 'Docs/Archive/Retours_ren338') -Force | Out-Null
Put $Repo 'Retours/E-ren338.md' 'v1'
Git $Repo add -- Retours/E-ren338.md | Out-Null
Git $Repo commit -q -m 'seed ren338' -- Retours/E-ren338.md | Out-Null
Git $Repo mv Retours/E-ren338.md Docs/Archive/Retours_ren338/E-ren338.md | Out-Null
Put $Repo 'Retours/E-fresh338.md' 'v1'
Put $Repo 'Auto_Journey_Jour.md' 'v5 rename-test'
$Only338 = 'Retours/E-ren338.md,Docs/Archive/Retours_ren338/E-ren338.md,Retours/E-fresh338.md,Auto_Journey_Jour.md'
$Head338 = (Git $Repo rev-parse HEAD | Out-String).Trim()
$o338 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only $Only338 -Message 'Docs: rename test 338' | Out-String
$c338 = $LASTEXITCODE
$Head338b = (Git $Repo rev-parse HEAD | Out-String).Trim()
$left338 = @(Git $Repo -c core.quotepath=false status --porcelain -uall -- Retours/E-ren338.md Docs/Archive/Retours_ren338/E-ren338.md Retours/E-fresh338.md Auto_Journey_Jour.md | Where-Object { "$_".Trim() })
Check ($c338 -eq 0 -and $Head338b -ne $Head338) '-Only avec un renommage (ancien + nouveau chemin) + un fichier non suivi + un modifie: HEAD a change, code 0' "code=$c338 head=$Head338->$Head338b out=$o338"
Check ($left338.Count -eq 0) '-Only avec un renommage + un non suivi + un modifie: aucun de ces fichiers n''est plus modifie apres le commit' ("restent: " + ($left338 -join ' | '))
Check ($o338 -match ('commit ' + $Head338b.Substring(0, 7))) '-Only avec un renommage: la ligne "commit <sha>" annonce le NOUVEAU HEAD' $o338

# Un git commit qui echoue (hook pre-commit refuse) : FAIL code non nul, jamais "commit <sha>" sur l'ancien HEAD, les fichiers restent modifies
$Hook = Join-Path $Repo '.git/hooks/pre-commit'
[IO.File]::WriteAllText($Hook, "#!/bin/sh`necho 'hook refuse le commit' >&2`nexit 1`n")
Put $Repo 'Retours/E-hook338.md' 'v1'
$Head338c = (Git $Repo rev-parse HEAD | Out-String).Trim()
$o338h = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'Retours/E-hook338.md' | Out-String
$c338h = $LASTEXITCODE
Remove-Item $Hook -Force -ErrorAction SilentlyContinue
Check ($c338h -ne 0 -and (Git $Repo rev-parse HEAD | Out-String).Trim() -eq $Head338c -and $o338h -notmatch 'commit [0-9a-f]{7,} :' -and $o338h -match 'ERREUR') 'git commit en echec (hook): code non nul, message ERREUR, jamais "commit <sha>" sur l''ancien HEAD' "code=$c338h out=$o338h"
$o338i = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Only 'Retours/E-hook338.md' | Out-String
Check ($LASTEXITCODE -eq 0 -and (Git $Repo rev-parse HEAD | Out-String).Trim() -ne $Head338c) 'le hook retire: le meme fichier est commite (code 0, HEAD change)' $o338i

# --- Pas un depot git
$NoGit = Join-Path $Tmp 'plain'
New-Item -ItemType Directory -Path $NoGit | Out-Null
$out4 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $NoGit | Out-String
Check ($LASTEXITCODE -ne 0) 'Root hors depot git: code non nul' $out4

# --- session_gate -Phase Merge : main n'a que des docs (WARN) ou du code modifie (FAIL). RESTE de L9-5 : tant que session_gate n'a pas -MainRoot, ces 3 cas sont sautes.
if (-not (Select-String -Path $Gate -Pattern 'MainRoot' -Quiet)) {
  Write-Output 'SKIP session_gate -Phase Merge (pas encore de -MainRoot : reste de L9-5)'
  Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
  Write-Output ("commit_docs_test : " + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
  exit $(if ($Fails -eq 0) { 0 } else { 1 })
}
$MainDocs = Join-Path $Tmp 'maindocs'
Copy-Item $Repo $MainDocs -Recurse
Git $MainDocs checkout -q -- Source/x.cpp | Out-Null
Git $MainDocs reset -q | Out-Null
Git $MainDocs checkout -q -- other.md | Out-Null
Git $MainDocs checkout -q -- Docs/Archive/OldInProgress.md | Out-Null
Put $MainDocs 'EtapeDefini.md' 'v9'
$g1 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Gate -Phase Merge -End 23:59 -MainRoot $MainDocs | Out-String
Check ($g1 -match '(?m)^WARN .*commit_docs' -and $g1 -notmatch '(?m)^FAIL .*copie principale') 'Merge: main avec seulement des docs modifies -> WARN (lancer commit_docs.ps1), pas de FAIL' $g1
$g2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Gate -Phase Merge -End 23:59 -MainRoot $Repo | Out-String
Check ($g2 -match '(?m)^FAIL .*copie principale.*x\.cpp') 'Merge: main avec du CODE modifie -> FAIL qui nomme le fichier' $g2
Git $MainDocs checkout -q -- EtapeDefini.md | Out-Null
$g3 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Gate -Phase Merge -End 23:59 -MainRoot $MainDocs | Out-String
Check ($g3 -match '(?m)^PASS .*copie principale' -and $g3 -notmatch '(?m)^(FAIL|WARN) .*copie principale') 'Merge: main propre -> PASS' $g3
# SAURON-1801 : commit_docs accepte Docs/Rapports/<nom>.md|.txt ; le gate Merge doit les compter comme docs (WARN), pas comme CODE (FAIL), quand un rapport SUIVI est modifie
Put $MainDocs 'Docs/Rapports/SAURON-1801.md' "rapport v3`r`n"
$g4 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Gate -Phase Merge -End 23:59 -MainRoot $MainDocs | Out-String
Check ($g4 -match '(?m)^WARN .*commit_docs' -and $g4 -notmatch '(?m)^FAIL .*copie principale') 'Merge: un rapport Docs\Rapports\ suivi et modifie -> WARN (doc), pas FAIL (code)' $g4
Put $MainDocs 'Docs/Rapports/x.log' "log`r`n"
Git $MainDocs add -f Docs/Rapports/x.log | Out-Null
$g5 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Gate -Phase Merge -End 23:59 -MainRoot $MainDocs | Out-String
Check ($g5 -match '(?m)^FAIL .*copie principale.*x\.log') 'Merge: un fichier Docs\Rapports\x.log ajoute reste hors docs -> FAIL qui le nomme' $g5

Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
Write-Output ("commit_docs_test : " + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $(if ($Fails -eq 0) { 0 } else { 1 })
