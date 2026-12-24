# essay_bybranch_test.ps1 (GLORFINDEL-1025t, prio:8 of OutilsEtProcessus.md) : session_gate -Phase Essay -ByBranch.
# A Retours\E-*.md fiche belongs to a BRANCH (line "branches: a, b"), not to the worktree whose -Root its play.ps1 command carries :
# the integration gate (integrate.ps1, step "gate essay") must not FAIL a green integration because a fiche was written for another worktree.
# Ordinary path (no switch) : the command must still carry the gate's -Root. -ByBranch path (what integrate.ps1 passes) : any -Root, but the
# branch tip must still be in the worktree, and play.ps1 must belong to its own -Root, and the scenario must exist in the gate worktree.
# Usage : powershell -ExecutionPolicy Bypass -File <this file>   (exit 1 if a case FAILs). No C++, no editor.
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Gate = Join-Path $Here 'session_gate.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output ('PASS ' + $Name) } else { $script:Fails++; Write-Output ('FAIL ' + $Name + ' ' + $Detail) }
}
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('essay_bybranch_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Tmp -Force | Out-Null
$env:HOL_GATE_SKIP_NW = '1'
try {
  $G = Join-Path $Tmp 'HeroesOfLiberty-Integ'
  $Other = Join-Path $Tmp 'HeroesOfLiberty-Arwen'      # the worktree the fiche was written for : does not need to exist any more
  New-Item -ItemType Directory -Path $G -Force | Out-Null
  function GitIn { git -C $G -c user.name=t -c user.email=t@t @args 2>&1 | Out-Null }
  GitIn init; GitIn checkout -b main; GitIn commit --allow-empty -m base
  # HALDIR-1625t (prio:3 bis) : a REAL main (clone at the base commit) passed as -MainDir, so the "code differs from main" check really runs
  $MainClone = Join-Path $Tmp 'MyCrusader'
  git clone -q $G $MainClone 2>&1 | Out-Null
  GitIn checkout -b fixa; GitIn commit --allow-empty -m a; GitIn checkout main
  GitIn checkout -b fixb; GitIn commit --allow-empty -m b; GitIn checkout main
  GitIn checkout -b work; GitIn merge fixa --no-edit
  # an integration worktree is ahead of main by code BY CONSTRUCTION (it carries the merged branches)
  New-Item -ItemType Directory -Path (Join-Path $G 'Source') -Force | Out-Null
  Set-Content -Path (Join-Path $G 'Source\merged_branch.cpp') -Value '// code of a merged branch'
  GitIn add Source/merged_branch.cpp; GitIn commit -m 'code of a merged branch'
  $Scn = Join-Path $G 'Tools\Scenarios'
  New-Item -ItemType Directory -Path $Scn -Force | Out-Null
  Set-Content -Path (Join-Path $Scn 'okscn.txt') -Value "# scenario`nquit"
  Set-Content -Path (Join-Path $Scn 'play.ps1') -Value '# fake play.ps1'
  $Ret = Join-Path $Tmp 'Retours'
  New-Item -ItemType Directory -Path $Ret | Out-Null
  function Add-Fiche([string]$Name, [string]$Branches, [string]$Cmd) {
    Set-Content -Path (Join-Path $Ret "E-$Name.md") -Encoding UTF8 -Value @("# [A ESSAYER] E-$Name : essai", 'GESTE: reel', "branches: $Branches", "Lancer UNE commande : ``$Cmd``")
  }
  $CmdOther = "powershell -ExecutionPolicy Bypass -File $Other\Tools\Scenarios\play.ps1 okscn -Root $Other"
  Add-Fiche 'arwen' 'fixa' $CmdOther                                                                  # written for another worktree, branch IS in the gate worktree
  Add-Fiche 'arwenmiss' 'fixb' $CmdOther                                                              # written for another worktree, branch is NOT in the gate worktree
  Add-Fiche 'mixplay' 'fixa' "powershell -ExecutionPolicy Bypass -File $Other\Tools\Scenarios\play.ps1 okscn -Root $G"   # play.ps1 of another worktree than its -Root
  Add-Fiche 'noscn' 'fixa' "powershell -ExecutionPolicy Bypass -File $Other\Tools\Scenarios\play.ps1 nosuchscn -Root $Other"  # scenario absent from the gate worktree
  Add-Fiche 'own' 'fixa' "powershell -ExecutionPolicy Bypass -File $G\Tools\Scenarios\play.ps1 okscn -Root $G"          # the ordinary fiche (same worktree)
  function Run-Gate([string]$Name, [string[]]$Extra) {
    return (& powershell -NoProfile -ExecutionPolicy Bypass -File $Gate -Phase Essay -Root $G -RetoursDir $Ret -MainDir $MainClone -Essay "E-$Name" @Extra | Out-String)
  }

  # ordinary path : unchanged
  $o = Run-Gate 'arwen' @()
  Check ($o -match '(?m)^FAIL .*-Root de la commande differe') 'ordinary path (no switch): command -Root of another worktree -> FAIL (behaviour unchanged)' $o
  $o = Run-Gate 'own' @()
  Check (($o -match '(?m)^PASS .*commande') -and ($o -notmatch '(?m)^FAIL .*commande')) 'ordinary path: command of the gate worktree -> PASS' $o

  # -ByBranch path (integrate.ps1)
  $b = Run-Gate 'arwen' @('-ByBranch')
  Check (($b -notmatch '(?m)^FAIL') -and ($b -match '(?m)^PASS .*rattach.* branche')) '-ByBranch: fiche written for another worktree, branch fixa in the gate worktree -> no FAIL, PASS "rattachee a la branche"' $b
  Check ($b -match '(?m)^PASS .*contient le tip de la branche fixa') '-ByBranch: the branch tip is still checked (fixa PASS)' $b
  $b = Run-Gate 'arwenmiss' @('-ByBranch')
  Check ($b -match "(?m)^FAIL .*branche 'fixb' ABSENTE du worktree") '-ByBranch: branch absent from the gate worktree -> still FAIL (guard not weakened)' $b
  $b = Run-Gate 'mixplay' @('-ByBranch')
  Check ($b -match "(?m)^FAIL .*play\.ps1 d'un autre worktree") '-ByBranch: play.ps1 of another worktree than its own -Root -> still FAIL' $b
  $b = Run-Gate 'noscn' @('-ByBranch')
  Check ($b -match '(?m)^FAIL .*scenario nosuchscn introuvable') '-ByBranch: scenario absent from the gate worktree -> still FAIL' $b
  $b = Run-Gate 'own' @('-ByBranch')
  Check (($b -notmatch '(?m)^FAIL') -and ($b -match '(?m)^PASS .*commande')) '-ByBranch: ordinary fiche of the gate worktree -> PASS' $b

  # HALDIR-1625t (prio:3 bis, bilan du test AutoJourney 12:03-13:03) : an integration worktree is ahead of main by code ; the gate must not FAIL it with -ByBranch
  $o = Run-Gate 'own' @()
  Check ($o -match '(?m)^FAIL .*fichier\(s\) de code different de main') 'ordinary path: worktree ahead of main by code -> FAIL "code different de main" (guard kept)' $o
  $b = Run-Gate 'own' @('-ByBranch')
  Check ($b -notmatch '(?m)^FAIL .*fichier\(s\) de code different de main') '-ByBranch: worktree ahead of main by code -> NO FAIL "code different de main" (integ-N is ahead by construction)' $b
  Check ($b -match '(?m)^PASS .*ecart de code avec main non controle .*-ByBranch') '-ByBranch: the skip is reported (PASS line names -ByBranch), not silent' $b
  $b = Run-Gate 'arwen' @('-ByBranch')
  Check (($b -notmatch '(?m)^FAIL') -and ($b -match '(?m)^PASS .*contient le tip de la branche fixa')) '-ByBranch: fiche of another worktree on a worktree ahead of main -> whole gate has no FAIL (the 4/4 DONNABLE FAIL of 12:03-13:03)' $b
  $b = Run-Gate 'arwenmiss' @('-ByBranch')
  Check ($b -match "(?m)^FAIL .*branche 'fixb' ABSENTE du worktree") '-ByBranch: missing branch still FAIL on a worktree ahead of main (the branch check replaces the main diff)' $b
} finally {
  Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
}
Write-Output ('essay_bybranch_test : ' + $(if ($Fails) { "$Fails FAIL" } else { 'PASS' }))
if ($Fails) { exit 1 } else { exit 0 }
