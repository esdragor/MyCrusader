# Auto_Journey : fin de seance, chaque worktree recupere main dans sa branche (git merge main), puis son binaire est remis a jour.
# Usage : powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\AutoJourney\sync_worktrees.ps1 [-DryRun] [-NoBuild] [-WaitBuilds] [-Close] [-Background [-OutFile <fichier>]]
# Regles : jamais de push ; un worktree avec des fichiers SUIVIS modifies (travail non commite) est saute et signale (ni fusion ni build) ;
# un worktree PRIS (1re ligne d'IN_USE.txt : OCCUPE, ou branche PRETE tant que -SkipReadyBranches vaut $true, L29-6) est saute (ni fusion ni build) ;
# un conflit annule la fusion (merge --abort) et est signale ; main lui-meme est ignore.
# ARWEN-FIX-1520 : un worktree d'une AUTRE session est saute (ligne SAUTE (ETRANGER : ...), meme propre) : nomme par -Exclude <noms>, ou dont IN_USE.txt nomme un agent sans Docs\Rapports\ENONCE-<agent>.txt (Auto_Journey.md, Pieges techniques).
# prio:33 : git merge-tree --write-tree avant la fusion (conflit = ligne CONFLIT (merge-tree ...), fusion non tentee) ; chaque worktree est borne a -WorktreeTimeoutSec (120) : SAUTE (delai ... depasse).
# BUILD (2026-11-05, Auto_Journey_Checklist L6-5) : un binaire perime donne 3 a 5 faux rouges (CommandGrid, Technologies, Map.Table).
# Apres la fusion, chaque worktree dont le CODE a change (Source, Script, Content, Tools/Data entre l'ancien et le nouveau HEAD),
# et chaque worktree deja a jour dont le binaire est plus ancien que le dernier commit de code (meme test que
# session_gate.ps1 -Phase Report), recoit un Tools\build.ps1 -Root <worktree> :
#  - PRIORITE BASSE = priorite de file "normal" (jamais "merge", donc derriere un build de fusion) + processus BelowNormal ;
#    la file de build.ps1 compile un worktree a la fois, donc rien n'est lance en double ;
#  - detache par defaut (HOL_BUILD_NO_ORPHAN_CHECK=1 : le build survit a ce script) ; sortie dans <worktree>\Saved\Logs\sync_build.out ;
#  - -WaitBuilds : attend la fin de tous les builds et imprime leur ligne PASS / FAIL (code 0 PASS, 1 FAIL, 2 occupe, 3 remplace, 4 orphelin) ;
#  - -NoBuild : ne lance aucun build ; -DryRun : ne fusionne ni ne compile, dit seulement ce qui serait fait.
# GLORFINDEL-1813 (prio:6) : la copie principale (MyCrusader, branche main) est jugee et construite de la meme facon quand sa DLL est plus ancienne
# que son dernier commit de code (ligne "MyCrusader | main | ...", fin de la sortie) ; jamais fusionnee, aucun fichier suivi modifie.
# Sortie : une ligne par worktree : nom | branche | resultat. Code de sortie 0 meme avec des sauts (lire la sortie).
# SAURON-1155 (prio:26) : CLOTURE = commit_docs.ps1 AVANT sync_worktrees.ps1. Avec -Close, des docs de la copie principale modifies et non commites
# (meme liste que commit_docs.ps1) = REFUS (ligne REFUS, code 4, aucun worktree touche) : un commit de docs apres la sync laissait chaque worktree
# en retard d'un commit (16 FAIL « retard de N commit(s) » au gate Close). Sans -Close (debut de seance) : inchange. -DryRun ne refuse pas.
# Parametres de test (Tools\Tests\sync_worktrees_test.ps1) : -BuildScript, -QueueDir, -CsvPath, -FakeBuild sont passes a build.ps1.
param(
    [string]$Docs = 'C:\Users\baudo\Documents',
    [switch]$DryRun,
    [switch]$NoBuild,
    [switch]$WaitBuilds,
    [switch]$Close,
    [string]$BuildScript = 'C:\Users\baudo\Documents\MyCrusader\Tools\build.ps1',
    [string]$QueueDir = '',
    [string]$CsvPath = '',
    [string]$FakeBuild = '',
    # L14-3 : un worktree avec un commit de moins de 2 h hors de main et absent de '## Agents du <date>' de ce fichier est SAUTE
    # (autre session de l'utilisateur) ; defaut <copie principale>\Auto_Journey_Jour.md.
    [string]$JourFile = '',
    # L29-6 (2026-11-26) : un worktree dont IN_USE.txt dit OCCUPE, ou annonce une branche PRETE (elle attend integrate.ps1), est saute ;
    # $false = seul OCCUPE saute (Retours\Q-sync-branche-prete-1126m.md : une ligne a changer).
    # SAURON-1825 : [string] et non [bool] : `powershell -File ... -SkipReadyBranches false` ne se lie pas a un [bool] (« Cannot convert value
    # System.String to type System.Boolean »), ni pour la principale ni pour l'enfant de -Background. Acceptes : true/false/1/0/$true/$false.
    [string]$SkipReadyBranches = 'true',
    # prio:33 (BILAN-1220) : chaque worktree est borne ; au-dela, il est saute et nomme (Arwen avait bloque la commande 10 min).
    [int]$WorktreeTimeoutSec = 120,
    # Test seulement : le nom d'un worktree dont le premier appel git est remplace par une attente de 60 s.
    [string]$FakeHang = '',
    # prio:33, partie demarrage (SAURON-1800) : -Background rend la main tout de suite, le travail continue detache (voir plus bas) ;
    # -OutFile = fichier du resultat ; -Child = interne (l'enfant detache) ; -HoldUntilFile et -FakeHangTimeoutSec = test seulement
    # (le second borne le seul worktree -FakeHang : la borne de 3 s du test ne depend plus de la vitesse de git).
    [switch]$Background,
    [string]$OutFile = '',
    [string]$HoldUntilFile = '',
    [switch]$Child,
    [int]$FakeHangTimeoutSec = 0,
    # CELEBORN-1801 (prio:2) : une publication en cours (publish.ps1 / BuildCookRun) est signalee puis attendue (PublishCheck.ps1), jamais arretee ;
    # au-dela de -PublishWaitSec : REFUS (code 5), aucun worktree touche. -FakePublishFile = test seulement (une ligne de commande par ligne).
    [int]$PublishWaitSec = 900,
    [int]$PublishPollSec = 10,
    [string]$FakePublishFile = '',
    # ARWEN-FIX-1520 : worktrees d'une autre session, jamais touches : noms (court, dossier ou branche) separes par virgule, point-virgule ou espace ;
    # s'ajoute a Docs\ForeignWorktrees.txt et a la detection automatique d'IN_USE.txt (ForeignSession.ps1 : un agent sans ENONCE-<agent>.txt = autre session).
    [string]$Exclude = ''
)

