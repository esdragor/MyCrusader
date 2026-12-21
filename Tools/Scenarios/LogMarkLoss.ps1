# Log mark lost by a scenario (2026-12-21, BUG-DUEL-1620: celeborn_duel_en "jamais eu de demande de duel").
# HOLTestSequence.cpp: `waitlog <Text>` only sees the log lines written SINCE THE LAST COMMAND (LogMark = Watcher->Num() at every step that is an
# engine command: hol.*, r.*, open ... ; `quiet <command>` is the one that leaves the mark where it was). A scenario that does
#   wait 60 / hol.Camera.Focus ... / (frames, capture, note) / waitlog <event the game makes by itself>
# loses the event when it was written during the wait: the Focus moved the mark after it. Hidden and alone (preflight) the event comes after the wait and
# the run passes; played by a human (his hero fights, other timing) it comes before, the waitlog never sees it and the step times out (60 s) while the game
# goes on: the panel stays "en preparation", its notes cover the windows the scenario was to show.
# Rule: after a `wait <s>` (s >= 1) a VIEW command (hol.Camera.Focus, hol.Camera.FocusNear: a placement logs nothing the scenario awaits) must not be the last engine command before the next
# waitlog: write `quiet hol.Camera.Focus ...` (the mark stays), or put the waitlog first. Another engine command in between (hol.Select.*, hol.Units.*,
# hol.Victory.* ...) may be what the waitlog waits for: not flagged.
function Get-LogMarkLoss([string[]] $Lines) {
    $Offenders = @()
    $Number = 0
    $Waited = $false      # a wait of 1 s or more has gone by since the last waitlog or engine command
    $ViewLine = 0         # the view command that followed that wait (0: none)
    $View = ''
    $Silent = '^(frames|wait|waitmap|waitplayers|waitunits|waitnear|waitidle|waitui|waitshaders|waitclock|capture|captureseq|seqclock|mark|panel|note|notereset|waitkey|quit|signal|waitfile|quiet)(\s|$)'
    foreach ($Raw in $Lines) {
        $Number++
        $Line = $Raw.Trim()
        if (-not $Line -or $Line.StartsWith('#')) { continue }
        if ($Line -match '^wait\s+([\d\.]+)') { if ([double]$Matches[1] -ge 1) { $Waited = $true; $ViewLine = 0 }; continue }
        if ($Line -match '^waitlog\s') {
            if ($Waited -and $ViewLine -gt 0) {
                $Offenders += "line ${Number}: '$Line' follows a wait and the view command '$View' (line $ViewLine): the command moves the log mark, a line written during the wait is never seen and the step times out (60 s); write 'quiet $View'"
            }
            $Waited = $false; $ViewLine = 0
            continue
        }
        if ($Line -match $Silent) { continue }
        if ($Waited -and $Line -match '^hol\.Camera\.Focus(Near)?\s') { if ($ViewLine -eq 0) { $ViewLine = $Number; $View = $Line }; continue }
        $Waited = $false; $ViewLine = 0   # another engine command: it may be the cause of the event the next waitlog waits for
    }
    return $Offenders
}
