# play_tree.ps1 (SAURON-0947) : the process-tree bookkeeping of play.ps1 -Hidden, pure functions (no process is touched here).
# A snapshot entry is [long[]]@(pid, parentPid, creationFileTime) (HolPlayTh.Snap in play.ps1). $Seen maps pid -> creation time of the process
# play.ps1 started or adopted. The test is play_tree_test.ps1.

function Add-PlayDescendants {
    # Adds to $Seen every process of $Snap descended from a process of $Seen; returns the number added.
    param($Seen, $Snap)
    $Kids = @{}
    foreach ($P in $Snap) { $K = [int]$P[1]; if (-not $Kids.ContainsKey($K)) { $Kids[$K] = @() }; $Kids[$K] += , $P }
    $Queue = New-Object 'System.Collections.Generic.Queue[int]'
    foreach ($Id in @($Seen.Keys)) { $Queue.Enqueue([int]$Id) }
    $Added = 0
    while ($Queue.Count -gt 0) {
        $Cur = $Queue.Dequeue()
        if ($Kids.ContainsKey($Cur)) {
            foreach ($C in $Kids[$Cur]) {
                $Cid = [int]$C[0]
                # A real child is created AFTER its parent. An older process that names a seen pid as its parent has a stale parent pid
                # (the pid was recycled): it belongs to someone else, e.g. another worktree's build. Unknown creation time (0): not adopted.
                if ($Seen.ContainsKey($Cid)) { continue }
                if ([long]$C[2] -le 0 -or [long]$C[2] -lt [long]$Seen[$Cur]) { continue }
                $Seen[$Cid] = [long]$C[2]; $Queue.Enqueue($Cid); $Added++
            }
        }
    }
    return $Added
}

function Get-PlayLive {
    # The pids of $Seen still running in $Snap WITH the creation time recorded: a recycled pid is another process, never ours to close.
    param($Seen, $Snap)
    $Live = @()
    foreach ($P in $Snap) { if ($Seen.ContainsKey([int]$P[0]) -and [long]$Seen[[int]$P[0]] -eq [long]$P[2]) { $Live += [int]$P[0] } }
    return $Live
}
