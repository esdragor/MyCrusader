# sleep_loop_check.ps1 : flags wait loops (Start-Sleep / sleep inside a loop, any Wait-Process) in the tool scripts of Tools\AutoJourney (prio:314, axe 14).
# Why: GALADRIEL-1300 and the integrators waited for integrate.ps1 / a build with sleep loops that burn calls and minutes ; the rule (brief_commun.md 3d) is
# ONE blocking call (Tools\AutoJourney\build_wait.ps1) or a command run in the background (run_in_background) whose end comes back as a notification.
# Usage : powershell -ExecutionPolicy Bypass -File <this file> [-Root <worktree>] [-Dir <folder to scan>] [-AllowFile <file>]   (exit 1 on any FLAG)
# The scan reads the PowerShell syntax tree, so Start-Sleep inside a string, a here-string or a comment is not code and is ignored.
# Flagged: Start-Sleep / sleep with a while, do/while, do/until, for, foreach or ForEach-Object around it ; Wait-Process anywhere.
# A single Start-Sleep outside a loop (a settle delay, not a wait) is not flagged.
# Allow file (default sleep_loop_allow.txt next to this script) : one line `<file name or relative path> : <reason>` per script that may keep a wait loop
# (polling of a fake file in a test, a bounded poll of a lock...) ; `#` starts a comment. A new script with a wait loop is not listed = FLAG.
# Test: Tools\AutoJourney\sleep_loop_check_test.ps1.
param([string] $Root = '', [string] $Dir = '', [string] $AllowFile = '')
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Root) { $Root = (Resolve-Path (Join-Path $Here '..\..')).Path }
if (-not $Dir) { $Dir = Join-Path $Root 'Tools\AutoJourney' }
if (-not $AllowFile) { $AllowFile = Join-Path $Here 'sleep_loop_allow.txt' }
$Dir = (Resolve-Path $Dir).Path

# Allowed scripts : name or relative path (lower case) -> reason.
$Allow = @{}
if (Test-Path $AllowFile) {
    foreach ($Line in (Get-Content $AllowFile -Encoding UTF8)) {
        $T = $Line.Trim()
        if (-not $T -or $T.StartsWith('#')) { continue }
        $Name, $Reason = $T -split '\s+:\s+', 2
        $Allow[$Name.Trim().ToLowerInvariant()] = $Reason
    }
}

$SleepNames = @('start-sleep', 'sleep')
$LoopCmds = @('foreach-object', 'foreach', '%')
$Flags = 0; $Allowed = 0; $Scripts = 0
$Used = @{}
foreach ($File in (Get-ChildItem $Dir -Filter '*.ps1' -Recurse -File | Sort-Object FullName)) {
    $Scripts++
    $Rel = $File.FullName.Substring($Dir.Length).TrimStart('\')
    $Key = @($Rel.ToLowerInvariant(), $File.Name.ToLowerInvariant()) | Where-Object { $Allow.ContainsKey($_) } | Select-Object -First 1
    $Tokens = $null; $Errs = $null
    $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$Tokens, [ref]$Errs)
    $Cmds = $Ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] }, $true)
    foreach ($C in $Cmds) {
        $Name = $C.GetCommandName()
        if (-not $Name) { continue }
        $Lower = $Name.ToLowerInvariant()
        $Why = ''
        if ($Lower -eq 'wait-process') { $Why = 'Wait-Process' }
        elseif ($SleepNames -contains $Lower) {
            $P = $C.Parent
            while ($P) {
                if ($P -is [System.Management.Automation.Language.LoopStatementAst]) { $Why = "$Name in a $($P.GetType().Name -replace 'StatementAst$','') loop"; break }
                if ($P -is [System.Management.Automation.Language.CommandAst] -and $LoopCmds -contains ("$($P.GetCommandName())").ToLowerInvariant()) { $Why = "$Name in a ForEach-Object loop"; break }
                $P = $P.Parent
            }
        }
        if (-not $Why) { continue }
        if ($Key) { $Allowed++; $Used[$Key] = $true; Write-Output ("ALLOWED {0}:{1} {2} ({3})" -f $Rel, $C.Extent.StartLineNumber, $Why, $Allow[$Key]); continue }
        $Flags++
        Write-Output ("FLAG {0}:{1} {2} : wait with build_wait.ps1 (one blocking call) or a command in the background (run_in_background, the end comes back as a notification), never a sleep loop (brief_commun.md 3d)" -f $Rel, $C.Extent.StartLineNumber, $Why)
    }
}
foreach ($K in $Allow.Keys) { if (-not $Used.ContainsKey($K)) { Write-Output "WARN sleep_loop_allow.txt : '$K' has no wait loop any more (remove the line)" } }
if ($Flags -gt 0) { Write-Output "FAIL sleep_loop_check : $Flags wait loop(s) in $Scripts script(s)"; exit 1 }
Write-Output "PASS sleep_loop_check : $Scripts script(s), $Allowed listed wait loop(s)"
exit 0
