# Opens the game on a test scenario (Tools/Scenarios/<Name>.txt, README.md), with the user's own settings (window,
# screen, saved games): the user's trial, not a scripted check. Run from Windows PowerShell (never Git Bash: it rewrites
# /Game/... paths):
#   powershell -ExecutionPolicy Bypass -File Tools\Scenarios\play.ps1 [-Name] <name> [-Root <worktree>] [-EngineDir <dir>] [-PlayerName <name>]
# Without a name: lists the scenarios, each with the first comment line of its file. -LiveCoding=0: an open game
# would otherwise block every build of the project (UnrealBuildTool refuses while Live Coding runs), any worktree.
# -Hidden (agents, L11-6 2026-11-11): no window, the virtual cursor is centred (hol.Camera.TestCursor 0.5 0.5, as the desktop mouse of a
# windowless game sits on the screen edge and the camera drifts), and play.ps1 WAITS for the game to end (at most -TimeoutSec, default 300)
# then closes the editor and every child it started, so nothing stays alive after the script. -NoWait gives the old behaviour (returns at once,
# the editor lives on: stray_processes.ps1 -Stop at the end). -DryRun prints the command line and starts nothing.
# A scenario whose last step is `quit` (HOLTestSequence.cpp: it closes the game only when nobody is at the keys) ends the hidden run at its
# real end: once the editor has quit, its children get 5 s, then are closed; -Hidden warns when the scenario has no final quit.
param(
    [Parameter(Position = 0)] [string] $Name = "",
    [string] $Root = "",
    [string] $EngineDir = "",
    [switch] $Hidden,   # for an AGENT replaying the user's gesture: no window (-RenderOffScreen -nosound -unattended, -WindowStyle Hidden); by default the window is visible, for the user only (agent_rules.md, "aucun lancement fenetre")
    [string] $PlayerName = "",   # -PlayerName=<name> on the game's command line: the local player of a scenario whose Human seats are NAMED (playerName in the .json) needs a name, otherwise it is a spectator
    [int] $ResX = 0,             # ARWEN-1127m2: -ResX=<n> on the game's command line (with -ResY); 0 = the game's own size
    [int] $ResY = 0,
    [int] $TimeoutSec = 300,    # -Hidden only: the longest wait for the game to end, then it is closed
    [switch] $NoWait,            # -Hidden only: do not wait, do not close (old behaviour)
    [switch] $DryRun,            # print the command line, start nothing
    [string] $Culture = "fr"     # HALDIR-1127ar2: the game's language (-culture=<fr|en|ja>), to look at a screen in English or Japanese; French by default as before
)

if (-not $Root) { $Root = Resolve-Path "$PSScriptRoot\..\.." }
$Root = (Resolve-Path $Root).Path
$Scenarios = Join-Path $Root "Tools\Scenarios"

if (-not $Name) {
    Write-Host "Scenarios ($Scenarios):"
    foreach ($File in Get-ChildItem (Join-Path $Scenarios "*.txt") | Sort-Object Name) {
        $Description = Get-Content -Encoding UTF8 $File.FullName | Where-Object { $_ -match "^\s*#" } | Select-Object -First 1
        $Description = $(if ($Description) { ($Description -replace "^\s*#\s*", "") } else { "" })
        Write-Host ("  {0,-20} {1}" -f $File.BaseName, $Description)
    }
    Write-Host "Usage: play.ps1 <name> [-Root <worktree>]"
    exit 0
}

if (-not (Test-Path (Join-Path $Scenarios "$Name.txt"))) {
    Write-Host "play: no scenario '$Name' in $Scenarios (play.ps1 alone lists them)"
    exit 1
}

# A scenario with NAMED Human seats needs the local player's name, or the user is a spectator and the scenario never starts (disconnect_1v1,
# 2026-11-11: the user's command had no -PlayerName). Without -PlayerName, the first named Human seat of the .json (LaunchCheck.ps1).
. (Join-Path $PSScriptRoot "LaunchCheck.ps1")
if (-not $PlayerName) { $PlayerName = Get-ScenarioPlayerName $Root $Name }

# ELROND-1155: a trial on a stale binary shows the user a game that is not the code (legions_roster_gesture, 2026-11-11). Refuse (exit 1); -DryRun only prints, so it stays allowed.
if (-not $DryRun) {
    $StaleProblem = Get-StaleBinaryProblem $Root
    if ($StaleProblem) { Write-Host ("play: refused, stale binary: " + $StaleProblem); exit 1 }
}

