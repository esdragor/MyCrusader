# integrate_test.ps1 : test d'effet de integrate.ps1 (L19-9), sur le plan imprime par -DryRun. Aucun build, aucun editeur, aucun quick_check ;
# travaille sur un VRAI depot git jetable dans %TEMP% (main + une branche rouge + des branches vertes, avec ou sans C++).
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier>   (une ligne PASS/FAIL par cas, code 1 s'il y a un FAIL)
# Piege du matin (2026-11-20) : `powershell -File` passe une liste en UN SEUL argument ("a,b") ; l'outil doit la couper aux virgules.
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'integrate.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
function Git { param([string]$Repo) & git.exe -C $Repo @args 2>&1 }   # git.exe : a bare "git" would call this function again
function Put([string]$Repo, [string]$Rel, [string]$Text) {
  $p = Join-Path $Repo $Rel
  $d = Split-Path $p -Parent
  if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
  [IO.File]::WriteAllText($p, $Text)
}
function CommitOn([string]$Repo, [string]$Branch, [string]$Rel, [string]$Text) {
  Git $Repo checkout -q $Branch | Out-Null
  Put $Repo $Rel $Text
  Git $Repo add $Rel | Out-Null
  Git $Repo commit -q -m "change $Rel" | Out-Null
  return (Git $Repo rev-parse HEAD | Out-String).Trim()
}
# The plan lines: "PLAN <n> <kind> ..." ; returns @{ Code; Lines }.
function Run-Plan([string[]]$ToolArgs) {
  $Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool @ToolArgs 2>&1 | ForEach-Object { "$_" })
  return @{ Code = $LASTEXITCODE; Out = $Out; Lines = @($Out | Where-Object { $_ -match '^PLAN \d+ ' }) }
}
function Kinds($Plan) { return @($Plan.Lines | ForEach-Object { if ($_ -match '^PLAN \d+ (\S+)') { $Matches[1] } }) }

Check (Test-Path $Tool) 'integrate.ps1 exists'
if (-not (Test-Path $Tool)) { Write-Output "integrate_test : $Fails FAIL"; exit 1 }

$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('integrate-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$Repo = Join-Path $Tmp 'wt'
New-Item -ItemType Directory -Path $Repo -Force | Out-Null
Git $Repo init -q -b main | Out-Null
Git $Repo config user.name 'Test' | Out-Null
Git $Repo config user.email 'test@example.com' | Out-Null
Git $Repo config core.autocrlf false | Out-Null
Put $Repo 'Source/a.cpp' 'int a;'
Put $Repo 'Script/a.as' 'a'
Put $Repo 'Tools/Data/UnitTypes.csv' 'id,hp'
Put $Repo 'Content/Units/UnitTypes.uasset' 'unit-v1'
Put $Repo 'Tools/Data/BuildingTypes.csv' 'id,hp'
Put $Repo 'Content/Buildings/BuildingTypes.uasset' 'bld-v1'
Put $Repo 'HeroesOfLiberty.uproject' '{}'
Put $Repo '.gitignore' "Binaries/`n"
Git $Repo add -A | Out-Null
Git $Repo commit -q -m init | Out-Null
foreach ($B in 'red-as', 'red-cpp', 'g1', 'g2', 'gcpp') { Git $Repo branch $B main | Out-Null }
$RedAs = CommitOn $Repo 'red-as' 'Script/Tests/t_test.as' 't'
$RedCpp = CommitOn $Repo 'red-cpp' 'Source/t.cpp' 't'
CommitOn $Repo 'g1' 'Script/g1.as' 'g1' | Out-Null
CommitOn $Repo 'g2' 'Script/g2.as' 'g2' | Out-Null
CommitOn $Repo 'gcpp' 'Source/g.h' 'g' | Out-Null
foreach ($B in 'gcsv', 'gboth') { Git $Repo branch $B main | Out-Null }
CommitOn $Repo 'gcsv' 'Tools/Data/BuildingTypes.csv' "id,hp`nnew,1" | Out-Null
CommitOn $Repo 'gboth' 'Tools/Data/UnitTypes.csv' "id,hp`nnew,1" | Out-Null
CommitOn $Repo 'gboth' 'Content/Units/UnitTypes.uasset' 'unit-v2' | Out-Null
Git $Repo branch gcppcsv main | Out-Null
CommitOn $Repo 'gcppcsv' 'Source/g2.h' 'g2' | Out-Null
CommitOn $Repo 'gcppcsv' 'Tools/Data/BuildingTypes.csv' "id,hp`nnew,2" | Out-Null
Git $Repo checkout -q main | Out-Null
$Base = @('-Root', $Repo, '-Branch', 'integ-x', '-DryRun')
# HALDIR-1127ar1: the DLL of the worktree carries <Root>\Binaries\Win64\HOL_BuildSource.txt (written by build.ps1 after a PASS) = the fingerprint
# of the C++ it was built from. Computed HERE with raw git (independent of the tool): "source=<tree of Source> uproject=<blob of the .uproject>".
$DllFile = Join-Path $Repo 'Binaries\Win64\HOL_BuildSource.txt'
function Main-Fingerprint { return "source=$((Git $Repo rev-parse 'main:Source' | Out-String).Trim()) uproject=$((Git $Repo rev-parse 'main:HeroesOfLiberty.uproject' | Out-String).Trim())" }
function Set-DllSource([string]$Text) {
  if (-not $Text) { Remove-Item $DllFile -Force -ErrorAction SilentlyContinue; return }
  New-Item -ItemType Directory -Path (Split-Path $DllFile -Parent) -Force | Out-Null
  [IO.File]::WriteAllText($DllFile, $Text)
}
Set-DllSource (Main-Fingerprint)   # cases 1-8: the DLL matches the C++ of main (only C++ in the change set decides)

# 1. Script only, one red, two greens given as ONE comma list (the -File trap): every step in order, no build.
$P = Run-Plan ($Base + @('-Reds', $RedAs, '-Greens', 'g1,g2'))
$K = Kinds $P
Check ($P.Code -eq 0) 'script only: exit 0' "code=$($P.Code) out=$($P.Out -join ' | ')"
Check (($K -join ',') -eq 'branch,red,ps1,build,tests,reset,green,green,regen,build,ps1,tests,parts,summary') 'script only: order of the steps (reset to main between the red tests and the greens)' ($K -join ',')
Check (@($P.Lines | Where-Object { $_ -match '^PLAN \d+ reset .*reset --hard [0-9a-f]{40}' }).Count -eq 1) 'plan shows the reset to the sha of main' ($P.Lines -join ' | ')
$GreenLines = @($P.Lines | Where-Object { $_ -match '^PLAN \d+ green ' })
Check ($GreenLines.Count -eq 2) 'list split at the commas: 2 green steps, not one name "g1,g2"' "count=$($GreenLines.Count)"
Check (($GreenLines[0] -match 'g1') -and ($GreenLines[1] -match 'g2') -and -not ($GreenLines -match 'g1,g2')) 'greens merged one by one in the order given' ($GreenLines -join ' | ')
$BuildLines = @($P.Lines | Where-Object { $_ -match '^PLAN \d+ build ' })
Check (($BuildLines.Count -eq 2) -and (@($BuildLines | Where-Object { $_ -match 'SKIP' }).Count -eq 2)) 'script only: both builds SKIP (no .cpp / .h changed)' ($BuildLines -join ' | ')
Check (@($P.Lines | Where-Object { $_ -match 'quick_check\.ps1 .*-Parts tests' }).Count -eq 2) 'tests run twice (after the reds, after the greens) with -Parts tests'
Check (@($P.Lines | Where-Object { $_ -match '^PLAN \d+ parts .*-Parts net,build' }).Count -eq 1) 'default final parts = net,build'
Check (@($P.Lines | Where-Object { $_ -match '^PLAN \d+ branch .*switch -c integ-x main' }).Count -eq 1) 'branch created from main'
Check (@($P.Lines | Where-Object { $_ -match "^PLAN \d+ red .*cherry-pick $RedAs" }).Count -eq 1) 'red = cherry-pick of its sha'
Check (@($P.Lines | Where-Object { $_ -match '^PLAN \d+ summary .*Docs\\Integrate_integ-x\.txt' }).Count -eq 1) 'summary goes to Docs\Integrate_<Branch>.txt'
Git $Repo rev-parse --verify -q 'integ-x' | Out-Null
Check ($LASTEXITCODE -ne 0) '-DryRun creates no branch'
Check (-not (Test-Path (Join-Path $Repo 'Docs\Integrate_integ-x.txt'))) '-DryRun writes no summary'

# 2. A green with C++ (.h): the second build is real, with the merge priority; the first (script red) stays skipped.
$P = Run-Plan ($Base + @('-Reds', $RedAs, '-Greens', 'g1,gcpp', '-Parts', 'tests,net'))
$BuildLines = @($P.Lines | Where-Object { $_ -match '^PLAN \d+ build ' })
Check (($BuildLines.Count -eq 2) -and ($BuildLines[0] -match 'SKIP') -and ($BuildLines[1] -notmatch 'SKIP') -and ($BuildLines[1] -match 'build\.ps1 .*-LiveCoding=0 .*-Wait .*-Priority merge')) 'C++ in a green: only the second build runs (-LiveCoding=0 -Wait -Priority merge)' ($BuildLines -join ' | ')
Check (@($P.Lines | Where-Object { $_ -match '^PLAN \d+ parts .*-Parts tests,net' }).Count -eq 1) '-Parts given as one comma string is kept whole for quick_check'

# 3. A red with C++ (.cpp): the first build is real.
$P = Run-Plan ($Base + @('-Reds', "$RedCpp,$RedAs", '-Greens', 'g1'))
$BuildLines = @($P.Lines | Where-Object { $_ -match '^PLAN \d+ build ' })
$RedLines = @($P.Lines | Where-Object { $_ -match '^PLAN \d+ red ' })
Check ($RedLines.Count -eq 2) 'two reds in one comma list: 2 red steps' "count=$($RedLines.Count)"
# HALDIR-1127ar1: the green has no C++, but the build of the reds leaves a DLL with the reds' C++ (not main's) -> the second build runs too.
Check (($BuildLines.Count -eq 2) -and ($BuildLines[0] -notmatch 'SKIP') -and ($BuildLines[1] -notmatch 'SKIP') -and ($BuildLines[1] -match 'rouges')) 'C++ in a red only: first build runs, second runs too (the reds DLL is not main''s C++)' ($BuildLines -join ' | ')

# 4. No reds: the red stage is skipped (no cherry-pick, no tests of the reds), the greens still merge.
$P = Run-Plan ($Base + @('-Greens', 'g1'))
Check ($P.Code -eq 0) 'no reds: exit 0' "out=$($P.Out -join ' | ')"
Check (@($P.Lines | Where-Object { $_ -match '^PLAN \d+ red ' -and $_ -notmatch 'SKIP' }).Count -eq 0) 'no reds: no cherry-pick step'
Check (@($P.Lines | Where-Object { $_ -match '^PLAN \d+ green ' -and $_ -match 'g1' }).Count -eq 1) 'no reds: the green is still merged'

# 5. An unknown ref stops the plan (exit 3) instead of printing a plan that cannot run.
$P = Run-Plan ($Base + @('-Reds', $RedAs, '-Greens', 'g1,nope'))
Check ($P.Code -eq 3) 'unknown green branch: exit 3' "code=$($P.Code)"
Check (($P.Out -join ' ') -match 'nope') 'unknown green branch: named in the message'

# 5b. -DryRun SIMULATES the git part (L27-1, 2026-11-24) instead of only printing the plan.
#     (a) a red whose parent is neither in main nor in the list: DryRun FAIL (integ-73a: red b465fd7, parent fad4af7 missing -> build FAIL after 564 s).
#     (b) two greens that conflict with each other: DryRun FAIL naming the file (integ-72: HOLDuelLedger_Test.as, found only after 442 s).
Git $Repo checkout -q main | Out-Null
Git $Repo branch chain main | Out-Null
$ChainParent = CommitOn $Repo 'chain' 'Script/chain.as' "c1`n"
$ChainRed = CommitOn $Repo 'chain' 'Script/chain.as' "c1`nc2`n"
Git $Repo branch gc1 main | Out-Null
Git $Repo branch gc2 main | Out-Null
CommitOn $Repo 'gc1' 'Script/a.as' 'from-gc1' | Out-Null
CommitOn $Repo 'gc2' 'Script/a.as' 'from-gc2' | Out-Null
Git $Repo checkout -q main | Out-Null
$P = Run-Plan ($Base + @('-Reds', $ChainRed, '-Greens', 'g1'))
Check ($P.Code -eq 1) 'red whose parent is not in main nor in the list: DryRun exit 1 (FAIL)' "code=$($P.Code) out=$($P.Out -join ' | ')"
Check (($P.Out -join ' ') -match $ChainParent.Substring(0, 7)) 'missing parent named in the message' ($P.Out -join ' | ')
$P = Run-Plan ($Base + @('-Reds', "$ChainParent,$ChainRed", '-Greens', 'g1'))
Check ($P.Code -eq 0) 'red whose parent is in the list: DryRun exit 0' "code=$($P.Code) out=$($P.Out -join ' | ')"
$P = Run-Plan ($Base + @('-Greens', 'gc1,gc2'))
Check ($P.Code -eq 1) 'two greens in conflict: DryRun exit 1 (FAIL)' "code=$($P.Code) out=$($P.Out -join ' | ')"
Check (($P.Out -join ' ') -match 'Script/a\.as') 'conflicting file named in the message' ($P.Out -join ' | ')
$P = Run-Plan ($Base + @('-Greens', 'g1,g2'))
Check ($P.Code -eq 0) 'two greens without conflict: DryRun exit 0' "code=$($P.Code) out=$($P.Out -join ' | ')"

# 6. REAL run (git only, -SkipBuildTests) : a red holds a STUB that a later commit of its own branch replaces (case integ-32, 2026-11-20).
#    The reds only serve to see the tests fail; the greens must merge from main, without the cherry-picked reds -> PASS, no conflict.
Git $Repo checkout -q main | Out-Null
Git $Repo branch stubbr main | Out-Null
$Stub1 = CommitOn $Repo 'stubbr' 'Script/stub.as' "line1`nSTUB`nline3`n"
CommitOn $Repo 'stubbr' 'Script/stub.as' "line1`nREAL`nline3`n" | Out-Null
Git $Repo checkout -q main | Out-Null
$MainSha = (Git $Repo rev-parse main | Out-String).Trim()
$Real = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch integ-real -Reds $Stub1 -Greens stubbr -SkipBuildTests 2>&1 | ForEach-Object { "$_" })
$RealCode = $LASTEXITCODE
Check ($RealCode -eq 0) 'stub red then its own branch: no conflict, exit 0 (was 2)' "code=$RealCode out=$($Real -join ' | ')"
Check (($Real -join ' ') -match 'INTEGRATE integ-real : PASS') 'stub red then its own branch: summary says PASS' ($Real -join ' | ')
Check (($Real -join ' ') -match 'verts depuis main, rouges retires') 'summary says "verts depuis main, rouges retires"' ($Real -join ' | ')
$Content = (Git $Repo show 'integ-real:Script/stub.as' | Out-String)
Check (($Content -match 'REAL') -and ($Content -notmatch 'STUB')) 'integration branch carries the real code, not the stub' $Content
$Base0 = (Git $Repo merge-base main integ-real | Out-String).Trim()
Check ($Base0 -eq $MainSha) 'integration branch still descends from the main it started from'

