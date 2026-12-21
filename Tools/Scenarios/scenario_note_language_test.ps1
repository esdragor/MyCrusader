# scenario_note_language_test.ps1 (GLORFINDEL-2045, prio:322): a capture taken after the scenario switched the UI language must not carry the yellow notes
# written for the previous language screen. `note` only ADDS to the panel (HOLTestSequence.cpp), `notereset <text>` clears it first: after a
# `hol.UI.Language` change the first note must be a `notereset`, or the English capture of biome_lobby keeps the two French-screen notes.
# Effect test: replays the note panel of each scenario (note = add, notereset = clear, then add), remembers the language in force when each note was added,
# and FAILS on every `capture` whose panel holds a note added under another language.
# Run : powershell -ExecutionPolicy Bypass -File Tools\Scenarios\scenario_note_language_test.ps1 [-Root <worktree>]   Code 0 = PASS.
param([string]$Root = (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent))
$ErrorActionPreference = 'Continue'
$Dir = Join-Path $Root 'Tools\Scenarios'
$Names = @('biome_lobby')
$Fails = 0
$Captures = 0
$Switches = 0
foreach ($Name in $Names) {
    $File = Join-Path $Dir ($Name + '.txt')
    if (-not (Test-Path -LiteralPath $File)) { Write-Host "  FAIL $Name.txt not found"; $Fails++; continue }
    $Language = 'start'
    $Panel = New-Object System.Collections.ArrayList   # one entry per note on the panel: "<language>|<line number>"
    $Number = 0
    foreach ($Line in Get-Content -LiteralPath $File) {
        $Number++
        $Text = $Line.Trim()
        if ($Text -match '^#') { continue }
        if ($Text -match '^hol\.UI\.Language\s+(\S+)') { if ($Language -ne $Matches[1]) { $Switches++ }; $Language = $Matches[1]; continue }
        # These scenarios run on the main menu, which has no scenario panel (OnScenarioChanged is set by HOLGameHUD.cpp:90 only): HOLTestHooks::NotifyScenarioChanged
        # (HOLTestSequence.cpp:113-125) then draws every note as a yellow on-screen debug message for 30 s, and `notereset` cannot take one back
        # (it only resets Display.Notes). Measured 2026-12-19 20:45 on biome_lobby: a notereset before biome_lobby_en_ferme left both French notes on the PNG.
        # So on the menu a note never leaves the screen: `notereset <text>` adds like `note`, an empty `notereset` does nothing.
        if ($Text -match '^notereset(\s+(.*))?$') { if ($Matches[2] -and $Matches[2].Trim()) { [void]$Panel.Add("$Language|$Number") }; continue }
        if ($Text -match '^note(\s|$)') { [void]$Panel.Add("$Language|$Number"); continue }
        if ($Text -match '^capture\s+(\S+)') {
            $Captures++
            $Capture = $Matches[1]
            foreach ($Entry in $Panel) {
                $Parts = $Entry.Split('|')
                if ($Parts[0] -ne $Language) {
                    Write-Host "  FAIL $Name.txt:$Number capture '$Capture' ($Language) still shows the note of line $($Parts[1]) written under '$($Parts[0])' (on the menu a note stays on screen for 30 s: write the notes after the last capture)"
                    $Fails++
                }
            }
        }
    }
}
Write-Host "scenario_note_language_test: $($Names.Count) scenario(s), $Captures capture(s), $Switches language change(s), $Fails stale note(s)"
if ($Fails -eq 0 -and $Captures -gt 0 -and $Switches -gt 0) { Write-Host 'PASS'; exit 0 }
if ($Captures -eq 0 -or $Switches -eq 0) { Write-Host 'FAIL: no capture or no language change found (test blind)' }
exit 1