$UProject = Join-Path $Root "HeroesOfLiberty.uproject"
if (-not $EngineDir) {
    # An installed build registered under its name (HKCU\Software\Epic Games\Unreal Engine\Builds), as quick_check.ps1.
    $Association = (Get-Content $UProject -Raw | ConvertFrom-Json).EngineAssociation
    $EngineRoot = (Get-ItemProperty "HKCU:\Software\Epic Games\Unreal Engine\Builds" -ErrorAction SilentlyContinue).$Association
    if (-not $EngineRoot) { Write-Host "play: engine '$Association' of the .uproject not found in the registry; pass -EngineDir"; exit 1 }
    $EngineDir = Join-Path $EngineRoot "Engine\Binaries\Win64"
}
$Editor = Join-Path $EngineDir "UnrealEditor.exe"
Write-Host "play: scenario $Name ($UProject)"
# The game starts without waiting behind another copy's build (UBT's SDK check, up to minutes) and with its Angelscript
# debug server on a free port, where no VS Code connects (on the default one the game froze, 2026-10-27).
$env:UE_SKIP_UBT_SDK_SETUP = "1"
$GameArgs = @("`"$UProject`"", "-game", "-nosplash", "-culture=$Culture", "-LiveCoding=0", "-asdebugport=0")
if ($PlayerName) { $GameArgs += "-PlayerName=$PlayerName" }
# ARWEN-1127m2: -ResX / -ResY give the window (or hidden viewport) size, e.g. the player's 1600x900, to replay a pixel-dependent gesture there.
if ($ResX -gt 0 -and $ResY -gt 0) { $GameArgs += @("-ResX=$ResX", "-ResY=$ResY") }
# Hidden: the virtual cursor first (a console variable, it survives the scenario's `open`), then the scenario.
$ExecCmds = "hol.Scenario $Name"
# A scenario that names a Templars seat needs the faction cheat first: the New game screen plays a Templars seat as the Dawn without it (HOLFactionChoice::Sanitize).
if (Select-String -LiteralPath (Join-Path $Scenarios "$Name.json") -Pattern '"Templars"' -Quiet -ErrorAction SilentlyContinue) { $ExecCmds = "hol.Faction.Cheat 1,$ExecCmds" }
# A scenario that drives the real mouse (hol.Mouse.Drag) keeps it: GetCursorFraction reads the virtual cursor BEFORE the mouse, so TestCursor 0.5 0.5 would freeze the drag at the screen centre
# (wall_line_long, SAURON-1123pa/pb 2026-11-23). It sets or clears hol.Camera.TestCursor itself. The ~130 other scenarios are unchanged.
# ARWEN-1123pd: same for a real click on the WORLD (hol.Mouse.Click <x> <y>, numeric): with TestCursor 0.5 0.5 the press is read at the screen centre whatever the point clicked.
# A click on a named widget (hol.Mouse.Click <WidgetName>) goes through Slate's hit test, not the world cursor: unchanged.
$UsesRealMouse = [bool](Select-String -LiteralPath (Join-Path $Scenarios "$Name.txt") -Pattern '^\s*hol\.Mouse\.(Drag\b|Click\s+-?\d)' -Quiet)
if ($Hidden -and -not $UsesRealMouse) { $ExecCmds = "hol.Camera.TestCursor 0.5 0.5,$ExecCmds" }
$GameArgs += "-ExecCmds=`"$ExecCmds`""
if ($Hidden) { $GameArgs += @("-RenderOffScreen", "-nosound", "-unattended") }
# Test seam (play_hidden_test.ps1): arguments put BEFORE the game's, so a fake engine can be a script host.
if ($env:HOL_PLAY_PREARGS) { $GameArgs = @($env:HOL_PLAY_PREARGS) + $GameArgs }
# A scenario whose last step is `quit` (HOLTestSequence.cpp) closes the hidden game at its real end; without it the hidden game runs until -TimeoutSec.
$LastStep = Get-Content -Encoding UTF8 (Join-Path $Scenarios "$Name.txt") | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith("#") } | Select-Object -Last 1
$EndsWithQuit = ($LastStep -eq "quit")
if ($Hidden -and -not $NoWait -and -not $EndsWithQuit) { Write-Host "play: scenario $Name does not end with quit: the hidden game runs until -TimeoutSec ($TimeoutSec s)" }
# ELROND-1950: the real desktop cursor of the machine (seen at x=0.000 y=0.153 under load, IsForegroundWindow 1, bScriptedCursor 0) scrolled the hidden game's camera to the left as soon as a
# scenario cleared hol.Camera.TestCursor, with the option bEdgeScroll on (deploy, step 29/31). An agent's hidden game gets the option off (Set-TestEdgeScrollOff, as check.ps1 and quick_check.ps1) and
# the file is put back at the end; the user's visible game (no -Hidden) keeps the user's own option.
$EdgeOff = $Hidden -and -not $NoWait
if ($EdgeOff) { Write-Host "play: edge scrolling off for the hidden game (bEdgeScroll=False in Saved\Config, put back at the end)" }
if ($DryRun) { Write-Host ("play: " + $Editor + " " + ($GameArgs -join " ")); exit 0 }