$main = Join-Path $Docs 'MyCrusader'

# SAURON-1800 (prio:33, partie demarrage) : -Background relance ce script detache et masque (memes parametres) et rend la main AU
# MEME INSTANT (pid + fichier) : la principale le lance dans le meme tour que ETAPE0 et la question fin/mode (19 min perdues 10:28-10:47
# le 2026-12-01). Le resultat arrive dans -OutFile (defaut <copie principale>\Docs\Rapports\0-SYNC-<HHmm>.txt), termine par la ligne
# « FIN sync (code 0) » ; pas de FIN apres 10 min = lire <OutFile>.err. -HoldUntilFile (test) retient l'enfant jusqu'a l'existence du fichier.
if ($Background -and -not $Child) {
    if (-not $OutFile) { $OutFile = Join-Path $main ('Docs\Rapports\0-SYNC-' + (Get-Date -Format 'HHmm') + '.txt') }
    New-Item -ItemType Directory -Force (Split-Path $OutFile) | Out-Null
    Remove-Item $OutFile, "$OutFile.err" -ErrorAction SilentlyContinue
    $fwd = @()
    foreach ($k in $PSBoundParameters.Keys) {
        if ($k -in @('Background', 'OutFile', 'Child')) { continue }
        $v = $PSBoundParameters[$k]
        if ($v -is [System.Management.Automation.SwitchParameter]) { if ($v.IsPresent) { $fwd += "-$k" } }
        else { $fwd += "-$k"; $fwd += "$v" }
    }
    $psArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $PSCommandPath) + $fwd + @('-Child')
    $quoted = ($psArgs | ForEach-Object { if ($_ -match '\s') { '"' + $_ + '"' } else { $_ } }) -join ' '
    # Win32_Process.Create (et non Start-Process -Redirect...) : l'enfant n'herite d'aucun descripteur du parent ; sinon un appelant qui lit
    # la sortie par un tube (Out-String, Bash) attend la fin de l'enfant (vu au test 12 : l'appel rendait la main apres l'attente de 180 s).
    $cmdLine = 'cmd.exe /c ""' + (Join-Path $PSHOME 'powershell.exe') + '" ' + $quoted + ' > "' + $OutFile + '" 2> "' + $OutFile + '.err""'
    $startup = New-CimInstance -ClassName Win32_ProcessStartup -ClientOnly -Property @{ ShowWindow = [uint16]0 }
    $r = Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = $cmdLine; ProcessStartupInformation = $startup }
    if ($r.ReturnValue -ne 0) { Write-Output ("sync_worktrees -Background : echec du lancement (code {0})" -f $r.ReturnValue); exit 1 }
    Write-Output ("sync_worktrees en arriere-plan : pid {0}, resultat dans {1} (attendre la ligne 'FIN sync')" -f $r.ProcessId, $OutFile)
    exit 0
}
if ($HoldUntilFile) {
    $t0 = Get-Date
    while (-not (Test-Path $HoldUntilFile) -and ((Get-Date) - $t0).TotalSeconds -lt 180) { Start-Sleep -Milliseconds 200 }
}
if (-not $JourFile) { $JourFile = Join-Path $main 'Auto_Journey_Jour.md' }
. (Join-Path $PSScriptRoot 'ForeignSession.ps1')
$dirs = @(Get-ChildItem $Docs -Directory -Filter 'HeroesOfLiberty-*' | ForEach-Object { $_.FullName })
$CodePaths = @('Source', 'Script', 'Content', 'Tools/Data')   # les memes que session_gate.ps1 -Phase Report
$Builds = New-Object System.Collections.Generic.List[object]