# 7. A count of 0/0 (or no count at all) from quick_check -Parts tests is a FAIL, never a PASS (integ-50, 2026-11-22: a script did not compile,
#    the tests of the reds gave 0/0, the tool wrote "FAIL attendu 0/0" + "rouges vus : aucun" and concluded PASS).
#    quick_check is SIMULATED by an untracked fake Tools\Tests\quick_check.ps1 in the temp repo (the run is real, git included, no -SkipBuildTests):
#    each "-Parts tests" call n prints $QcDir\tests<n>.txt (line 1 = exit code, the rest = output); any other -Parts prints "parts ok" and exits 0.
$QcDir = Join-Path $Tmp 'qc'
New-Item -ItemType Directory -Path $QcDir -Force | Out-Null
Put $Repo 'Tools/Tests/quick_check.ps1' ("param([string]`$Parts = '')`r`n`$d = `$env:HOL_FAKE_QC_DIR`r`nif (`$Parts -ne 'tests') { 'parts ok'; exit 0 }`r`n`$nf = Join-Path `$d 'n.txt'`r`n`$n = 1 + [int](@(Get-Content `$nf -ErrorAction SilentlyContinue)[0])`r`nSet-Content -Path `$nf -Value `$n`r`n`$f = Join-Path `$d ('tests' + `$n + '.txt')`r`n`$lines = @(Get-Content `$f)`r`n`$lines | Select-Object -Skip 1`r`nexit ([int]`$lines[0])`r`n")
$KoLine1 = "  [KO] scripts compiled (C:/x/Script/Fake/Broken_Test.as: (12:5): No matching signatures to 'Foo()')"
$KoLine2 = 'red summary : 1 regression(s) : tests 0/0 ; 0 rouge(s) connu(s)'
$script:CaseNo = 0
function Run-Fake([string]$Reds, [string]$Greens, [string[]]$TestsFiles) {
  $script:CaseNo++
  Remove-Item (Join-Path $QcDir '*') -Force -ErrorAction SilentlyContinue
  for ($i = 0; $i -lt $TestsFiles.Count; $i++) { [IO.File]::WriteAllText((Join-Path $QcDir ('tests' + ($i + 1) + '.txt')), $TestsFiles[$i]) }
  Git $Repo checkout -q -f main | Out-Null
  $env:HOL_FAKE_QC_DIR = $QcDir
  $ToolArgs = @('-Root', $Repo, '-Branch', "integ-fake$($script:CaseNo)")
  if ($Reds) { $ToolArgs += @('-Reds', $Reds) }
  if ($Greens) { $ToolArgs += @('-Greens', $Greens) }
  $Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool @ToolArgs 2>&1 | ForEach-Object { "$_" })
  return @{ Code = $LASTEXITCODE; Text = ($Out -join "`n") }
}
$RedOk = "1`ntests 1/2 : FAIL`nall green (failed: Fake.Case)`n"
$GreenOk = "0`ntests 2/2 : PASS`n"

# 7a. Reds give 0/0 and a script KO: FAIL, exact lines, "rouges vus : aucun (0/0)", the greens are never run.
$R = Run-Fake $RedAs 'g1' @("1`ntests 0/0 : FAIL`n$KoLine1`n$KoLine2`n", $GreenOk)
Check ($R.Code -eq 1) '0/0 in the red tests: exit 1 (was a PASS)' "code=$($R.Code) out=$($R.Text)"
Check ($R.Text -match 'INTEGRATE integ-fake1 : FAIL') '0/0 in the red tests: summary says FAIL' $R.Text
Check ($R.Text -match 'rouges vus : aucun \(0/0\)') '0/0 in the red tests: "rouges vus : aucun (0/0)"' $R.Text
Check (($R.Text -match 'scripts compiled') -and ($R.Text -match 'Broken_Test\.as: \(12:5\)')) '0/0 in the red tests: the "scripts compiled" KO and the .as error line are in the summary' $R.Text
Check ($R.Text -match 'tests verts : NON LANCE') '0/0 in the red tests: the greens are not run' $R.Text

# 7b. Reds give no count at all (the tool crashed / printed nothing usable): same FAIL.
$R = Run-Fake $RedAs 'g1' @("1`nsomething went wrong`n", $GreenOk)
Check ($R.Code -eq 1) 'no count in the red tests: exit 1' "code=$($R.Code) out=$($R.Text)"
Check ($R.Text -match 'rouges vus : aucun \(0/0\)') 'no count in the red tests: "rouges vus : aucun (0/0)"' $R.Text

# 7c. Reds seen red (1/2, a failed name), greens 2/2: still a PASS, the red is named.
$R = Run-Fake $RedAs 'g1' @($RedOk, $GreenOk)
Check ($R.Code -eq 0) 'reds 1/2 then greens 2/2: exit 0 (rule untouched)' "code=$($R.Code) out=$($R.Text)"
Check ($R.Text -match 'rouges vus : Fake\.Case') 'reds 1/2: the red seen is named' $R.Text

# 7d. Greens give 0/0 (exit 0 or not): FAIL.
$R = Run-Fake $RedAs 'g1' @($RedOk, "0`ntests 0/0 : PASS`n$KoLine1`n$KoLine2`n")
Check ($R.Code -eq 1) '0/0 in the green tests: exit 1' "code=$($R.Code) out=$($R.Text)"
Check (($R.Text -match 'INTEGRATE integ-fake4 : FAIL') -and ($R.Text -match 'tests verts : FAIL') -and ($R.Text -match 'Broken_Test\.as: \(12:5\)')) '0/0 in the green tests: summary FAIL with the .as error line' $R.Text

# 7e. No reds (-Reds empty): the red stage is untouched (skipped), greens 2/2 -> PASS ; greens 0/0 -> FAIL.
$R = Run-Fake '' 'g1' @($GreenOk)
Check ($R.Code -eq 0) 'no reds, greens 2/2: exit 0' "code=$($R.Code) out=$($R.Text)"
Check (($R.Text -match 'tests rouges : SKIP \(pas de rouge\)') -and ($R.Text -notmatch 'rouges vus : aucun \(0/0\)')) 'no reds: tests rouges SKIP, no 0/0 verdict on the red stage' $R.Text
$R = Run-Fake '' 'g1' @("0`ntests 0/0 : PASS`n")
Check ($R.Code -eq 1) 'no reds, greens 0/0: exit 1' "code=$($R.Code) out=$($R.Text)"
Git $Repo checkout -q -f main | Out-Null

