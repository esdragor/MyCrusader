# play_tree_test.ps1 (SAURON-0947) : play.ps1 -Hidden must never close a process the game did not start.
# Cause seen 2026-12-09 (CELEBORN-0937 / FARAMIR-0937): the set of seen pids only grew and children were found by parent pid alone. A pid of a
# dead child of the game was recycled by a process of ANOTHER worktree's build (or the same pid was the stale parent of an orphan), the build's
# cmd / dotnet / cl / powershell were adopted and closed ("play: closing 10 process(es) ... cl, dotnet, powershell x3"); Stop-Process leaves exit
# code -1 to the killed build.ps1 = "FAIL build exit -1 in 10 s, no error" in after_commit.ps1.
# Run : powershell -ExecutionPolicy Bypass -File Tools\Scenarios\play_tree_test.ps1   (instant, no process). Code 0 = PASS.
$ErrorActionPreference = 'Continue'
. (Join-Path $PSScriptRoot 'play_tree.ps1')
$Fails = 0
function Check([bool]$Ok, [string]$Text) { if ($Ok) { Write-Host "  OK   $Text" } else { Write-Host "  FAIL $Text"; $script:Fails++ } }
function Entry([long]$P, [long]$Parent, [long]$Created) { return , ([long[]]@($P, $Parent, $Created)) }

# 1. a real descendant chain (editor 100 -> child 200 -> grandchild 300, each created after its parent) is adopted
$Seen = @{ 100 = [long]1000 }
$Snap = @((Entry 100 1 1000), (Entry 200 100 1010), (Entry 300 200 1020), (Entry 999 1 500))
$n = Add-PlayDescendants $Seen $Snap
Check ($Seen.ContainsKey(200) -and $Seen.ContainsKey(300) -and $n -eq 2) 'children and grandchildren of the game are adopted'
Check (-not $Seen.ContainsKey(999)) 'an unrelated process is not adopted'

# 2. a foreign build whose recorded parent pid (100) is now the game's, but that was created BEFORE the game (stale parent pid of an orphan,
#    the pid recycled): the powershell / cmd / dotnet / cl chain is not adopted, nor its descendants
$Seen = @{ 100 = [long]1000 }
$Snap = @((Entry 100 1 1000), (Entry 400 100 900), (Entry 410 400 905), (Entry 420 410 906), (Entry 430 420 907))
[void](Add-PlayDescendants $Seen $Snap)
Check (-not $Seen.ContainsKey(400)) 'an older process claiming the game as its parent (recycled pid) is not adopted'
Check (-not $Seen.ContainsKey(410) -and -not $Seen.ContainsKey(420) -and -not $Seen.ContainsKey(430)) 'the descendants of such a foreign process are not adopted either'

# 3. a seen pid recycled by another process (same pid, other creation time) is no longer ours: not live, so never closed
$Seen = @{ 100 = [long]1000; 200 = [long]1010 }
$Snap = @((Entry 100 1 1000), (Entry 200 777 5000))
$Live = @(Get-PlayLive $Seen $Snap)
Check ($Live -contains 100) 'the game itself is live'
Check (-not ($Live -contains 200)) 'a recycled pid (different creation time) is not live: it is never closed'

if ($Fails -gt 0) { Write-Host "play_tree_test: FAIL ($Fails)"; exit 1 }
Write-Host 'play_tree_test: PASS'
exit 0
