# next_decision_test.ps1 : test de next_decision.ps1 sur un depot temporaire (main + un worktree). ASCII seulement.
# Usage : powershell -ExecutionPolicy Bypass -File <wt>\Tools\AutoJourney\next_decision_test.ps1 ; code 0 = tout PASS.
$ErrorActionPreference = 'Continue'
$script = Join-Path $PSScriptRoot 'next_decision.ps1'
$base = Join-Path ([IO.Path]::GetTempPath()) ('next_decision_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$r = "$base\main"; $w = "$base\wt"
$script:fails = 0
function Ok([string]$Name, [bool]$Cond, [string]$More = '') { if ($Cond) { Write-Output "PASS $Name" } else { $script:fails++; Write-Output "FAIL $Name $More" } }
function G { & git.exe -c user.name=t -c user.email=t@t -c core.autocrlf=false @args 2>&1 | Out-Null }
function Next { (& powershell -NoProfile -ExecutionPolicy Bypass -File $script -Root $r 2>&1 | Out-String).Trim() }
try {
  [void][IO.Directory]::CreateDirectory("$r\Docs\GDD\Historique"); G init -q -b main $r
  Set-Content "$r\GDD.md" 'rien'; G -C $r add -A; G -C $r commit -q -m a
  $n = Next; Ok 'aucun numero : erreur, pas D1' ($n -match 'ERREUR') $n
  Set-Content "$r\GDD.md" 'regle (D101)', 'HD777X n est pas un numero'
  Set-Content "$r\Docs\GDD\Historique\h.md" '**D105** : regle', 'Prochain numero : **D214**.', ('Prochain num' + [char]0xE9 + 'ro : **D300**.') -Encoding UTF8
  G -C $r add -A; G -C $r commit -q -m b
  $n = Next; Ok 'plus grand numero + 1, lignes Prochain num ignorees' ($n -eq 'D106') $n
  G -C $r worktree add -q -b autre $w
  [IO.File]::AppendAllText("$w\GDD.md", "D120`n"); G -C $w commit -q -am c
  $n = Next; Ok 'numero commite dans la branche d un worktree' ($n -eq 'D121') $n
  [IO.File]::AppendAllText("$r\Docs\GDD\Historique\h.md", "D130 pas encore commite`n")
  $n = Next; Ok 'numero ecrit mais non commite dans la copie principale' ($n -eq 'D131') $n
  Set-Content "$r\Docs\GDD\neuf.md" 'D140 fichier non suivi'
  $n = Next; Ok 'numero d un document non suivi' ($n -eq 'D141') $n
  Remove-Item "$r\Docs\GDD\neuf.md"
  [IO.File]::AppendAllText("$w\GDD.md", "D150 pas encore commite`n")
  $n = Next; Ok 'numero ecrit mais non commite dans un worktree' ($n -eq 'D151') $n
  [void][IO.Directory]::CreateDirectory("$r\Docs\Sujets")
  Set-Content "$r\Docs\Sujets\audio.md" '**D160** (Audio) : pas encore commite'
  $n = Next; Ok 'numero non commite d un document de Docs\Sujets' ($n -eq 'D161') $n
  G -C $r add -A; G -C $r commit -q -m d
  Remove-Item "$r\Docs\Sujets\audio.md"
  $n = Next; Ok 'numero de Docs\Sujets commite dans main, fichier absent du disque' ($n -eq 'D161') $n
} finally { Remove-Item -Recurse -Force $base -ErrorAction SilentlyContinue }
if ($script:fails) { Write-Output "next_decision_test : $($script:fails) FAIL"; exit 1 }
Write-Output 'next_decision_test : PASS'; exit 0