if (-not $Hidden) {
    Start-Process -FilePath $Editor -ArgumentList $GameArgs
    exit 0
}
if ($NoWait) {   # returns at once: a ticket owned by this script would die with it, so no slot (the stray_processes.ps1 -Stop of the caller closes the editor)
    Start-Process -FilePath $Editor -ArgumentList $GameArgs -WindowStyle Hidden | Out-Null
    exit 0
}
# ELROND-1155 (L7-3): an agent's hidden game takes one of the shared editor slots (at most 2 editors on the machine) for the whole wait, freed in the
# finally below. The user's visible game takes none (it must start at once, and the script returns right after Start-Process).
. (Join-Path $PSScriptRoot "EditorSlot.ps1")
if (-not (Enter-EditorSlot -Name "play $Name" -Root $Root)) { Write-Host "play: no editor slot, nothing started"; exit 1 }
$Started = Get-Date
$Proc = $null
$IniFile = Join-Path $Root "Saved\Config\WindowsEditor\GameUserSettings.ini"
$IniBefore = if (Test-Path -LiteralPath $IniFile) { [IO.File]::ReadAllBytes($IniFile) } else { $null }
if ($EdgeOff) { . (Join-Path $PSScriptRoot "..\Tests\TestSettings.ps1"); Set-TestEdgeScrollOff (Join-Path $Root "Saved") }
try { $Proc = Start-Process -FilePath $Editor -ArgumentList $GameArgs -WindowStyle Hidden -PassThru } catch { Exit-EditorSlot; throw }