# 8. Regen of the tables (GALADRIEL-1123pa ; DIAG-1123a: integ-55 went red because BuildingTypes.uasset was not regenerated after a new line of BuildingTypes.csv).
#    Rule: after the merge of the greens, if a table CSV (Tools/Data/UnitTypes.csv, BuildingTypes.csv) changed vs main and its .uasset did not, integrate.ps1 runs
#    regen_tables.ps1 (here a FAKE script given by -RegenScript, never the editor), checks its exit code, commits the regenerated .uasset ("Regen tables after merge")
#    and the summary says "regen: lance" ; "regen: inutile" when nothing is needed ; "regen: FAIL" when the script fails.
$FakeRegen = Join-Path $Tmp 'fake_regen.ps1'
[IO.File]::WriteAllText($FakeRegen, "param([string]`$Root, [switch]`$DryRun)`r`nif (`$env:HOL_FAKE_REGEN_CODE -and `$env:HOL_FAKE_REGEN_CODE -ne '0') { 'fake regen fails'; exit ([int]`$env:HOL_FAKE_REGEN_CODE) }`r`n[IO.File]::WriteAllText((Join-Path `$Root 'Content\Buildings\BuildingTypes.uasset'), 'bld-regen')`r`nexit 0`r`n")
$RegenArgs = @('-RegenScript', $FakeRegen)
function Regen-Line($Plan) { return @($Plan.Lines | Where-Object { $_ -match '^PLAN \d+ regen ' }) }
$P = Run-Plan ($Base + @('-Greens', 'g1,gcsv') + $RegenArgs)
$L = @(Regen-Line $P)
Check (($L.Count -eq 1) -and ($L[0] -notmatch 'SKIP') -and ($L[0] -match 'fake_regen\.ps1')) 'a green changes BuildingTypes.csv without its .uasset: the plan has a real regen step' ($P.Lines -join ' | ')
$P = Run-Plan ($Base + @('-Greens', 'g1,g2') + $RegenArgs)
$L = @(Regen-Line $P)
Check (($L.Count -eq 1) -and ($L[0] -match 'SKIP')) 'no table CSV changed: the regen step is SKIP' ($P.Lines -join ' | ')
$P = Run-Plan ($Base + @('-Greens', 'gboth') + $RegenArgs)
$L = @(Regen-Line $P)
Check (($L.Count -eq 1) -and ($L[0] -match 'SKIP')) 'UnitTypes.csv AND UnitTypes.uasset changed in the greens: the regen step is SKIP (already regenerated)' ($P.Lines -join ' | ')
# integ-144: Technologies.csv is a table too. Its .uasset is absent from this test repo: the real runs below also prove that a missing asset does not stop the commit.
Git $Repo branch gtech main | Out-Null
CommitOn $Repo 'gtech' 'Tools/Data/Technologies.csv' 'id,cost' | Out-Null
Git $Repo checkout -q -f main | Out-Null
$P = Run-Plan ($Base + @('-Greens', 'gtech') + $RegenArgs)
$L = @(Regen-Line $P)
Check (($L.Count -eq 1) -and ($L[0] -notmatch 'SKIP') -and ($L[0] -match 'fake_regen\.ps1')) 'a green changes Technologies.csv without its .uasset: the plan has a real regen step' ($P.Lines -join ' | ')
function Run-Regen([string]$Greens, [string]$Code) {
  $script:CaseNo++
  Git $Repo checkout -q -f main | Out-Null
  $env:HOL_FAKE_REGEN_CODE = $Code
  $Br = "integ-regen$($script:CaseNo)"
  $Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch $Br -Greens $Greens -SkipBuildTests @RegenArgs 2>&1 | ForEach-Object { "$_" })
  $Rc = $LASTEXITCODE
  $env:HOL_FAKE_REGEN_CODE = ''
  return @{ Code = $Rc; Text = ($Out -join "`n"); Branch = $Br }
}
$R = Run-Regen 'g1,gcsv' '0'
$Subject = (Git $Repo log -1 --format=%s $R.Branch | Out-String).Trim()
$Asset = (Git $Repo show "$($R.Branch):Content/Buildings/BuildingTypes.uasset" | Out-String).Trim()
Check ($R.Code -eq 0) 'real run, BuildingTypes.csv changed: exit 0' "code=$($R.Code) out=$($R.Text)"
Check ($R.Text -match 'regen: lance') 'real run: the summary says "regen: lance"' $R.Text
Check ($Subject -eq 'Regen tables after merge') 'real run: the last commit of the integration branch is "Regen tables after merge"' "subject=$Subject"
Check ($Asset -eq 'bld-regen') 'real run: the regenerated .uasset is committed on the integration branch' "asset=$Asset"
$R = Run-Regen 'g1' '0'
$Subject = (Git $Repo log -1 --format=%s $R.Branch | Out-String).Trim()
Check (($R.Code -eq 0) -and ($R.Text -match 'regen: inutile') -and ($Subject -ne 'Regen tables after merge')) 'real run, no CSV changed: "regen: inutile", no regen commit' "code=$($R.Code) subject=$Subject out=$($R.Text)"
$R = Run-Regen 'gboth' '0'
Check (($R.Code -eq 0) -and ($R.Text -match 'regen: inutile')) 'real run, CSV and .uasset both changed in the green: "regen: inutile"' "code=$($R.Code) out=$($R.Text)"
$R = Run-Regen 'gcsv' '2'
$Subject = (Git $Repo log -1 --format=%s $R.Branch | Out-String).Trim()
Check (($R.Code -eq 1) -and ($R.Text -match 'regen: FAIL') -and ($R.Text -match 'INTEGRATE integ-regen\d+ : FAIL') -and ($Subject -ne 'Regen tables after merge')) 'regen script exits 2: exit 1, "regen: FAIL", nothing committed' "code=$($R.Code) subject=$Subject out=$($R.Text)"
Git $Repo checkout -q -f main | Out-Null
# 8b. HALDIR-1128f (integ-118, 2026-11-28: a green with C++ and a table CSV made the regen FAIL in 24 s because it ran BEFORE the build, on a stale DLL:
#     the editor could not compile the scripts). When a green touches C++, the build comes first and the regen right after it; without C++ the order is unchanged.
$P = Run-Plan ($Base + @('-Greens', 'g1,gcppcsv') + $RegenArgs)
$K = Kinds $P
Check (($K -join ',') -eq 'branch,red,ps1,build,tests,reset,green,green,build,regen,ps1,tests,parts,summary') 'C++ and a table CSV in the greens: the build runs BEFORE the regen' ($K -join ',')
$R = Run-Regen 'g1,gcppcsv' '0'
$BuildAt = $R.Text.IndexOf('integrate : build verts')
$RegenAt = $R.Text.IndexOf('integrate : regen des tables')
Check (($R.Code -eq 0) -and ($BuildAt -ge 0) -and ($RegenAt -gt $BuildAt) -and ($R.Text -match 'regen: lance')) 'real run, C++ and BuildingTypes.csv in the greens: the build stage is logged before the regen, regen still runs' "code=$($R.Code) build@$BuildAt regen@$RegenAt out=$($R.Text)"
Git $Repo checkout -q -f main | Out-Null

