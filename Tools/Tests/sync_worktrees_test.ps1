# Test de bout en bout de Tools\AutoJourney\sync_worktrees.ps1 (fusion de main + build en priorite basse) SANS compiler de C++ :
# un depot temporaire (main + un worktree), la vraie file de build.ps1 (-QueueDir et -CsvPath temporaires), un faux build (-FakeBuild)
# qui ecrit une DLL, et le vrai session_gate.ps1 -Phase Report pour juger le binaire.
# Usage : powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Tests\sync_worktrees_test.ps1
# Code de sortie : nombre d'assertions rouges (0 = tout vert). N'ecrit rien hors du dossier temporaire.
$ErrorActionPreference = 'Continue'
$Tools = Split-Path $PSScriptRoot
$Sync = Join-Path $Tools 'AutoJourney\sync_worktrees.ps1'
$Gate = Join-Path $Tools 'AutoJourney\session_gate.ps1'
$Build = Join-Path $Tools 'build.ps1'
$RealUProject = Join-Path (Split-Path $Tools) 'HeroesOfLiberty.uproject'
$Root = Join-Path $env:TEMP ('sync_wt_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$Docs = Join-Path $Root 'Docs'
$Main = Join-Path $Docs 'MyCrusader'
$Wt = Join-Path $Docs 'HeroesOfLiberty-T'
$Queue = Join-Path $Root 'queue'
$Csv = Join-Path $Root 'BuildQueue.csv'
$Fake = Join-Path $Root 'fake_build.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$What, [string]$Detail = '') {
    if ($Ok) { Write-Output "PASS $What" } else { $script:Fails++; Write-Output "FAIL $What  $Detail" }
}
function RunGit([string]$Dir, [string[]]$GitArgs) { $o = & git -C $Dir @GitArgs 2>&1; if ($LASTEXITCODE -ne 0) { throw "git $GitArgs : $o" }; $o }
function Sync([string[]]$Extra) {
    $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $Sync -Docs $Docs -BuildScript $Build -QueueDir $Queue -CsvPath $Csv -FakeBuild $Fake @Extra 2>&1 | Out-String
    Write-Host $o.TrimEnd()
    $o
}
function GateBinary { (& powershell -NoProfile -ExecutionPolicy Bypass -File $Gate -Phase Report -Root $Wt -End 23:59 2>&1 | Out-String) -split "`r?`n" | Where-Object { $_ -match 'binaire' } }
function Commit-OnMain([string]$File, [string]$Text, [string]$Msg) {
    $p = Join-Path $Main $File
    New-Item -ItemType Directory -Force (Split-Path $p) | Out-Null
    Set-Content $p $Text
    RunGit $Main @('add', $File) | Out-Null
    RunGit $Main @('commit', '-m', $Msg) | Out-Null
}
function DllTime { (Get-Item (Join-Path $Wt 'Binaries\Win64\x.dll')).LastWriteTime }

