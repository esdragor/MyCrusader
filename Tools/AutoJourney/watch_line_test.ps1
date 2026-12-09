# watch_line_test.ps1 : test of watch_line.ps1 (SAURON-1304, prio:30 axe 10 : veilleur of ONE line when nothing changed). ASCII only, no editor launched.
# Usage : powershell -ExecutionPolicy Bypass -File <this file>   (one PASS/FAIL line per case, exit 1 on any FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'watch_line.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
function Put([string]$Path, [string]$Text) { [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding $false)) }
function NewRepo([string]$Dir) {
  New-Item -ItemType Directory -Path $Dir -Force | Out-Null
  git -C $Dir init -q 2>&1 | Out-Null; git -C $Dir config user.email t@example.com; git -C $Dir config user.name T; git -C $Dir config commit.gpgsign false
  Put (Join-Path $Dir 'f.txt') "one`n"; git -C $Dir add f.txt 2>&1 | Out-Null; git -C $Dir commit -q -m first 2>&1 | Out-Null
}
function Run([string[]]$ToolArgs) { $o = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool @ToolArgs 2>&1 | ForEach-Object { "$_" }); $script:Code = $LASTEXITCODE; , $o }
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('watch-line-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$Main = Join-Path $Tmp 'main'; $Wts = Join-Path $Tmp 'wts'; $Rap = Join-Path $Tmp 'Rapports'; $State = Join-Path $Tmp 'watch.state'
NewRepo $Main; NewRepo (Join-Path $Wts 'HeroesOfLiberty-Alpha'); NewRepo (Join-Path $Wts 'HeroesOfLiberty-Beta')
New-Item -ItemType Directory -Path $Rap -Force | Out-Null
Put (Join-Path $Rap 'R1.md') "x`n"
$A = @('-Main', $Main, '-Docs', $Wts, '-ReportDir', $Rap, '-StateFile', $State)
Check (Test-Path $Tool) 'watch_line.ps1 exists' $Tool
$o = Run $A
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR ETAT-INITIAL ' -and (Test-Path $State)) 'first run : ONE line ETAT-INITIAL, state written, exit 0' "code=$Code out=$($o -join '|')"
$o = Run $A
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR RIEN ' -and $o[0].Length -lt 200) 'nothing changed : exactly ONE short line RIEN, exit 0' "code=$Code out=$($o -join '|')"
Put (Join-Path $Main 'f.txt') "two`n"; git -C $Main commit -q -am second 2>&1 | Out-Null
$o = Run $A
Check ($Code -eq 3 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR CHANGE .*main') 'new commit in main : ONE line CHANGE naming main, exit 3' "code=$Code out=$($o -join '|')"
$o = Run $A
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR RIEN ') 'after a CHANGE the state is updated : next run is RIEN' "code=$Code out=$($o -join '|')"
$wa = Join-Path $Wts 'HeroesOfLiberty-Alpha'
Put (Join-Path $wa 'f.txt') "two`n"; git -C $wa commit -q -am second 2>&1 | Out-Null
$o = Run $A
Check ($Code -eq 3 -and $o.Count -eq 1 -and $o[0] -match 'Alpha' -and $o[0] -notmatch 'Beta') 'new commit in one worktree : CHANGE names that worktree only' "code=$Code out=$($o -join '|')"
Put (Join-Path $Rap 'R2.md') "y`n"
$o = Run $A
Check ($Code -eq 3 -and $o.Count -eq 1 -and $o[0] -match 'rapports') 'new report file : CHANGE names rapports' "code=$Code out=$($o -join '|')"
$null = Run $A
$wb = Join-Path $Wts 'HeroesOfLiberty-Beta'
Put (Join-Path $wb 'f.txt') "dirty`n"
$o = Run $A
Check ($Code -eq 3 -and $o.Count -eq 1 -and $o[0] -match 'Beta') 'uncommitted tracked change in a worktree : CHANGE names it' "code=$Code out=$($o -join '|')"
$o = Run @('-Main', (Join-Path $Tmp 'absent'), '-Docs', $Wts, '-ReportDir', $Rap, '-StateFile', $State)
Check ($Code -eq 2) 'missing -Main repo : exit 2' "code=$Code out=$($o -join '|')"
Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
if ($Fails -gt 0) { Write-Output "watch_line_test : $Fails FAIL"; exit 1 }
Write-Output 'watch_line_test : all PASS'
exit 0
