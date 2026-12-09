# jour_synthese_test.ps1 : test of jour_synthese.ps1 (SAURON-1522, prio:30 RESTE, option A of Q-jour-groupe-integration-1304 : one INTEG-N synthesis line per integration, per-agent lines untouched). ASCII only, no editor launched.
# Usage : powershell -ExecutionPolicy Bypass -File <this file>   (one PASS/FAIL line per case, exit 1 on any FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'jour_synthese.ps1'
$Batch = Join-Path $Here 'batch_report.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
function Put([string]$Path, [string]$Text) { [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding $false)) }
function Run([string[]]$ToolArgs) { if (-not (Test-Path $Tool)) { $script:Code = -1; return , @('tool absent') }; $o = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool @ToolArgs 2>&1 | ForEach-Object { "$_" }); $script:Code = $LASTEXITCODE; , $o }
Check (Test-Path $Tool) 'jour_synthese.ps1 exists' $Tool
$Dir = Join-Path ([IO.Path]::GetTempPath()) ('jour-synthese-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Dir -Force | Out-Null
$Jour = Join-Path $Dir 'Jour.md'
$Base = "# Auto_Journey : l'etat du jour`n`n## Agents du 2026-12-09`n`n| Agent | Worktree | Branche | Fin | Tache |`n|---|---|---|---|---|`n| X-0900 | W | a | - | t1 |`n| X-0901 | W | b | - | t2 |`n| Y-0902 | W | c | - | t3 |`n`n## Bilan`n- rien`n"
Put $Jour $Base
$Before = [IO.File]::ReadAllText($Jour)

# 1. print only (no -Write) : ONE line, Jour untouched
$o = Run @('-Jour', $Jour, '-Integ', 'INTEG-1352', '-Agents', 'X-0900,X-0901', '-Main', 'abc1234', '-Tests', '2706/2706')
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -eq 'INTEG-1352 : X-0900, X-0901 -> abc1234, tests 2706/2706') 'print only : ONE line INTEG-N : agents -> sha, tests N/N' "code=$Code out=$($o -join '|')"
Check ([IO.File]::ReadAllText($Jour) -eq $Before) 'print only : the Jour is not modified'

# 2. -Agents from the table of the Jour by -Match (same source as batch_report -FromJour)
$o = Run @('-Jour', $Jour, '-Integ', 'INTEG-1353', '-Match', '^X-', '-Main', 'def5678', '-Tests', '10/10')
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -eq 'INTEG-1353 : X-0900, X-0901 -> def5678, tests 10/10') 'agents read from the table by -Match : only the matching ones, in table order' "code=$Code out=$($o -join '|')"

# 3. -Write : creates the section, appends the line, per-agent lines untouched, table still parsed by batch_report
$o = Run @('-Jour', $Jour, '-Integ', 'INTEG-1352', '-Agents', 'X-0900,X-0901', '-Main', 'abc1234', '-Tests', '2706/2706', '-Write')
$txt = [IO.File]::ReadAllText($Jour)
Check ($Code -eq 0 -and $txt.StartsWith($Base.TrimEnd()) -and $txt -match '(?m)^## Syntheses d.integration\r?$' -and $txt -match '(?m)^INTEG-1352 : X-0900, X-0901 -> abc1234, tests 2706/2706\r?$') '-Write : section created, line appended, existing content kept as is' "code=$Code out=$($o -join '|')"
$b = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Batch -FromJour $Jour -ReportDir $Dir 2>&1 | ForEach-Object { "$_" })
Check ($b.Count -eq 1 -and $b[0] -match '^BILAN LOT 0/3 ' -and $b[0] -notmatch 'INTEG-1352') 'batch_report -FromJour still sees exactly the 3 table agents (the synthesis is not an agent)' "out=$($b -join '|')"

# 4. same INTEG twice : refused (exit 3), no duplicate
$o = Run @('-Jour', $Jour, '-Integ', 'INTEG-1352', '-Agents', 'X-0900', '-Main', 'zzz', '-Tests', '1/1', '-Write')
$n = ([regex]::Matches([IO.File]::ReadAllText($Jour), '(?m)^INTEG-1352 :')).Count
Check ($Code -eq 3 -and $n -eq 1) 'same INTEG-N written twice : exit 3, still ONE line' "code=$Code n=$n out=$($o -join '|')"

# 5. a second INTEG goes after the first, inside the same section
$o = Run @('-Jour', $Jour, '-Integ', 'INTEG-1353', '-Agents', 'Y-0902', '-Main', 'def5678', '-Tests', '2710/2710', '-Write')
$txt = [IO.File]::ReadAllText($Jour)
$secs = ([regex]::Matches($txt, '(?m)^## Syntheses d.integration')).Count
Check ($Code -eq 0 -and $secs -eq 1 -and $txt.IndexOf('INTEG-1352 :') -lt $txt.IndexOf('INTEG-1353 :')) 'second INTEG-N appended after the first, ONE section' "code=$Code secs=$secs"

# 6. -List : only the synthesis lines (what the main session reads)
$o = Run @('-Jour', $Jour, '-List')
Check ($Code -eq 0 -and $o.Count -eq 2 -and $o[0] -match '^INTEG-1352 :' -and $o[1] -match '^INTEG-1353 :') '-List : exactly the two synthesis lines, nothing else' "code=$Code out=$($o -join '|')"

# 7. unusable input
$o = Run @('-Jour', (Join-Path $Dir 'absent.md'), '-Integ', 'INTEG-9', '-Agents', 'A', '-Main', 's', '-Tests', '1/1', '-Write')
Check ($Code -eq 2) 'absent Jour with -Write : exit 2' "code=$Code out=$($o -join '|')"
$o = Run @('-Jour', $Jour, '-Integ', 'INTEG-9', '-Main', 's', '-Tests', '1/1')
Check ($Code -eq 2) 'no agent at all (no -Agents, no -Match hit) : exit 2' "code=$Code out=$($o -join '|')"

Remove-Item -Recurse -Force $Dir -ErrorAction SilentlyContinue
if ($Fails -gt 0) { Write-Output "jour_synthese_test : $Fails FAIL"; exit 1 }
Write-Output 'jour_synthese_test : all PASS'
exit 0
