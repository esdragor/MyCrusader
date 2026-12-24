# integrate.ps1 : script d'integration unique de la session principale (L19-9). ASCII seulement (pas de BOM a garder).
# Usage (une ligne) :
#   powershell -ExecutionPolicy Bypass -File <wt>\Tools\AutoJourney\integrate.ps1 -Root <worktree d'integration> -Branch <branche a creer depuis main, ou depuis -Base <branche> (HALDIR-0932c)> [-Reds sha1,sha2] [-Greens br1,br2] [-Parts net,build] [-DryRun]
# Deroule : branche neuve depuis main ; cherry-pick des rouges (commits "test seul") ; tests ps1 des rouges (chaque Tools/**/*_test.ps1 ajoute ou modifie
# par les rouges DOIT echouer, code <> 0, sinon FAIL "rouge non vu" ; INTEG-181) ; build (seulement si un .cpp / .h / .hpp / .inl / .cs a change
# dans les rouges) ; quick_check -Parts tests (les rouges DOIVENT y etre vus) ; remise a main (reset --hard du sha de main au depart : "verts depuis
# main, rouges retires", L20-6 ; les verts portent les memes commits, un bouchon de rouge remplace dans sa branche ne conflite plus) ; merge des verts (tips) un par un ; build (seulement si C++ dans
# un vert) ; tests ps1 des rouges + verts (chaque Tools/**/*_test.ps1 ajoute ou modifie par les rouges ou les verts DOIT passer, code 0) ;
# quick_check -Parts tests (doit etre vert) ; quick_check -Parts <Parts> ; resume court (10 lignes) imprime ET ecrit dans
# <Root>\Docs\Integrate_<Branch>.txt (sortie complete : Docs\Integrate_<Branch>.log).
# DLL (HALDIR-1127ar1) : un build sans C++ dans les rouges / verts n'est saute QUE si <Root>\Binaries\Win64\HOL_BuildSource.txt (ecrit par build.ps1)
# vaut l'empreinte du C++ de main (Tools\AutoJourney\build_source.ps1) ; sinon il est lance, raison dans le plan et le resume.
# Tables (GALADRIEL-1123pa, DIAG-1123a) : apres le merge des verts et avant leur build / tests, si Tools/Data/UnitTypes.csv, BuildingTypes.csv ou Technologies.csv a change sans que le .uasset
# correspondant ait ete regenere dans les verts, lance regen_tables.ps1, verifie son code, commite le .uasset ("Regen tables after merge") ; le resume dit "regen: lance / inutile / FAIL".
# -DryRun : imprime le plan (lignes "PLAN <n> <genre> : <commande>" ou "... : SKIP (<raison>)") sans rien creer ni lancer (lit seulement git) ;
# les lignes "PLAN <n> ps1" nomment les tests ps1 prevus. La simulation git applique chaque rouge par cherry-pick simule (merge-tree) sur la base.
# Tests ps1 (INTEG-181 : quick_check ne lance pas Tools/**/*_test.ps1, un rouge ps1 n'etait jamais vu) : lances comme gate_test / les tests d'outils,
# `powershell -NoProfile -ExecutionPolicy Bypass -File <test>` sans fenetre, verdict = code de sortie, plafond 900 s par test ; gate_test.ps1 exclu
# (lance detache, AXE 5). Le resume a deux lignes "ps1 rouges" / "ps1 verts" : tests lances, code de chacun.
# Parent d'un rouge (INTEG-181, -Reds 581725cc2 refuse : parent 301dc8983 = fusion de main dans la branche, absente de main) : un parent absent de main
# et hors de -Reds refuse le DryRun (integ-73a), SAUF un parent qui est un commit de FUSION quand le cherry-pick simule du rouge s'applique sans conflit.
# `powershell -File` passe une liste en UN SEUL argument ("a,b") : -Reds, -Greens et -Parts sont des chaines coupees aux virgules ici
# (piege du 2026-11-20 : "liste lue comme un seul nom"). -Parts est transmis tel quel a quick_check (qui coupe lui aussi).
# Codes : 0 PASS ; 1 FAIL (build, tests, ou compte 0/0 / aucun compte de tests lu, rouges comme verts) ; 2 conflit (etat laisse tel quel, fichiers en conflit imprimes) ; 3 usage / reference inconnue.
param(
  [string] $Root = '',
  [string] $Branch = '',
  [string] $Base = 'main',   # HALDIR-0932c : branche de depart (defaut main) ; une integration posee sur une branche pas encore fusionnee (integ-127...)
  [string] $Reds = '',
  [string] $Greens = '',
  [string] $Parts = 'net,build',
  [string] $AllowOpenQ = '',   # L32-5 : noms de fiches Q-*.md ouvertes que l'utilisateur laisse passer (liste a virgules)
  [string] $Jour = '',   # D1049 : Auto_Journey_Jour.md receiving the INTEG-N synthesis line after a PASS (default : the main copy's, found by the git common dir)
  [switch] $DryRun,
  [switch] $SkipBuildTests,  # RESERVE AU TEST (integrate_test.ps1) : saute build.ps1 et quick_check (etapes build / tests / parts), garde toute la partie git
  [switch] $NoGateTest,        # AXE 5 : sans lui, le gate_test complet est lance DETACHE apres la fusion des verts (Docs\GATETEST-<Branch>.txt)
  [string] $GateTestScript = '',   # RESERVE AU TEST : faux gate_test ; sans lui, -SkipBuildTests ne lance pas de gate_test
  [string] $RegenScript = '',   # RESERVE AU TEST : script de regen factice (sans lui, -SkipBuildTests saute aussi la regen : jamais d'editeur dans le test)
  [string] $EssayGateScript = '',   # RESERVE AU TEST : faux session_gate pour l'etape "gate essay" (sans lui, -SkipBuildTests saute cette etape)
  [string] $RetoursDir = ''   # RESERVE AU TEST : dossier Retours\ des fiches E-*.md (defaut : Retours\ de la copie principale)
)
$ErrorActionPreference = 'Continue'
if (-not $Root) { $Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path }
$Root = $Root.TrimEnd('\')
if (-not $Branch) { Write-Output 'integrate : ERROR -Branch est obligatoire'; exit 3 }
function Split-List([string] $Text) { return @($Text -split '[,;\s]+' | Where-Object { $_ }) }
function Git-Out { return @(& git.exe -C $Root @args 2>&1 | ForEach-Object { "$_" }) }
$RedList = Split-List $Reds
$GreenList = Split-List $Greens
$PartsText = (Split-List $Parts) -join ','
if (-not $PartsText) { $PartsText = 'net,build' }
$CppPattern = '\.(cpp|h|hpp|inl|cs)$'
# INTEG-181: PowerShell tests of the tools (quick_check never runs them). gate_test.ps1 is excluded: ~20 min, launched detached after the greens (AXE 5).
$Ps1TestPattern = '^Tools/.+_test\.ps1$'
$Ps1Excluded = @('Tools/AutoJourney/gate_test.ps1')
$Ps1TimeoutSec = 900
function Get-Ps1Tests([string[]] $Names) { return @($Names | ForEach-Object { "$_".Trim() } | Where-Object { ($_ -match $Ps1TestPattern) -and ($Ps1Excluded -notcontains $_) } | Select-Object -Unique) }

# References: each red is a commit, each green a branch / commit; the integration branch must be new.
$Bad = @()
foreach ($RedItem in $RedList) { Git-Out rev-parse --verify -q "$RedItem^{commit}" | Out-Null; if ($LASTEXITCODE -ne 0) { $Bad += "rouge '$RedItem'" } }
foreach ($GreenItem in $GreenList) { Git-Out rev-parse --verify -q "$GreenItem^{commit}" | Out-Null; if ($LASTEXITCODE -ne 0) { $Bad += "vert '$GreenItem'" } }
Git-Out rev-parse --verify -q "$Base^{commit}" | Out-Null; if ($LASTEXITCODE -ne 0) { $Bad += "base '$Base' (Root '$Root' n'est pas un depot git, ou la base n'existe pas ?)" }
Git-Out rev-parse --verify -q "refs/heads/$Branch" | Out-Null; if ($LASTEXITCODE -eq 0) { $Bad += "branche d'integration '$Branch' existe deja (il faut une branche NEUVE)" }
# L32-5 (2026-11-29, Pretre voie Foi fusionne sans reponse a sa Q) : un vert lie a une fiche Retours\Q-*.md ENCORE OUVERTE (titre "[... REPONDRE]") qui dit
# "ne pas fusionner" n'entre pas dans main (regle 3h de brief_commun.md). Fiches lues dans main (git show), liees par le nom de la branche. -AllowOpenQ <fiche.md> pour passer.
$AllowQ = Split-List $AllowOpenQ
$QFiles = @(Git-Out ls-tree --name-only $Base 'Retours/' | Where-Object { $_ -match '^Retours/Q-.*\.md$' })
foreach ($QFile in $QFiles) {
  $QName = Split-Path $QFile -Leaf
  if ($AllowQ -contains $QName) { continue }
  $QText = @(Git-Out show "${Base}:$QFile")
  if (-not $QText.Count -or $QText[0] -notmatch 'PONDRE\]') { continue }
  if (($QText -join ' ') -notmatch '(?i)ne pas fusionner') { continue }
  foreach ($GreenItem in $GreenList) {
    if (($QText -join ' ') -match ('(?<![\w/.-])' + [regex]::Escape($GreenItem) + '(?![\w-])')) { $Bad += "vert '$GreenItem' lie a la question ouverte Retours\$QName (B = ne pas fusionner) : reponds-y, ou -AllowOpenQ $QName" }
  }
}
# L27-2 (2026-11-24, integ-41 stayed frozen on aa1bbfe) : a green whose TIP is a "test seul" / stub commit (subject starting with "Test" and naming red / rouge /
# stub / bouchon) is a red, not a green: its fix never landed on the branch. Refused like an invalid reference (exit 3) ; pass such a commit in -Reds instead.
# A plain "Test: more coverage" tip (no red marker) and a tip that is the fix are accepted.
foreach ($GreenItem in $GreenList) {
  if ($Bad -match [regex]::Escape("vert '$GreenItem'")) { continue }
  $TipSubject = (@(Git-Out log -1 --format=%s "$GreenItem") -join ' ').Trim()
  # "red seen" / "rouge vu" / "red then green" say the red was SEEN and its fix is in the branch (integ-118, integ-193 tips): not a missing fix.
  if (($TipSubject -match '^Test') -and ($TipSubject -match '(?i)\b(red|rouge|stub|bouchon|test seul)\b') -and ($TipSubject -notmatch '(?i)(red seen|seen red|red then (green|its)|rouge vu|vu rouge)')) {
    $Bad += "vert '$GreenItem' : son tip est un commit 'test seul' / bouchon ('$TipSubject') : le correctif n'y est pas (L27-2) ; ajoute le correctif au tip, ou passe ce commit en -Reds"
  }
}
if ($Bad.Count) { Write-Output "integrate : ERROR reference inconnue ou invalide : $($Bad -join ' ; ')"; exit 3 }
# prio:315 (GALADRIEL-1813, celeborn-v5-1515: not replayed by its agent after `git merge main`, only this integration checked it): a green whose TIP is the
# merge of main (a 2nd parent already in $Base) with nothing after it, and no "replay" / "rejou" in that message, shows no replay of the agent's tests after the
# merge (agent_rules.md 15). WARN only (the integration runs the tests itself) ; a commit after the merge, or a message saying "replayed", silences it.
foreach ($GreenItem in $GreenList) {
  $GreenParents = @(Git-Out rev-parse "$GreenItem^@" | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^[0-9a-f]{40}$' })
  if ($GreenParents.Count -lt 2) { continue }
  $MergesMain = $false
  foreach ($GreenParent in ($GreenParents | Select-Object -Skip 1)) { Git-Out merge-base --is-ancestor $GreenParent $Base | Out-Null; if ($LASTEXITCODE -eq 0) { $MergesMain = $true } }
  if (-not $MergesMain) { continue }
  $GreenMsg = (@(Git-Out log -1 --format=%B "$GreenItem") -join ' ')
  if ($GreenMsg -match '(?i)(replay|rejou)') { continue }
  $GreenTip = (Git-Out rev-parse --short "$GreenItem^{commit}" | Select-Object -First 1).Trim()
  Write-Output "integrate : WARN vert '$GreenItem' : son tip $GreenTip est la fusion de main sans commit apres elle ni 'replayed' dans son message : rien ne montre que l'agent a rejoue ses tests apres git merge main (agent_rules.md 15, prio:315)"
}

# Does the change set touch C++ ?
$RedsCpp = $false
foreach ($RedItem in $RedList) { if (@(Git-Out diff-tree --no-commit-id --name-only -r $RedItem) -match $CppPattern) { $RedsCpp = $true } }
$GreensCpp = $false
foreach ($GreenItem in $GreenList) { if (@(Git-Out diff --name-only "$Base...$GreenItem") -match $CppPattern) { $GreensCpp = $true } }
# HALDIR-1127ar1 (integ-98-art, 2026-11-26: DLL of another branch, 2328 tests instead of 2330): without C++ in the reds / greens, a build is
# skipped ONLY when <Root>\Binaries\Win64\HOL_BuildSource.txt (written by build.ps1) equals the fingerprint of main's C++ (build_source.ps1).
. (Join-Path $PSScriptRoot 'build_source.ps1')
function Get-BuildDecision([bool] $HasCpp, [string] $Where, [bool] $RedsBuilt = $false) {
  # @{ Skip = reason to skip, or '' ; Why = reason to build when it is not the C++ of the change set }
  if ($HasCpp) { return @{ Skip = ''; Why = '' } }
  if ($RedsBuilt) { return @{ Skip = ''; Why = "le build des rouges (C++) laisse une DLL qui n'est pas le C++ de main" } }
  $Problem = Get-DllSourceProblem $Root $Base
  if ($Problem) { return @{ Skip = ''; Why = $Problem } }
  return @{ Skip = "pas de C++ (.cpp/.h) dans les $Where, DLL du worktree = C++ de main (empreinte $(Get-SourceFingerprint $Root $Base))"; Why = '' }
}
$DllProblem = Get-DllSourceProblem $Root $Base

# Tables: a CSV of Tools/Data and the .uasset that regen_tables.ps1 builds from it (make_unit_types.py / make_building_types.py / make_technologies.py).
$Tables = @(
  @{ Csv = 'Tools/Data/UnitTypes.csv'; Asset = 'Content/Units/UnitTypes.uasset' },
  @{ Csv = 'Tools/Data/BuildingTypes.csv'; Asset = 'Content/Buildings/BuildingTypes.uasset' },
  @{ Csv = 'Tools/Data/Technologies.csv'; Asset = 'Content/Technologies/Technologies.uasset' }
)
function Get-TableAssets { return @($Tables | ForEach-Object { $_.Asset }) }
function Get-RegenNeed([string[]] $Changed) {
  $Need = @()
  foreach ($Table in $Tables) { if (($Changed -contains $Table.Csv) -and -not ($Changed -contains $Table.Asset)) { $Need += $Table.Csv } }
  return $Need
}
# SAURON-1255 (axis 3 of 2026-12-11: BuildingTypes conflicts = 2 FAIL at the Close gate): two greens that each ADD rows to Tools/Data/BuildingTypes.csv conflict
# at the merge (adjacent lines). A conflict whose files are ONLY table .uasset and/or this CSV is resolved by the UNION of the lines (git merge-file --union) ;
# the .uasset goes by ours and the regen rebuilds it from the merged CSV. A key (first column) on two lines that are not the same line = both greens changed the
# same row = no union, the merge stops. A stale copy of a row the other green modified (the base line) is dropped, an identical added row is kept once.
$UnionCsv = 'Tools/Data/BuildingTypes.csv'
$UnionAsset = 'Content/Buildings/BuildingTypes.uasset'
function Merge-CsvUnion([string] $OursSpec, [string] $BaseSpec, [string] $TheirsSpec) {
  # Specs are git blob specs (":2:path", "<rev>:path"). Returns @{ Ok; Bytes; Dups } ; Dups = keys kept twice with different lines (or the error text when not Ok).
  $Dir = Join-Path ([IO.Path]::GetTempPath()) ('sauron-union-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
  New-Item -ItemType Directory -Path $Dir -Force | Out-Null
  try {
    foreach ($Pair in @(@('o', $OursSpec), @('b', $BaseSpec), @('t', $TheirsSpec))) {
      $File = Join-Path $Dir $Pair[0]
      & cmd.exe /c "git.exe -C `"$Root`" show `"$($Pair[1])`" > `"$File`" 2>nul" | Out-Null
      if (-not (Test-Path -LiteralPath $File)) { [IO.File]::WriteAllBytes($File, [byte[]]@()) }
    }
    $Merged = Join-Path $Dir 'm'
    & cmd.exe /c "git.exe -C `"$Root`" merge-file --union -p `"$Dir\o`" `"$Dir\b`" `"$Dir\t`" > `"$Merged`" 2>nul" | Out-Null
    if (($LASTEXITCODE -gt 127) -or ($LASTEXITCODE -lt 0)) { return @{ Ok = $false; Bytes = @(); Dups = @("git merge-file a echoue (code $LASTEXITCODE)") } }
    $BaseLine = @{}
    foreach ($Line in @([IO.File]::ReadAllText((Join-Path $Dir 'b')) -split "\r?\n")) { if ($Line) { $BaseLine[($Line -split ',', 2)[0]] = $Line } }
    $Text = [IO.File]::ReadAllText($Merged)
    $Eol = $(if ($Text.Contains("`r`n")) { "`r`n" } else { "`n" })
    $Kept = New-Object System.Collections.ArrayList
    $Dups = @()
    $Seen = @{}
    foreach ($Line in @($Text -split "\r?\n")) {
      if (-not $Line) { continue }
      $Key = ($Line -split ',', 2)[0]
      if (-not $Seen.ContainsKey($Key)) { $Seen[$Key] = New-Object System.Collections.ArrayList }
      if ($Seen[$Key] -contains $Line) { continue }   # same line twice: keep one
      [void] $Seen[$Key].Add($Line)
      [void] $Kept.Add(@($Key, $Line))
    }
    $Out = @()
    foreach ($Item in $Kept) {
      $Same = @($Seen[$Item[0]])
      if ($Same.Count -eq 1) { $Out += $Item[1]; continue }
      $NonBase = @($Same | Where-Object { $_ -ne $BaseLine[$Item[0]] })
      if ($NonBase.Count -eq 1) { if ($Item[1] -eq $NonBase[0]) { $Out += $Item[1] }; continue }   # one side modified the row, the other kept the base line
      if ($Dups -notcontains $Item[0]) { $Dups += $Item[0] }
    }
    $Final = ($Out -join $Eol) + $Eol
    return @{ Ok = $true; Bytes = [Text.UTF8Encoding]::new($false).GetBytes($Final); Dups = $Dups }
  } finally { Remove-Item -LiteralPath $Dir -Recurse -Force -ErrorAction SilentlyContinue }
}
$GreensChanged = @()
foreach ($GreenItem in $GreenList) { $GreensChanged += @(Git-Out diff --name-only "$Base...$GreenItem") }
$RegenNeed = @(Get-RegenNeed $GreensChanged)
# ps1 tests added / modified (not deleted) by the reds (must fail after their cherry-pick), then by reds + greens (must pass after the merge of the greens).
$RedPs1Names = @()
foreach ($RedItem in $RedList) { $RedPs1Names += @(Git-Out diff-tree --no-commit-id --name-only -r --diff-filter=ACMR $RedItem) }
$RedPs1 = @(Get-Ps1Tests $RedPs1Names)
$GreenPs1Names = @($RedPs1)
foreach ($GreenItem in $GreenList) { $GreenPs1Names += @(Git-Out diff --name-only --diff-filter=ACMR "$Base...$GreenItem") }
$GreenPs1 = @(Get-Ps1Tests $GreenPs1Names)
if (-not $RegenScript) { $RegenScript = Join-Path $Root 'Tools\AutoJourney\regen_tables.ps1' }
$RegenGiven = $PSBoundParameters.ContainsKey('RegenScript')
# AXE 5 (HALDIR-1329a): the full gate_test (~20 min) outlives an agent's hard stop: launched DETACHED after the merge of the greens, result in Docs\GATETEST-<Branch>.txt.
if (-not $GateTestScript) { $GateTestScript = Join-Path $Root 'Tools\AutoJourney\gate_test.ps1' }
$GateWanted = [bool]($GreenList.Count -and -not $NoGateTest -and ($PSBoundParameters.ContainsKey('GateTestScript') -or -not $SkipBuildTests))
$GateFile = Join-Path $Root "Docs\GATETEST-$Branch.txt"

$PS = 'powershell -NoProfile -ExecutionPolicy Bypass -File'
$RegenCmd = "$PS $RegenScript -Root $Root"
$BuildCmd = "$PS $Root\Tools\build.ps1 -Root $Root -LiveCoding=0 -Wait -Priority merge"
$QcCmd = "$PS $Root\Tools\Tests\quick_check.ps1"
$SummaryPath = Join-Path $Root "Docs\Integrate_$Branch.txt"
$LogPath = Join-Path $Root "Docs\Integrate_$Branch.log"

# The plan: one record per step. Kind is what the summary and the test read; Skip is the reason, or '' when the step runs.
$Plan = New-Object System.Collections.ArrayList
function Add-Step([string] $Kind, [string] $Text, [string] $Skip = '', [scriptblock] $Action = $null, [string] $Why = '') {
  if ($SkipBuildTests -and -not $Skip -and ($Kind -in 'build', 'tests', 'parts')) { $Skip = '-SkipBuildTests (reserve au test)' }
  [void] $Plan.Add([pscustomobject]@{ Kind = $Kind; Text = $Text; Skip = $Skip; Action = $Action; Why = $Why })
}
Add-Step 'branch' "git -C $Root switch -c $Branch $Base"
if ($RedList.Count) { foreach ($RedItem in $RedList) { Add-Step 'red' "git -C $Root cherry-pick $RedItem" } }
else { Add-Step 'red' 'cherry-pick' 'pas de rouge' }
Add-Step 'ps1' "rouges, chacun DOIT echouer : $($RedPs1 -join ', ')" $(if (-not $RedList.Count) { 'pas de rouge' } elseif (-not $RedPs1.Count) { 'aucun Tools/**/*_test.ps1 ajoute ou modifie par les rouges' } else { '' })
$RedBuild = $(if ($RedList.Count) { Get-BuildDecision $RedsCpp 'rouges' } else { @{ Skip = 'pas de rouge'; Why = '' } })
Add-Step 'build' $BuildCmd $RedBuild.Skip $null $RedBuild.Why
Add-Step 'tests' "$QcCmd -Parts tests" $(if ($RedList.Count) { '' } else { 'pas de rouge' })
# L20-6: the reds only served to see the tests fail; the greens carry the same commits (a red may hold a stub that a later commit of its own
# branch replaces -> conflict if the cherry-picks stay). The integration branch holds only what this script created: back to main, then the greens.
$MainSha = (Git-Out rev-parse "$Base^{commit}" | Select-Object -First 1).Trim()
Add-Step 'reset' "git -C $Root reset --hard $MainSha" $(if ($RedList.Count) { '' } else { 'pas de rouge' })
if ($GreenList.Count) { foreach ($GreenItem in $GreenList) { Add-Step 'green' "git -C $Root merge --no-ff --no-edit $GreenItem" } }
else { Add-Step 'green' 'merge' 'pas de vert' }
$RegenSkip = $(if (-not $GreenList.Count) { 'pas de vert' } elseif ($SkipBuildTests -and -not $RegenGiven) { '-SkipBuildTests (reserve au test)' } elseif (-not $RegenNeed.Count) { 'aucun CSV de table change sans son .uasset dans les verts' } else { '' })
$GreenBuild = $(if ($GreenList.Count) { Get-BuildDecision $GreensCpp 'verts' ($RedList.Count -and $RedsCpp) } else { @{ Skip = 'pas de vert'; Why = '' } })
# HALDIR-1128f (integ-118: regen FAIL in 24 s on a stale DLL): a green with C++ means the DLL is stale, and the regen starts the editor, which must compile the
# scripts against the new C++ : build first, regen after. Without C++ in the greens the order is unchanged (regen, then the build decision).
if ($GreensCpp) { Add-Step 'build' $BuildCmd $GreenBuild.Skip $null $GreenBuild.Why; Add-Step 'regen' $RegenCmd $RegenSkip }
else { Add-Step 'regen' $RegenCmd $RegenSkip; Add-Step 'build' $BuildCmd $GreenBuild.Skip $null $GreenBuild.Why }
Add-Step 'ps1' "rouges + verts, chacun DOIT passer : $($GreenPs1 -join ', ')" $(if (-not $GreenList.Count) { 'pas de vert' } elseif (-not $GreenPs1.Count) { 'aucun Tools/**/*_test.ps1 ajoute ou modifie par les rouges ou les verts' } else { '' })
Add-Step 'tests' "$QcCmd -Parts tests"
Add-Step 'parts' "$QcCmd -Parts $PartsText"
Add-Step 'summary' "ecrit $SummaryPath"

if ($DryRun) {
  $Number = 0
  foreach ($Step in $Plan) {
    $Number++
    if ($Step.Skip) { Write-Output "PLAN $Number $($Step.Kind) : SKIP ($($Step.Skip))" } else { Write-Output "PLAN $Number $($Step.Kind) : $($Step.Text)$(if ($Step.Why) { " (raison : $($Step.Why))" })" }
  }
  # L27-1 (2026-11-24): the DryRun SIMULATES the git part with `git merge-tree --write-tree` (no worktree, no index, no branch touched; only unreachable
  # objects are written) so a doomed integration fails in seconds, not after a 564 s build (integ-73a) or a 442 s test run (integ-72).
  $SimFail = @()
  $SimNotes = @()
  function Get-SimConflictFiles([string[]] $SimOut) {
    # git merge-tree --write-tree --name-only: line 1 = tree, then the conflicted files, a blank line, then the messages
    $Trimmed = @($SimOut | ForEach-Object { "$_".Trim() })
    $Blank = [array]::IndexOf($Trimmed, '')
    if ($Blank -gt 0) { return @($Trimmed[1..($Blank - 1)] | Where-Object { $_ }) }
    return @($Trimmed | Select-Object -Skip 1 | Where-Object { $_ } | Select-Object -First 8)
  }
  $RedShas = @($RedList | ForEach-Object { (Git-Out rev-parse "$_^{commit}" | Select-Object -First 1).Trim() })
  $SimRedCur = $MainSha
  foreach ($RedSha in $RedShas) {
    $RedShort = $RedSha.Substring(0, 7)
    $RedParents = @(Git-Out rev-parse "$RedSha^@" | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^[0-9a-f]{40}$' })
    # (a) a cherry-picked red needs its parent in main or in the list of reds (integ-73a: red b465fd7, parent fad4af7 absent -> build FAIL).
    #     INTEG-181 (-Reds 581725cc2, parent 301dc8983 = merge of main into the branch): a MERGE parent absent from main is accepted when the simulated
    #     cherry-pick below applies without conflict ; a non-merge parent absent from main is still refused.
    $MergeMissing = @()
    foreach ($ParentSha in $RedParents) {
      Git-Out merge-base --is-ancestor $ParentSha $MainSha | Out-Null
      if ($LASTEXITCODE -eq 0 -or ($RedShas -contains $ParentSha)) { continue }
      if (@(Git-Out rev-parse "$ParentSha^@" | Where-Object { "$_".Trim() -match '^[0-9a-f]{40}$' }).Count -ge 2) { $MergeMissing += $ParentSha; continue }
      $SimFail += "rouge $RedShort : son parent $($ParentSha.Substring(0, 7)) n'est ni dans main ni dans la liste des rouges (ajoute-le a -Reds ou fusionne-le dans main)"
    }
    $MergeText = $(if ($MergeMissing.Count) { " (parent de fusion $(($MergeMissing | ForEach-Object { $_.Substring(0, 7) }) -join ',') absent de main)" } else { '' })
    # (a2) the cherry-pick itself, simulated on the base + the reds before it (merge-base = the red's parent, like git cherry-pick)
    if ($RedParents.Count -ne 1) { continue }
    $SimOut = @(Git-Out merge-tree --write-tree --name-only "--merge-base=$($RedParents[0])" $SimRedCur $RedSha)
    $SimCode = $LASTEXITCODE
    if ($SimCode -eq 0) {
      $SimRedCur = (Git-Out -c user.name=integrate-dryrun -c user.email=integrate-dryrun@localhost commit-tree $SimOut[0].Trim() -p $SimRedCur -m 'integrate -DryRun red simulation' | Select-Object -First 1).Trim()
      if ($MergeMissing.Count) { $SimNotes += "rouge $RedShort$MergeText : cherry-pick simule sans conflit sur $Base : accepte" }
    } elseif ($SimCode -eq 1) {
      $SimFail += "rouge $RedShort$MergeText : cherry-pick en conflit sur $Base : $((Get-SimConflictFiles $SimOut) -join ', ')"
    } else { $SimFail += "rouge $RedShort : git merge-tree (cherry-pick simule) a echoue (code $SimCode) : $($SimOut -join ' | ')" }
  }
  # (b) the greens merge one after the other from main (the reds are dropped before, L20-6): a conflict between two greens is found here (integ-72)
  $SimCur = $MainSha
  $SimOurs = @()
  $SimUnions = @()
  foreach ($GreenItem in $GreenList) {
    $GreenSha = (Git-Out rev-parse "$GreenItem^{commit}" | Select-Object -First 1).Trim()
    $SimOut = @(Git-Out merge-tree --write-tree --name-only $SimCur $GreenSha)
    $SimCode = $LASTEXITCODE
    if ($SimCode -eq 0) {
      $SimCur = (Git-Out -c user.name=integrate-dryrun -c user.email=integrate-dryrun@localhost commit-tree $SimOut[0].Trim() -p $SimCur -p $GreenSha -m 'integrate -DryRun simulation' | Select-Object -First 1).Trim()
    } elseif ($SimCode -eq 1) {
      $SimFiles = @(Get-SimConflictFiles $SimOut)
      # L31-5 (HALDIR-1329a): a conflict on table .uasset ONLY is not a failure: the real run resolves it by ours and the regen rebuilds the asset.
      $SimNonTable = @($SimFiles | Where-Object { ((Get-TableAssets) -notcontains $_) -and ($_ -ne $UnionCsv) })
      if ($SimFiles.Count -and -not $SimNonTable.Count) {
        if ($SimFiles -contains $UnionCsv) {
          # SAURON-1255: same union as the real run (base = merge-base of the merged side and the green) ; a row changed by both greens fails here
          $SimBase = (Git-Out merge-base $SimCur $GreenSha | Select-Object -First 1).Trim()
          $SimUnion = Merge-CsvUnion "${SimCur}:$UnionCsv" "${SimBase}:$UnionCsv" "${GreenSha}:$UnionCsv"
          if (-not $SimUnion.Ok -or $SimUnion.Dups.Count) { $SimFail += "vert '$GreenItem' : $UnionCsv, pas d'union possible, cle(s) en double (les deux verts changent la meme ligne) : $($SimUnion.Dups -join ', ')"; break }
          $SimUnions += $UnionCsv
        }
        $SimOurs += @($SimFiles | Where-Object { $_ -ne $UnionCsv })
        $SimCur = (Git-Out -c user.name=integrate-dryrun -c user.email=integrate-dryrun@localhost commit-tree $SimOut[0].Trim() -p $SimCur -p $GreenSha -m 'integrate -DryRun simulation (ours)' | Select-Object -First 1).Trim()
        continue
      }
      $SimFail += "vert '$GreenItem' en conflit avec main + les verts precedents ($($GreenList -join ',')) : $($SimFiles -join ', ')"
      break
    } else { $SimFail += "vert '$GreenItem' : git merge-tree a echoue (code $SimCode) : $($SimOut -join ' | ')"; break }
  }
  Write-Output "integrate : DryRun (rien cree, rien lance) ; rouges=$($RedList.Count) verts=$($GreenList.Count) C++ rouges=$RedsCpp verts=$GreensCpp ; DLL : $(if ($DllProblem) { $DllProblem } else { 'C++ de main' })"
  foreach ($Line in $SimNotes) { Write-Output "integrate : DryRun : $Line" }
  if ($SimFail.Count) { foreach ($Line in $SimFail) { Write-Output "integrate : DRYRUN FAIL : $Line" }; exit 1 }
  if ($GateWanted) { Write-Output "integrate : gate_test detache apres la fusion des verts : $GateTestScript -> $GateFile (-NoGateTest pour ne pas le lancer)" }
  if ($SimOurs.Count) { Write-Output "integrate : DryRun : conflit .uasset de table resolu par ours ($(($SimOurs | Select-Object -Unique) -join ', ')) : le .uasset est regenere depuis le CSV apres le build (L31-5)" }
  if ($SimUnions.Count) { Write-Output "integrate : DryRun : conflit $UnionCsv resolu par union des lignes ; le .uasset est regenere depuis le CSV apres le build (SAURON-1255)" }
  Write-Output 'integrate : DryRun simulation git : PASS (rouges appliques sans conflit, parents presents ou fusions acceptees ; verts sans conflit)'
  exit 0
}

# ---------------------------------------------------------------- real run
if (-not (Test-Path (Join-Path $Root 'Docs'))) { New-Item -ItemType Directory -Path (Join-Path $Root 'Docs') -Force | Out-Null }
Set-Content -Path $LogPath -Value "integrate $Branch $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -Encoding ASCII
$Started = Get-Date
$Rows = [ordered]@{}        # stage -> text of the summary line
$RedsSeen = @()
$RedsNote = ''
$RegenNote = ''   # "lance" / "inutile" / "FAIL", appended to the merge verts line of the summary
function Log([string] $Line) { Write-Output $Line; Add-Content -Path $LogPath -Value $Line -Encoding ASCII }
function Run-Native([string] $Command) {
  # Runs one command line, mirrors the output to the log, returns @{ Code; Out }.
  $Collected = New-Object System.Collections.ArrayList
  if ($SkipBuildTests -and ($Command -match 'build\.ps1|quick_check\.ps1')) { Add-Content -Path $LogPath -Value "SKIP (-SkipBuildTests) $Command" -Encoding ASCII; return @{ Code = 0; Out = @('SKIP (-SkipBuildTests)') } }
  & cmd.exe /c "$Command 2>&1" | ForEach-Object { [void] $Collected.Add("$_"); Add-Content -Path $LogPath -Value "$_" -Encoding ASCII }
  return @{ Code = $LASTEXITCODE; Out = @($Collected) }
}
function Write-Summary([string] $Verdict) {
  $Lines = @("INTEGRATE $Branch : $Verdict ($([int]((Get-Date) - $Started).TotalSeconds) s, $(Get-Date -Format 'yyyy-MM-dd HH:mm'))")
  foreach ($Key in 'branche+rouges', 'ps1 rouges', 'build rouges', 'tests rouges', 'remise a main', 'merge verts', 'build verts', 'ps1 verts', 'tests verts', "parts $PartsText") {
    $Value = $(if ($Rows.Contains($Key)) { $Rows[$Key] } else { 'NON LANCE' })
    if (($Key -eq 'merge verts') -and $RegenNote) { $Value += " ; regen: $RegenNote" }
    $Lines += "  $Key : $Value"
  }
  if ($Rows.Contains('gate essay')) { $Lines += "  gate essay : $($Rows['gate essay'])" }
  if ($Rows.Contains('merge main docs')) { $Lines += "  merge main docs : $($Rows['merge main docs'])" }
  if ($Rows.Contains('jour synthese')) { $Lines += "  jour synthese : $($Rows['jour synthese'])" }
  $Lines += "  rouges vus : $(if ($RedsSeen.Count) { $RedsSeen -join ', ' } else { if ($RedsNote) { $RedsNote } else { 'aucun' } }) ; sortie complete : Docs\Integrate_$Branch.log"
  Set-Content -Path $SummaryPath -Value $Lines -Encoding ASCII
  $Lines | ForEach-Object { Write-Output $_ }
}
function Stop-Conflict([string] $Where) {
  $Files = @(Git-Out diff --name-only --diff-filter=U)
  Log "integrate : CONFLIT pendant $Where ; etat laisse tel quel. Fichiers en conflit :"
  $Files | ForEach-Object { Log "  $_" }
  $Rows['conflit'] = "$Where : $($Files -join ', ')"
  Write-Summary 'FAIL (conflit)'
  exit 2
}
function Stage-Time([datetime] $Since) { return "$([int]((Get-Date) - $Since).TotalSeconds) s" }
function Qc-Result($Run) {
  $Text = $Run.Out -join "`n"
  $Count = ''
  if ($Text -match 'tests (\d+)/(\d+) : (PASS|FAIL)') { $Count = "$($Matches[1])/$($Matches[2]) tests" }
  $Names = @()
  if ($Text -match 'all green \(failed: ([^)]*)\)') { $Names = @($Matches[1] -split ',\s*' | Where-Object { $_ }) }
  # FARAMIR-1055 (VAGUE1-0941): a known red (Tools\Tests\known_reds.txt) must not block, only a REGRESSION does. -match is case-insensitive: the plain
  # 'REGRESSION' also matched the line "red summary : aucune regression", so a known red was never Known and the parts net,build were skipped.
  # quick_check tags a failed part "(rouge connu depuis ...)" or "(REGRESSION : pas dans known_reds.txt)" and ends with "red summary : <N> regression(s)".
  $Known = ($Text -match '\(rouge connu depuis') -and ($Text -cnotmatch '\(REGRESSION : ') -and ($Text -notmatch 'red summary : [1-9]\d* regression')
  # 0/0 (a script did not compile: "scripts compiled" KO) or no count read at all = no test ran: never a verdict (integ-50, 2026-11-22).
  $NoTests = $true
  if ($Text -match 'tests (\d+)/(\d+) : (PASS|FAIL)') { $NoTests = ([int]$Matches[2] -eq 0) }
  $KoLines = @($Run.Out | Where-Object { ($_ -match 'scripts compiled') -or (($_ -match '\.as') -and ($_ -match '\[KO\]|error')) } | ForEach-Object { $_.Trim() } | Select-Object -First 3)
  $Ko = ($KoLines | ForEach-Object { if ($_.Length -gt 400) { $_.Substring(0, 400) } else { $_ } }) -join ' | '
  return @{ Ok = ($Run.Code -eq 0) -or $Known; Known = ($Known -and ($Run.Code -ne 0)); Count = $Count; Names = $Names; NoTests = ($NoTests -and -not $SkipBuildTests); Ko = $Ko }
}

# Label of the "tests rouges" row (FARAMIR-1121): a known red (known_reds.txt) alone is not "no red seen".
function Get-RedsLabel($Result) {
  if ($Result.Known) { return 'PASS : rouge connu seul vu (known_reds.txt), aucune regression' }
  return $(if ($Result.Ok) { 'PASS : AUCUN rouge vu (les rouges sont-ils de vrais rouges ?)' } else { 'FAIL attendu' })
}

# INTEG-181: one ps1 test, run like gate_test runs the tool tests (powershell -File, verdict = exit code), with no window and a ceiling of $Ps1TimeoutSec s.
function Run-Ps1Test([string] $Rel) {
  $Full = Join-Path $Root ($Rel -replace '/', '\')
  if (-not (Test-Path -LiteralPath $Full -PathType Leaf)) { return [pscustomobject]@{ File = $Rel; Code = 'absent'; Last = '' } }
  $OutFile = [IO.Path]::GetTempFileName()
  $Psi = New-Object System.Diagnostics.ProcessStartInfo
  $Psi.FileName = 'cmd.exe'
  $Psi.Arguments = "/c powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$Full`" > `"$OutFile`" 2>&1"
  $Psi.UseShellExecute = $false
  $Psi.CreateNoWindow = $true
  $Psi.WorkingDirectory = $Root
  $Proc = [System.Diagnostics.Process]::Start($Psi)
  if ($Proc.WaitForExit($Ps1TimeoutSec * 1000)) { $Proc.WaitForExit(); $Code = "$($Proc.ExitCode)" }
  else { & taskkill.exe /PID $Proc.Id /T /F 2>&1 | Out-Null; $Code = "timeout $Ps1TimeoutSec s" }
  $Lines = @(Get-Content -LiteralPath $OutFile -ErrorAction SilentlyContinue)
  Remove-Item -LiteralPath $OutFile -Force -ErrorAction SilentlyContinue
  Add-Content -Path $LogPath -Value (@("--- test ps1 $Rel (code $Code)") + $Lines) -Encoding ASCII
  $Last = "$(@($Lines | Where-Object { "$_".Trim() }) | Select-Object -Last 1)".Trim()
  if ($Last.Length -gt 120) { $Last = $Last.Substring(0, 120) }
  return [pscustomobject]@{ File = $Rel; Code = $Code; Last = $Last }
}
function Get-Ps1Skip([int] $Index) { return @($Plan | Where-Object { $_.Kind -eq 'ps1' })[$Index].Skip }

# 1. Branch + reds.
$T0 = Get-Date
$Out = Git-Out switch -c $Branch $Base
if ($LASTEXITCODE -ne 0) { Log "integrate : ERROR switch -c : $($Out -join ' ')"; Write-Summary 'FAIL (branche)'; exit 3 }
$Picked = 0
foreach ($RedItem in $RedList) {
  $Out = Git-Out cherry-pick $RedItem
  Add-Content -Path $LogPath -Value ($Out -join "`n") -Encoding ASCII
  if ($LASTEXITCODE -ne 0) { Stop-Conflict "cherry-pick $RedItem" }
  $Picked++
}
$Rows['branche+rouges'] = "PASS ($Picked cherry-pick, $(Stage-Time $T0))"
Log "integrate : branche $Branch creee, $Picked rouge(s) appliques"

# 1b. ps1 tests of the reds (INTEG-181): each one MUST fail on main + reds, else the red is not a red ("rouge non vu").
if ($RedList.Count -and $RedPs1.Count) {
  $Since = Get-Date
  Log "integrate : tests ps1 des rouges (chacun doit echouer) : $($RedPs1 -join ', ') ..."
  $Ps1Res = @($RedPs1 | ForEach-Object { Run-Ps1Test $_ })
  $Desc = ($Ps1Res | ForEach-Object { "$($_.File) (code $($_.Code))" }) -join ', '
  $NotSeen = @($Ps1Res | Where-Object { $_.Code -notmatch '^-?[1-9]\d*$' })
  if ($NotSeen.Count) {
    $Rows['ps1 rouges'] = "FAIL rouge non vu : $(($NotSeen | ForEach-Object { "$($_.File) (code $($_.Code))" }) -join ', ') ; lances : $Desc ($(Stage-Time $Since))"
    Write-Summary 'FAIL (rouge ps1 non vu)'
    exit 1
  }
  $Rows['ps1 rouges'] = "PASS : $($Ps1Res.Count) test(s) ps1 vu(s) rouge(s) : $Desc ($(Stage-Time $Since))"
} else { $Rows['ps1 rouges'] = "SKIP ($(Get-Ps1Skip 0))" }

function Build-Stage([string] $Key, $Decision) {
  # $Decision = Get-BuildDecision evaluated NOW (HALDIR-1127ar1: the DLL may have changed since the plan, e.g. after the build of the reds)
  if ($Decision.Skip) { $Rows[$Key] = "SKIP ($($Decision.Skip))"; Log "integrate : $Key SKIP ($($Decision.Skip))"; return }
  $Since = Get-Date
  $Reason = $(if ($Decision.Why) { " ; raison : $($Decision.Why)" } else { '' })
  Log "integrate : $Key ...$Reason"
  $Run = Run-Native $BuildCmd
  if ($Run.Code -ne 0) { $Rows[$Key] = "FAIL (code $($Run.Code), $(Stage-Time $Since)$Reason)"; Write-Summary 'FAIL (build)'; exit 1 }
  $Rows[$Key] = "PASS ($(Stage-Time $Since)$Reason)"
}

# 2-3. Build + tests of the reds: the reds MUST be seen red here.
if ($RedList.Count) {
  Build-Stage 'build rouges' (Get-BuildDecision $RedsCpp 'rouges')
  $Since = Get-Date
  Log 'integrate : tests des rouges ...'
  $Run = Run-Native "$QcCmd -Parts tests"
  $Result = Qc-Result $Run
  $RedsSeen = $Result.Names
  if ($Result.NoTests) {
    $RedsNote = 'aucun (0/0)'
    $Rows['tests rouges'] = "FAIL $(if ($Result.Count) { $Result.Count } else { 'aucun nombre de tests lu' }) : aucun test lance, les rouges ne sont pas vus ($(Stage-Time $Since))$(if ($Result.Ko) { ' : ' + $Result.Ko })"
    Write-Summary 'FAIL (tests rouges 0/0)'
    exit 1
  }
  $Rows['tests rouges'] = "$(Get-RedsLabel $Result) $($Result.Count) ($(Stage-Time $Since))"
} else { $Rows['build rouges'] = 'SKIP (pas de rouge)'; $Rows['tests rouges'] = 'SKIP (pas de rouge)' }

# 3b. Back to main WITHOUT the cherry-picked reds (they served to see the tests fail; the greens carry the same commits).
if ($RedList.Count) {
  $Out = Git-Out reset --hard $MainSha
  Add-Content -Path $LogPath -Value ($Out -join "`n") -Encoding ASCII
  if ($LASTEXITCODE -ne 0) { Log "integrate : ERROR reset --hard $MainSha : $($Out -join ' ')"; Write-Summary 'FAIL (reset)'; exit 3 }
  $Rows['remise a main'] = "PASS (verts depuis main, rouges retires : reset --hard $($MainSha.Substring(0, 7)))"
  Log "integrate : verts depuis main, rouges retires (reset --hard $($MainSha.Substring(0, 7)))"
} else { $Rows['remise a main'] = 'SKIP (pas de rouge)' }

# 4. Merge the greens, one by one (stop at the first conflict).
$Since = Get-Date
$Merged = 0
$OursAssets = @()   # table .uasset resolved by ours (L31-5): their CSV must be regenerated even when the .uasset shows as changed
$UnionDone = @()    # SAURON-1255: CSV resolved by union of the lines
foreach ($GreenItem in $GreenList) {
  $Out = Git-Out merge --no-ff --no-edit $GreenItem
  Add-Content -Path $LogPath -Value ($Out -join "`n") -Encoding ASCII
  if ($LASTEXITCODE -ne 0) {
    # L31-5 (HALDIR-1329a): a conflict on table .uasset ONLY (binary, nothing to merge by hand) is resolved by ours and committed; the regen after the build
    # rebuilds the .uasset from the merged CSV (never "theirs" blind, agent_rules 12). Any other file in the conflict still stops here.
    $ConflictFiles = @(Git-Out diff --name-only --diff-filter=U | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $NonTable = @($ConflictFiles | Where-Object { ((Get-TableAssets) -notcontains $_) -and ($_ -ne $UnionCsv) })
    if (-not $ConflictFiles.Count -or $NonTable.Count) { Stop-Conflict "merge $GreenItem" }
    $AssetFiles = @($ConflictFiles | Where-Object { $_ -ne $UnionCsv })
    if ($ConflictFiles -contains $UnionCsv) {
      # SAURON-1255: union of the lines of BuildingTypes.csv (stages :1 base, :2 ours, :3 theirs) ; a row changed by both greens stops the merge.
      $Union = Merge-CsvUnion ":2:$UnionCsv" ":1:$UnionCsv" ":3:$UnionCsv"
      if (-not $Union.Ok -or $Union.Dups.Count) { Log "integrate : $UnionCsv : pas d'union possible, cle(s) en double ou erreur : $($Union.Dups -join ', ')"; Stop-Conflict "merge $GreenItem ($UnionCsv : cle en double $($Union.Dups -join ', '))" }
      [IO.File]::WriteAllBytes((Join-Path $Root ($UnionCsv -replace '/', '\')), [byte[]]$Union.Bytes)
      Git-Out add -- $UnionCsv | Out-Null
      $UnionDone += $UnionCsv
      $OursAssets += $UnionAsset   # the merged CSV differs from both greens: its .uasset must be regenerated
    }
    foreach ($ConflictFile in $AssetFiles) {
      Git-Out checkout --ours -- $ConflictFile | Out-Null
      Git-Out add -- $ConflictFile | Out-Null
    }
    $Out = Git-Out commit -q --no-edit
    Add-Content -Path $LogPath -Value ($Out -join "`n") -Encoding ASCII
    if ($LASTEXITCODE -ne 0) { Stop-Conflict "merge $GreenItem (commit apres ours)" }
    $OursAssets += $AssetFiles
    if ($AssetFiles.Count) { Log "integrate : merge $GreenItem : conflit .uasset de table resolu par ours ($($AssetFiles -join ', ')) ; regenere apres le build" }
    if ($ConflictFiles -contains $UnionCsv) { Log "integrate : merge $GreenItem : conflit $UnionCsv resolu par union des lignes ; .uasset regenere apres le build" }
  }
  $Merged++
}
$Rows['merge verts'] = "PASS ($Merged merge, $(Stage-Time $Since)$(if ($OursAssets.Count) { "; .uasset resolu par ours : $(($OursAssets | Select-Object -Unique) -join ', ')" })$(if ($UnionDone.Count) { "; CSV resolu par union : $(($UnionDone | Select-Object -Unique) -join ', ')" }))"
Log "integrate : $Merged vert(s) fusionne(s)"
if ($GateWanted) {
  # Detached hidden powershell: first line "EN COURS", then the gate_test output, last line "GATETEST <Branch> : PASS|FAIL (code N)" (read it with Get-Content).
  $GateInner = "Set-Content -Path '$GateFile' -Value 'GATETEST $Branch : EN COURS' -Encoding ASCII; & '$GateTestScript' *>&1 | Out-File -FilePath '$GateFile' -Append -Encoding ASCII; `$c = `$LASTEXITCODE; Add-Content -Path '$GateFile' -Value ('GATETEST $Branch : ' + `$(if (`$c -eq 0) { 'PASS' } else { 'FAIL' }) + ' (code ' + `$c + ')') -Encoding ASCII"
  Set-Content -Path $GateFile -Value "GATETEST $Branch : EN COURS" -Encoding ASCII
  Start-Process -FilePath powershell.exe -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', $GateInner) -WindowStyle Hidden | Out-Null
  Log "integrate : gate_test detache lance ($GateTestScript) ; resultat : $GateFile"
}

# 4b. Regen of the tables (DIAG-1123a): a table CSV changed in the merged tree without its .uasset -> regen_tables.ps1, exit code checked, .uasset committed.
# HALDIR-1128f: run AFTER the green build when a green touches C++ (see the plan), before it otherwise.
function Regen-Stage {
$RegenStep = @($Plan | Where-Object { $_.Kind -eq 'regen' })[0]
$RegenNow = @(Get-RegenNeed @(Git-Out diff --name-only $MainSha HEAD))
# L31-5: a table .uasset resolved by ours always needs its regen, whatever the plan-time skip said (except the two skips that mean "no regen at all").
$RegenNow = @($RegenNow + @($Tables | Where-Object { $OursAssets -contains $_.Asset } | ForEach-Object { $_.Csv }) | Select-Object -Unique)
$RegenBlocked = $RegenStep.Skip -and ($RegenStep.Skip -match 'SkipBuildTests|pas de vert' -or -not $OursAssets.Count)
if ($RegenBlocked -or -not $RegenNow.Count) {
  $script:RegenNote = 'inutile'
  Log "integrate : regen inutile ($(if ($RegenStep.Skip) { $RegenStep.Skip } else { 'aucun CSV de table change sans son .uasset' }))"
} else {
  Log "integrate : regen des tables ($($RegenNow -join ', ')) ..."
  $Run = Run-Native $RegenCmd
  if ($Run.Code -ne 0) { $script:RegenNote = 'FAIL'; Log "integrate : regen FAIL (code $($Run.Code)) : $(($Run.Out | Select-Object -Last 3) -join ' | ')"; Write-Summary 'FAIL (regen)'; exit 1 }
  # integ-144: one missing path makes the whole git add fail (nothing staged), so only the assets present in the tree are added.
  $AssetPaths = @($Tables | ForEach-Object { $_.Asset } | Where-Object { Test-Path -LiteralPath (Join-Path $Root $_) })
  Git-Out add -- @AssetPaths | Out-Null
  Git-Out diff --cached --quiet | Out-Null
  if ($LASTEXITCODE -ne 0) {
    $Out = Git-Out commit -q -m 'Regen tables after merge'
    Add-Content -Path $LogPath -Value ($Out -join "`n") -Encoding ASCII
    if ($LASTEXITCODE -ne 0) { $script:RegenNote = 'FAIL'; Log "integrate : ERROR commit regen : $($Out -join ' ')"; Write-Summary 'FAIL (regen commit)'; exit 1 }
    $script:RegenNote = 'lance'
  } else { $script:RegenNote = 'lance (aucun .uasset change)' }
  Log "integrate : regen $RegenNote"
}
}

# 5-7. Build, tests (must be green), final parts.
if (-not $GreensCpp) { Regen-Stage }
Build-Stage 'build verts' (Get-BuildDecision $GreensCpp 'verts' ($RedList.Count -and $RedsCpp))
if ($GreensCpp) { Regen-Stage }
# 5b. ps1 tests of reds + greens (INTEG-181): each one present in the merged tree MUST pass.
if ($GreenList.Count -and $GreenPs1.Count) {
  $Since = Get-Date
  Log "integrate : tests ps1 apres les verts (chacun doit passer) : $($GreenPs1 -join ', ') ..."
  $Ps1Res = @($GreenPs1 | ForEach-Object { Run-Ps1Test $_ })
  $Ran = @($Ps1Res | Where-Object { $_.Code -ne 'absent' })
  $Passed = @($Ran | Where-Object { $_.Code -eq '0' })
  $Desc = ($Ps1Res | ForEach-Object { "$($_.File) (code $($_.Code)$(if (($_.Code -ne '0') -and $_.Last) { ' : ' + $_.Last }))" }) -join ', '
  if ($Passed.Count -ne $Ran.Count) { $Rows['ps1 verts'] = "FAIL $($Passed.Count)/$($Ran.Count) : $Desc ($(Stage-Time $Since))"; Write-Summary 'FAIL (tests ps1 verts)'; exit 1 }
  $Rows['ps1 verts'] = "PASS $($Passed.Count)/$($Ran.Count) : $Desc ($(Stage-Time $Since))"
} else { $Rows['ps1 verts'] = "SKIP ($(Get-Ps1Skip 1))" }
$Since = Get-Date
Log 'integrate : tests (apres les verts) ...'
$Run = Run-Native "$QcCmd -Parts tests"
$Result = Qc-Result $Run
if ($Result.NoTests) { $Rows['tests verts'] = "FAIL $(if ($Result.Count) { $Result.Count } else { 'aucun nombre de tests lu' }) : aucun test lance ($(Stage-Time $Since))$(if ($Result.Ko) { ' : ' + $Result.Ko })"; Write-Summary 'FAIL (tests verts 0/0)'; exit 1 }
if (-not $Result.Ok) { $Rows['tests verts'] = "FAIL $($Result.Count) ($(Stage-Time $Since)) : $($Result.Names -join ', ')"; Write-Summary 'FAIL (tests)'; exit 1 }
$Rows['tests verts'] = "PASS $($Result.Count) ($(Stage-Time $Since))"
$Since = Get-Date
Log "integrate : parts $PartsText ..."
$Run = Run-Native "$QcCmd -Parts $PartsText"
$Result = Qc-Result $Run
$PartsKey = "parts $PartsText"
if (-not $Result.Ok) { $Rows[$PartsKey] = "FAIL ($(Stage-Time $Since))"; Write-Summary 'FAIL (parts)'; exit 1 }
$Rows[$PartsKey] = "PASS ($(Stage-Time $Since))"
# 7a. GALADRIEL-1915 (prio:325, axe 25 de AXES-2026-12-19.md): the essays played on a worktree are to be revalidated after each integration that changes the binary.
#     When the greens made a build run (a green with C++, or a DLL that is not main's), replay `session_gate.ps1 -Phase Essay -Root <integration worktree> -Essay <scenario>`
#     for EACH DONNABLE fiche of Retours\ (essay_donnable.ps1 : "# [A ESSAYER]", no answer, STATUT VU, a play.ps1 command) ; one FAIL blocks the pass (exit 1, before the
#     merge of main docs and the Jour synthesis). No donnable fiche / no binary change / -SkipBuildTests without -EssayGateScript = SKIP, never a FAIL.
$EssayGateRun = (-not $GreenBuild.Skip) -and ((-not $SkipBuildTests) -or $EssayGateScript)
if (-not $EssayGateRun) {
  $Rows['gate essay'] = $(if ($SkipBuildTests -and -not $EssayGateScript) { 'SKIP (-SkipBuildTests)' } else { "SKIP (binaire inchange : $($GreenBuild.Skip))" })
} else {
  $EssayRetours = $RetoursDir
  if (-not $EssayRetours) { $EssayCommon = (@(Git-Out rev-parse --path-format=absolute --git-common-dir) | Select-Object -First 1); if ($EssayCommon) { $EssayRetours = Join-Path (Split-Path ($EssayCommon -replace '/', '\') -Parent) 'Retours' } }
  $EssayList = Join-Path $PSScriptRoot 'essay_donnable.ps1'
  $EssayGate = $(if ($EssayGateScript) { $EssayGateScript } else { Join-Path $PSScriptRoot 'session_gate.ps1' })
  if (-not $EssayRetours -or -not (Test-Path -LiteralPath $EssayRetours -PathType Container) -or -not (Test-Path -LiteralPath $EssayList)) { $Rows['gate essay'] = "SKIP (pas de dossier Retours : $EssayRetours)" }
  else {
    $EssayNames = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $EssayList -Retours $EssayRetours 2>&1 | ForEach-Object { "$_" } | Where-Object { $_ -match '^DONNABLE ' } | ForEach-Object { ($_ -split '\s+')[1] })
    if (-not $EssayNames.Count) { $Rows['gate essay'] = 'SKIP (aucune fiche E-*.md DONNABLE)' }
    else {
      $Since = Get-Date
      $EssayFails = @()
      foreach ($EssayName in $EssayNames) {
        Log "integrate : gate essay $EssayName ..."
        $EssayOut = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $EssayGate -Phase Essay -Root $Root -Essay $EssayName -RetoursDir $EssayRetours -ByBranch 2>&1 | ForEach-Object { "$_" })
        $EssayCode = $LASTEXITCODE
        Add-Content -Path $LogPath -Value ($EssayOut -join "`n") -Encoding ASCII
        $EssayFirst = @($EssayOut | Where-Object { $_ -match '^FAIL' } | Select-Object -First 1)
        if ($EssayCode -ne 0 -or $EssayFirst.Count) { $EssayFails += "$EssayName : $(if ($EssayFirst.Count) { ($EssayFirst[0] -replace '\s+', ' ').Trim() } else { "code $EssayCode" })" }
      }
      if ($EssayFails.Count) { $Rows['gate essay'] = "FAIL $($EssayFails.Count)/$($EssayNames.Count) ($(Stage-Time $Since)) : $($EssayFails -join ' ; ')"; Write-Summary 'FAIL (gate essay)'; exit 1 }
      $Rows['gate essay'] = "PASS $($EssayNames.Count)/$($EssayNames.Count) ($(Stage-Time $Since)) : $($EssayNames -join ', ')"
    }
  }
}
Log "integrate : gate essay : $($Rows['gate essay'])"
# 7b. AXE 9 (GALADRIEL-1801, INTEG-1230): main moves (docs commits of the main copy) while the integration runs, and the gate Merge (preflight_merge.ps1 (1))
#     then refuses the branch ("n'a pas les N dernier(s) commit(s) de main"). JUST BEFORE the end (after the parts), merge main into the integration branch
#     when ALL its new commits are docs (Docs/ Retours/ or a root *.md / *.txt) : no rebuild, no retest (nothing the tests read changed). A commit with code
#     is NOT merged here (it needs a rebuild : the main session decides) ; a conflict is aborted ; the row "merge main docs" says which. Never blocks.
$JourTip = ((Git-Out rev-parse HEAD) | Select-Object -First 1)   # tip of the integration BEFORE this merge : the Agent trailers of main's docs commits are not integration agents
$MainDocsPattern = '^(Docs/|Retours/|[^/]+\.(md|txt)$)'
$NewMainText = "$((Git-Out rev-list --count HEAD..main) | Select-Object -First 1)".Trim()
if ($NewMainText -notmatch '^\d+$') { $Rows['merge main docs'] = "SKIP (main introuvable : $NewMainText)" }
elseif ([int]$NewMainText -eq 0) { $Rows['merge main docs'] = 'SKIP (main deja dans la branche)' }
else {
  $NewMainFiles = @(Git-Out diff --name-only HEAD...main | Where-Object { $_ })
  $NewMainCode = @($NewMainFiles | Where-Object { $_ -notmatch $MainDocsPattern })
  if ($NewMainCode.Count) { $Rows['merge main docs'] = "SKIP ($NewMainText commit(s) de main avec du code, pas fusionnes sans rebuild : $((@($NewMainCode | Select-Object -First 3)) -join ', '))" }
  else {
    $MergeOut = Git-Out merge --no-edit main
    $MergeCode = $LASTEXITCODE
    Add-Content -Path $LogPath -Value ($MergeOut -join "`n") -Encoding ASCII
    if ($MergeCode -eq 0) { $Rows['merge main docs'] = "PASS ($NewMainText commit(s) de docs de main fusionnes, sans rebuild)" }
    else { Git-Out merge --abort | Out-Null; $Rows['merge main docs'] = "SKIP (conflit en fusionnant main, abandonne : $((@($MergeOut | Select-Object -Last 1)) -join ' '))" }
  }
}
Log "integrate : merge main docs : $($Rows['merge main docs'])"
# 8. D1049 = A (SAURON-0918): ONE synthesis line per PASSING integration in Auto_Journey_Jour.md (jour_synthese.ps1 -Write). Never blocks the integration.
#    Jour = -Jour, else Auto_Journey_Jour.md of the main copy (parent of the git common dir) ; absent file = SKIP. Agents = the `Agent:` trailers of the commits
#    brought in since main (else the green names) ; tests = the N/N of the "tests verts" row.
$JourFile = $Jour
if (-not $JourFile) { $Common = (@(Git-Out rev-parse --path-format=absolute --git-common-dir) | Select-Object -First 1); if ($Common) { $JourFile = Join-Path (Split-Path ($Common -replace '/', '\') -Parent) 'Auto_Journey_Jour.md' } }
$JourTool = Join-Path $PSScriptRoot 'jour_synthese.ps1'
if (-not $JourFile -or -not (Test-Path -LiteralPath $JourFile) -or -not (Test-Path -LiteralPath $JourTool)) {
  $Rows['jour synthese'] = 'SKIP (pas de Jour : ' + $(if ($JourFile) { $JourFile } else { 'chemin inconnu' }) + ')'
} else {
  $JourAgents = @(Git-Out log "$MainSha..$JourTip" '--format=%(trailers:key=Agent,valueonly,separator=%x2C)' | ForEach-Object { $_ -split '[,;]' } | ForEach-Object { "$_".Trim() } | Where-Object { $_ } | Select-Object -Unique)
  if (-not $JourAgents.Count) { $JourAgents = @($GreenList) }
  $JourSha = ((Git-Out rev-parse --short=7 HEAD) | Select-Object -First 1)
  $JourTests = if ("$($Rows['tests verts'])" -match '(\d+/\d+)') { $Matches[1] } else { 'non-lus' }
  $JourOut = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $JourTool -Jour $JourFile -Integ $Branch -Agents ($JourAgents -join ',') -Main $JourSha -Tests $JourTests -Write 2>&1 | ForEach-Object { "$_" })
  $JourCode = $LASTEXITCODE
  Add-Content -Path $LogPath -Value ($JourOut -join "`n") -Encoding ASCII
  $Rows['jour synthese'] = $(if ($JourCode -eq 0) { ($JourOut | Select-Object -Last 1) } else { "NON ECRITE (code $JourCode) : $(($JourOut | Select-Object -Last 1))" })
}
Write-Summary 'PASS'
exit 0
