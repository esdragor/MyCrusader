# check_scripts.ps1 : compile (parse, never run) the PowerShell scripts of a prepared batch before delivery (SAURON-1424, prio:36 RESTE : "compiler les scripts d'un lot prepare avant livraison").
# The batch = every .ps1 / .psm1 added, copied, modified or renamed between the merge-base of -Base and the working tree of -Root (committed, uncommitted tracked, and untracked-not-ignored) ;
# a script already broken on -Base and not touched by the batch is never looked at. Each one goes through [System.Management.Automation.Language.Parser]::ParseFile.
# Output = exactly ONE line :
#   SCRIPTS PASS <N> (vs <Base>)                                  (exit 0, N may be 0)
#   SCRIPTS FAIL <k>/<N> : <file>:<line> <message> ; ...          (exit 1, first parse error of each broken script)
# Usage : check_scripts.ps1 -Root <worktree> [-Base main]      Exit : 0 pass ; 1 a script does not parse ; 2 -Root or -Base unusable. Test : check_scripts_test.ps1.
param(
  [string]$Root = '',
  [string]$Base = 'main'
)
$ErrorActionPreference = 'Continue'
if (-not $Root -or -not (Test-Path -LiteralPath $Root -PathType Container)) { Write-Output "SCRIPTS ERREUR : -Root introuvable ($Root)"; exit 2 }
$mb = ([string](git -C $Root merge-base $Base HEAD 2>$null)).Trim()
if (-not $mb) { Write-Output "SCRIPTS ERREUR : pas de merge-base entre $Base et HEAD dans $Root"; exit 2 }
$names = New-Object System.Collections.Generic.List[string]
foreach ($n in @(git -C $Root diff --name-only --diff-filter=ACMR $mb 2>$null) + @(git -C $Root ls-files --others --exclude-standard 2>$null)) {
  $n = ([string]$n).Trim()
  if ($n -match '\.(ps1|psm1)$' -and $n -notin $names) { $names.Add($n) }
}
$bad = New-Object System.Collections.Generic.List[string]
foreach ($n in $names) {
  $full = Join-Path $Root ($n -replace '/', '\')
  if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
  $errs = $null
  [void][System.Management.Automation.Language.Parser]::ParseFile($full, [ref]$null, [ref]$errs)
  if ($errs -and @($errs).Count -gt 0) {
    $e = @($errs)[0]
    $msg = (([string]$e.Message) -replace '\s+', ' ').Trim()
    if ($msg.Length -gt 90) { $msg = $msg.Substring(0, 90) }
    $bad.Add("$n`:$($e.Extent.StartLineNumber) $msg")
  }
}
if ($bad.Count -eq 0) { Write-Output "SCRIPTS PASS $($names.Count) (vs $Base)"; exit 0 }
Write-Output ("SCRIPTS FAIL $($bad.Count)/$($names.Count) : " + ($bad -join ' ; '))
exit 1