# 9. DLL of the worktree vs the C++ of main (HALDIR-1127ar1; integ-98-art 2026-11-26: the DLL of Haldir came from integ-100, 3 C++ tests of main
#    missing -> 2328 instead of 2330, the proof ran on a foreign DLL). Without C++ in the reds / greens, a build is skipped ONLY when
#    HOL_BuildSource.txt exists and equals the fingerprint of main; otherwise it runs, with a readable reason in the plan and the summary.
function Build-Lines($Plan) { return @($Plan.Lines | Where-Object { $_ -match '^PLAN \d+ build ' }) }
$MainPrint = Main-Fingerprint
# 9a. Foreign fingerprint (a DLL built from another branch): both builds run, the plan names the two fingerprints.
Set-DllSource 'source=0123456789abcdef0123456789abcdef01234567 uproject=89abcdef0123456789abcdef0123456789abcdef'
$P = Run-Plan ($Base + @('-Reds', $RedAs, '-Greens', 'g1,g2'))
$BuildLines = Build-Lines $P
Check (($BuildLines.Count -eq 2) -and (@($BuildLines | Where-Object { $_ -match 'SKIP' }).Count -eq 0)) 'foreign DLL, script only: both builds run (was SKIP)' ($BuildLines -join ' | ')
Check (@($BuildLines | Where-Object { ($_ -match 'ne correspond pas au C\+\+ de main') -and ($_ -match 'source=0123456789abcdef') -and ($_ -match [regex]::Escape($MainPrint)) }).Count -eq 2) 'foreign DLL: the plan gives the reason with both fingerprints' ($BuildLines -join ' | ')
# 9b. No fingerprint file (never built by build.ps1, or a FAIL erased it): the builds run, reason "absente".
Set-DllSource ''
$P = Run-Plan ($Base + @('-Reds', $RedAs, '-Greens', 'g1'))
$BuildLines = Build-Lines $P
Check ((@($BuildLines | Where-Object { $_ -match 'SKIP' }).Count -eq 0) -and (@($BuildLines | Where-Object { $_ -match 'absente' }).Count -eq 2)) 'no HOL_BuildSource.txt: both builds run, reason "absente"' ($BuildLines -join ' | ')
# 9c. "dirty" (built from a dirty tree, matches no commit): the builds run.
Set-DllSource 'dirty'
$P = Run-Plan ($Base + @('-Greens', 'g1'))
$BuildLines = Build-Lines $P
Check (($BuildLines.Count -eq 2) -and ($BuildLines[1] -notmatch 'SKIP') -and ($BuildLines[1] -match 'empreinte dirty')) 'fingerprint "dirty": the green build runs' ($BuildLines -join ' | ')
# 9d. Matching fingerprint: both builds SKIP, the reason says the DLL is the C++ of main.
Set-DllSource $MainPrint
$P = Run-Plan ($Base + @('-Reds', $RedAs, '-Greens', 'g1'))
$BuildLines = Build-Lines $P
Check ((@($BuildLines | Where-Object { $_ -match 'SKIP' }).Count -eq 2) -and (@($BuildLines | Where-Object { $_ -match 'empreinte' }).Count -eq 2)) 'matching DLL: both builds SKIP, reason names the fingerprint' ($BuildLines -join ' | ')
# 9e. REAL run (-SkipBuildTests): the summary says why the green build ran / was skipped.
$script:CaseNo++
$Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch "integ-dll$($script:CaseNo)" -Greens g1 -SkipBuildTests 2>&1 | ForEach-Object { "$_" })
Check (($Out -join "`n") -match 'build verts : SKIP \(.*empreinte') 'real run, matching DLL: "build verts : SKIP (... empreinte ...)"' ($Out -join ' | ')
Git $Repo checkout -q -f main | Out-Null
Set-DllSource 'source=0123456789abcdef0123456789abcdef01234567 uproject=89abcdef0123456789abcdef0123456789abcdef'
$script:CaseNo++
$Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch "integ-dll$($script:CaseNo)" -Greens g1 -SkipBuildTests 2>&1 | ForEach-Object { "$_" })
Check ((($Out -join "`n") -match 'build verts : PASS .*ne correspond pas au C\+\+ de main') -and (($Out -join "`n") -notmatch 'build verts : SKIP')) 'real run, foreign DLL: the green build runs, the summary says why' ($Out -join ' | ')
Git $Repo checkout -q -f main | Out-Null
# 9f. The real trap: a C++ file DELETED on main after the DLL was built (the date check of Get-StaleBinaryProblem cannot see it).
Set-DllSource $MainPrint
Git $Repo rm -q 'Source/a.cpp' | Out-Null
Git $Repo commit -q -m 'main deletes a.cpp' | Out-Null
$P = Run-Plan ($Base + @('-Greens', 'g1'))
$BuildLines = Build-Lines $P
Check (($BuildLines.Count -eq 2) -and ($BuildLines[1] -notmatch 'SKIP') -and ($BuildLines[1] -match 'ne correspond pas au C\+\+ de main')) 'a .cpp deleted on main after the build: the green build runs' ($BuildLines -join ' | ')
# 9. L31-5 (HALDIR-1329a): two greens that both change a table .uasset conflict at every data merge (binary file, nothing to merge by hand).
#    Rule: a conflict whose files are ALL table .uasset (UnitTypes / BuildingTypes) is resolved by "ours", the merge is committed, and the regen after the
#    build rebuilds the .uasset from the merged CSV ("regen: lance", the regenerated bytes win). Any other file in the conflict still stops (exit 2).
$FakeRegen2 = Join-Path $Tmp 'fake_regen2.ps1'
[IO.File]::WriteAllText($FakeRegen2, "param([string]`$Root, [switch]`$DryRun)`r`n[IO.File]::WriteAllText((Join-Path `$Root 'Content\Units\UnitTypes.uasset'), 'unit-regen')`r`nexit 0`r`n")
$RegenArgs2 = @('-RegenScript', $FakeRegen2)
Git $Repo checkout -q -f main | Out-Null
foreach ($B in 'gu1', 'gu2', 'gm1', 'gm2') { Git $Repo branch $B main | Out-Null }
CommitOn $Repo 'gu1' 'Tools/Data/UnitTypes.csv' "id,hp`nu1,1" | Out-Null
CommitOn $Repo 'gu1' 'Content/Units/UnitTypes.uasset' 'unit-g1' | Out-Null
CommitOn $Repo 'gu2' 'Content/Units/UnitTypes.uasset' 'unit-g2' | Out-Null
CommitOn $Repo 'gm1' 'Content/Units/UnitTypes.uasset' 'unit-m1' | Out-Null
CommitOn $Repo 'gm1' 'Script/a.as' 'a-m1' | Out-Null
CommitOn $Repo 'gm2' 'Content/Units/UnitTypes.uasset' 'unit-m2' | Out-Null
CommitOn $Repo 'gm2' 'Script/a.as' 'a-m2' | Out-Null
Git $Repo checkout -q -f main | Out-Null
$P = Run-Plan ($Base + @('-Greens', 'gu1,gu2') + $RegenArgs2)
Check (($P.Code -eq 0) -and (($P.Out -join ' | ') -match 'resolu par ours')) 'DryRun, two greens conflicting only on UnitTypes.uasset: exit 0 and the ours resolution is announced' "code=$($P.Code) out=$($P.Out -join ' | ')"
$P = Run-Plan ($Base + @('-Greens', 'gm1,gm2') + $RegenArgs2)
Check (($P.Code -eq 1) -and (($P.Out -join ' | ') -match 'Script/a\.as')) 'DryRun, conflict on UnitTypes.uasset AND Script/a.as: still exit 1, the .as file named' "code=$($P.Code) out=$($P.Out -join ' | ')"
Git $Repo checkout -q -f main | Out-Null
$Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch integ-ours1 -Greens 'gu1,gu2' -SkipBuildTests @RegenArgs2 2>&1 | ForEach-Object { "$_" })
$Rc = $LASTEXITCODE
$Asset = (Git $Repo show 'integ-ours1:Content/Units/UnitTypes.uasset' | Out-String).Trim()
$Csv = (Git $Repo show 'integ-ours1:Tools/Data/UnitTypes.csv' | Out-String).Trim()
$Merges = @(Git $Repo log --merges --format=%s main..integ-ours1)
Check ($Rc -eq 0) 'real run, greens conflicting only on UnitTypes.uasset: exit 0 (was 2)' "code=$Rc out=$($Out -join ' | ')"
Check (($Out -join ' ') -match 'regen: lance') 'ours resolution: the regen runs ("regen: lance") although the CSV changed in only one green' ($Out -join ' | ')
Check (($Out -join ' ') -match 'resolu par ours') 'ours resolution: the log says "resolu par ours"' ($Out -join ' | ')
Check ($Asset -eq 'unit-regen') 'ours resolution: the integration branch carries the REGENERATED .uasset (not a green side)' "asset=$Asset"
Check ($Csv -match 'u1,1') 'ours resolution: the merged CSV keeps the green change' "csv=$Csv"
Check ($Merges.Count -eq 2) 'ours resolution: both greens are merged (2 merge commits)' "merges=$($Merges -join ',')"
Git $Repo checkout -q -f main | Out-Null
$Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch integ-ours2 -Greens 'gm1,gm2' -SkipBuildTests @RegenArgs2 2>&1 | ForEach-Object { "$_" })
$Rc = $LASTEXITCODE
Check (($Rc -eq 2) -and (($Out -join ' ') -match 'FAIL \(conflit\)') -and (($Out -join ' ') -match 'Script/a\.as')) 'real run, conflict on UnitTypes.uasset AND Script/a.as: exit 2, the .as file named (no ours resolution)' "code=$Rc out=$($Out -join ' | ')"
Git $Repo merge --abort 2>&1 | Out-Null
Git $Repo checkout -q -f main | Out-Null
# 9b. SAURON-1255 (axis 3 of 2026-12-11: "conflicts BuildingTypes = 2 FAIL at the Close gate"): two greens that each ADD rows to Tools/Data/BuildingTypes.csv
#     conflict at the merge (adjacent lines). Rule: a conflict whose files are ONLY table .uasset and/or BuildingTypes.csv is resolved by the UNION of the lines
#     (git merge-file --union), the .uasset by ours, then the regen rebuilds the .uasset from the merged CSV. A duplicated key (same first column on two
#     lines: both greens changed the same row) is NOT a union: the merge still stops (exit 2, the key named). Any other file in the conflict still stops.
foreach ($B in 'xgb1', 'xgb2', 'xgc1', 'xgc2', 'xgd1', 'xgd2') { Git $Repo branch $B main | Out-Null }
CommitOn $Repo 'xgb1' 'Tools/Data/BuildingTypes.csv' "id,hp`nrowa,1" | Out-Null
CommitOn $Repo 'xgb1' 'Content/Buildings/BuildingTypes.uasset' 'bld-g1' | Out-Null
CommitOn $Repo 'xgb2' 'Tools/Data/BuildingTypes.csv' "id,hp`nrowb,2" | Out-Null
CommitOn $Repo 'xgb2' 'Content/Buildings/BuildingTypes.uasset' 'bld-g2' | Out-Null
CommitOn $Repo 'xgc1' 'Tools/Data/BuildingTypes.csv' "id,hp`nrowc,3" | Out-Null
CommitOn $Repo 'xgc2' 'Tools/Data/BuildingTypes.csv' "id,hp`nrowd,4" | Out-Null
CommitOn $Repo 'xgd1' 'Tools/Data/BuildingTypes.csv' "id,hp`nsame,1" | Out-Null
CommitOn $Repo 'xgd2' 'Tools/Data/BuildingTypes.csv' "id,hp`nsame,2" | Out-Null
Git $Repo checkout -q -f main | Out-Null
$P = Run-Plan ($Base + @('-Greens', 'xgb1,xgb2') + $RegenArgs)
Check (($P.Code -eq 0) -and (($P.Out -join ' | ') -match 'union')) 'DryRun, two greens adding rows to BuildingTypes.csv: exit 0 and the union resolution is announced' "code=$($P.Code) out=$($P.Out -join ' | ')"
$P = Run-Plan ($Base + @('-Greens', 'xgd1,xgd2') + $RegenArgs)
Check (($P.Code -eq 1) -and (($P.Out -join ' | ') -match 'same')) 'DryRun, two greens changing the SAME BuildingTypes.csv row: exit 1, the duplicated key named' "code=$($P.Code) out=$($P.Out -join ' | ')"
Git $Repo checkout -q -f main | Out-Null
$Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch integ-union1 -Greens 'xgb1,xgb2' -SkipBuildTests @RegenArgs 2>&1 | ForEach-Object { "$_" })
$Rc = $LASTEXITCODE
$Csv = (Git $Repo show 'integ-union1:Tools/Data/BuildingTypes.csv' | Out-String)
$Asset = (Git $Repo show 'integ-union1:Content/Buildings/BuildingTypes.uasset' | Out-String).Trim()
$Merges = @(Git $Repo log --merges --format=%s main..integ-union1)
Check ($Rc -eq 0) 'real run, greens conflicting on BuildingTypes.csv + .uasset: exit 0 (was 2)' "code=$Rc out=$($Out -join ' | ')"
Check (($Csv -match 'rowa,1') -and ($Csv -match 'rowb,2') -and ($Csv -notmatch '<<<<<<<')) 'union: the merged CSV keeps the rows of BOTH greens, no conflict marker' "csv=$Csv"
Check (($Out -join ' ') -match 'regen: lance') 'union: the regen runs ("regen: lance")' ($Out -join ' | ')
Check ($Asset -eq 'bld-regen') 'union: the integration branch carries the REGENERATED .uasset' "asset=$Asset"
Check ($Merges.Count -eq 2) 'union: both greens are merged (2 merge commits)' "merges=$($Merges -join ',')"
Git $Repo checkout -q -f main | Out-Null
$Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch integ-union2 -Greens 'xgc1,xgc2' -SkipBuildTests @RegenArgs 2>&1 | ForEach-Object { "$_" })
$Rc = $LASTEXITCODE
$Csv = (Git $Repo show 'integ-union2:Tools/Data/BuildingTypes.csv' | Out-String)
$Asset = (Git $Repo show 'integ-union2:Content/Buildings/BuildingTypes.uasset' | Out-String).Trim()
Check (($Rc -eq 0) -and ($Csv -match 'rowc,3') -and ($Csv -match 'rowd,4') -and ($Asset -eq 'bld-regen')) 'real run, greens conflicting on BuildingTypes.csv ONLY (no .uasset change): union, then the regen rebuilds the .uasset' "code=$Rc asset=$Asset csv=$Csv out=$($Out -join ' | ')"
Git $Repo checkout -q -f main | Out-Null
$Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch integ-union3 -Greens 'xgd1,xgd2' -SkipBuildTests @RegenArgs 2>&1 | ForEach-Object { "$_" })
$Rc = $LASTEXITCODE
Check (($Rc -eq 2) -and (($Out -join ' ') -match 'FAIL \(conflit\)') -and (($Out -join ' ') -match 'same')) 'real run, both greens change the SAME BuildingTypes.csv row: exit 2, the duplicated key named (no silent union)' "code=$Rc out=$($Out -join ' | ')"
Git $Repo merge --abort 2>&1 | Out-Null
Git $Repo checkout -q -f main | Out-Null