# prio:33 : `git` est redefini ici (une fonction passe avant git.exe, aussi dans ForeignSession.ps1) : meme sortie qu'un git natif
# (lignes de stdout, $LASTEXITCODE), mais chaque appel est borne par l'echeance du worktree en cours ($script:WtDeadline, UTC) ;
# a l'echeance l'arbre de processus est tue et 'WORKTREE_TIMEOUT' est leve (attrape dans la boucle). Sans echeance : pas de borne.
$script:WtDeadline = $null
$script:CurrentName = ''
function git {
    $exe = 'git'; $argList = @($args | ForEach-Object { "$_" })
    if ($FakeHang -and $script:CurrentName -eq $FakeHang) { $exe = Join-Path $PSHOME 'powershell.exe'; $argList = @('-NoProfile', '-Command', 'Start-Sleep -Seconds 600') }   # 600 s : le test juge « n'a pas attendu » avec une marge (< 300 s) que la lenteur de git ne rattrape pas
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $exe
    $psi.Arguments = (($argList | ForEach-Object { if ($_ -eq '' -or $_ -match '[\s"]') { '"' + $_.Replace('"', '\"') + '"' } else { $_ } }) -join ' ')
    $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true; $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = [Text.Encoding]::UTF8
    $p = [System.Diagnostics.Process]::Start($psi)
    $outTask = $p.StandardOutput.ReadToEndAsync(); $errTask = $p.StandardError.ReadToEndAsync()
    $ms = -1
    if ($script:WtDeadline) { $ms = [int][Math]::Max(1, ($script:WtDeadline - [DateTime]::UtcNow).TotalMilliseconds) }
    if (-not $p.WaitForExit($ms)) {
        & taskkill.exe /PID $p.Id /T /F 2>&1 | Out-Null
        throw 'WORKTREE_TIMEOUT'
    }
    $p.WaitForExit()
    $global:LASTEXITCODE = $p.ExitCode
    $text = $outTask.Result
    if ($text) { $text.TrimEnd("`r", "`n") -split "`r?`n" }
}

