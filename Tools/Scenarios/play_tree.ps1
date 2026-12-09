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
                if (-not $Seen.ContainsKey($Cid)) { $Seen[$Cid] = [long]$C[2]; $Queue.Enqueue($Cid); $Added++ }
            }
        }
    }
    return $Added
}

function Get-PlayLive {
    # The pids of $Seen still running in $Snap.
    param($Seen, $Snap)
    $Live = @()
    foreach ($P in $Snap) { if ($Seen.ContainsKey([int]$P[0])) { $Live += [int]$P[0] } }
    return $Live
}