# 10. AXE 5 (HALDIR-1329a): the full gate_test (~20 min) outlives an agent: integrate.ps1 launches it DETACHED after the merge of the greens and it writes
#     Docs\GATETEST-<Branch>.txt (first line "EN COURS", last line "GATETEST <Branch> : PASS|FAIL (code N)"). Here a FAKE gate script (-GateTestScript, 8 s
#     of sleep) stands in: integrate must return BEFORE it ends (detached), then the file must end with the PASS line. -NoGateTest launches nothing.
$FakeGate = Join-Path $Tmp 'fake_gate.ps1'
[IO.File]::WriteAllText($FakeGate, "Write-Output 'fake gate begins'`r`nStart-Sleep -Seconds 8`r`nWrite-Output 'fake gate PASS 3/3'`r`nexit 0`r`n")
$FakeGateRed = Join-Path $Tmp 'fake_gate_red.ps1'
[IO.File]::WriteAllText($FakeGateRed, "Write-Output 'FAIL fake case'`r`nexit 1`r`n")
Git $Repo checkout -q -f main | Out-Null
$P = Run-Plan ($Base + @('-Greens', 'g1', '-GateTestScript', $FakeGate))
Check (($P.Code -eq 0) -and (($P.Out -join ' | ') -match 'gate_test detache')) 'DryRun announces the detached gate_test' "code=$($P.Code) out=$($P.Out -join ' | ')"
$GateFile = Join-Path $Repo 'Docs\GATETEST-integ-gt1.txt'
$T = Get-Date
$Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch integ-gt1 -Greens 'g1' -SkipBuildTests -GateTestScript $FakeGate 2>&1 | ForEach-Object { "$_" })
$Rc = $LASTEXITCODE
$Elapsed = ((Get-Date) - $T).TotalSeconds
Check (($Rc -eq 0) -and (($Out -join ' ') -match 'gate_test detache')) 'real run: exit 0 and the log says gate_test detache' "code=$Rc out=$($Out -join ' | ')"
Check ($Elapsed -lt 8) 'real run returns before the fake gate (8 s) ends: the gate is detached' "elapsed=$Elapsed"
Check ((Test-Path $GateFile) -and ((Get-Content $GateFile -TotalCount 1) -match 'EN COURS|fake gate begins')) 'GATETEST-<branch>.txt exists right after the launch' "file=$(if (Test-Path $GateFile) { Get-Content $GateFile -Raw })"
$Deadline = (Get-Date).AddSeconds(40)
while ((Get-Date) -lt $Deadline) { if ((Test-Path $GateFile) -and ((Get-Content $GateFile -Raw) -match 'GATETEST integ-gt1 : (PASS|FAIL)')) { break }; Start-Sleep -Milliseconds 500 }
$GateText = $(if (Test-Path $GateFile) { Get-Content $GateFile -Raw } else { '' })
Check (($GateText -match 'fake gate PASS 3/3') -and ($GateText -match 'GATETEST integ-gt1 : PASS \(code 0\)')) 'the detached gate_test ends: output kept, last line "GATETEST integ-gt1 : PASS (code 0)"' $GateText
Git $Repo checkout -q -f main | Out-Null
$Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch integ-gt2 -Greens 'g1' -SkipBuildTests -GateTestScript $FakeGateRed 2>&1 | ForEach-Object { "$_" })
$GateFile2 = Join-Path $Repo 'Docs\GATETEST-integ-gt2.txt'
$Deadline = (Get-Date).AddSeconds(40)
while ((Get-Date) -lt $Deadline) { if ((Test-Path $GateFile2) -and ((Get-Content $GateFile2 -Raw) -match 'GATETEST integ-gt2 : (PASS|FAIL)')) { break }; Start-Sleep -Milliseconds 500 }
$GateText2 = $(if (Test-Path $GateFile2) { Get-Content $GateFile2 -Raw } else { '' })
Check ($GateText2 -match 'GATETEST integ-gt2 : FAIL \(code 1\)') 'a failing gate_test: last line "GATETEST integ-gt2 : FAIL (code 1)"' $GateText2
Git $Repo checkout -q -f main | Out-Null
$Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch integ-gt3 -Greens 'g1' -SkipBuildTests -GateTestScript $FakeGate -NoGateTest 2>&1 | ForEach-Object { "$_" })
Check ((($Out -join ' ') -notmatch 'gate_test detache') -and -not (Test-Path (Join-Path $Repo 'Docs\GATETEST-integ-gt3.txt'))) '-NoGateTest: no gate_test launched, no file' ($Out -join ' | ')
Git $Repo checkout -q -f main | Out-Null
# L32-5 (2026-11-29): a green linked to an OPEN question (Retours\Q-*.md, title "[A REPONDRE]") that says "ne pas fusionner" does not enter main.
Put $Repo 'Retours/Q-open-g1.md' "# [A REPONDRE] question about g1`n`nOptions : B = ne pas fusionner la branche `g1`.`n"
Git $Repo add -A | Out-Null
Git $Repo commit -q -m 'open question' | Out-Null
$P = Run-Plan ($Base + @('-Greens', 'g1'))
Check ($P.Code -eq 3) 'L32-5 open question naming the green: exit 3' "code=$($P.Code) out=$($P.Out -join ' | ')"
Check (($P.Out -join ' ') -match 'Q-open-g1') 'L32-5 the open question is named in the message' ($P.Out -join ' | ')
$P = Run-Plan ($Base + @('-Greens', 'g2'))
Check ($P.Code -eq 0) 'L32-5 an unrelated green is not blocked' "code=$($P.Code) out=$($P.Out -join ' | ')"
$P = Run-Plan ($Base + @('-Greens', 'g1', '-AllowOpenQ', 'Q-open-g1.md'))
Check ($P.Code -eq 0) 'L32-5 -AllowOpenQ lets the green in' "code=$($P.Code) out=$($P.Out -join ' | ')"
Put $Repo 'Retours/Q-open-g1.md' "# [REPONDU A] question about g1`n`nOptions : B = ne pas fusionner la branche `g1`.`n"
Git $Repo add -A | Out-Null
Git $Repo commit -q -m 'answered question' | Out-Null
$P = Run-Plan ($Base + @('-Greens', 'g1'))
Check ($P.Code -eq 0) 'L32-5 an answered question does not block' "code=$($P.Code) out=$($P.Out -join ' | ')"
# HALDIR-0932c: -Base <branch> replaces "main" as the starting point (an integration branch that is not merged into main yet, e.g. integ-127).
# base1 = main + one commit ; gbase = a green branched from base1. Without -Base a green on top of an unmerged base would drag base1 along as a foreign commit.
Git $Repo checkout -q -f main | Out-Null
Git $Repo branch base1 main | Out-Null
$Base1Sha = CommitOn $Repo 'base1' 'Script/base1.as' 'b1'
Git $Repo branch gbase base1 | Out-Null
CommitOn $Repo 'gbase' 'Script/gbase.as' 'gb' | Out-Null
Git $Repo checkout -q -f main | Out-Null
$MainBefore = (Git $Repo rev-parse main | Out-String).Trim()
$P = Run-Plan @('-Root', $Repo, '-Branch', 'integ-b0', '-Base', 'base1', '-Greens', 'gbase', '-DryRun')
$BranchLine = @($P.Lines | Where-Object { $_ -match ' branch ' }) -join ' '
Check (($P.Code -eq 0) -and ($BranchLine -match 'switch -c integ-b0 base1')) '-Base DryRun: exit 0 and the branch step starts from base1' "code=$($P.Code) line=$BranchLine out=$($P.Out -join ' | ')"
$P = Run-Plan @('-Root', $Repo, '-Branch', 'integ-b0', '-Base', 'no-such-base', '-Greens', 'gbase', '-DryRun')
Check (($P.Code -eq 3) -and (($P.Out -join ' ') -match 'no-such-base')) '-Base unknown reference: exit 3, the base is named' "code=$($P.Code) out=$($P.Out -join ' | ')"
$Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch integ-b1 -Base base1 -Greens 'gbase' -SkipBuildTests -NoGateTest 2>&1 | ForEach-Object { "$_" })
$Rc = $LASTEXITCODE
$FirstParent = (Git $Repo rev-parse 'integ-b1^1' | Out-String).Trim()
$HasBase = ($FirstParent -eq $Base1Sha)
$HasGreen = (Git $Repo cat-file -e 'integ-b1:Script/gbase.as' | Out-String).Trim() -eq ''
$MainAfter = (Git $Repo rev-parse main | Out-String).Trim()
Check (($Rc -eq 0) -and $HasBase -and $HasGreen) '-Base real run: exit 0, integ-b1 holds the base commit and the green file' "code=$Rc base=$HasBase green=$HasGreen out=$($Out -join ' | ')"
Check ($MainAfter -eq $MainBefore) '-Base real run: main is untouched' "before=$MainBefore after=$MainAfter"
Git $Repo checkout -q -f main | Out-Null