# Vrai si le binaire du worktree est plus ancien que son dernier commit de code ($null si pas de binaire ou pas de commit de code).
function Test-StaleBinary([string]$Dir) {
    $lastCode = git -C $Dir log -1 --format=%ct '--' @CodePaths 2>$null
    $bin = Get-ChildItem (Join-Path $Dir 'Binaries\Win64') -Filter '*.dll' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $bin -or -not $lastCode) { return $null }
    return ($bin.LastWriteTime -lt [DateTimeOffset]::FromUnixTimeSeconds([int64]$lastCode).LocalDateTime)
}

# Lance build.ps1 en priorite basse pour ce worktree ; renvoie une phrase pour la ligne de sortie.
function Start-LowPriorityBuild([string]$Dir, [string]$Name) {
    $logDir = Join-Path $Dir 'Saved\Logs'
    New-Item -ItemType Directory -Force $logDir | Out-Null
    $out = Join-Path $logDir 'sync_build.out'
    $psArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $BuildScript, '-Root', $Dir, '-Priority', 'normal')
    if ($QueueDir) { $psArgs += @('-QueueDir', $QueueDir) }
    if ($CsvPath) { $psArgs += @('-CsvPath', $CsvPath) }
    if ($FakeBuild) { $psArgs += @('-FakeBuild', $FakeBuild) }
    $quoted = ($psArgs | ForEach-Object { if ($_ -match '\s') { '"' + $_ + '"' } else { $_ } }) -join ' '
    $old = $env:HOL_BUILD_NO_ORPHAN_CHECK
    $env:HOL_BUILD_NO_ORPHAN_CHECK = '1'
    try {
        $p = Start-Process powershell -ArgumentList $quoted -WindowStyle Hidden -PassThru -RedirectStandardOutput $out -RedirectStandardError "$out.err"
        $null = $p.Handle   # garde le handle : sans cela ExitCode reste vide une fois le processus fini
        try { $p.PriorityClass = 'BelowNormal' } catch { }
    } finally { $env:HOL_BUILD_NO_ORPHAN_CHECK = $old }
    $Builds.Add([pscustomobject]@{ Name = $Name; Process = $p; Out = $out })
    return "build lance (priorite basse, pid $($p.Id), sortie $out)"
}

