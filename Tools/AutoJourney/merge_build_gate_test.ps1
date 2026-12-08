# merge_build_gate_test.ps1 (SAURON-1108, prio:23) : test de merge_build_gate.ps1 sur un depot git temporaire, faux build et faux gate (aucun C++, aucun editeur).
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier>   (PASS/FAIL par cas, code 1 s'il y a un FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'merge_build_gate.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('mbg-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$Repo = Join-Path $Tmp 'repo'
New-Item -ItemType Directory -Path $Repo -Force | Out-Null
$Log = Join-Path $Tmp 'order.log'
function G { & git.exe -C $Repo -c user.email=t@t -c user.name=t @args 2>&1 | Out-Null }
G init -q -b main
[IO.File]::WriteAllText((Join-Path $Repo 'a.txt'), "a`r`n")
[IO.File]::WriteAllText((Join-Path $Repo 'shared.txt'), "base`r`n")
G add a.txt shared.txt; G commit -q -m base
G checkout -q -b work
G checkout -q main
[IO.File]::WriteAllText((Join-Path $Repo 'b.txt'), "from main`r`n")
G add b.txt; G commit -q -m 'main moves on'
G checkout -q work
# faux build : note si b.txt (venu de main) est deja la quand le build tourne ; faux gate : note ses arguments
$FakeBuild = Join-Path $Tmp 'fake_build.ps1'
[IO.File]::WriteAllText($FakeBuild, "param([Parameter(ValueFromRemainingArguments = `$true)]`$rest)`r`nAdd-Content -LiteralPath '$Log' -Value ('build b_txt_present=' + (Test-Path -LiteralPath '$Repo\b.txt') + ' args=' + (`$rest -join ' '))`r`nexit 0`r`n")
$FakeBuildFail = Join-Path $Tmp 'fake_build_fail.ps1'
[IO.File]::WriteAllText($FakeBuildFail, "Add-Content -LiteralPath '$Log' -Value 'build FAILING'`r`nexit 1`r`n")
$FakeGate = Join-Path $Tmp 'fake_gate.ps1'
[IO.File]::WriteAllText($FakeGate, "Add-Content -LiteralPath '$Log' -Value ('gate ' + (`$args -join ' '))`r`nWrite-Output 'PASS gate'`r`nexit 0`r`n")

# 1) chemin nominal : merge main, puis build (qui voit deja b.txt), puis gate Launch avec -AgentName transmis
$o1 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -BuildScript $FakeBuild -GateScript $FakeGate -AgentName '0a-FILE-TEST')
$c1 = $LASTEXITCODE
$log1 = if (Test-Path $Log) { @(Get-Content $Log) } else { @() }
Check ($c1 -eq 0 -and $o1.Count -eq 1 -and $o1[0] -match '^PASS ') 'nominal : code 0 et UNE ligne PASS' "code=$c1 out=$($o1 -join '|')"
Check (Test-Path (Join-Path $Repo 'b.txt')) 'nominal : main est fusionne dans la branche (b.txt present)'
Check ($log1.Count -eq 2 -and $log1[0] -match '^build b_txt_present=True' -and $log1[1] -match '^gate ') 'nominal : ordre merge -> build (sur l''arbre fusionne) -> gate' "log=$($log1 -join '|')"
Check ($log1.Count -ge 2 -and $log1[1] -match '-Phase Launch' -and $log1[1] -match [regex]::Escape("-Root $Repo") -and $log1[1] -match '-AgentName 0a-FILE-TEST' -and $log1[1] -match '-NoCpp') 'nominal : gate -Phase Launch -Root -AgentName transmis, -NoCpp sans -Cpp' "log=$($log1 -join '|')"
Check ($log1.Count -ge 1 -and $log1[0] -match 'args=-LiveCoding=0 -Wait') 'nominal : build lance avec -LiveCoding=0 -Wait' "log=$($log1 -join '|')"

# 2) deja a jour : le build et le gate tournent quand meme (le gate Launch refuse une DLL perimee)
Remove-Item $Log -Force -ErrorAction SilentlyContinue
$o2 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -BuildScript $FakeBuild -GateScript $FakeGate -Integration -Cpp)
$log2 = if (Test-Path $Log) { @(Get-Content $Log) } else { @() }
Check ($LASTEXITCODE -eq 0 -and $log2.Count -eq 2 -and $log2[1] -match '-Integration' -and $log2[1] -notmatch '-NoCpp') 'deja a jour : build + gate tournent, -Integration transmis, -Cpp retire -NoCpp' "code=$LASTEXITCODE log=$($log2 -join '|')"

# 3) build en echec : code 1, UNE ligne FAIL build, gate non lance
Remove-Item $Log -Force -ErrorAction SilentlyContinue
$o3 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -BuildScript $FakeBuildFail -GateScript $FakeGate)
$c3 = $LASTEXITCODE
$log3 = if (Test-Path $Log) { @(Get-Content $Log) } else { @() }
Check ($c3 -eq 1 -and $o3.Count -eq 1 -and $o3[0] -match '^FAIL .*build') 'build en echec : code 1 et UNE ligne FAIL qui cite build' "code=$c3 out=$($o3 -join '|')"
Check (@($log3 | Where-Object { $_ -match '^gate' }).Count -eq 0) 'build en echec : le gate n''est pas lance' "log=$($log3 -join '|')"

# 4) conflit de fusion : code 1, FAIL merge, fusion annulee, ni build ni gate
G checkout -q main
[IO.File]::WriteAllText((Join-Path $Repo 'shared.txt'), "main side`r`n")
G add shared.txt; G commit -q -m 'main edits shared'
G checkout -q work
[IO.File]::WriteAllText((Join-Path $Repo 'shared.txt'), "work side`r`n")
G add shared.txt; G commit -q -m 'work edits shared'
Remove-Item $Log -Force -ErrorAction SilentlyContinue
$o4 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -BuildScript $FakeBuild -GateScript $FakeGate)
$c4 = $LASTEXITCODE
Check ($c4 -eq 1 -and $o4.Count -eq 1 -and $o4[0] -match '^FAIL .*merge') 'conflit : code 1 et UNE ligne FAIL qui cite merge' "code=$c4 out=$($o4 -join '|')"
Check (-not (Test-Path $Log)) 'conflit : ni build ni gate lances'
Check (-not (Test-Path (Join-Path $Repo '.git\MERGE_HEAD'))) 'conflit : la fusion est annulee (pas de MERGE_HEAD)'
Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
Write-Output ("merge_build_gate_test : " + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $(if ($Fails -eq 0) { 0 } else { 1 })