# 12. INTEG-181 (2026-12-09): a red written in PowerShell (Tools/**/*_test.ps1, e.g. Tools/Localization/voie_labels_gathered_test.ps1) was never seen:
#     quick_check -Parts tests does not run those tests. Rule: after the cherry-pick of the reds, integrate.ps1 runs every Tools/**/*_test.ps1 added or
#     modified by the reds and each one MUST fail (exit code <> 0), else FAIL "rouge non vu" ; after the merge of the greens it runs those touched by
#     reds + greens and each one MUST pass (exit 0). The summary names the ps1 tests run and their result ; -DryRun shows them in the plan.
#     Real tests here (small scripts of the temp repo, no editor): feature_test.ps1 fails while Tools/Fake/feature.txt is missing.
Git $Repo branch ps1br main | Out-Null
$Ps1Test = "if (Test-Path (Join-Path `$PSScriptRoot 'feature.txt')) { 'PASS feature present'; exit 0 }`r`n'FAIL feature missing'`r`nexit 1`r`n"
$Ps1Red = CommitOn $Repo 'ps1br' 'Tools/Fake/feature_test.ps1' $Ps1Test
CommitOn $Repo 'ps1br' 'Tools/Fake/feature.txt' 'on' | Out-Null
Git $Repo branch ps1nofix $Ps1Red | Out-Null
CommitOn $Repo 'ps1nofix' 'Script/nofix.as' 'n' | Out-Null
Git $Repo branch ps1fake main | Out-Null
$Ps1Fake = CommitOn $Repo 'ps1fake' 'Tools/Fake/always_test.ps1' "'PASS always'`r`nexit 0`r`n"
Git $Repo checkout -q -f main | Out-Null
$P = Run-Plan @('-Root', $Repo, '-Branch', 'integ-ps0', '-Reds', $Ps1Red, '-Greens', 'ps1br', '-DryRun')
$Ps1Lines = @($P.Lines | Where-Object { $_ -match '^PLAN \d+ ps1 ' })
Check (($P.Code -eq 0) -and ($Ps1Lines.Count -eq 2) -and (@($Ps1Lines | Where-Object { ($_ -notmatch 'SKIP') -and ($_ -match 'Tools/Fake/feature_test\.ps1') }).Count -eq 2)) 'ps1 red: the DryRun plan shows the ps1 test after the reds AND after the greens' "code=$($P.Code) out=$($P.Out -join ' | ')"
$P = Run-Plan @('-Root', $Repo, '-Branch', 'integ-ps0', '-Reds', $RedAs, '-Greens', 'g1', '-DryRun')
Check (@($P.Lines | Where-Object { ($_ -match '^PLAN \d+ ps1 ') -and ($_ -match 'SKIP') }).Count -eq 2) 'no ps1 test in reds / greens: both ps1 steps SKIP' ($P.Lines -join ' | ')
function Run-Real([string]$Br, [string]$Reds, [string]$Greens) {
  Git $Repo checkout -q -f main | Out-Null
  $Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch $Br -Reds $Reds -Greens $Greens -SkipBuildTests -NoGateTest 2>&1 | ForEach-Object { "$_" })
  $Rc = $LASTEXITCODE
  $Sum = Join-Path $Repo "Docs\Integrate_$Br.txt"
  return @{ Code = $Rc; Text = ($Out -join "`n"); Summary = $(if (Test-Path $Sum) { Get-Content $Sum -Raw } else { '' }) }
}
# 12a. Real red (fails on main + red), fixed by its green: PASS ; the summary names the test, seen red then green.
$R = Run-Real 'integ-ps1' $Ps1Red 'ps1br'
Check ($R.Code -eq 0) 'ps1 red seen red then green: exit 0' "code=$($R.Code) out=$($R.Text)"
Check ($R.Summary -match 'ps1 rouges : PASS.*feature_test\.ps1') 'ps1 red: the summary says the ps1 red test was run and seen red' $R.Summary
Check ($R.Summary -match 'ps1 verts : PASS 1/1.*feature_test\.ps1') 'ps1 red: the summary says the ps1 test passes after the greens (1/1)' $R.Summary
# 12b. A ps1 "red" that already passes: FAIL "rouge non vu", the greens are never merged.
$R = Run-Real 'integ-ps2' $Ps1Fake 'ps1fake'
Check ($R.Code -eq 1) 'ps1 red that passes on main + red: exit 1 (was a PASS: never run)' "code=$($R.Code) out=$($R.Text)"
Check (($R.Summary -match 'rouge non vu') -and ($R.Summary -match 'always_test\.ps1') -and ($R.Summary -match 'merge verts : NON LANCE')) 'ps1 red that passes: summary "rouge non vu" names the test, greens not merged' $R.Summary
# 12c. The green does not fix it: the ps1 test still fails after the greens -> FAIL (tests ps1 verts).
$R = Run-Real 'integ-ps3' $Ps1Red 'ps1nofix'
Check ($R.Code -eq 1) 'ps1 test still red after the greens: exit 1' "code=$($R.Code) out=$($R.Text)"
Check ($R.Summary -match 'ps1 verts : FAIL.*feature_test\.ps1') 'ps1 test still red after the greens: summary "ps1 verts : FAIL" names the test' $R.Summary
Git $Repo checkout -q -f main | Out-Null

# 13. INTEG-181: -Reds 581725cc2 was refused by the DryRun because its parent 301dc8983 is a merge of main into the branch, absent from main.
#     Rule: a red whose parent is a MERGE commit absent from main is accepted when its cherry-pick onto the base applies without conflict (simulated);
#     a real conflict is still refused (DryRun exit 1, file named) ; a non-merge parent absent from main stays refused (case 5b, integ-73a).
Git $Repo branch mbr main | Out-Null
CommitOn $Repo 'mbr' 'Script/mbr.as' "m1`n" | Out-Null
CommitOn $Repo 'main' 'Script/mainmove.as' 'mm' | Out-Null
Git $Repo checkout -q mbr | Out-Null
Git $Repo merge -q --no-ff --no-edit main | Out-Null
$MergeParent = (Git $Repo rev-parse HEAD | Out-String).Trim()
$MbRed = CommitOn $Repo 'mbr' 'Script/Tests/mb_test.as' 'mb'
Git $Repo branch mbr2 $MergeParent | Out-Null
$MbRedConflict = CommitOn $Repo 'mbr2' 'Script/mbr.as' "m1`nm2`n"
Git $Repo checkout -q -f main | Out-Null
$P = Run-Plan @('-Root', $Repo, '-Branch', 'integ-mb0', '-Reds', $MbRed, '-Greens', 'mbr', '-DryRun')
Check ($P.Code -eq 0) 'red whose parent is a merge absent from main, clean cherry-pick: DryRun exit 0 (was 1)' "code=$($P.Code) out=$($P.Out -join ' | ')"
Check (($P.Out -join ' ') -match $MergeParent.Substring(0, 7)) 'merge parent accepted: the DryRun names it' ($P.Out -join ' | ')
$P = Run-Plan @('-Root', $Repo, '-Branch', 'integ-mb0', '-Reds', $MbRedConflict, '-Greens', 'mbr', '-DryRun')
Check (($P.Code -eq 1) -and (($P.Out -join ' ') -match 'Script/mbr\.as')) 'red with a merge parent whose cherry-pick conflicts: DryRun still exit 1, the file named' "code=$($P.Code) out=$($P.Out -join ' | ')"
$R = Run-Real 'integ-mb1' $MbRed 'mbr'
Check ($R.Code -eq 0) 'red with a merge parent: the real run passes (cherry-pick applied, greens merged)' "code=$($R.Code) out=$($R.Text)"
Git $Repo checkout -q -f main | Out-Null

