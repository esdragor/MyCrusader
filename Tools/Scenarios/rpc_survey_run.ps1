# PT5 (D725, D1118, SAURON-SURVEY-1623): the end-of-match survey over the network: a dedicated server (no -ManagerUrl: nothing sent to a manager, the file only)
# and three clients. Alice sends 13 x 4, Bob 13 x 2 (hol.Survey.TestValue, 3 s after their RPC actor arrives): both answers must be in the server's
# Saved*/Surveys/Local-*.json under their names. Carol sends 13 x 6: the server must refuse it ('Survey: refused (4') and her name must be absent from the file.
# A client without a slot (a spectator) is refused with 'Survey: refused (2'. hol.Survey.SendToManager 0 on the server: never the host's manager.
# Usage: powershell -ExecutionPolicy Bypass -File Tools\Scenarios\rpc_survey_run.ps1 -Root <worktree>   (exit 0: PASS, 1: FAIL)
param([string]$Root = (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent), [string]$Out = (Join-Path $env:TEMP "rpc_survey"))
New-Item -ItemType Directory -Force $Out | Out-Null
$up = (Get-ChildItem $Root -Filter *.uproject).FullName
$ed = 'C:\UE\UE_5.8_HOL\Engine\Binaries\Win64\UnrealEditor.exe'
$port = 7991
$sl = "$Out\survey_server.log"
$clients = @(@{ Name = 'Alice'; Value = 4 }, @{ Name = 'Bob'; Value = 2 }, @{ Name = 'Carol'; Value = 6 }, @{ Name = 'Dave'; Value = 3 })
# The slots named by the lobby manager (R3.2, as quick_check's net part): Alice, Bob and Carol hold slots 0 to 2; Dave, named in none, joins without a slot (a spectator).
$names = @('Alice', 'Bob', 'Carol')
$slots = for ($i = 0; $i -lt 8; $i++) { if ($i -lt 3) { '{ "state": "Human", "colorIndex": ' + $i + ', "playerName": "' + $names[$i] + '" }' } else { '{ "state": "Closed", "colorIndex": ' + $i + ' }' } }
$config = "$Out\survey_match.json"
('{ "version": 2, "map": "/Game/Maps/Plain.Plain", "seed": 4242, "slots": [ ' + ($slots -join ', ') + ' ] }') | Set-Content -Encoding ascii $config
Remove-Item "$Out\*.log" -ErrorAction SilentlyContinue
# The server's Saved folder for this suffix; its old surveys removed so that only this run's file is read.
Get-ChildItem $Root -Directory -Filter "Saved*SurvSrv*" -ErrorAction SilentlyContinue | ForEach-Object { Remove-Item (Join-Path $_.FullName "Surveys") -Recurse -Force -ErrorAction SilentlyContinue }
function WaitFor($f, $pat, $sec) { $t0 = Get-Date; while (((Get-Date) - $t0).TotalSeconds -lt $sec) { if ((Test-Path $f) -and (Select-String -Path $f -Pattern $pat -Quiet)) { return $true }; Start-Sleep 2 }; return $false }
"start $(Get-Date -Format HH:mm:ss)"
$sv = Start-Process $ed -ArgumentList "`"$up`" /Game/Maps/Plain -server -nullrhi -nosound -Port=$port -unattended -nosplash -Multiprocess -LiveCoding=0 -asdebugport=0 -as-exit-on-error -saveddirsuffix=SurvSrv -MatchConfig=`"$config`" -abslog=`"$sl`" -ExecCmds=`"hol.Survey.SendToManager 0`"" -PassThru -WindowStyle Hidden
"server up: $(WaitFor $sl 'Bringing World .* up for play|Angelscript: Error' 90) $(Get-Date -Format HH:mm:ss)"
$procs = @()
foreach ($c in $clients) {
    $cl = "$Out\survey_client_$($c.Name).log"
    $procs += Start-Process $ed -ArgumentList "`"$up`" 127.0.0.1:${port}?Name=$($c.Name) -game -nullrhi -nosound -unattended -nosplash -Multiprocess -LiveCoding=0 -asdebugport=0 -saveddirsuffix=SurvCli$($c.Name) -abslog=`"$cl`" -ExecCmds=`"hol.Survey.TestValue $($c.Value)`"" -PassThru -WindowStyle Hidden
    "client $($c.Name) sent: $(WaitFor $cl 'Survey: the client sends the test answer' 120) $(Get-Date -Format HH:mm:ss)"
}
"server received Dave: $(WaitFor $sl "received by the server from slot .* 'Dave'" 30) $(Get-Date -Format HH:mm:ss)"
Start-Sleep 3
foreach ($p in $procs + $sv) { if ($p -and -not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
"=====SERVER"
Select-String -Path $sl -Pattern 'Survey:|Angelscript: Error|Join succeeded' | ForEach-Object { $_.Line.Substring(0, [Math]::Min(240, $_.Line.Length)) } | Select-Object -First 20
$file = Get-ChildItem $Root -Recurse -Filter "Local-*.json" -ErrorAction SilentlyContinue | Where-Object { $_.FullName -match 'SurvSrv' -and $_.FullName -match '\\Surveys\\' } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
"=====FILE $($file.FullName)"
$text = if ($file) { Get-Content $file.FullName -Raw } else { "" }
$text
$fail = 0
function Check($name, $ok) { if ($ok) { "PASS $name" } else { "FAIL $name"; $script:fail++ } }
Check "Alice's answer in the file under her name" ($text -match '"Alice": \{"slot": \d+, "answers": \[4,4,4,4,4,4,4,4,4,4,4,4,4\], "note": "test 4"\}')
Check "Bob's answer in the file under his name" ($text -match '"Bob": \{"slot": \d+, "answers": \[2,2,2,2,2,2,2,2,2,2,2,2,2\], "note": "test 2"\}')
Check "Carol's 6 refused by the server" (Select-String -Path $sl -Pattern "Survey: refused \(4, value out of range\) for 'Carol'" -Quiet)
Check "Carol absent from the file" (-not ($text -match '"Carol"'))
Check "Dave (no slot, a spectator) refused" (Select-String -Path $sl -Pattern "Survey: refused \(2, spectator\) for 'Dave'" -Quiet)
Check "Dave absent from the file" (-not ($text -match '"Dave"'))
if ($fail -gt 0) { "rpc_survey_run: $fail FAIL"; exit 1 }
"rpc_survey_run: all PASS"
exit 0
