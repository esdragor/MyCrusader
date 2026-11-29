# launch_window_test.ps1 : FARAMIR-0932c, L32-1 (Auto_Journey_Checklist) : `session_gate.ps1 -Phase Launch -Isolated` refuse un lancement d'agent
# isole hors fenetre de passage du veilleur (minutes :07 a :11 et :37 a :41) ; sans -Isolated (lancement en lot) la regle ne dit rien.
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier>   (code de sortie = nombre de cas rouges ; n'ecrit que dans %TEMP%)
# Effet teste : la sortie REELLE du vrai session_gate.ps1 (ligne FAIL / PASS L32-1), l'heure est injectee par -At HH:mm.
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Gate = Join-Path $Here 'session_gate.ps1'
$env:HOL_GATE_SKIP_NW = '1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('lwtest-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Tmp | Out-Null
$Repo = Join-Path $Tmp 'Repo'
& git.exe init -q $Repo 2>&1 | Out-Null
$Root = Join-Path $Tmp 'HeroesOfLiberty-LW'
New-Item -ItemType Directory -Path $Root | Out-Null

function Run-Gate([string]$At, [bool]$Isolated) {
  $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Gate, '-Phase', 'Launch', '-End', '23:59', '-Root', $Root, '-WorktreeRepo', $Repo, '-WorktreesDir', $Tmp, '-At', $At)
  if ($Isolated) { $a += '-Isolated' }
  (& powershell @a 2>&1 | Out-String)
}

try {
  # Hors fenetre : un lancement isole est refuse (FAIL L32-1).
  foreach ($t in '10:20', '10:36', '10:12', '10:06', '10:42') {
    $o = Run-Gate $t $true
    Check ($o -match '(?m)^FAIL .*L32-1') "L32-1 isole a $t (hors :07-:11 / :37-:41) -> FAIL L32-1" $o
  }
  # Dans la fenetre : PASS, aucun FAIL L32-1.
  foreach ($t in '10:07', '10:09', '10:11', '10:37', '10:41') {
    $o = Run-Gate $t $true
    Check (($o -match '(?m)^PASS .*L32-1') -and -not ($o -match '(?m)^FAIL .*L32-1')) "L32-1 isole a $t (dans la fenetre) -> PASS L32-1" $o
  }
  # Sans -Isolated (lancement en lot) : la regle ne s'applique pas, meme hors fenetre.
  $o = Run-Gate '10:20' $false
  Check (-not ($o -match '(?m)^FAIL .*L32-1')) 'L32-1 lancement en lot (sans -Isolated) a 10:20 -> aucun FAIL L32-1' $o
} finally {
  Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
}
Write-Output ("launch_window_test : {0} rouge(s)" -f $Fails)
exit $Fails
