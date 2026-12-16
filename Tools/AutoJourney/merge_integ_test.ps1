# merge_integ_test.ps1 (ARWEN-1255) : teste merge_integ.ps1 sur des depots JETABLES (jamais la vraie copie principale). ASCII seulement.
# Cas : A tout vert -> main avance (ff) sur le tip d'integ-N, doc nomme commite ; B gate FAIL (code 1) -> main n'avance PAS ; C gate imprime FAIL mais code 0 -> main n'avance PAS ;
# D main a du CODE neuf depuis le depart d'integ-N -> refus, rien fusionne ; E -DryRun -> rien ne bouge, lignes PLAN ; F doc non nomme dirty dans main -> pas commite ; G mauvaise branche dans -IntegRoot -> refus.
# Usage : powershell -NoProfile -ExecutionPolicy Bypass -File <ce fichier> ; code 0 = vert.
$ErrorActionPreference = 'Continue'
$Script = Join-Path $PSScriptRoot 'merge_integ.ps1'
$Base = Join-Path ([IO.Path]::GetTempPath()) ('merge_integ_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Base -Force | Out-Null
$fail = 0
function Check([bool] $Ok, [string] $Name) { if ($Ok) { Write-Output "PASS $Name" } else { Write-Output "FAIL $Name"; $script:fail++ } }
function G([string] $Dir, [string[]] $GitArgs) { $o = & git.exe -C $Dir -c user.name=t -c user.email=t@t -c core.autocrlf=false @GitArgs 2>&1 | Out-String; return $o.Trim() }
function Put([string] $Dir, [string] $Rel, [string] $Text) {
  $p = Join-Path $Dir $Rel
  New-Item -ItemType Directory -Path (Split-Path $p) -Force | Out-Null
  [IO.File]::WriteAllText($p, $Text, (New-Object Text.UTF8Encoding $false))
}
# fausses portes : PASS ; FAIL avec code 1 ; FAIL imprime mais code 0
Set-Content -Path "$Base\gate_pass.ps1" -Value 'param([Parameter(ValueFromRemainingArguments=$true)]$a) ; Write-Output "PASS copie principale propre" ; Write-Output "=> aucun FAIL" ; exit 0' -Encoding ASCII
Set-Content -Path "$Base\gate_fail.ps1" -Value 'param([Parameter(ValueFromRemainingArguments=$true)]$a) ; Write-Output "FAIL integ : pre-vol REFUSE" ; Write-Output "=> 1 FAIL" ; exit 1' -Encoding ASCII
Set-Content -Path "$Base\gate_failtext.ps1" -Value 'param([Parameter(ValueFromRemainingArguments=$true)]$a) ; Write-Output "FAIL integ : pre-vol REFUSE" ; exit 0' -Encoding ASCII

# Depot jetable : main + worktree integ-1 (un commit de code) ; $docOnMain = un commit de doc sur main depuis le depart d'integ-1 ; $codeOnMain = un commit de code
function New-Fixture([string] $Name, [bool] $CodeOnMain = $false) {
  $m = "$Base\$Name-main"; $w = "$Base\$Name-integ"
  New-Item -ItemType Directory -Path $m -Force | Out-Null
  G $m @('init', '-q', '-b', 'main') | Out-Null
  Put $m 'Source/a.cpp' "a`r`n"
  Put $m 'Retours/Q-un.md' "un`r`n"
  Put $m 'Retours/Q-deux.md' "deux`r`n"
  G $m @('add', '-A') | Out-Null; G $m @('commit', '-q', '-m', 'init') | Out-Null
  G $m @('worktree', 'add', '-q', '-b', 'integ-1', $w) | Out-Null
  Put $w 'Source/b.cpp' "b`r`n"
  G $w @('add', 'Source/b.cpp') | Out-Null; G $w @('commit', '-q', '-m', 'integ code') | Out-Null
  if ($CodeOnMain) { Put $m 'Source/z.cpp' "z`r`n"; G $m @('add', 'Source/z.cpp') | Out-Null; G $m @('commit', '-q', '-m', 'main code') | Out-Null }
  return @{ Main = $m; Integ = $w }
}
function Run-Tool($Fx, [string[]] $Extra) {
  $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Script -Branch integ-1 -IntegRoot $Fx.Integ -MainRoot $Fx.Main @Extra 2>&1 | Out-String
  return @{ Out = $out; Code = $LASTEXITCODE }
}
function Head([string] $Dir) { return (G $Dir @('rev-parse', 'HEAD')) }
function Is-Anc([string] $Dir, [string] $A, [string] $B) { & git.exe -C $Dir merge-base --is-ancestor $A $B 2>$null; return ($LASTEXITCODE -eq 0) }

# A : tout vert
$fx = New-Fixture 'A'
Put $fx.Main 'Retours/Q-un.md' "un modifie`r`n"
$tip = G $fx.Integ @('rev-parse', 'integ-1')
$r = Run-Tool $fx @('-Docs', 'Retours/Q-un.md', '-GateScript', "$Base\gate_pass.ps1")
Check ($r.Code -eq 0) "A code 0 (sortie : $(($r.Out -replace '\s+', ' ').Trim()))"
Check (Is-Anc $fx.Main $tip (Head $fx.Main)) 'A main contient le tip d integ-1 (avance rapide)'
Check (@((G $fx.Main @('log', '--format=%H', '--', 'Retours/Q-un.md')) -split "`n" | Where-Object { $_ }).Count -eq 2) 'A le doc nomme est commite dans main (2 commits : init + doc)'
Check ((G $fx.Main @('status', '--short')) -eq '') 'A main propre'
Check ((Head $fx.Main) -eq (G $fx.Integ @('rev-parse', 'HEAD'))) 'A main = tip de la branche d integ apres fusion de main'

# B : le gate dit FAIL (code 1) -> main n'avance pas
$fx = New-Fixture 'B'
Put $fx.Main 'Retours/Q-un.md' "un modifie`r`n"
$tip = G $fx.Integ @('rev-parse', 'integ-1')
$r = Run-Tool $fx @('-Docs', 'Retours/Q-un.md', '-GateScript', "$Base\gate_fail.ps1")
Check ($r.Code -eq 1) "B code 1 sur FAIL du gate (code vu : $($r.Code))"
Check (-not (Is-Anc $fx.Main $tip (Head $fx.Main))) 'B main n avance PAS sur le tip d integ-1 malgre le FAIL'
Check ($r.Out -match 'FAIL') 'B la sortie nomme le FAIL'

# C : le gate imprime FAIL mais sort 0 -> main n'avance pas non plus
$fx = New-Fixture 'C'
$tip = G $fx.Integ @('rev-parse', 'integ-1')
$r = Run-Tool $fx @('-GateScript', "$Base\gate_failtext.ps1")
Check ($r.Code -eq 1) "C code 1 sur ligne FAIL imprimee (code vu : $($r.Code))"
Check (-not (Is-Anc $fx.Main $tip (Head $fx.Main))) 'C main n avance PAS'

# D : main a du code neuf depuis le depart d'integ-1 -> refus, l'integ n'est pas fusionnee, main intact
$fx = New-Fixture 'D' $true
$mainBefore = Head $fx.Main; $integBefore = Head $fx.Integ
$r = Run-Tool $fx @('-GateScript', "$Base\gate_pass.ps1")
Check ($r.Code -eq 1) "D code 1 : main a du code neuf (code vu : $($r.Code))"
Check ((Head $fx.Main) -eq $mainBefore) 'D main inchange'
Check ((Head $fx.Integ) -eq $integBefore) 'D integ-1 non fusionnee avec main'
Check ($r.Out -match 'z\.cpp') 'D la sortie nomme le fichier de code'

# E : -DryRun -> rien ne bouge, lignes PLAN
$fx = New-Fixture 'E'
Put $fx.Main 'Retours/Q-un.md' "un modifie`r`n"
$mainBefore = Head $fx.Main; $integBefore = Head $fx.Integ
$r = Run-Tool $fx @('-Docs', 'Retours/Q-un.md', '-GateScript', "$Base\gate_pass.ps1", '-DryRun')
Check ($r.Code -eq 0) "E DryRun code 0 (code vu : $($r.Code))"
Check (((Head $fx.Main) -eq $mainBefore) -and ((Head $fx.Integ) -eq $integBefore)) 'E DryRun : aucun commit'
Check ((G $fx.Main @('status', '--short')) -match 'Q-un') 'E DryRun : le doc reste modifie'
Check ($r.Out -match 'PLAN 1' -and $r.Out -match 'PLAN 4') 'E DryRun : lignes PLAN 1 a 4'

# F : un doc NON nomme dirty dans main n'est pas commite
$fx = New-Fixture 'F'
Put $fx.Main 'Retours/Q-un.md' "un modifie`r`n"
Put $fx.Main 'Retours/Q-deux.md' "deux modifie`r`n"
$r = Run-Tool $fx @('-Docs', 'Retours/Q-un.md', '-GateScript', "$Base\gate_pass.ps1")
Check (@((G $fx.Main @('log', '--format=%H', '--', 'Retours/Q-deux.md')) -split "`n" | Where-Object { $_ }).Count -eq 1) 'F le doc non nomme n est pas commite (1 commit : init)'
Check ((G $fx.Main @('status', '--short')) -match 'Q-deux') 'F le doc non nomme reste modifie dans main'

# G : -IntegRoot n'est pas sur la branche demandee -> refus
$fx = New-Fixture 'G'
G $fx.Integ @('checkout', '-q', '-b', 'autre') | Out-Null
$mainBefore = Head $fx.Main
$r = Run-Tool $fx @('-GateScript', "$Base\gate_pass.ps1")
Check ($r.Code -eq 1) "G code 1 : mauvaise branche dans IntegRoot (code vu : $($r.Code))"
Check ((Head $fx.Main) -eq $mainBefore) 'G main inchange'

# H (bug CLOTURE-1700 du 2026-12-15) : main a PLUSIEURS docs de la racine depuis le depart d'integ-1 ; Out-String joint
# les lignes de git par CRLF, un decoupage sur "`n" seul laissait un `r et Auto_Journey_Jour.md`r ne passait plus $DocRe
$fx = New-Fixture 'H'
Put $fx.Main 'Auto_Journey_Jour.md' "jour`r`n"
Put $fx.Main 'EtapeDefini.md' "etapes`r`n"
G $fx.Main @('add', 'Auto_Journey_Jour.md', 'EtapeDefini.md') | Out-Null; G $fx.Main @('commit', '-q', '-m', 'docs racine') | Out-Null
$tip = G $fx.Integ @('rev-parse', 'integ-1')
$r = Run-Tool $fx @('-GateScript', "$Base\gate_pass.ps1")
Check ($r.Code -eq 0) "H code 0 : 2 docs de la racine sur main ne sont pas du code (sortie : $(($r.Out -replace '\s+', ' ').Trim()))"
Check (Is-Anc $fx.Main $tip (Head $fx.Main)) 'H main contient le tip d integ-1'

# nettoyage
try { Remove-Item -Recurse -Force $Base -ErrorAction SilentlyContinue } catch { }
if ($fail -gt 0) { Write-Output "=> $fail FAIL"; exit 1 } else { Write-Output '=> merge_integ_test : tout vert'; exit 0 }