if ($Close -and -not $DryRun) {
    $docOk = '^(Auto_Journey.*\.md|EtapeDefini\.md|Docs/(GDD|Sujets)/.+\.md|Retours/.*|Placeholders[^/]*\.(txt|md)|[A-Za-z0-9_]+InProgress\.md|Docs/SessionEnd\.txt|Docs/Priorite_[A-Za-z0-9_]+\.md)$'   # = Specs de commit_docs.ps1
    $pendingDocs = @(git -C $main -c core.quotepath=false status --short 2>$null | Where-Object { $_ -match '^ ?[MADR]' } | ForEach-Object { $_.Substring(3).Trim('"') } | Where-Object { $_ -match $docOk })
    if ($pendingDocs.Count -gt 0) {
        Write-Output ("REFUS (-Close) : {0} doc(s) de la copie principale modifie(s) et non commite(s) ({1}) : lancer Tools\AutoJourney\commit_docs.ps1 AVANT sync_worktrees.ps1 (sinon chaque worktree est en retard d'un commit au gate Close) ; aucun worktree touche" -f $pendingDocs.Count, ((@($pendingDocs | Select-Object -First 5)) -join ', '))
        if ($Child) { Write-Output 'FIN sync (code 4)' }
        exit 4
    }
}
# CELEBORN-1801 (prio:2) : une publication en cours (publish.ps1 / RunUAT BuildCookRun, PublishCheck.ps1) est SIGNALEE ; la sync l'ATTEND (jusqu'a
# -PublishWaitSec) sans rien arreter, puis reprend ; toujours en cours = REFUS code 5, aucun worktree touche. -DryRun signale sans attendre.
. (Join-Path $PSScriptRoot 'PublishCheck.ps1')
$pubNow = @(Get-PublishInProgress $FakePublishFile)
if ($pubNow.Count -gt 0) {
    Write-Output ("PUBLICATION en cours ({0}) : rien n'est arrete" -f ($pubNow -join ' ; '))
    if ($DryRun) { Write-Output "(-DryRun : la sync n'attend pas la publication)" }
    else {
        $pubT0 = Get-Date
        while ($pubNow.Count -gt 0 -and ((Get-Date) - $pubT0).TotalSeconds -lt $PublishWaitSec) {
            Start-Sleep -Seconds ([Math]::Max(1, $PublishPollSec))
            $pubNow = @(Get-PublishInProgress $FakePublishFile)
        }
        $pubWaited = [int]((Get-Date) - $pubT0).TotalSeconds
        if ($pubNow.Count -gt 0) {
            Write-Output ("REFUS : publication toujours en cours apres {0} s ({1}) ; aucun worktree touche, rien arrete : relancer sync_worktrees.ps1 quand la publication est finie" -f $pubWaited, ($pubNow -join ' ; '))
            if ($Child) { Write-Output 'FIN sync (code 5)' }
            exit 5
        }
        Write-Output ("publication terminee apres {0} s : sync reprise" -f $pubWaited)
    }
}
Write-Output ("Heure PowerShell : " + (Get-Date -Format 'HH:mm') + "  main = " + (git -C $main rev-parse --short HEAD))
foreach ($d in $dirs) {
    $name = Split-Path $d -Leaf
    $branch = $null
    $script:CurrentName = $name
    # SAURON-1800 : -FakeHangTimeoutSec (test) ne borne QUE le worktree qui pend ; les autres gardent -WorktreeTimeoutSec (git lent = pas de faux saut).
    $bound = if ($FakeHang -and $name -eq $FakeHang -and $FakeHangTimeoutSec -gt 0) { $FakeHangTimeoutSec } else { $WorktreeTimeoutSec }
    $script:WtDeadline = [DateTime]::UtcNow.AddSeconds($bound)
    try {
    $branch = (git -C $d rev-parse --abbrev-ref HEAD 2>$null)
    if (-not $branch) { Write-Output "$name | ? | pas un worktree git"; continue }
    # TOOLS-1100 : worktree declare etranger (Docs\ForeignWorktrees.txt) : ni fusion ni build, jamais touche
    $decl = Get-ForeignWorktreeEntry (Join-Path $main 'Docs\ForeignWorktrees.txt') $d
    if ($decl) { Write-Output ("{0} | {1} | SAUTE (ETRANGER declare : {2}) : ni fusion ni build" -f $name, $branch, $decl.Reason); continue }
    # ARWEN-FIX-1520 : -Exclude, puis IN_USE.txt qui nomme un agent sans ENONCE : jamais touche, meme propre (avant le test « sale », avant tout git qui ecrit)
    $excl = Get-ExcludedWorktreeNote $Exclude $d $branch
    if (-not $excl) { $excl = Get-InUseForeignAgentNote $d (Join-Path $main 'Docs\Rapports') }
    if ($excl) { Write-Output ("{0} | {1} | SAUTE (ETRANGER : {2}) : ni fusion ni build" -f $name, $branch, $excl); continue }
    $dirty = @(git -C $d status --porcelain --untracked-files=no 2>$null | Where-Object { $_ -notmatch 'IN_USE\.txt' -and $_ -notmatch 'HeroesOfLiberty\.uproject' })
    if ($dirty.Count -gt 0) { Write-Output ("{0} | {1} | SAUTE : {2} fichier(s) suivi(s) modifie(s) non commite(s)" -f $name, $branch, $dirty.Count); continue }
    $taken = Get-InUseTakenNote $d ($SkipReadyBranches.Trim() -notmatch '^(?i:\$?false|0|no|non)$')
    if ($taken) { Write-Output ("{0} | {1} | SAUTE ({2}) : ni fusion ni build" -f $name, $branch, $taken); continue }
    $foreign = Get-ForeignSessionNote $d $JourFile
    if ($foreign) { Write-Output ("{0} | {1} | SAUTE ({2}) : ni fusion ni build ; ajouter le worktree au tableau s'il est de la seance" -f $name, $branch, $foreign); continue }
    $behind = [int]((git -C $d rev-list --count 'HEAD..main' 2>$null))
    $wantBuild = $false; $why = ''
    if ($behind -eq 0) {
        $stale = Test-StaleBinary $d
        if ($stale -eq $true) { $wantBuild = $true; $why = 'binaire plus ancien que le dernier code' }
        else { Write-Output ("$name | $branch | deja a jour" + $(if ($null -eq $stale) { ' (pas de binaire a comparer)' } else { ', binaire a jour' })); continue }
        if ($NoBuild) { Write-Output "$name | $branch | deja a jour, MAIS $why (-NoBuild : pas de build)"; continue }
        if ($DryRun) { Write-Output "$name | $branch | deja a jour, build a lancer ($why)"; continue }
        Write-Output "$name | $branch | deja a jour, $why : $(Start-LowPriorityBuild $d $name)"
        continue
    }
    $codeChanged = @(git -C $d diff --name-only 'HEAD...main' '--' @CodePaths 2>$null).Count -gt 0
    if ($DryRun) { Write-Output ("$name | $branch | retard de $behind commit(s) : a fusionner" + $(if ($codeChanged -and -not $NoBuild) { ', puis build (code change)' } else { '' })); continue }
    # prio:33 : le conflit est juge AVANT de fusionner (git merge-tree --write-tree : code 1 = conflit, 1re ligne = arbre, puis les
    # fichiers en conflit jusqu'a la ligne vide) : le worktree est saute, aucun merge ni merge --abort n'est tente.
    $mt = @(git -C $d merge-tree --write-tree --name-only HEAD main 2>$null)
    if ($LASTEXITCODE -eq 1) {
        $cf = @(); foreach ($ln in ($mt | Select-Object -Skip 1)) { if (-not $ln) { break }; $cf += $ln }
        Write-Output ("{0} | {1} | CONFLIT (merge-tree, {2} fichier(s) : {3}) : fusion non tentee" -f $name, $branch, $cf.Count, ((@($cf | Select-Object -First 3)) -join ', '))
        continue
    }
    $uproj = @(git -C $d status --porcelain --untracked-files=no 2>$null | Where-Object { $_ -match 'HeroesOfLiberty\.uproject' })
    if ($uproj.Count -gt 0) { git -C $d checkout '--' HeroesOfLiberty.uproject 2>$null }
    $before = git -C $d rev-parse HEAD 2>$null
    $null = git -C $d merge main -m "Merge branch 'main' into $branch" 2>&1
    $code = $LASTEXITCODE
    $unmerged = @(git -C $d diff --name-only --diff-filter=U 2>$null)
    if ($unmerged.Count -gt 0) {
        git -C $d merge --abort 2>$null
        $names = (@($unmerged | Select-Object -First 3) -join ', ')   # SUIVI-2323 : joindre AVANT -f (sinon System.Object[])
        Write-Output ("{0} | {1} | CONFLIT annule ({2} fichier(s) : {3})" -f $name, $branch, $unmerged.Count, $names)
        continue
    }
    $now = [int]((git -C $d rev-list --count 'HEAD..main' 2>$null))
    if ($now -ne 0) { Write-Output "$name | $branch | ECHEC fusion (code $code), retard restant $now"; continue }
    $line = "$name | $branch | mis a jour (+$behind de main) = $(git -C $d rev-parse --short HEAD)"
    $codeNow = @(git -C $d diff --name-only $before HEAD '--' @CodePaths 2>$null).Count -gt 0
    if ($codeNow -and -not $NoBuild) { $line += " ; code change : $(Start-LowPriorityBuild $d $name)" }
    elseif ($codeNow) { $line += ' ; code change, MAIS -NoBuild : binaire perime, lancer Tools\build.ps1' }
    # CELEBORN-1801 (prio:7) : pas de code dans CETTE fusion, mais le binaire etait DEJA plus ancien que le dernier commit de code (fusions
    # precedentes sans build) : a la cloture du 2026-12-19 16:01 Celeborn n'etait pas construit. Meme test que le chemin « deja a jour ».
    elseif ((Test-StaleBinary $d) -eq $true) {
        if ($NoBuild) { $line += ' ; binaire deja plus ancien que le dernier code, MAIS -NoBuild : lancer Tools\build.ps1' }
        else { $line += " ; binaire deja plus ancien que le dernier code : $(Start-LowPriorityBuild $d $name)" }
    }
    Write-Output $line
    } catch {
        if ($_.Exception.Message -ne 'WORKTREE_TIMEOUT') { throw }
        $script:WtDeadline = [DateTime]::UtcNow.AddSeconds(20)   # nettoyage borne d'une fusion eventuellement commencee
        try { git -C $d merge --abort 2>$null | Out-Null } catch { }
        Write-Output ("{0} | {1} | SAUTE (delai de {2} s depasse) : fusion et build abandonnes pour ce worktree, a refaire a la main" -f $name, $(if ($branch) { $branch } else { '?' }), $bound)
    }
}
$script:WtDeadline = $null

