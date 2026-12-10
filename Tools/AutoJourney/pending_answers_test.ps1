# pending_answers_test.ps1 : test de pending_answers.ps1 (lignes [?] de la file, fiches Retours\ et fiches Q archivees sans Reponse) et de ses
# branchements : status.ps1 (liste en tete), session_gate.ps1 -Phase Close (FAIL si -Strict echoue), commit_docs.ps1 (refuse d'archiver une fiche Q
# sans Reponse, code 8). Dossiers et depots jetables dans %TEMP%. ASCII seulement.
# Usage : powershell -ExecutionPolicy Bypass -File <wt>\Tools\AutoJourney\pending_answers_test.ps1 ; code 0 = tout PASS.
$ErrorActionPreference = 'Continue'
$Tool = Join-Path $PSScriptRoot 'pending_answers.ps1'
$Status = Join-Path $PSScriptRoot 'status.ps1'
$Gate = Join-Path $PSScriptRoot 'session_gate.ps1'
$CommitDocs = Join-Path $PSScriptRoot 'commit_docs.ps1'
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('pending_answers_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$main = Join-Path $tmp 'MyCrusader'
$utf8 = New-Object Text.UTF8Encoding($false)
$e = [string][char]0xE9; $a = [string][char]0xE0
$script:fails = 0
function Ok([string]$Name, [bool]$Cond, [string]$More = '') { if ($Cond) { Write-Output "PASS $Name" } else { $script:fails++; Write-Output "FAIL $Name $More" } }
function Put([string]$Base, [string]$Rel, [string[]]$Lines) { $p = Join-Path $Base $Rel; [void][IO.Directory]::CreateDirectory((Split-Path -Parent $p)); [IO.File]::WriteAllText($p, ($Lines -join "`r`n") + "`r`n", $utf8) }
function Git { param([string]$Repo) & git.exe -C $Repo @args 2>&1 }
function Run([string[]]$More) { $script:out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $main @More 2>&1 | Out-String; $script:code = $LASTEXITCODE }
try {
  [void][IO.Directory]::CreateDirectory($main)
  Git $main init -q | Out-Null
  Put $main 'Auto_Journey_File.md' @('# File', '<!-- GENERE debut : make_tracking.ps1 -->',
    '- [?] {prio:10 wt:Alpha} question ouverte `Retours\Q-ok.md` -> Docs/Sujets/S.md',
    "- [?] {prio:20 wt:Beta} (attend l'utilisateur) essai ``Retours\E-gone.md`` -> Docs/Sujets/S.md",
    '- [?] {prio:30 wt:libre} attend sans fiche -> Docs/Sujets/S.md',
    '- [?] {prio:40 wt:libre} vieille question Q-old.md -> Docs/Sujets/S.md',
    '- [ ] {prio:50 wt:libre} pas une question Q-ignored.md -> Docs/Sujets/S.md',
    '<!-- GENERE fin -->')
  Put $main 'Retours/Q-ok.md' @('# [A REPONDRE] ok', 'Options : A, B', '', 'Reponse:')
  Put $main 'Retours/Q-answered.md' @('# Q', 'Reponse: B (utilisateur, 2026-12-10)')
  Put $main 'Retours/Q-next.md' @('# Q', 'Reponse (utilisateur, 2026-12-08) :', '- Q1 : B', '- Q2 : C')
  Put $main 'Retours/Q-placeholder.md' @('# Q', "R$($e)ponse : ($a remplir : A, B ou C)")
  Put $main 'Retours/E-open.md' @('# [A ESSAYER] essai', "R$($e)ponse attendue : OK, BUG: ...")
  Put $main 'Docs/Archive/Retours_2026-12-09/Q-old.md' @('# [A REPONDRE] vieille', 'Options : A, B')
  Put $main 'Docs/Archive/Retours_2026-12-09/Q-done.md' @('# Q', '**Reponse :** A')
  Put $main 'Docs/Archive/Retours_2026-12-09/E-arch.md' @('# [A ESSAYER] vieil essai')
  Put $main 'EtapeDefini.md' @('# Etapes')

  Run @()
  Ok 'sans -Strict : code 0' ($code -eq 0) "code $code $out"
  Ok '[?] fiche presente dans Retours\ : ligne qui la nomme' ($out -match '(?m)^\[\?\] .*prio:10.*Q-ok\.md.*Retours') $out
  Ok '[?] fiche introuvable : INTROUVABLE' ($out -match '(?m)^\[\?\] .*prio:20.*E-gone\.md.*INTROUVABLE') $out
  Ok '[?] sans fiche : SANS FICHE' ($out -match '(?m)^\[\?\] .*prio:30.*SANS FICHE') $out
  Ok '[?] fiche archivee : ARCHIVEE' ($out -match '(?m)^\[\?\] .*prio:40.*Q-old\.md.*ARCHIVEE') $out
  Ok 'ligne [ ] ignoree' ($out -notmatch 'Q-ignored') $out
  Ok 'Retours\ : Reponse: vide, (a remplir), Reponse attendue = SANS REPONSE' ($out -match '(?m)^SANS REPONSE Retours\\Q-ok\.md' -and $out -match '(?m)^SANS REPONSE Retours\\Q-placeholder\.md' -and $out -match '(?m)^SANS REPONSE Retours\\E-open\.md') $out
  Ok 'Retours\ : Reponse sur la ligne ou sur la ligne suivante = repondue' ($out -notmatch 'SANS REPONSE Retours\\Q-(answered|next)\.md') $out
  Ok 'archive : fiche Q sans Reponse listee, Q repondue et E ignorees' ($out -match '(?m)^ARCHIVEE SANS REPONSE Docs/Archive/Retours_2026-12-09/Q-old\.md' -and $out -notmatch 'Q-done' -and $out -notmatch 'E-arch') $out
  $items = @($out -split "`r?`n" | Where-Object { $_ -match '^(\[\?\] |SANS REPONSE |ARCHIVEE SANS REPONSE )' })
  Ok 'une ligne par element (4 [?] + 3 Retours + 1 archive)' ($items.Count -eq 8) "n=$($items.Count) $out"
  Run @('-Strict')
  Ok '-Strict : fiche introuvable ou Q archivee sans Reponse -> code 1' ($code -eq 1 -and $out -match 'STRICT') "code $code $out"

  # branchement status.ps1 : la liste en tete (avant les lignes des worktrees)
  $st = & powershell -NoProfile -ExecutionPolicy Bypass -File $Status -Docs $tmp 2>&1 | Out-String
  $stl = @($st -split "`r?`n")
  $iP = -1; $iW = -1
  for ($i = 0; $i -lt $stl.Count; $i++) { if ($iP -lt 0 -and $stl[$i] -match 'E-gone\.md.*INTROUVABLE') { $iP = $i }; if ($iW -lt 0 -and $stl[$i] -match '^MyCrusader\(main\)') { $iW = $i } }
  Ok 'status.ps1 : liste de pending_answers en tete, avant les worktrees' ($iP -ge 0 -and $iW -gt $iP) "iP=$iP iW=$iW $st"

  # branchement session_gate.ps1 -Phase Close
  $noWt = Join-Path $tmp 'nowt'; [void][IO.Directory]::CreateDirectory($noWt)
  function Run-Close { & powershell -NoProfile -ExecutionPolicy Bypass -File $Gate -Phase Close -End 23:59 -MainDir $main -WorktreesDir $noWt -RetoursDir (Join-Path $main 'Retours') -JourFile (Join-Path $main 'Jour.md') -EtapeFile (Join-Path $main 'EtapeDefini.md') 2>&1 | Out-String }
  $gc = Run-Close
  Ok 'session_gate Close : pending_answers -Strict en echec -> FAIL qui nomme pending_answers' ($gc -match '(?m)^FAIL .*pending_answers') $gc
  Ok 'session_gate Close : detail = la fiche introuvable et la Q archivee, pas le bilan ni les fiches presentes' ($gc -match '(?m)^\s+\[\?\] .*E-gone\.md.*INTROUVABLE' -and $gc -match '(?m)^\s+ARCHIVEE SANS REPONSE .*Q-old\.md' -and $gc -notmatch '(?m)^\s+pending_answers :' -and $gc -notmatch '(?m)^\s+\[\?\] .*Q-ok\.md') $gc

  # reparation : la ligne [?] cite une fiche presente, la fiche archivee recoit sa Reponse
  Put $main 'Auto_Journey_File.md' @('# File', '- [?] {prio:20 wt:Beta} essai `Retours\E-open.md` -> Docs/Sujets/S.md')
  Put $main 'Docs/Archive/Retours_2026-12-09/Q-old.md' @('# vieille', 'Reponse: A (utilisateur)')
  Run @('-Strict')
  Ok '-Strict : plus rien d''introuvable ni de Q archivee sans Reponse -> code 0' ($code -eq 0) "code $code $out"
  $gc = Run-Close
  Ok 'session_gate Close : pending_answers -Strict vert -> PASS, aucun FAIL pending_answers' ($gc -match '(?m)^PASS .*pending_answers' -and $gc -notmatch '(?m)^FAIL .*pending_answers') $gc
  # suite du 2026-12-10 : (1) une ligne [?] qui cite une fiche archivee REPONDUE (ligne restee [?]) et (2) une ligne [?] sans fiche font echouer -Strict
  Put $main 'Auto_Journey_File.md' @('# File', '- [?] {prio:60 wt:libre} question deja tranchee `Q-done.md` -> Docs/Sujets/S.md')
  Run @('-Strict')
  Ok '(1) [?] qui cite une fiche archivee REPONDUE : ligne nommee, -Strict code 1' ($code -eq 1 -and $out -match '(?m)^\[\?\] .*prio:60.*Q-done\.md.*REPONDUE') "code $code $out"
  Put $main 'Auto_Journey_File.md' @('# File', '- [?] {prio:70 wt:libre} attend sans fiche -> Docs/Sujets/S.md')
  Run @('-Strict')
  Ok '(2) [?] sans fiche : -Strict code 1' ($code -eq 1 -and $out -match '(?m)^\[\?\] .*prio:70.*SANS FICHE') "code $code $out"
  $gc = Run-Close
  Ok '(1)(2) session_gate Close : la ligne [?] sans fiche est detaillee sous le FAIL' ($gc -match '(?m)^FAIL .*pending_answers' -and $gc -match '(?m)^\s+\[\?\] .*prio:70.*SANS FICHE') $gc
  Put $main 'Auto_Journey_File.md' @('# File', '- [?] {prio:20 wt:Beta} essai `Retours\E-open.md` -> Docs/Sujets/S.md')

  # mode -Files (utilise par commit_docs.ps1)
  Run @('-Files', 'Retours/Q-placeholder.md,Retours/Q-answered.md')
  Ok '-Files : une fiche Q sans Reponse -> code 1, nommee seule' ($code -eq 1 -and $out -match 'Q-placeholder\.md' -and $out -notmatch 'Q-answered') "code $code $out"
  Run @('-Files', (Join-Path $main 'Retours\Q-answered.md'))
  Ok '-Files : fiche Q repondue (chemin absolu) -> code 0' ($code -eq 0) "code $code $out"

  # branchement commit_docs.ps1 : archiver une fiche Q sans Reponse est refuse (code 8, aucun commit)
  $repo = Join-Path $tmp 'cd'
  [void][IO.Directory]::CreateDirectory($repo)
  Git $repo init -q | Out-Null; Git $repo config user.name 'Test' | Out-Null; Git $repo config user.email 'test@example.com' | Out-Null; Git $repo config core.autocrlf false | Out-Null
  Put $repo 'Retours/Q-noans.md' @('# Q', 'Options : A, B', 'Reponse:')
  Put $repo 'Retours/Q-ans.md' @('# Q', 'Reponse: A (utilisateur)')
  Git $repo add -A | Out-Null; Git $repo commit -q -m init | Out-Null
  $head0 = (Git $repo rev-parse HEAD | Out-String).Trim()
  [void][IO.Directory]::CreateDirectory((Join-Path $repo 'Docs/Archive/Retours_X'))
  Git $repo mv Retours/Q-noans.md Docs/Archive/Retours_X/Q-noans.md | Out-Null
  Git $repo mv Retours/Q-ans.md Docs/Archive/Retours_X/Q-ans.md | Out-Null
  $cd = & powershell -NoProfile -ExecutionPolicy Bypass -File $CommitDocs -Root $repo -Only 'Retours/Q-noans.md,Docs/Archive/Retours_X/Q-noans.md' -Message 'Docs: archive' 2>&1 | Out-String
  $cdc = $LASTEXITCODE
  Ok 'commit_docs : archiver une fiche Q sans Reponse -> code 8, fiche nommee, aucun commit' ($cdc -eq 8 -and $cd -match 'Q-noans\.md' -and (Git $repo rev-parse HEAD | Out-String).Trim() -eq $head0) "code $cdc $cd"
  $cd = & powershell -NoProfile -ExecutionPolicy Bypass -File $CommitDocs -Root $repo -Only 'Retours/Q-ans.md,Docs/Archive/Retours_X/Q-ans.md' -Message 'Docs: archive' 2>&1 | Out-String
  $cdc = $LASTEXITCODE
  Ok 'commit_docs : archiver une fiche Q repondue -> code 0, un commit' ($cdc -eq 0 -and (Git $repo rev-list --count "$head0..HEAD" | Out-String).Trim() -eq '1') "code $cdc $cd"

  # (d) lots NON COMPILE (demande de l'utilisateur du 2026-12-10) : lignes de suivi (Avancement / Taches des documents de sujet, lignes manuelles
  # d'EtapeDefini.md et d'Auto_Journey_File.md) qui portent l'ETAT 'NON COMPILE' ; -Strict echoue si l'une a plus de 24 h.
  # Date du lot (suite du 2026-12-10) : git blame (date d'auteur de la ligne) ; ligne non commitee ou fichier non suivi = date du fichier ;
  # le texte de la ligne ne sert plus (faux positif Fortifications.md:73, CELEBORN-1544 ecrit vers 15:44 mais sans date dans le texte).
  $T = 'T' + [char]0xE2 + 'ches'; $E = [string][char]0xC9
  $main = Join-Path $tmp 'nc'
  [void][IO.Directory]::CreateDirectory($main)
  Git $main init -q | Out-Null; Git $main config user.name 'Test' | Out-Null; Git $main config user.email 'test@example.com' | Out-Null; Git $main config core.autocrlf false | Out-Null
  Put $main 'Auto_Journey_File.md' @('# File')
  $nHead = @('# N', '## Avancement',
    '- lot X : 2026-12-10 09:2x FARAMIR-0918 (aube-1520, C++ NON COMPILE) : reste build',
    "- lot Y : CELEBORN-1432 14:3x : regle (walls-1520, non compil$($e)) ; reste after_commit")
  $nTail = @("## $T",
    '- [ ] {prio:1 wt:libre} (sans C++, OUTIL) un agent construit avant son rapport (3 builds rouges : lots NON COMPILE) -> x',
    "- [ ] {prio:2 wt:libre} 14 rapports C++ NON COMPIL$($E)S en une s$($e)ance",
    '- [ ] {prio:3 wt:libre} FUSION-146 (2026-12-01 12:16, BILAN-1220) : legions-1520 (2 tests script non lances, NON COMPILE), reste',
    '## Journal',
    '- 2026-12-10 09:2x GALADRIEL-0918 (C++ lot, NON COMPILE) : journal, jamais compte')
  Put $main 'Docs/Sujets/N.md' ($nHead + $nTail)
  Git $main add -A | Out-Null
  $env:GIT_AUTHOR_DATE = '2026-12-01T12:00:00+01:00'; $env:GIT_COMMITTER_DATE = '2026-12-01T12:00:00+01:00'
  Git $main commit -q -m init | Out-Null
  Remove-Item Env:GIT_AUTHOR_DATE, Env:GIT_COMMITTER_DATE
  $lotZ = '- lot Z : prio:16 porte (CELEBORN-1544, 22c62cca1, NON COMPILE, rouge NON VU) ; SUIVANT : lot C++'
  Put $main 'Docs/Sujets/N.md' ($nHead + @($lotZ) + $nTail)
  (Get-Item (Join-Path $main 'Docs/Sujets/N.md')).LastWriteTime = [datetime]'2026-12-10 14:44'
  Put $main 'EtapeDefini.md' @('# Etapes', '<!-- GENERE debut : make_tracking.ps1 -->', '- lot X (aube-1520, C++ NON COMPILE) : copie generee -> Docs/Sujets/N.md', '<!-- GENERE fin -->',
    "- manuel 2026-11-01 ELROND-2000 (tiers, Non Compil$($e)) : reste build")
  (Get-Item (Join-Path $main 'EtapeDefini.md')).LastWriteTime = [datetime]'2026-12-09 20:00'
  Run @('-Now', '2026-12-10 15:00')
  $nc = @($out -split "`r?`n" | Where-Object { $_ -match '^NON COMPILE ' })
  Ok '(d) sans -Strict : code 0' ($code -eq 0) "code $code $out"
  Ok '(d) ligne commitee le 2026-12-01 : date git blame (pas celle du texte) = ANCIEN' ($out -match '(?m)^NON COMPILE Docs/Sujets/N\.md:3 .*FARAMIR-0918.*date:2026-12-01 12:00 \(git\).*ANCIEN') $out
  Ok '(d) lot sans date dans le texte (minuscules, accent), commite le 2026-12-01 = ANCIEN' ($out -match '(?m)^NON COMPILE Docs/Sujets/N\.md:4 .*CELEBORN-1432.*ANCIEN') $out
  Ok '(d) ligne non commitee sans date dans le texte (Fortifications.md:73) : date du fichier, pas ANCIEN' ($out -match '(?m)^NON COMPILE Docs/Sujets/N\.md:5 .*CELEBORN-1544.*date:2026-12-10 14:44 \(fichier\)' -and $out -notmatch '(?m)^NON COMPILE Docs/Sujets/N\.md:5 .*ANCIEN') $out
  Ok '(d) Taches : lot commite le 2026-12-01 = ANCIEN' ($out -match '(?m)^NON COMPILE Docs/Sujets/N\.md:9 .*FUSION-146.*ANCIEN') $out
  Ok '(d) faux positifs : une tache qui CITE des lots NON COMPILE n''est pas un lot (lignes 7, 8)' ($out -notmatch 'N\.md:(7|8) ') $out
  Ok '(d) Journal et bloc genere ignores ; EtapeDefini non suivi : date du fichier (19 h), pas celle du texte (2026-11-01)' ($out -notmatch 'N\.md:11 ' -and $out -notmatch 'EtapeDefini\.md:3 ' -and $out -match '(?m)^NON COMPILE EtapeDefini\.md:5 .*ELROND-2000.*date:2026-12-09 20:00 \(fichier\)' -and $out -notmatch '(?m)^NON COMPILE EtapeDefini\.md:5 .*ANCIEN') $out
  Ok '(d) une ligne par lot (5)' ($nc.Count -eq 5) "n=$($nc.Count) $out"
  Run @('-Strict', '-Now', '2026-12-10 15:00')
  Ok '(d) -Strict : lot NON COMPILE de plus de 24 h -> code 1' ($code -eq 1 -and $out -match 'STRICT') "code $code $out"
  Put $main 'Docs/Sujets/N.md' @('# N', '## Avancement', $lotZ)
  (Get-Item (Join-Path $main 'Docs/Sujets/N.md')).LastWriteTime = [datetime]'2026-12-10 14:44'
  Run @('-Strict', '-Now', '2026-12-10 15:00')
  Ok '(d) -Strict : lots de moins de 24 h seulement -> code 0' ($code -eq 0) "code $code $out"
  Run @('-Strict', '-Now', '2026-12-11 16:00')
  Ok '(d) -Strict : le meme lot 25 h plus tard -> code 1' ($code -eq 1) "code $code $out"
} finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
if ($script:fails) { Write-Output "pending_answers_test : $($script:fails) FAIL"; exit 1 }
Write-Output 'pending_answers_test : PASS'; exit 0