# Wait for the game and every process it started (even one whose parent already left: the set of seen PIDs only grows),
# at most -TimeoutSec, then close them all, deepest first. Never touches a process this launch did not start.
. (Join-Path $PSScriptRoot "play_tree.ps1")   # pure tree bookkeeping, tested by play_tree_test.ps1 (SAURON-0947)
# $Seen: pid -> creation time of every process this launch started. A pid alone is not an identity: a dead child's pid is recycled by processes of
# OTHER worktrees (their builds' cmd / dotnet / cl / powershell were adopted and closed, exit -1 for the build, 2026-12-09), so each entry keeps its creation time.
$Seen = @{}
$Seen[[int]$Proc.Id] = $Proc.StartTime.ToFileTimeUtc()
# The process table comes from a Toolhelp32 snapshot (0.13 s) and not from Get-CimInstance (1.7-3 s a pass, longer while the game
# loads): with CIM the wait overshot -TimeoutSec by 15-18 s (2026-11-11).
Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public static class HolPlayTh { [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)] public struct PE { public uint dwSize, cntUsage, th32ProcessID; public IntPtr th32DefaultHeapID; public uint th32ModuleID, cntThreads, th32ParentProcessID; public int pcPriClassBase; public uint dwFlags; [MarshalAs(UnmanagedType.ByValTStr, SizeConst=260)] public string szExeFile; } [DllImport("kernel32.dll")] public static extern IntPtr CreateToolhelp32Snapshot(uint f, uint p); [DllImport("kernel32.dll", CharSet=CharSet.Unicode)] public static extern bool Process32First(IntPtr h, ref PE e); [DllImport("kernel32.dll", CharSet=CharSet.Unicode)] public static extern bool Process32Next(IntPtr h, ref PE e); [DllImport("kernel32.dll")] public static extern bool CloseHandle(IntPtr h); [DllImport("kernel32.dll")] public static extern IntPtr OpenProcess(uint a, bool i, uint p); [DllImport("kernel32.dll")] public static extern bool GetProcessTimes(IntPtr h, out long c, out long x, out long k, out long u); public static long Created(uint pid) { IntPtr h = OpenProcess(0x1000, false, pid); if (h == IntPtr.Zero) return 0; long c, x, k, u; long r = GetProcessTimes(h, out c, out x, out k, out u) ? c : 0; CloseHandle(h); return r; } public static System.Collections.Generic.List<long[]> Snap() { var l = new System.Collections.Generic.List<long[]>(); IntPtr h = CreateToolhelp32Snapshot(2, 0); PE e = new PE(); e.dwSize = (uint)Marshal.SizeOf(typeof(PE)); if (Process32First(h, ref e)) { do { l.Add(new long[]{ e.th32ProcessID, e.th32ParentProcessID, Created(e.th32ProcessID) }); } while (Process32Next(h, ref e)); } CloseHandle(h); return l; } }'
function Update-Seen {
    $Snap = @([HolPlayTh]::Snap())
    [void](Add-PlayDescendants $Seen $Snap)
    return $Snap
}
function Get-Alive { $Ids = @(Get-PlayLive $Seen @([HolPlayTh]::Snap())); if ($Ids.Count -eq 0) { return @() }; return @(Get-Process -Id $Ids -ErrorAction SilentlyContinue) }
$Deadline = (Get-Date).AddSeconds($TimeoutSec)
$Clean = $false
$TimedOut = $false
# Once the editor itself has quit (a scenario's `quit`), its children get -GraceSec to follow it, then are closed: a straggler no longer holds
# the script until -TimeoutSec.
$GraceSec = 5
$QuitAt = $null
try {
    while ($true) {
        if ((Get-Date) -ge $Deadline) { $TimedOut = $true; break }
        [void](Update-Seen)
        if ((Get-Alive).Count -eq 0) { $Clean = $true; break }
        if (-not $QuitAt -and $Proc.HasExited) { $QuitAt = Get-Date }
        if ($QuitAt -and ((Get-Date) - $QuitAt).TotalSeconds -ge $GraceSec) { break }
        Start-Sleep -Milliseconds 300
    }
} finally {
    if (-not $Clean) { [void](Update-Seen) }   # timeout or interrupted: find the children before closing them
    $Left = @(Get-Alive | Where-Object { -not $_.HasExited -and $_.StartTime.ToFileTimeUtc() -eq $Seen[[int]$_.Id] })
    if ($Left.Count -gt 0) {
        Write-Host ("play: closing {0} process(es) of the hidden game ({1})" -f $Left.Count, (($Left | ForEach-Object { $_.ProcessName + ":" + $_.Id }) -join ", "))
        # Stop-Process, not taskkill.exe: taskkill took 2-3 s per call here
        foreach ($P in ($Left | Sort-Object Id -Descending)) { Stop-Process -Id $P.Id -Force -ErrorAction SilentlyContinue }
    }
    Exit-EditorSlot   # the editor and its children are gone: free the slot
    if ($EdgeOff) {   # the option as it was before this launch
        if ($null -ne $IniBefore) { [IO.File]::WriteAllBytes($IniFile, $IniBefore) } else { Remove-Item -LiteralPath $IniFile -Force -ErrorAction SilentlyContinue }
    }
}
if (-not $QuitAt -and $Proc.HasExited -and -not $TimedOut) { $QuitAt = Get-Date }
if ($QuitAt) {
    Write-Host ("play: the game quit by itself after {0:N1} s{1}" -f ($QuitAt - $Deadline.AddSeconds(-$TimeoutSec)).TotalSeconds, $(if ($EndsWithQuit) { " (the scenario's last step is quit)" } else { "" }))
}
Write-Host ("play: hidden game ended after {0:N1} s (-TimeoutSec {1})" -f ((Get-Date) - $Deadline.AddSeconds(-$TimeoutSec)).TotalSeconds, $TimeoutSec)
# Exit code (CELEBORN-1124se: play.ps1 returned 0 on a failed scenario, "Test sequence: timeout at step N" in the journal). The game wrote Saved\Logs\HeroesOfLiberty.log during THIS launch
# (written at or after $Started: an older journal is not judged); a timeout step in it = the scenario failed = exit 2. Read with FileShare.ReadWrite (the game may still hold the file).
$JournalFile = Join-Path $Root "Saved\Logs\HeroesOfLiberty.log"
$Failure = $null
if (Test-Path -LiteralPath $JournalFile) {
    try {
        if ((Get-Item -LiteralPath $JournalFile).LastWriteTime -ge $Started.AddSeconds(-1)) {
            $Fs = [IO.File]::Open($JournalFile, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
            $Sr = New-Object IO.StreamReader($Fs)
            try { while (($Ln = $Sr.ReadLine()) -ne $null) { if ($Ln -match 'Test sequence: timeout at step') { $Failure = $Ln; break } } } finally { $Sr.Dispose() }
        }
    } catch { Write-Host ("play: journal not readable ({0}): exit code not judged" -f $_.Exception.Message) }
}
if ($Failure) { Write-Host ("play: scenario FAILED (exit 2): " + $Failure.Trim()); exit 2 }
exit 0