try {
    New-Item -ItemType Directory -Force $Main, $Queue | Out-Null
    git -C $Main init -b main 2>&1 | Out-Null
    RunGit $Main @('config', 'user.email', 't@t'); RunGit $Main @('config', 'user.name', 'sync test'); RunGit $Main @('config', 'core.autocrlf', 'false')
    Copy-Item $RealUProject (Join-Path $Main 'HeroesOfLiberty.uproject')
    RunGit $Main @('add', 'HeroesOfLiberty.uproject') | Out-Null
    Commit-OnMain 'Source\a.cpp' 'v1' 'init'
    RunGit $Main @('worktree', 'add', $Wt, '-b', 't') | Out-Null
    New-Item -ItemType Directory -Force (Join-Path $Wt 'Binaries\Win64') | Out-Null
    Set-Content (Join-Path $Wt 'Binaries\Win64\x.dll') 'old'
    Set-Content $Fake ("Set-Content '" + (Join-Path $Wt 'Binaries\Win64\x.dll') + "' (Get-Date -Format o); 'fake compile ok'; exit 0")

    Write-Output '--- 1. docs-only change on main: merged, NO build'
    Commit-OnMain 'Docs\note.md' 'doc' 'docs only'
    $o = Sync @('-DryRun'); Check ($o -match 'retard de 1 commit' -and $o -notmatch 'puis build') 'dry run: lagging, no build announced for a docs change'
    $o = Sync @(); Check ($o -match 'mis a jour' -and $o -notmatch 'build lance') 'docs-only merge launches no build'

    # CELEBORN-1801 (prio:7, axe 7 du 2026-12-19) : a la cloture de 16:01 Celeborn a ete fusionne (+15 de main, sans diff de code) mais pas construit,
    # alors que sa DLL (2026-12-18 23:59) etait plus ancienne que son dernier commit de code : seul le chemin "deja a jour" jugeait le binaire.
    Write-Output '--- 1b. docs-only merge but the binary was ALREADY stale (older than the last code commit): the build is chained'
    (Get-Item (Join-Path $Wt 'Binaries\Win64\x.dll')).LastWriteTime = (Get-Date).AddHours(-2)
    $before = DllTime
    Commit-OnMain 'Docs\note2.md' 'doc2' 'docs only, binary already stale'
    $o = Sync @('-WaitBuilds')
    Check ($o -match 'mis a jour .*build lance') 'docs-only merge with an already stale binary chains the build' $o
    Check ($o -match 'build HeroesOfLiberty-T \| code 0 \| build : PASS') 'that build ends PASS (1b)' $o
    Check ((DllTime) -gt $before) 'binary refreshed after the docs-only merge (1b)' "before $before after $(DllTime)"

    # GLORFINDEL-1813 (prio:6, axe 6) : a la cloture de 16:01 la copie principale (hors de HeroesOfLiberty-*) n'etait pas construite par la sync :
    # sa DLL avait 44 commits Source de retard et le gate refusait tout agent enracine dans la copie principale. La sync juge aussi son binaire
    # (meme Test-StaleBinary) et lui lance Tools\build.ps1 ; elle ne fusionne rien dans main et ne modifie aucun fichier suivi.
    Write-Output '--- 1c. the main copy itself: stale binary is built by the sync (DryRun/-NoBuild only report), fresh binary is left alone'
    $MainDll = Join-Path $Main 'Binaries\Win64\x.dll'
    $fakeBase = Get-Content $Fake -Raw
    Set-Content $Fake ("Set-Content '" + $MainDll + "' (Get-Date -Format o)`r`n" + $fakeBase)   # before the base's final exit 0
    New-Item -ItemType Directory -Force (Split-Path $MainDll) | Out-Null
    Set-Content $MainDll 'old'
    (Get-Item $MainDll).LastWriteTime = (Get-Date).AddHours(-2)
    $mainHead = (RunGit $Main @('rev-parse', 'HEAD') | Out-String).Trim()
    $mainBefore = (Get-Item $MainDll).LastWriteTime
    $o = Sync @('-DryRun')
    Check ($o -match 'MyCrusader \| main \|.*build a lancer') '1c dry run: the main copy is named with its build to launch' $o
    Check ((Get-Item $MainDll).LastWriteTime -eq $mainBefore) '1c dry run: the main binary is untouched'
    $o = Sync @('-NoBuild')
    Check ($o -match 'MyCrusader \| main \|.*-NoBuild' -and $o -notmatch 'build lance') '1c -NoBuild: the stale main binary is flagged, no build launched' $o
    $o = Sync @('-WaitBuilds')
    Check ($o -match 'MyCrusader \| main \|.*build lance \(priorite basse') '1c: the stale main copy gets a low-priority build' $o
    Check ($o -match 'build MyCrusader \| code 0 \| build : PASS') '1c: the main build ends PASS' $o
    Check ((Get-Item $MainDll).LastWriteTime -gt $mainBefore) '1c: the main binary is now newer' "before $mainBefore after $((Get-Item $MainDll).LastWriteTime)"
    Check (((RunGit $Main @('rev-parse', 'HEAD') | Out-String).Trim() -eq $mainHead) -and -not (RunGit $Main @('status', '--porcelain', '--untracked-files=no') | Out-String).Trim()) '1c: main HEAD unchanged and no tracked file modified (no code written in main)'
    $csvText = if (Test-Path $Csv) { Get-Content $Csv -Raw } else { '' }
    Check ($csvText -match 'MyCrusader.*PASS.*normal') '1c: the main build went through the queue with priority normal' $csvText
    $o = Sync @()
    Check ($o -match 'MyCrusader \| main \|.*binaire a jour' -and $o -notmatch 'build lance') '1c: the main copy with a fresh binary is left alone' $o
    Set-Content $Fake $fakeBase
    Remove-Item -Recurse -Force (Join-Path $Main 'Binaries') -ErrorAction SilentlyContinue   # later sections: main without a binary = nothing to compare

    Write-Output '--- 2. code change on main, -NoBuild: merged, stale binary is flagged and the gate WARNs'
    (Get-Item (Join-Path $Wt 'Binaries\Win64\x.dll')).LastWriteTime = (Get-Date).AddHours(-1)
    Commit-OnMain 'Source\a.cpp' 'v2' 'code change 2'
    $o = Sync @('-NoBuild'); Check ($o -match 'mis a jour' -and $o -match 'MAIS -NoBuild' -and $o -notmatch 'build lance') '-NoBuild: no build, stale binary reported'
    $g = GateBinary; Check (($g -join ' ') -match 'WARN.*plus ANCIEN') 'session_gate Report WARNs about the stale binary' ($g -join ' ')

    Write-Output '--- 3. already up to date but stale binary: build chained (low priority), waited'
    $before = DllTime
    $o = Sync @('-WaitBuilds')
    Check ($o -match 'deja a jour, binaire plus ancien que le dernier code : build lance \(priorite basse') 'up-to-date worktree with stale binary gets a build'
    Check ($o -match 'build HeroesOfLiberty-T \| code 0 \| build : PASS') 'build.ps1 (real queue, fake compile) ends PASS'
    Check ((DllTime) -gt $before) 'the binary is now newer' "before $before after $(DllTime)"
    $g = GateBinary; Check (($g -join ' ') -match 'PASS.*binaire') 'session_gate Report now PASSes on the binary' ($g -join ' ')
    $csvText = if (Test-Path $Csv) { Get-Content $Csv -Raw } else { '' }
    Check ($csvText -match 'HeroesOfLiberty-T.*PASS.*normal') 'the build went through the queue with priority normal (not merge)' $csvText

    Write-Output '--- 4. lagging worktree with a code change: merge and build in one run'
    Commit-OnMain 'Source\a.cpp' 'v3' 'code change 3'
    $before = DllTime; Start-Sleep -Seconds 2
    $o = Sync @('-WaitBuilds')
    Check ($o -match 'mis a jour .*code change : build lance') 'merge with code change chains the build'
    Check ($o -match 'build HeroesOfLiberty-T \| code 0 \| build : PASS') 'that build ends PASS'
    Check ((DllTime) -gt $before) 'binary refreshed after the merge'

    Write-Output '--- 5. nothing to do'
    $o = Sync @(); Check ($o -match 'deja a jour, binaire a jour' -and $o -notmatch 'build lance') 'up to date and fresh binary: nothing launched'

    Write-Output '--- 6. dirty worktree is skipped (no merge, no build)'
    Commit-OnMain 'Source\a.cpp' 'v4' 'code change 4'
    Add-Content (Join-Path $Wt 'Source\a.cpp') 'local edit'
    $o = Sync @(); Check ($o -match 'SAUTE' -and $o -notmatch 'build lance') 'dirty worktree skipped'

    # L14-3 (2026-11-13) : une AUTRE session de l'utilisateur commitait dans Arwen (d751-root, "Faction choice", 19:11-19:17) ;
    # sync_worktrees y a fusionne main et la recette a conclu a tort. Un commit de moins de 2 h hors de main, d'un worktree absent
    # du tableau '## Agents du <date>' d'Auto_Journey_Jour.md, fait sauter ET signaler le worktree (sync et status).
    Write-Output '--- 7. recent commit of another session (worktree not in the Agents table): skipped and reported'
    RunGit $Wt @('checkout', '--', 'Source\a.cpp') | Out-Null
    Set-Content (Join-Path $Wt 'Source\b.cpp') 'faction choice'
    RunGit $Wt @('add', 'Source\b.cpp') | Out-Null
    RunGit $Wt @('commit', '-m', 'Faction choice (other session)') | Out-Null
    $foreign = (RunGit $Wt @('rev-parse', '--short', 'HEAD') | Out-String).Trim()
    $o = Sync @('-NoBuild')
    Check ($o -match 'SAUTE' -and $o -match 'autre session' -and $o -match $foreign) 'sync: worktree with a recent commit of another session is skipped and named' $o
    Check ([int](RunGit $Wt @('rev-list', '--count', 'HEAD..main')) -gt 0) 'sync: main was NOT merged into it'
    $st = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Tools 'AutoJourney\status.ps1') -Docs $Docs 2>&1 | Out-String
    Write-Host $st.TrimEnd()
    Check ($st -match 'HeroesOfLiberty-T .*AUTRE SESSION') 'status: the worktree is flagged AUTRE SESSION' $st
    $st = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Tools 'AutoJourney\status.ps1') -Docs $Docs -InMain $foreign 2>&1 | Out-String
    Check ($st -match "$foreign.*ABSENT de main") 'status -InMain: a branch-only commit is ABSENT de main (merge-base --is-ancestor)' $st
    $mainSha = (RunGit $Main @('rev-parse', '--short', 'main') | Out-String).Trim()
    $st = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Tools 'AutoJourney\status.ps1') -Docs $Docs -InMain $mainSha 2>&1 | Out-String
    Check ($st -match "$mainSha.*DANS main") 'status -InMain: a main commit is DANS main' $st

    Write-Output '--- 8. the same worktree listed in today''s Agents table: merged as usual'
    [IO.File]::WriteAllText((Join-Path $Main 'Auto_Journey_Jour.md'), ("## Agents du " + (Get-Date -Format 'yyyy-MM-dd') + "`r`n`r`n| Agent | id | worktree |`r`n|---|---|---|`r`n| TESTEUR-1114a | a1 | HeroesOfLiberty-T |`r`n"))
    $o = Sync @('-NoBuild')
    Check ($o -match 'mis a jour' -and $o -notmatch 'autre session') 'sync: a listed worktree is merged' $o

    # L29-6 (2026-11-26) : la sync de fin a fusionne main dans tests-bindings-1125s (Faramir) alors qu'elle l'avait sautee au debut.
    # Un worktree dont IN_USE.txt dit OCCUPE, ou dit « libre » mais annonce une branche PRETE (elle attend integrate.ps1), est « pris » :
    # ni fusion ni build. Un « libre : ... » sans mention est fusionne comme avant. L'EFFET est juge sur git rev-parse HEAD.
    Write-Output '--- 9. worktrees taken through IN_USE.txt (OCCUPE / branche PRETE) are skipped, a plain libre one is merged'
    $taken = @(
        @{ N = 'U1'; Line = 'OCCUPE par TEST-1 (2026-11-26 11:00) : une tache'; Skip = $true },
        @{ N = 'U2'; Line = 'libre : X fini 2026-11-26 (DEUX BRANCHES PRETES pour integrate.ps1)'; Skip = $true; Ahead = $true },
        @{ N = 'U3'; Line = 'libre : Y fini 2026-11-26 10:00 (rien a signaler)'; Skip = $false },
        # 2026-11-28 (FARAMIR-1128c) : PRETE est verifie par git ; une branche PRETE dont tout le travail est deja dans main (ahead = 0)
        # n'attend plus rien : sautee a tort, elle restait en retard de main. Fusionnee comme un worktree libre.
        @{ N = 'U4'; Line = 'libre : Z fini 2026-11-26 (BRANCHE PRETE pour integrate.ps1, integree depuis)'; Skip = $false }
    )
    foreach ($t in $taken) {
        $t.Dir = Join-Path $Docs ('HeroesOfLiberty-' + $t.N)
        RunGit $Main @('worktree', 'add', $t.Dir, '-b', ('b-' + $t.N)) | Out-Null
    }
    Commit-OnMain 'Docs\after_taken.md' 'later' 'main moves after the worktrees were cut'
    foreach ($t in $taken) {
        if ($t.Ahead) {   # une branche PRETE qui a vraiment un commit hors de main (ahead > 0) reste sautee
            [IO.File]::WriteAllText((Join-Path $t.Dir ('ahead_' + $t.N + '.txt')), 'work')
            RunGit $t.Dir @('add', ('ahead_' + $t.N + '.txt')) | Out-Null
            RunGit $t.Dir @('commit', '-m', 'branch-only work') | Out-Null
        }
        [IO.File]::WriteAllText((Join-Path $t.Dir 'IN_USE.txt'), ($t.Line + "`r`nCPP: non`r`n"))
        $t.Before = (RunGit $t.Dir @('rev-parse', 'HEAD') | Out-String).Trim()
    }
    $o = Sync @('-NoBuild')
    foreach ($t in $taken) {
        $after = (RunGit $t.Dir @('rev-parse', 'HEAD') | Out-String).Trim()
        $line = @($o -split "`r?`n" | Where-Object { $_ -match ('HeroesOfLiberty-' + $t.N + ' \|') }) -join ' '
        if ($t.Skip) {
            Check ($after -eq $t.Before) ("IN_USE '" + $t.Line.Substring(0, 12) + "': HEAD unchanged (main NOT merged)") "before $($t.Before) after $after"
            Check ($line -match 'SAUTE' -and $line -match 'pris') ("IN_USE '" + $t.Line.Substring(0, 12) + "': line says SAUTE ... pris") $line
        } else {
            Check ($after -ne $t.Before) 'IN_USE libre without mention: main merged (HEAD moved)' "before $($t.Before) after $after"
            Check ($line -match 'mis a jour' -and $line -notmatch 'pris') 'IN_USE libre without mention: reported as mis a jour' $line
        }
    }

    # SUIVI-2323 (2026-12-01) : un worktree en conflit affichait « CONFLIT annule (2 fichier(s) : System.Object[]) » : la liste des fichiers
    # n'etait pas jointe avant d'etre formatee. L'EFFET juge ici est le texte de la ligne CONFLIT : les NOMS des fichiers en conflit y sont.
    Write-Output '--- 10. conflicting worktree: the CONFLIT line names the files (no System.Object[]), HEAD unchanged'
    Commit-OnMain 'conf1.txt' 'base' 'conflict base 1'
    Commit-OnMain 'conf2.txt' 'base' 'conflict base 2'
    $cdir = Join-Path $Docs 'HeroesOfLiberty-C1'
    RunGit $Main @('worktree', 'add', $cdir, '-b', 'b-C1') | Out-Null
    foreach ($f in 'conf1.txt', 'conf2.txt') { [IO.File]::WriteAllText((Join-Path $cdir $f), 'branch side') }
    RunGit $cdir @('add', 'conf1.txt', 'conf2.txt') | Out-Null
    RunGit $cdir @('commit', '-m', 'branch edits both files') | Out-Null
    Commit-OnMain 'conf1.txt' 'main side' 'main edits conf1'
    Commit-OnMain 'conf2.txt' 'main side' 'main edits conf2'
    [IO.File]::WriteAllText((Join-Path $Main 'Auto_Journey_Jour.md'), ("## Agents du " + (Get-Date -Format 'yyyy-MM-dd') + "`r`n`r`n| Agent | id | worktree |`r`n|---|---|---|`r`n| TESTEUR-1114a | a1 | HeroesOfLiberty-T |`r`n| TESTEUR-1202c | a2 | HeroesOfLiberty-C1 |`r`n"))
    $cBefore = (RunGit $cdir @('rev-parse', 'HEAD') | Out-String).Trim()
    $o = Sync @('-NoBuild')
    $cline = @($o -split "`r?`n" | Where-Object { $_ -match 'HeroesOfLiberty-C1 \|' }) -join ' '
    Check ($cline -match 'CONFLIT') 'conflict: the line says CONFLIT' $cline
    Check ($cline -notmatch 'System\.Object') 'conflict: no System.Object[] in the line' $cline
    Check ($cline -match 'conf1\.txt' -and $cline -match 'conf2\.txt') 'conflict: both file names are printed' $cline
    Check ((RunGit $cdir @('rev-parse', 'HEAD') | Out-String).Trim() -eq $cBefore) 'conflict: HEAD unchanged' $cline

    # prio:33 (BILAN-1220, 2026-12-01) : Arwen a bloque la commande 10 min. (a) `git merge-tree --write-tree` juge le conflit AVANT
    # toute fusion : le worktree en conflit est saute (ligne CONFLIT) sans merge ni merge --abort ; (b) chaque worktree est borne
    # (-WorktreeTimeoutSec, 120 par defaut) : un worktree qui pend est saute et nomme, les suivants sont traites.
    Write-Output '--- 11a. conflict is detected by merge-tree BEFORE any merge: worktree skipped, HEAD unchanged'
    $o = Sync @('-NoBuild')
    $cline = @($o -split "`r?`n" | Where-Object { $_ -match 'HeroesOfLiberty-C1 \|' }) -join ' '
    Check ($cline -match 'CONFLIT' -and $cline -match 'merge-tree' -and $cline -match 'conf1\.txt') 'merge-tree: CONFLIT line names merge-tree and the file' $cline
    Check ($cline -match 'fusion non tentee') 'merge-tree: the line says the merge was not attempted' $cline
    Check ((RunGit $cdir @('rev-parse', 'HEAD') | Out-String).Trim() -eq $cBefore -and -not (Test-Path (Join-Path (RunGit $cdir @('rev-parse', '--git-dir') | Out-String).Trim() 'MERGE_HEAD'))) 'merge-tree: HEAD unchanged, no MERGE_HEAD left' $cline

    Write-Output '--- 11b. a worktree that hangs is skipped after -WorktreeTimeoutSec, the next ones are still processed'
    $hdir = Join-Path $Docs 'HeroesOfLiberty-H1'
    RunGit $Main @('worktree', 'add', $hdir, '-b', 'b-H1') | Out-Null
    Commit-OnMain 'Docs\after_hang.md' 'later' 'main moves after H1 was cut'
    [IO.File]::WriteAllText((Join-Path $Main 'Auto_Journey_Jour.md'), ("## Agents du " + (Get-Date -Format 'yyyy-MM-dd') + "`r`n`r`n| Agent | id | worktree |`r`n|---|---|---|`r`n| TESTEUR-1114a | a1 | HeroesOfLiberty-T |`r`n| TESTEUR-1202c | a2 | HeroesOfLiberty-C1 |`r`n| TESTEUR-1202d | a3 | HeroesOfLiberty-H1 |`r`n"))
    $hBefore = (RunGit $hdir @('rev-parse', 'HEAD') | Out-String).Trim()
    $sw = [Diagnostics.Stopwatch]::StartNew()
    # SAURON-1800 : la borne de 3 s ne vaut QUE pour le worktree qui pend (-FakeHangTimeoutSec) ; les vrais worktrees gardent 120 s
    # (sur cette machine chargee, T et U3 depassaient 3 s : le test dependait de la vitesse de git, pas de la borne).
    $o = Sync @('-NoBuild', '-WorktreeTimeoutSec', '120', '-FakeHang', 'HeroesOfLiberty-H1', '-FakeHangTimeoutSec', '3')
    $sw.Stop()
    $hline = @($o -split "`r?`n" | Where-Object { $_ -match 'HeroesOfLiberty-H1 \|' }) -join ' '
    Check ($hline -match 'SAUTE' -and $hline -match 'delai de 3 s') 'timeout: the hanging worktree is skipped and the bound is named' $hline
    Check ($o -notmatch '(?m)^HeroesOfLiberty-(T|C1|U\d) \|.*delai de') 'timeout: no real worktree is skipped by the delay, however slow git is' $o
    Check ($sw.Elapsed.TotalSeconds -lt 300) 'timeout: the run did not wait for the 600 s hang (sync of ~12 worktrees alone takes ~45 s here)' ("{0:N0} s" -f $sw.Elapsed.TotalSeconds)
    Check ((RunGit $hdir @('rev-parse', 'HEAD') | Out-String).Trim() -eq $hBefore) 'timeout: the hanging worktree HEAD is unchanged'
    Check ($o -match 'HeroesOfLiberty-C1 \|' -and $o -match 'HeroesOfLiberty-U3 \|') 'timeout: the other worktrees are still reported' $o
    # SAURON-1800 (prio:33, partie demarrage) : au lancement de la seance, sync_worktrees part en arriere-plan dans le MEME tour que
    # ETAPE0 et la question fin/mode : -Background rend la main tout de suite (pid + fichier), le travail continue detache et le
    # resultat arrive dans -OutFile, termine par « FIN sync (code N) ». -HoldUntilFile (test) retient l'enfant : l'asynchronisme
    # se juge sur l'ETAT (fichier sans FIN, processus vivant), pas sur une duree.
    Write-Output '--- 12. -Background: returns at once, the run continues detached, the result lands in the file'
    $hold = Join-Path $Root 'hold.flag'; $bgOut = Join-Path $Root 'bg_out.txt'
    $o = Sync @('-NoBuild', '-DryRun', '-Background', '-OutFile', $bgOut, '-HoldUntilFile', $hold)
    $bgPid = if ($o -match 'pid (\d+)') { [int]$Matches[1] } else { 0 }
    Check ($o -match 'arriere-plan' -and $bgPid -gt 0 -and $o.Contains($bgOut)) 'background: the call names the pid and the output file' $o
    # SAURON-1353 : un fichier VIDE (enfant retenu) donne $null (Get-Content -Raw ne sort rien) et `$null -notmatch` rend un tableau vide, pas un booleen : [string] force ''
    $early = [string]$(if (Test-Path $bgOut) { Get-Content $bgOut -Raw })
    Check ($early -notmatch 'FIN sync') 'background: no result yet at return (the child is held)' $early
    Check ($bgPid -gt 0 -and $null -ne (Get-Process -Id $bgPid -ErrorAction SilentlyContinue)) 'background: the detached run is alive after the call returned' "pid $bgPid"
    Set-Content $hold 'go'
    $deadline = (Get-Date).AddSeconds(150); $res = ''
    while ((Get-Date) -lt $deadline) { $res = [string]$(if (Test-Path $bgOut) { Get-Content $bgOut -Raw }); if ($res -match 'FIN sync') { break }; Start-Sleep -Milliseconds 500 }
    Check ($res -match 'FIN sync \(code 0\)') 'background: the file ends with FIN sync (code 0)' $res
    Check ($res -match 'HeroesOfLiberty-T \|' -and $res -match 'HeroesOfLiberty-C1 \|') 'background: the per-worktree lines are in the file' $res

    # SAURON-1825 : -SkipReadyBranches est un [bool] ; lance par `powershell -File` (comme la principale), « -SkipReadyBranches false » ne se
    # lie pas ("Cannot convert value System.String to type System.Boolean") et -Background ne pouvait pas le passer a l'enfant detache.
    # L'EFFET juge : le fichier resultat se termine par FIN sync, son .err est vide, et la branche PRETE (U2, commits hors de main) n'est
    # plus sautee (retard de N commit(s) : a fusionner) ; par defaut (sans l'option) elle reste sautee.
    Write-Output '--- 13. -Background -SkipReadyBranches false: the option reaches the detached child, the READY branch is no longer skipped'
    [IO.File]::WriteAllText((Join-Path $Main 'Auto_Journey_Jour.md'), ("## Agents du " + (Get-Date -Format 'yyyy-MM-dd') + "`r`n`r`n| Agent | id | worktree |`r`n|---|---|---|`r`n| TESTEUR-1114a | a1 | HeroesOfLiberty-T |`r`n| TESTEUR-1202c | a2 | HeroesOfLiberty-C1 |`r`n| TESTEUR-1202d | a3 | HeroesOfLiberty-H1 |`r`n| TESTEUR-1825a | a4 | HeroesOfLiberty-U2 |`r`n"))
    foreach ($case in @(@{ Name = 'default'; Extra = @(); Skipped = $true }, @{ Name = 'false'; Extra = @('-SkipReadyBranches', 'false'); Skipped = $false })) {
        $out13 = Join-Path $Root ('bg13_' + $case.Name + '.txt')
        $o = Sync (@('-NoBuild', '-DryRun', '-Background', '-OutFile', $out13) + $case.Extra)
        Check ($o -match 'pid \d+' -and $o -match 'arriere-plan' -and $o -notmatch 'Cannot') ("background $($case.Name): the call returned the pid and the file (no binding error)") $o
        $dl = (Get-Date).AddSeconds(150); $r13 = ''
        while ((Get-Date) -lt $dl) { $r13 = if (Test-Path $out13) { Get-Content $out13 -Raw } else { '' }; if ($r13 -match 'FIN sync') { break }; Start-Sleep -Milliseconds 500 }
        $errText = if (Test-Path "$out13.err") { (Get-Content "$out13.err" -Raw) } else { '' }
        Check ($r13 -match 'FIN sync \(code 0\)') ("background $($case.Name): the result file ends with FIN sync (code 0)") ("file [$r13] err [$errText]")
        Check ([string]::IsNullOrWhiteSpace($errText)) ("background $($case.Name): the .err file is empty") $errText
        $u2 = @($r13 -split "`r?`n" | Where-Object { $_ -match 'HeroesOfLiberty-U2 \|' }) -join ' '
        if ($case.Skipped) { Check ($u2 -match 'SAUTE' -and $u2 -match 'pris') 'background default: the READY branch U2 is skipped (pris)' $u2 }
        else { Check ($u2 -match 'retard de \d+ commit' -and $u2 -notmatch 'SAUTE') 'background -SkipReadyBranches false: the READY branch U2 is no longer skipped' $u2 }
    }

    # SAURON-1155 (prio:26) : cloture = commit_docs AVANT sync_worktrees (un commit de docs apres la sync a donne 16 FAIL « retard de N commit(s) » au gate Close).
    # -Close : des docs de la copie principale modifies et non commites = REFUS (code 4), aucun worktree touche ; apres commit_docs, la sync passe.
    Write-Output '--- 14. -Close: uncommitted docs on main = refusal (exit 4, nothing merged) ; after the docs commit the sync runs'
    Commit-OnMain 'Auto_Journey_Test.md' 'v1' 'doc to be modified'
    Set-Content (Join-Path $Main 'Auto_Journey_Test.md') 'v2 not committed'
    $head14 = (RunGit $Wt @('rev-parse', 'HEAD')) -join ''
    $o = Sync @('-NoBuild', '-Close'); $code14 = $LASTEXITCODE
    Check ($code14 -eq 4 -and $o -match 'REFUS' -and $o -match 'commit_docs' -and $o -match 'Auto_Journey_Test\.md') '-Close with a modified doc on main: REFUS naming commit_docs and the file, exit code 4' "code $code14 $o"
    Check ($o -notmatch 'HeroesOfLiberty-T \|' -and ((RunGit $Wt @('rev-parse', 'HEAD')) -join '') -eq $head14) '-Close refusal: no worktree line and the worktree HEAD did not move' $o
    RunGit $Main @('add', 'Auto_Journey_Test.md') | Out-Null
    RunGit $Main @('commit', '-m', 'docs committed first') | Out-Null
    $o = Sync @('-NoBuild', '-Close'); $code14 = $LASTEXITCODE
    Check ($code14 -eq 0 -and $o -notmatch 'REFUS' -and $o -match 'HeroesOfLiberty-T \| .*mis a jour') '-Close after the docs commit: the sync runs and merges' "code $code14 $o"

    # ARWEN-FIX-1520 (2026-12-21) : la sync de cloture de 13:5x a fusionne main dans arwen-319-0944, branche du worktree Arwen lance par
    # UNE AUTRE session (ARWEN-0944 : aucun ENONCE-ARWEN-0944.txt, ligne du tableau « lance par une AUTRE session »). ForeignSession.ps1 ne l'a pas vu
    # (sa regle exige un commit de moins de 2 h absent de main) et IN_USE.txt disait « libre : ARWEN-0944 terminee ... prete » avec ahead = 0 : fusionnee.
    # Deux garde-fous, juges sur l'EFFET (HEAD du worktree) :
    #  (a) -Exclude <noms> (nom court, dossier ou branche ; virgule / point-virgule / espace) : jamais touche ;
    #  (b) detection automatique : la 1re ligne d'IN_USE.txt nomme un agent (OCCUPE par X seulement ; « libre : X » ne juge plus, GALADRIEL-0025a) dont Docs\Rapports\ENONCE-X.txt n'existe pas
    #      = agent que launch_agent.ps1 n'a jamais lance dans cette copie principale = autre session. Une ligne sans nom d'agent ne juge rien.
    Write-Output '--- 15. -Exclude and automatic detection: a worktree of another session is never merged'
    $Rap = Join-Path $Main 'Docs\Rapports'
    New-Item -ItemType Directory -Force $Rap | Out-Null
    [IO.File]::WriteAllText((Join-Path $Rap 'ENONCE-OWN-1520.txt'), 'enonce lance par launch_agent.ps1')
    $fx = @(
        @{ N = 'X1'; InUse = ''; Merged = $false; Why = '-Exclude by short name' },
        @{ N = 'X2'; InUse = 'OCCUPE par FOREIGN-0944 (2026-12-21 09:44) : tache d une autre session'; Merged = $false; Why = 'IN_USE OCCUPE names an agent without ENONCE' },
        @{ N = 'X6'; InUse = 'libre : GHOST-1224 fini (aucun ENONCE dans cette copie principale)'; Merged = $true; Why = 'IN_USE libre names an agent without ENONCE: finished agent, not a foreign session (GALADRIEL-0025a)' },
        @{ N = 'X3'; InUse = 'libre : OWN-1520 fini (rien a signaler)'; Merged = $true; Why = 'IN_USE names an agent WITH its ENONCE' },
        @{ N = 'X4'; InUse = 'libre : vague 3 finie (marqueur perime efface)'; Merged = $true; Why = 'IN_USE names no agent: nothing to judge' },
        @{ N = 'X5'; InUse = ''; Merged = $false; Why = '-Exclude by branch name (in a list with spaces)' }
    )
    foreach ($x in $fx) {
        $x.Dir = Join-Path $Docs ('HeroesOfLiberty-' + $x.N)
        RunGit $Main @('worktree', 'add', $x.Dir, '-b', ('b-' + $x.N)) | Out-Null
    }
    Commit-OnMain 'Docs\after_x.md' 'later' 'main moves after the X worktrees were cut'
    foreach ($x in $fx) {
        if ($x.InUse) { [IO.File]::WriteAllText((Join-Path $x.Dir 'IN_USE.txt'), ($x.InUse + "`r`nCPP: non`r`n")) }
        $x.Before = (RunGit $x.Dir @('rev-parse', 'HEAD') | Out-String).Trim()
    }
    $o = Sync @('-NoBuild', '-Exclude', 'X9, b-X5, HeroesOfLiberty-X1')
    foreach ($x in $fx) {
        $after = (RunGit $x.Dir @('rev-parse', 'HEAD') | Out-String).Trim()
        $line = @($o -split "`r?`n" | Where-Object { $_ -match ('HeroesOfLiberty-' + $x.N + ' \|') }) -join ' '
        if ($x.Merged) {
            Check ($after -ne $x.Before -and $line -match 'mis a jour') ("15 $($x.N) ($($x.Why)): main merged") "before $($x.Before) after $after : $line"
        } else {
            Check ($after -eq $x.Before) ("15 $($x.N) ($($x.Why)): HEAD unchanged, main NOT merged") "before $($x.Before) after $after : $line"
            Check ($line -match 'SAUTE' -and $line -match 'ETRANGER' -and $line -notmatch 'mis a jour') ("15 $($x.N): line says SAUTE (ETRANGER ...)") $line
        }
    }
    $l2 = @($o -split "`r?`n" | Where-Object { $_ -match 'HeroesOfLiberty-X2 \|' }) -join ' '
    $l1 = @($o -split "`r?`n" | Where-Object { $_ -match 'HeroesOfLiberty-X1 \|' }) -join ' '
    Check ($l2 -match 'FOREIGN-0944' -and $l2 -match 'ENONCE') '15 X2: the line names the agent and the missing ENONCE file' $l2
    Check ($l1 -match '-Exclude') '15 X1: the line says it came from -Exclude' $l1
    # sans -Exclude : X1 et X5 (rien d'etranger a constater) sont fusionnes comme avant ; X2 reste saute SANS aucune option (detection automatique)
    $o = Sync @('-NoBuild')
    foreach ($x in $fx) {
        $after = (RunGit $x.Dir @('rev-parse', 'HEAD') | Out-String).Trim()
        if ($x.N -eq 'X2') { Check ($after -eq $x.Before) '15 X2 without any option: still not merged (automatic)' "before $($x.Before) after $after" }
        elseif ($x.N -in 'X1', 'X5') { Check ($after -ne $x.Before) ("15 $($x.N) without -Exclude: merged as before (the option was the cause)") "before $($x.Before) after $after" }
    }
    # -Background doit transmettre -Exclude a l'enfant detache (valeur avec espaces)
    $out15 = Join-Path $Root 'bg15.txt'
    $o = Sync @('-NoBuild', '-DryRun', '-Background', '-OutFile', $out15, '-Exclude', 'X1 b-X5')
    $dl = (Get-Date).AddSeconds(150); $r15 = ''
    while ((Get-Date) -lt $dl) { $r15 = if (Test-Path $out15) { Get-Content $out15 -Raw } else { '' }; if ($r15 -match 'FIN sync') { break }; Start-Sleep -Milliseconds 500 }
    $b1 = @($r15 -split "`r?`n" | Where-Object { $_ -match 'HeroesOfLiberty-X1 \|' }) -join ' '
    $b5 = @($r15 -split "`r?`n" | Where-Object { $_ -match 'HeroesOfLiberty-X5 \|' }) -join ' '
    Check ($r15 -match 'FIN sync \(code 0\)' -and $b1 -match 'SAUTE' -and $b5 -match 'SAUTE') '15 -Background: -Exclude reaches the detached child' $r15
} catch {
    $Fails++; Write-Output ('FAIL exception : ' + $_ + ' (line ' + $_.InvocationInfo.ScriptLineNumber + ')')
} finally {
    try { git -C $Main worktree remove --force $Wt 2>&1 | Out-Null } catch { }
    Remove-Item -Recurse -Force $Root -ErrorAction SilentlyContinue
}
Write-Output ("sync_worktrees_test : " + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $Fails
