# check_scripts_test.ps1 : test of check_scripts.ps1 (SAURON-1424, prio:36 RESTE : compile the scripts of a prepared batch before delivery). ASCII only, no editor launched.
# Usage : powershell -ExecutionPolicy Bypass -File <this file>   (one PASS/FAIL line per case, exit 1 on any FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'check_scripts.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
function Put([string]$Path, [string]$Text) { [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding $false)) }
function GitR([string[]]$GitArgs) { git -C $Repo @GitArgs 2>&1 | Out-Null }
function Run([string[]]$ToolArgs) { if (-not (Test-Path $Tool)) { $script:Code = -1; return , @('tool absent') }; $o = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool @ToolArgs 2>&1 | ForEach-Object { "$_" }); $script:Code = $LASTEXITCODE; , $o }
Check (Test-Path $Tool) 'check_scripts.ps1 exists' $Tool
$Repo = Join-Path ([IO.Path]::GetTempPath()) ('check-scripts-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Repo -Force | Out-Null
git -C $Repo init -q -b main 2>&1 | Out-Null; git -C $Repo config user.email t@example.com; git -C $Repo config user.name T; git -C $Repo config commit.gpgsign false
# an old script already broken on main : NOT part of the batch, must never be reported
Put (Join-Path $Repo 'old_broken.ps1') "if (`$true) {`n"
Put (Join-Path $Repo 'readme.txt') "x`n"
GitR @('add', '-A'); GitR @('commit', '-q', '-m', 'base')
GitR @('checkout', '-q', '-b', 'batch')
# no script touched yet
$o = Run @('-Root', $Repo, '-Base', 'main')
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^SCRIPTS PASS 0 ') 'no script in the batch : ONE line SCRIPTS PASS 0, exit 0 (old broken script ignored)' "code=$Code out=$($o -join '|')"
# a good committed script + a good uncommitted modification
Put (Join-Path $Repo 'good.ps1') "param([string]`$A)`nWrite-Output `$A`n"
GitR @('add', 'good.ps1'); GitR @('commit', '-q', '-m', 'good')
$o = Run @('-Root', $Repo, '-Base', 'main')
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^SCRIPTS PASS 1 ') 'one good committed script : SCRIPTS PASS 1, exit 0' "code=$Code out=$($o -join '|')"
# a broken script committed on the batch : FAIL names file and line, ONE line
Put (Join-Path $Repo 'bad.ps1') "Write-Output 'ok'`nif (`$true) {`n  Write-Output 'x'`n"
GitR @('add', 'bad.ps1'); GitR @('commit', '-q', '-m', 'bad')
$o = Run @('-Root', $Repo, '-Base', 'main')
Check ($Code -eq 1 -and $o.Count -eq 1 -and $o[0] -match '^SCRIPTS FAIL ' -and $o[0] -match 'bad\.ps1' -and $o[0] -notmatch 'good\.ps1' -and $o[0] -notmatch 'old_broken') 'broken script of the batch : ONE line SCRIPTS FAIL naming bad.ps1 only, exit 1' "code=$Code out=$($o -join '|')"
# a tracked script broken by an UNCOMMITTED edit is caught too
GitR @('rm', '-q', '-f', 'bad.ps1'); GitR @('commit', '-q', '-m', 'rm bad')
Put (Join-Path $Repo 'good.ps1') "param([string]`$A`nWrite-Output `$A`n"
$o = Run @('-Root', $Repo, '-Base', 'main')
Check ($Code -eq 1 -and $o.Count -eq 1 -and $o[0] -match 'good\.ps1') 'uncommitted edit that breaks a batch script : SCRIPTS FAIL naming it' "code=$Code out=$($o -join '|')"
$o = Run @('-Root', (Join-Path $Repo 'absent'), '-Base', 'main')
Check ($Code -eq 2) 'unusable -Root : exit 2' "code=$Code out=$($o -join '|')"
Remove-Item -Recurse -Force $Repo -ErrorAction SilentlyContinue
if ($Fails -gt 0) { Write-Output "check_scripts_test : $Fails FAIL"; exit 1 }
Write-Output 'check_scripts_test : all PASS'
exit 0