# 14. D1049 = A (SAURON-0918, prio:31): after a PASSING integration, integrate.ps1 calls jour_synthese.ps1 -Write : ONE `INTEG-N : <agents> -> <sha>, tests N/N`
#     line in the "Syntheses d'integration" section of the Jour ; agents = the `Agent:` trailers of the integrated commits ; the table lines are untouched ;
#     no Jour (a temp repo has none) = the integration still passes, the summary says SKIP ; a FAILING integration writes nothing.
function Run-RealJour([string]$Br, [string]$Greens, [string]$JourPath) {
  Git $Repo checkout -q -f main | Out-Null
  $Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo -Branch $Br -Greens $Greens -SkipBuildTests -NoGateTest -Jour $JourPath 2>&1 | ForEach-Object { "$_" })
  $Rc = $LASTEXITCODE
  $Sum = Join-Path $Repo "Docs\Integrate_$Br.txt"
  return @{ Code = $Rc; Text = ($Out -join "`n"); Summary = $(if (Test-Path $Sum) { Get-Content $Sum -Raw } else { '' }) }
}
Git $Repo branch jsbr main | Out-Null
Git $Repo checkout -q jsbr | Out-Null
Put $Repo 'Script/js.as' 'js'
Git $Repo add 'Script/js.as' | Out-Null
Git $Repo commit -q -m "change js`n`nAgent: JS-0900" | Out-Null
Git $Repo branch jsfail main | Out-Null
Git $Repo checkout -q jsfail | Out-Null
Put $Repo 'Tools/Fake/jsfail_test.ps1' "'FAIL always'`r`nexit 1`r`n"
Git $Repo add 'Tools/Fake/jsfail_test.ps1' | Out-Null
Git $Repo commit -q -m "change jsfail`n`nAgent: JS-0901" | Out-Null
Git $Repo checkout -q -f main | Out-Null
$JourBase = "# Auto_Journey : l'etat du jour`n`n## Agents du 2026-12-10`n`n| Agent | Worktree | Branche | Fin | Tache |`n|---|---|---|---|---|`n| JS-0900 | W | jsbr | - | t1 |`n`n## Bilan`n- rien`n"
$JourFile = Join-Path $Tmp 'Jour.md'
[IO.File]::WriteAllText($JourFile, $JourBase, (New-Object Text.UTF8Encoding $false))
$R = Run-RealJour 'integ-js1' 'jsbr' $JourFile
$JourTxt = [IO.File]::ReadAllText($JourFile)
$IntegSha = (Git $Repo rev-parse --short=7 'integ-js1' | Out-String).Trim()
Check ($R.Code -eq 0) 'D1049: a passing integration with -Jour : exit 0' "code=$($R.Code) out=$($R.Text)"
Check ($JourTxt -match '(?m)^## Syntheses d.integration\r?$' -and $JourTxt -match ('(?m)^integ-js1 : JS-0900 -> ' + [regex]::Escape($IntegSha) + ', tests \S+\r?$')) 'D1049: ONE synthesis line "integ-js1 : <Agent trailer> -> <sha of the integration>, tests N" is written in the Jour' $JourTxt
Check ($JourTxt.StartsWith($JourBase.TrimEnd())) 'D1049: the existing lines of the Jour (agent table) are untouched' $JourTxt
Check ($R.Summary -match 'jour synthese : .*integ-js1') 'D1049: the integrate summary names the synthesis line' $R.Summary
# a failing integration (its ps1 test stays red after the greens) writes no synthesis
$JourBefore = [IO.File]::ReadAllText($JourFile)
$R = Run-RealJour 'integ-js2' 'jsfail' $JourFile
Check (($R.Code -eq 1) -and ([IO.File]::ReadAllText($JourFile) -eq $JourBefore)) 'D1049: a FAILING integration writes no synthesis line' "code=$($R.Code) out=$($R.Text)"
# no Jour file : the integration still passes, the summary says SKIP
$R = Run-RealJour 'integ-js3' 'jsbr' (Join-Path $Tmp 'absent_Jour.md')
Check (($R.Code -eq 0) -and ($R.Summary -match 'jour synthese : SKIP') -and -not (Test-Path (Join-Path $Tmp 'absent_Jour.md'))) 'D1049: no Jour file : exit 0, summary "jour synthese : SKIP", nothing created' "code=$($R.Code) summary=$($R.Summary)"
Git $Repo checkout -q -f main | Out-Null
# 20. L27-2 (integ-41 stayed frozen on aa1bbfe): a green whose TIP is a "test seul" / stub commit (subject "Test..." naming red / rouge / stub / bouchon)
# is a red, not a green: the fix never landed on that branch. Refused with exit 3 (also in -DryRun) ; a real fix at the tip, or a plain
# "Test: more coverage" tip with no red marker, is accepted.
function CommitSubject([string]$Repo, [string]$Branch, [string]$Rel, [string]$Text, [string]$Subject) {
  Git $Repo checkout -q $Branch | Out-Null
  Put $Repo $Rel $Text
  Git $Repo add $Rel | Out-Null
  Git $Repo commit -q -m $Subject | Out-Null
  return (Git $Repo rev-parse HEAD | Out-String).Trim()
}
foreach ($B in 'tip-red', 'tip-stub', 'tip-fixed', 'tip-cover') { Git $Repo branch $B main | Out-Null }
CommitSubject $Repo 'tip-red' 'Script/Tests/tip_test.as' 't' 'Test (red): the Damned Lord has no generic hero ability' | Out-Null
CommitSubject $Repo 'tip-stub' 'Script/tipstub.as' 'STUB' 'Test: lobby label follows the language (stub returns an empty key, red)' | Out-Null
CommitSubject $Repo 'tip-fixed' 'Script/Tests/tipf_test.as' 't' 'Test (red): the label follows the language' | Out-Null
CommitSubject $Repo 'tip-fixed' 'Script/tipf.as' 'REAL' 'Label follows the language (green)' | Out-Null
CommitSubject $Repo 'tip-cover' 'Script/Tests/tipc_test.as' 't' 'Test: more coverage of the label table' | Out-Null
Git $Repo checkout -q -f main | Out-Null
$TipRed = Run-Plan @('-Root', $Repo, '-Branch', 'integ-tipred', '-Greens', 'tip-red', '-DryRun')
Check ($TipRed.Code -eq 3) 'L27-2: a green whose tip is "Test (red): ..." is refused (exit 3)' "code=$($TipRed.Code) out=$($TipRed.Out -join ' | ')"
Check (($TipRed.Out -join ' ') -match 'test seul' -and ($TipRed.Out -join ' ') -match 'tip-red') 'L27-2: the refusal names the branch and says "test seul"' ($TipRed.Out -join ' | ')
$TipStub = Run-Plan @('-Root', $Repo, '-Branch', 'integ-tipstub', '-Greens', 'tip-stub', '-DryRun')
Check ($TipStub.Code -eq 3) 'L27-2: a green whose tip is a stub commit ("Test: ... stub ... red") is refused too' "code=$($TipStub.Code)"
$TipFixed = Run-Plan @('-Root', $Repo, '-Branch', 'integ-tipfixed', '-Greens', 'tip-fixed', '-DryRun')
Check ($TipFixed.Code -eq 0) 'L27-2: a red then its fix: the tip is the fix, accepted' "code=$($TipFixed.Code) out=$($TipFixed.Out -join ' | ')"
$TipCover = Run-Plan @('-Root', $Repo, '-Branch', 'integ-tipcover', '-Greens', 'tip-cover', '-DryRun')
Check ($TipCover.Code -eq 0) 'L27-2: a plain "Test: more coverage" tip (no red marker) is accepted' "code=$($TipCover.Code) out=$($TipCover.Out -join ' | ')"
Git $Repo branch 'tip-seen' main | Out-Null
CommitSubject $Repo 'tip-seen' 'Script/Tests/tips_test.as' 't' 'Test: gallery marks read footprints (red seen on integ-118 11:38)' | Out-Null
Git $Repo checkout -q -f main | Out-Null
$TipSeen = Run-Plan @('-Root', $Repo, '-Branch', 'integ-tipseen', '-Greens', 'tip-seen', '-DryRun')
Check ($TipSeen.Code -eq 0) 'L27-2: a "Test: ... (red seen on ...)" tip (red already seen, fix in the branch history) is accepted' "code=$($TipSeen.Code) out=$($TipSeen.Out -join ' | ')"
# prio:315 (GALADRIEL-1813, celeborn-v5-1515: the branch was not replayed after its `git merge main`, only the integration checked it):
# a green whose TIP is the merge of main (nothing after it, no "replayed" in its message) is flagged WARN in the plan ; a merge followed by a commit,
# or a merge that says "replayed", is not ; so is a green that never merged main.
function Merge-MainInto([string]$Repo, [string]$Branch, [string]$Message) {
  Git $Repo checkout -q $Branch | Out-Null
  Git $Repo merge -q --no-ff -m $Message main | Out-Null
}
CommitOn $Repo 'main' 'Docs/rp_main.md' 'm' | Out-Null
foreach ($B in 'gmm', 'gmr', 'gmk') { Git $Repo branch $B main~1 | Out-Null; CommitOn $Repo $B "Script/$B.as" $B | Out-Null }
Merge-MainInto $Repo 'gmm' 'Merge main into gmm'
Merge-MainInto $Repo 'gmr' 'Merge main into gmr'
CommitOn $Repo 'gmr' 'Script/gmr_after.as' 'after' | Out-Null
Merge-MainInto $Repo 'gmk' 'Merge main into gmk, tests replayed after the merge'
Git $Repo checkout -q main | Out-Null
$RpBase = @('-Root', $Repo, '-Branch', 'integ-rp', '-DryRun')
$RpMm = Run-Plan ($RpBase + @('-Greens', 'gmm'))
Check (($RpMm.Code -eq 0) -and (@($RpMm.Out | Where-Object { $_ -match "WARN.*vert 'gmm'.*fusion de main.*rejou" }).Count -eq 1)) 'prio:315: green tip = merge of main, no replay proof : one WARN line naming the green, exit 0' "code=$($RpMm.Code) out=$($RpMm.Out -join ' | ')"
$RpMr = Run-Plan ($RpBase + @('-Greens', 'gmr'))
Check (($RpMr.Code -eq 0) -and (@($RpMr.Out | Where-Object { $_ -match 'WARN.*fusion de main' }).Count -eq 0)) 'prio:315: merge of main followed by a commit : no WARN' "code=$($RpMr.Code) out=$($RpMr.Out -join ' | ')"
$RpMk = Run-Plan ($RpBase + @('-Greens', 'gmk'))
Check (($RpMk.Code -eq 0) -and (@($RpMk.Out | Where-Object { $_ -match 'WARN.*fusion de main' }).Count -eq 0)) 'prio:315: merge of main whose message says "replayed" : no WARN' "code=$($RpMk.Code) out=$($RpMk.Out -join ' | ')"
$RpG1 = Run-Plan ($RpBase + @('-Greens', 'g1'))
Check (($RpG1.Code -eq 0) -and (@($RpG1.Out | Where-Object { $_ -match 'WARN.*fusion de main' }).Count -eq 0)) 'prio:315: green that never merged main : no WARN' "code=$($RpG1.Code) out=$($RpG1.Out -join ' | ')"
# the typical enonce (launch_agent.ps1) carries the reminder: replay the tests after `git merge main`, before the report
$RpDir = Join-Path $Tmp 'rp_enonce'
New-Item -ItemType Directory -Path $RpDir -Force | Out-Null
$RpJour = Join-Path $RpDir 'Auto_Journey_Jour.md'
[IO.File]::WriteAllText($RpJour, "## Agents du $(Get-Date -Format 'yyyy-MM-dd')`r`n`r`n| Agent | Worktree | Branche | Commits | Tache | C++ |`r`n")
$RpFv = Join-Path $RpDir 'feuvert.txt'; [IO.File]::WriteAllText($RpFv, 'test accord')
$RpOut = @(& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Here 'launch_agent.ps1') -Agent 'TEST-RP' -Root $Here -FeuVert $RpFv -Task 'tache' -JourFile $RpJour -EnonceDir $RpDir -Now '21:30' -NoGate)
$RpEnonce = $(if (Test-Path -LiteralPath (Join-Path $RpDir 'ENONCE-TEST-RP.txt')) { [IO.File]::ReadAllText((Join-Path $RpDir 'ENONCE-TEST-RP.txt')) } else { '' })
Check (($RpEnonce -match 'git merge main') -and ($RpEnonce -match 'rejoue') -and ($RpEnonce -match 'avant le rapport')) 'prio:315: the launch_agent.ps1 enonce says to replay the tests after git merge main, before the report' "out=$($RpOut -join ' | ') enonce=$RpEnonce"

Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
# 11. A known red does not block (FARAMIR-1055): Qc-Result of integrate.ps1, fed with the lines quick_check prints, read from the tool itself.
#     Bug seen (VAGUE1-0941): "red summary : aucune regression" matched 'REGRESSION' (-match is case-insensitive), so a known red was never Known:
#     integrate stopped at "FAIL (tests)" and skipped the parts net,build. Only a REGRESSION tag may block.
$ToolText = [IO.File]::ReadAllText($Tool)
$QcFn = [regex]::Match($ToolText, '(?s)function Qc-Result\(\$Run\) \{.*?\r?\n\}')
Check $QcFn.Success 'Qc-Result is found in integrate.ps1'
if ($QcFn.Success) {
  $SkipBuildTests = $false
  Invoke-Expression $QcFn.Value
  $KnownRun = @{ Code = 1; Out = @(
    'tests : FAIL (rouge connu depuis 2026-12-01 : rouge VOULU D1026 NecroTower)',
    '  [KO] all green (failed: HeroesOfLiberty.Angelscript.Test_LegionsNecropolisGrid)',
    'tests 2600/2601 : FAIL',
    'red summary : aucune regression (1 rouge(s) connu(s) : tests)') }
  $R = Qc-Result $KnownRun
  Check ([bool]$R.Ok) 'known red only (quick_check code 1, "red summary : aucune regression"): not blocking' ($KnownRun.Out -join ' | ')
  $RegRun = @{ Code = 1; Out = @(
    'tests : FAIL (REGRESSION : pas dans known_reds.txt)',
    '  [KO] all green (failed: HeroesOfLiberty.Some.NewTest)',
    'tests 2600/2601 : FAIL',
    'red summary : 1 regression(s) : tests ; 0 rouge(s) connu(s)') }
  $R = Qc-Result $RegRun
  Check (-not [bool]$R.Ok) 'a REGRESSION still blocks' ($RegRun.Out -join ' | ')
  $MixedRun = @{ Code = 1; Out = @(
    'tests : FAIL (rouge connu depuis 2026-12-01 : rouge VOULU)',
    'net : FAIL (REGRESSION : pas dans known_reds.txt)',
    'red summary : 1 regression(s) : net ; 1 rouge(s) connu(s) : tests') }
  $R = Qc-Result $MixedRun
  Check (-not [bool]$R.Ok) 'a known red AND a REGRESSION in the same run: blocks' ($MixedRun.Out -join ' | ')
  $GreenRun = @{ Code = 0; Out = @('tests 2601/2601 : PASS', 'quick_check : PASS') }
  $R = Qc-Result $GreenRun
  Check ([bool]$R.Ok) 'green run (code 0): ok'
  # FARAMIR-1121: the "tests rouges" row must not say "AUCUN rouge vu" when a known red (known_reds.txt) was seen.
  $LabelFn = [regex]::Match($ToolText, '(?s)function Get-RedsLabel\(\$Result\) \{.*?\r?\n\}')
  Check $LabelFn.Success 'Get-RedsLabel is found in integrate.ps1'
  if ($LabelFn.Success) {
    Invoke-Expression $LabelFn.Value
    $KnownLabel = Get-RedsLabel (Qc-Result $KnownRun)
    Check (($KnownLabel -notmatch 'AUCUN rouge vu') -and ($KnownLabel -match 'rouge connu') -and ($KnownLabel -match '^PASS')) 'known red only: the tests rouges row says a known red was seen, not AUCUN rouge vu' $KnownLabel
    $GreenLabel = Get-RedsLabel (Qc-Result $GreenRun)
    Check (($GreenLabel -match '^PASS : AUCUN rouge vu') -and ($GreenLabel -notmatch 'rouge connu')) 'green run: the row still warns AUCUN rouge vu' $GreenLabel
    $RegLabel = Get-RedsLabel (Qc-Result $RegRun)
    Check ($RegLabel -match '^FAIL attendu') 'a REGRESSION red: row stays FAIL attendu' $RegLabel
  }
}
# 21. AXE 9 (GALADRIEL-1801, INTEG-1230): main moved (docs commits) while the integration ran, so the gate Merge (preflight_merge.ps1 (1)) refused the
#     branch ("n'a pas les N dernier(s) commit(s) de main"). integrate.ps1 merges main into the integration branch JUST BEFORE the end (after the parts,
#     no rebuild) when main's new commits are DOCS ONLY ; a commit with code (Source / Script / Content / Tools / Config) is NOT merged (it needs a rebuild)
#     and the summary row "merge main docs" says why ; main already in the branch = SKIP. Runs on its own throwaway repo (main moves).
$Repo2 = Join-Path $Tmp 'wt2'
New-Item -ItemType Directory -Path $Repo2 -Force | Out-Null
Git $Repo2 init -q -b main | Out-Null
Git $Repo2 config user.name 'Test' | Out-Null
Git $Repo2 config user.email 'test@example.com' | Out-Null
Git $Repo2 config core.autocrlf false | Out-Null
Put $Repo2 'Script/a.as' 'a'
Put $Repo2 'Docs/Sujets/s.md' 'doc-v1'
Put $Repo2 '.gitignore' "Binaries/`n"
Git $Repo2 add -A | Out-Null
Git $Repo2 commit -q -m init | Out-Null
Git $Repo2 branch basebr main | Out-Null
Git $Repo2 branch gm1 main | Out-Null
CommitOn $Repo2 'gm1' 'Script/gm1.as' 'gm1' | Out-Null
function Run-RealMain([string]$Br, [string]$BaseBr) {
  Git $Repo2 checkout -q -f main | Out-Null
  $Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo2 -Branch $Br -Base $BaseBr -Greens gm1 -SkipBuildTests -NoGateTest -Jour (Join-Path $Tmp 'absent_Jour2.md') 2>&1 | ForEach-Object { "$_" })
  $Rc = $LASTEXITCODE
  $Sum = Join-Path $Repo2 "Docs\Integrate_$Br.txt"
  $Anc = $false
  Git $Repo2 merge-base --is-ancestor main $Br | Out-Null
  if ($LASTEXITCODE -eq 0) { $Anc = $true }
  return @{ Code = $Rc; Text = ($Out -join "`n"); Summary = $(if (Test-Path $Sum) { Get-Content $Sum -Raw } else { '' }); MainIn = $Anc }
}
# main already in the branch (nothing new since the base) : SKIP, exit 0
$R = Run-RealMain 'integ-m0' 'main'
Check (($R.Code -eq 0) -and $R.MainIn -and ($R.Summary -match 'merge main docs : SKIP')) 'AXE 9: main already in the integration branch : row "merge main docs : SKIP", exit 0' "code=$($R.Code) summary=$($R.Summary) out=$($R.Text)"
# main gets a DOCS-only commit after the base : merged (no rebuild), the new doc is in the branch, the green is still there
CommitOn $Repo2 'main' 'Docs/Sujets/s.md' 'doc-v2' | Out-Null
Git $Repo2 checkout -q -f main | Out-Null
$R = Run-RealMain 'integ-m1' 'basebr'
$DocInBranch = (Git $Repo2 show 'integ-m1:Docs/Sujets/s.md' | Out-String).Trim()
$GreenInBranch = (Git $Repo2 show 'integ-m1:Script/gm1.as' | Out-String).Trim()
Check (($R.Code -eq 0) -and $R.MainIn -and ($DocInBranch -eq 'doc-v2') -and ($GreenInBranch -eq 'gm1')) 'AXE 9: main moved by a docs-only commit : merged into the branch (preflight (1) no longer refuses), green kept' "code=$($R.Code) main-in=$($R.MainIn) doc=$DocInBranch green=$GreenInBranch out=$($R.Text)"
Check ($R.Summary -match 'merge main docs : PASS') 'AXE 9: the summary row says "merge main docs : PASS"' $R.Summary
# main then gets a commit WITH CODE : not merged (needs a rebuild), the row names the file, the integration still passes
CommitOn $Repo2 'main' 'Script/z.as' 'z' | Out-Null
Git $Repo2 checkout -q -f main | Out-Null
$R = Run-RealMain 'integ-m2' 'basebr'
Check (($R.Code -eq 0) -and (-not $R.MainIn) -and ($R.Summary -match 'merge main docs : SKIP .*Script/z\.as')) 'AXE 9: main moved by a commit with code : NOT merged, the row names the code file, exit 0' "code=$($R.Code) main-in=$($R.MainIn) summary=$($R.Summary)"
Git $Repo2 checkout -q -f main | Out-Null

