# stray_processes_test.ps1 : stray_processes.ps1 -Stop doit epargner toute la chaine d'un build en cours
# (build.ps1 / Build.bat / UnrealBuildTool et leurs fils) et tuer les faux editeurs / scripts detaches.
# Usage : powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-<nom>\Tools\AutoJourney\stray_processes_test.ps1
# Aucun vrai build ni vrai editeur : des cmd.exe factices (copies renommees) dont la ligne de commande contient un Root factice.
# Code de sortie 0 = vert, 1 = rouge.
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$script = Join-Path $here 'stray_processes.ps1'
$tmp = Join-Path $env:TEMP ('stray_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $tmp | Out-Null
$root = Join-Path $tmp 'FakeWorktree'
$cmdExe = Join-Path $env:SystemRoot 'System32\cmd.exe'
$fakeEditor = Join-Path $tmp 'UnrealEditor.exe'
Copy-Item $cmdExe $fakeEditor

$started = @()
function Start-Fake([string]$Exe, [string]$ArgString) {
  $p = Start-Process -FilePath $Exe -ArgumentList $ArgString -WindowStyle Hidden -PassThru
  $script:started += $p
  return $p
}
function Get-ChildPids([int]$ParentPid) {
  # conhost.exe (console cachee) suit la mort de son parent : ce n'est pas un fils applicatif.
  return @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$ParentPid" | Where-Object { $_.Name -ne 'conhost.exe' } | ForEach-Object { [int]$_.ProcessId })
}
function Alive([int]$ProcId) { return [bool](Get-Process -Id $ProcId -ErrorAction SilentlyContinue) }

$fail = 0
function Check([string]$Name, [bool]$Ok) {
  if ($Ok) { Write-Output "  ok    $Name" } else { Write-Output "  ROUGE $Name"; $script:fail++ }
}

try {
  $sleep = 'ping -n 120 127.0.0.1 >nul'
  # Faux builds (3 formes) : le parent porte le Root, le fils (ping) ne le porte pas.
  $buildPs1 = Start-Fake $cmdExe "/c `"set MARK=$root\Tools\build.ps1 & $sleep`""
  $buildBat = Start-Fake $cmdExe "/c `"set MARK=$root\Engine\Build\BatchFiles\Build.bat & $sleep`""
  $buildUbt = Start-Fake $cmdExe "/c `"set MARK=$root\Binaries\DotNET\UnrealBuildTool\UnrealBuildTool.exe & $sleep`""
  # Faux editeur detache (nom UnrealEditor.exe) et faux script de mesure detache (chain), ce dernier parent d'un faux build.
  $editor = Start-Fake $fakeEditor "/c `"set MARK=$root\Game.uproject & $sleep`""
  # Le nom build.ps1 n'apparait pas dans la ligne du parent (expansion retardee), seulement dans celle de son fils.
  $chain = Start-Fake $cmdExe "/v:on /c `"set A=bui& set B=ld.ps1& set MARK=$root\Tools\Tests\chain_measure.ps1 & cmd.exe /c set MARK=$root\Tools\!A!!B! ^& $sleep`""
  # 2026-11-10 (L11-1) : orphelins Python (glade_budget.py : 7 pythonw detaches ont ralenti la machine 30 min). Faux python / pythonw (copies de cmd.exe
  # renommees) dont la ligne de commande porte le Root ; un leurre `pythonw` d'un AUTRE projet (Root voisin FakeWorktree2, meme prefixe) doit survivre.
  $fakePyW = Join-Path $tmp 'pythonw.exe'
  $fakePy = Join-Path $tmp 'python.exe'
  Copy-Item $cmdExe $fakePyW
  Copy-Item $cmdExe $fakePy
  $pyW = Start-Fake $fakePyW "/c `"set MARK=$root\Tools\Tests\glade_budget.py & $sleep`""
  $py = Start-Fake $fakePy "/c `"set MARK=$root\Tools\Tests\glade_budget.py & $sleep`""
  $pyOther = Start-Fake $fakePyW "/c `"set MARK=${root}2\Tools\Tests\glade_budget.py & $sleep`""
  # L32-3 (2026-11-29) : un after_commit.ps1 en cours (le parent porte le Root, son fils non) ne doit JAMAIS etre arrete par -Stop.
  $afterCommit = Start-Fake $cmdExe "/c `"set MARK=$root\Tools\AutoJourney\after_commit.ps1 & $sleep`""
  # SAURON-1040 (2026-12-07) : un `play.ps1 <nom> -Hidden -Root <root>` EN COURS (lance par un AUTRE agent, p. ex. FARAMIR-0950 avec le -Root Sauron
  # de la fiche E-monk_luminous) n'est pas un reste : son editeur fils (le Root dans sa ligne) ne doit pas etre arrete. Un play -Hidden -NoWait a deja
  # rendu la main : son editeur sans parent reste un reste (faux editeur detache tue ci-dessus).
  $playActive = Start-Fake $cmdExe "/c `"set MARK=$root\Tools\Scenarios\play.ps1 monk_luminous -Hidden -Root $root & $fakeEditor /c set MARK=$root\Game.uproject ^& $sleep`""
  # ARWEN-0950 (2026-12-19, D1084) : 0a-JOUR-0935 (Root = copie principale) a arrete deux publish.ps1 d une AUTRE session (PID 5724, 32256) : un
  # publish.ps1 / package.ps1 en cours (le parent porte le Root, son fils non) et un RunUAT (AutomationTool) ne sont JAMAIS arretes par -Stop.
  $publishPs1 = Start-Fake $cmdExe "/c `"set MARK=$root\Tools\Package\publish.ps1 -Notes x.txt & $sleep`""
  $packagePs1 = Start-Fake $cmdExe "/c `"set MARK=$root\Tools\Package\package.ps1 & $sleep`""
  $runUat = Start-Fake $cmdExe "/c `"set MARK=$root\Engine\Build\BatchFiles\RunUAT.bat BuildCookRun -project=$root\Game.uproject & $sleep`""
  Start-Sleep -Milliseconds 1500
  $kids = @{}
  foreach ($p in @($buildPs1, $buildBat, $buildUbt, $editor, $chain, $afterCommit, $playActive, $publishPs1, $packagePs1, $runUat)) { $kids[$p.Id] = @(Get-ChildPids $p.Id) }
  $nestedBuild = @($kids[$chain.Id])
  Check 'precondition : faux processus vivants' ((@($buildPs1, $buildBat, $buildUbt, $editor, $chain) | Where-Object { -not (Alive $_.Id) }).Count -eq 0)
  Check 'precondition : chaque faux parent a un fils' ((@($buildPs1, $buildBat, $buildUbt, $editor) | Where-Object { $kids[$_.Id].Count -eq 0 }).Count -eq 0)

  $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $script -Root $root -Stop 2>&1 | Out-String
  Write-Output $out
  Start-Sleep -Milliseconds 500

  Check 'build.ps1 epargne' (Alive $buildPs1.Id)
  Check 'fils de build.ps1 epargne' ((@($kids[$buildPs1.Id]) | Where-Object { -not (Alive $_) }).Count -eq 0)
  Check 'Build.bat epargne' (Alive $buildBat.Id)
  Check 'fils de Build.bat epargne' ((@($kids[$buildBat.Id]) | Where-Object { -not (Alive $_) }).Count -eq 0)
  Check 'UnrealBuildTool epargne' (Alive $buildUbt.Id)
  Check 'fils de UnrealBuildTool epargne' ((@($kids[$buildUbt.Id]) | Where-Object { -not (Alive $_) }).Count -eq 0)
  Check 'L32-3 after_commit epargne' (Alive $afterCommit.Id)
  Check 'L32-3 fils de after_commit epargne' ((@($kids[$afterCommit.Id]) | Where-Object { -not (Alive $_) }).Count -eq 0 -and @($kids[$afterCommit.Id]).Count -gt 0)
  Check 'SAURON-1040 precondition : le faux play -Hidden a un fils (l editeur)' (@($kids[$playActive.Id]).Count -gt 0)
  Check 'SAURON-1040 play -Hidden en cours epargne' (Alive $playActive.Id)
  Check 'SAURON-1040 editeur fils du play -Hidden en cours epargne' ((@($kids[$playActive.Id]) | Where-Object { -not (Alive $_) }).Count -eq 0 -and @($kids[$playActive.Id]).Count -gt 0)
  Check 'SAURON-1040 sortie : le play -Hidden est liste avec le type Actif' ($out -match "PID\s+$($playActive.Id)\s+Actif")
  Check 'ARWEN-0950 publish.ps1 d une autre session epargne' (Alive $publishPs1.Id)
  Check 'ARWEN-0950 fils de publish.ps1 epargne' ((@($kids[$publishPs1.Id]) | Where-Object { -not (Alive $_) }).Count -eq 0 -and @($kids[$publishPs1.Id]).Count -gt 0)
  Check 'ARWEN-0950 package.ps1 d une autre session epargne' (Alive $packagePs1.Id)
  Check 'ARWEN-0950 RunUAT (AutomationTool) epargne' (Alive $runUat.Id)
  Check 'ARWEN-0950 fils de RunUAT epargne' ((@($kids[$runUat.Id]) | Where-Object { -not (Alive $_) }).Count -eq 0 -and @($kids[$runUat.Id]).Count -gt 0)
  Check 'faux editeur tue' (-not (Alive $editor.Id))
  Check 'fils du faux editeur tue' ((@($kids[$editor.Id]) | Where-Object { Alive $_ }).Count -eq 0)
  Check 'faux script de mesure detache tue' (-not (Alive $chain.Id))
  Check 'build lance par le script detache epargne' ((@($nestedBuild) | Where-Object { -not (Alive $_) }).Count -eq 0 -and $nestedBuild.Count -gt 0)
  Check 'pythonw detache du Root tue' (-not (Alive $pyW.Id))
  Check 'python detache du Root tue' (-not (Alive $py.Id))
  Check 'pythonw d un autre projet (Root voisin FakeWorktree2) epargne' (Alive $pyOther.Id)
  Check 'sortie : les python sont listes avec le type Python' ($out -match "PID\s+$($pyW.Id)\s+Python" -and $out -match "PID\s+$($py.Id)\s+Python")

  # -PythonOnly : ne touche QUE les python du Root (faux editeur epargne), code 0 apres l'arret.
  $pyW2 = Start-Fake $fakePyW "/c `"set MARK=$root\Tools\Tests\other.py & $sleep`""
  $editor2 = Start-Fake $fakeEditor "/c `"set MARK=$root\Game.uproject & $sleep`""
  Start-Sleep -Milliseconds 1200
  $out2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $script -Root $root -PythonOnly -Stop 2>&1 | Out-String
  $code2 = $LASTEXITCODE
  Write-Output $out2
  Start-Sleep -Milliseconds 500
  Check '-PythonOnly : pythonw tue' (-not (Alive $pyW2.Id))
  Check '-PythonOnly : faux editeur epargne' (Alive $editor2.Id)
  Check '-PythonOnly : code 0 une fois les python arretes' ($code2 -eq 0)

  # ARWEN-1801 (2026-12-19, prio:1, suite de D1084) : AutomationTool.exe (le vrai nom du processus RunUAT) lance hors de l agent n est jamais arrete.
  $fakeUat = Join-Path $tmp 'AutomationTool.exe'
  Copy-Item $cmdExe $fakeUat
  $uatExe = Start-Fake $fakeUat "/c `"set MARK=$root\Engine\Binaries\DotNET\AutomationTool\AutomationTool.exe -project=$root\Game.uproject & $sleep`""
  $uatOut = & powershell -NoProfile -ExecutionPolicy Bypass -File $script -Root $root -Stop 2>&1 | Out-String
  Start-Sleep -Milliseconds 500
  Check 'ARWEN-1801 AutomationTool.exe d une autre session epargne' (Alive $uatExe.Id)

  # ARWEN-1801 : -Stop est REFUSE (code 2, rien d arrete) quand le Root est la copie principale (dossier .git, un worktree n a qu un fichier .git) :
  # 0a-JOUR-0935 / 0a-PROC-1925 ont arrete des processus d autres sessions avec le Root de la copie principale.
  $mainRoot = Join-Path $tmp 'FakeMain'
  New-Item -ItemType Directory -Path (Join-Path $mainRoot '.git') -Force | Out-Null
  $mainEditor = Start-Fake $fakeEditor "/c `"set MARK=$mainRoot\Game.uproject & $sleep`""
  Start-Sleep -Milliseconds 1200
  $outMain = & powershell -NoProfile -ExecutionPolicy Bypass -File $script -Root $mainRoot -Stop 2>&1 | Out-String
  $codeMain = $LASTEXITCODE
  Write-Output $outMain
  Start-Sleep -Milliseconds 500
  Check 'ARWEN-1801 -Stop sur la copie principale : code 2' ($codeMain -eq 2)
  Check 'ARWEN-1801 -Stop sur la copie principale : processus d une autre session epargne' (Alive $mainEditor.Id)
  $outMainList = & powershell -NoProfile -ExecutionPolicy Bypass -File $script -Root $mainRoot 2>&1 | Out-String
  Check 'ARWEN-1801 sans -Stop la copie principale est listee' ($outMainList -match "PID\s+$($mainEditor.Id)\s")

  # ARWEN-1801 : la regle est ecrite dans brief_commun.md et agent_rules.md (les agents 0a et de travail les lisent).
  $ruleRx = '(?i)jamais[^\r\n]{0,60}stray_processes\.ps1[^\r\n]{0,20}-Stop[^\r\n]{0,80}copie principale'
  Check 'ARWEN-1801 brief_commun.md interdit -Stop sur la copie principale' ([IO.File]::ReadAllText((Join-Path $here 'brief_commun.md')) -match $ruleRx)
  Check 'ARWEN-1801 agent_rules.md interdit -Stop sur la copie principale' ([IO.File]::ReadAllText((Join-Path $here 'agent_rules.md')) -match $ruleRx)
} finally {
  # Nettoyage : tout ce qui porte le Root factice, puis les copies.
  $ErrorActionPreference = 'Continue'
  foreach ($p in @(Get-CimInstance Win32_Process)) {
    $c = [string]$p.CommandLine
    if ($c -and $c.IndexOf($tmp, [StringComparison]::OrdinalIgnoreCase) -ge 0 -and [int]$p.ProcessId -ne $PID) {
      & taskkill /PID $p.ProcessId /T /F 2>&1 | Out-Null
    }
  }
  foreach ($p in $started) { & taskkill /PID $p.Id /T /F 2>&1 | Out-Null }
  Start-Sleep -Milliseconds 500
  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
if ($fail -eq 0) { Write-Output 'stray_processes_test : VERT'; exit 0 }
Write-Output "stray_processes_test : ROUGE ($fail)"
exit 1