# GLORFINDEL-1813 (prio:6, axe 6) : la copie principale (hors de HeroesOfLiberty-*) n'etait jamais construite : a la cloture du 2026-12-19 16:01
# sa DLL avait 44 commits Source de retard et le gate refusait tout agent enracine dans elle. Meme jugement que pour un worktree (Test-StaleBinary :
# DLL plus ancienne que le dernier commit de code) ; elle n'est jamais fusionnee (c'est main) et seul son binaire change, aucun fichier suivi
# (les builds de sync sont deja en priorite basse, derriere les builds de fusion). -DryRun / -NoBuild : dit seulement ce qui serait fait.
function Sync-MainCopy {
    if (-not (Test-Path (Join-Path $main '.git'))) { return }
    $mname = Split-Path $main -Leaf
    $mbranch = (git -C $main rev-parse --abbrev-ref HEAD 2>$null)
    if (-not $mbranch) { $mbranch = '?' }
    $stale = Test-StaleBinary $main
    if ($stale -ne $true) {
        Write-Output ("$mname | $mbranch | " + $(if ($null -eq $stale) { 'pas de binaire a comparer' } else { 'binaire a jour' }))
        return
    }
    $why = 'binaire plus ancien que le dernier code'
    if ($NoBuild) { Write-Output "$mname | $mbranch | $why, MAIS -NoBuild : pas de build, lancer Tools\build.ps1" }
    elseif ($DryRun) { Write-Output "$mname | $mbranch | $why, build a lancer" }
    else { Write-Output "$mname | $mbranch | $why : $(Start-LowPriorityBuild $main $mname)" }
}
Sync-MainCopy

if ($WaitBuilds -and $Builds.Count -gt 0) {
    foreach ($b in $Builds) {
        $b.Process.WaitForExit()
        $res = @(if (Test-Path $b.Out) { Get-Content $b.Out | Where-Object { $_ -match '^build :' } | Select-Object -Last 1 })
        Write-Output ("build {0} | code {1} | {2}" -f $b.Name, $b.Process.ExitCode, $(if ($res.Count) { $res[0] } else { '(pas de ligne build :)' }))
    }
}
if ($Child) { Write-Output 'FIN sync (code 0)' }   # SAURON-1800 : marque de fin lue par la principale dans le fichier de -Background