# 22. GALADRIEL-1915 (prio:325, axe 25 de AXES-2026-12-19.md): after a binary change, integrate.ps1 replays session_gate -Phase Essay for each DONNABLE essay
#     fiche (essay_donnable.ps1 lists them from Retours\) ; a FAIL blocks the pass (exit 1, no merge main docs / jour synthese row) ; no donnable fiche or no
#     binary change = SKIP. -EssayGateScript / -RetoursDir are the test's fake gate and fixture folder (-SkipBuildTests alone never runs the gate).
$Repo3 = Join-Path $Tmp 'wt3'
New-Item -ItemType Directory -Path $Repo3 -Force | Out-Null
Git $Repo3 init -q -b main | Out-Null
Git $Repo3 config user.name 'Test' | Out-Null
Git $Repo3 config user.email 'test@example.com' | Out-Null
Git $Repo3 config core.autocrlf false | Out-Null
Put $Repo3 'Source/a.cpp' 'int a;'
Put $Repo3 '.gitignore' "Binaries/`n"
Git $Repo3 add -A | Out-Null
Git $Repo3 commit -q -m init | Out-Null
Git $Repo3 branch ge1 main | Out-Null
CommitOn $Repo3 'ge1' 'Source/b.cpp' 'int b;' | Out-Null
$Ret3 = Join-Path $Tmp 'Retours3'
$FakeGate = Join-Path $Tmp 'fake_gate.ps1'
$FakeCalls = Join-Path $Tmp 'fake_gate_calls.txt'
Put $Tmp 'fake_gate.ps1' "param([string]`$Phase, [string]`$Root, [string]`$Essay, [string]`$RetoursDir, [switch]`$ByBranch)`r`nAdd-Content -Path '$FakeCalls' -Value `"`$Phase|`$Essay|`$Root|ByBranch=`$ByBranch`"`r`nif (`$Essay -eq 'bad_scn') { 'PASS worktree propre'; 'FAIL E-bad_one.md : commande illisible'; exit 1 }`r`n'PASS tout va bien'; exit 0`r`n"
function Put-Fiche([string]$Name, [string]$Scn) {
  Put $Ret3 "E-$Name.md" "# [A ESSAYER] E-$Name : a donner`r`n`r`nSTATUT : VU A L ECRAN`r`nLancer UNE commande : ``powershell -ExecutionPolicy Bypass -File C:\wt\Tools\Scenarios\play.ps1 $Scn -Root C:\wt```r`n"
}
Put-Fiche 'good_one' 'good_scn'
Put $Ret3 'E-logic.md' "# [LOGIQUE SEULEMENT] E-logic : rien`r`n`r`nSTATUT : LOGIQUE SEULEMENT`r`nLancer UNE commande : ``powershell -ExecutionPolicy Bypass -File C:\wt\Tools\Scenarios\play.ps1 logic_scn -Root C:\wt```r`n"
function Run-Essay([string]$Br, [string[]]$Extra) {
  Git $Repo3 checkout -q -f main | Out-Null
  $Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Root $Repo3 -Branch $Br -Greens ge1 -SkipBuildTests -NoGateTest -Jour (Join-Path $Tmp 'absent_Jour3.md') @Extra 2>&1 | ForEach-Object { "$_" })
  $Rc = $LASTEXITCODE
  $Sum = Join-Path $Repo3 "Docs\Integrate_$Br.txt"
  return @{ Code = $Rc; Text = ($Out -join "`n"); Summary = $(if (Test-Path $Sum) { Get-Content $Sum -Raw } else { '' }) }
}
$R = Run-Essay 'integ-e1' @('-EssayGateScript', $FakeGate, '-RetoursDir', $Ret3)
$Calls = @(if (Test-Path $FakeCalls) { Get-Content $FakeCalls })
Check (($R.Code -eq 0) -and ($R.Summary -match 'gate essay : PASS.*good_scn')) 'prio:325: one donnable fiche, gate PASS : row "gate essay : PASS" names the scenario, exit 0' "code=$($R.Code) summary=$($R.Summary) out=$($R.Text)"
Check (($Calls.Count -eq 1) -and ($Calls[0] -match '^Essay\|good_scn\|')) 'prio:325: the gate is called once, -Phase Essay, for the donnable fiche only (not the LOGIQUE SEULEMENT one)' ($Calls -join ' ; ')
Check (($Calls.Count -eq 1) -and ($Calls[0] -like "*|$Repo3|*")) 'prio:325: the gate gets -Root = the integration worktree (the one that holds the new binary)' ($Calls -join ' ; ')
Check (($Calls.Count -eq 1) -and ($Calls[0] -like '*|ByBranch=True')) 'prio:8 (GLORFINDEL-1025t): the integration path passes -ByBranch to the essay gate (fiches belong to a branch, not to the worktree of their play.ps1 -Root)' ($Calls -join ' ; ')
Put-Fiche 'bad_one' 'bad_scn'
$R = Run-Essay 'integ-e2' @('-EssayGateScript', $FakeGate, '-RetoursDir', $Ret3)
Check (($R.Code -eq 1) -and ($R.Summary -match 'INTEGRATE integ-e2 : FAIL') -and ($R.Summary -match 'gate essay : FAIL.*bad_scn')) 'prio:325: a FAIL of the gate on one donnable fiche blocks the pass (exit 1, summary FAIL naming the scenario)' "code=$($R.Code) summary=$($R.Summary)"
Check (($R.Summary -notmatch 'merge main docs :') -and ($R.Summary -notmatch 'jour synthese :')) 'prio:325: a blocked pass writes no merge main docs / jour synthese row' $R.Summary
$R = Run-Essay 'integ-e3' @()
Check (($R.Code -eq 0) -and ($R.Summary -match 'gate essay : SKIP')) 'prio:325: -SkipBuildTests without a fake gate never runs the real gate : row "gate essay : SKIP"' "code=$($R.Code) summary=$($R.Summary)"
Git $Repo3 checkout -q -f main | Out-Null

Write-Output "integrate_test :$(if ($Fails) { "$Fails FAIL" } else { 'PASS' })"
if ($Fails) { exit 1 } else { exit 0 }
