# GateTrace.ps1 (GLORFINDEL-0130) : journal du gate de lancement, a dot-sourcer depuis session_gate.ps1 et launch_agent.ps1.
# Cause : CHEF-VAGUE4-2350 (00:5x) a vu `session_gate.ps1 -Phase Launch` rendre le code 255 (-196608 dans launch_agent.ps1) sans ligne FAIL ; le gate ne sort que par `exit 0` / `exit 1`
# (derniere ligne de session_gate.ps1) : un autre code = processus tue, plante ou lance d'une facon qui n'est pas la sienne. 3 rejeux (GLORFINDEL-0130 01:3x) ne le reproduisent pas :
# ce journal garde la preuve du prochain. Une ligne `GATE START` a l'entree et `GATE END code=N` a la sortie normale : un START SANS END = processus tue ou plante AVANT sa fin ;
# un END avec un code hors 0 et 1 est impossible ; `GATE HORS CONTRAT` (ecrite par launch_agent.ps1) = code recu hors 0 et 1, avec la chaine des parents et la fin de la sortie.
# Journal : -GateLog de launch_agent.ps1 (qui le passe au gate par $env:HOL_GATE_LOG), sinon $env:HOL_GATE_LOG, sinon <TEMP>\hol_gate_launch.log.
function Get-GateTracePath([string]$Explicit = '') {
  if ($Explicit) { return $Explicit }
  if ($env:HOL_GATE_LOG) { return $env:HOL_GATE_LOG }
  return (Join-Path ([IO.Path]::GetTempPath()) 'hol_gate_launch.log')
}
# Chaine des parents d'un processus, du plus proche au plus lointain : "pid:nom <- pid:nom ..." (8 niveaux au plus ; jamais d'exception).
function Get-GateParentChain([int]$StartPid) {
  try {
    $parts = @(); $cur = $StartPid
    for ($i = 0; $i -lt 8 -and $cur -gt 0; $i++) {
      $pr = Get-CimInstance Win32_Process -Filter "ProcessId=$cur" -ErrorAction Stop
      if (-not $pr) { $parts += "${cur}:(disparu)"; break }
      $parts += ("{0}:{1}" -f $pr.ProcessId, $pr.Name)
      $cur = [int]$pr.ParentProcessId
    }
    return ($parts -join ' <- ')
  } catch { return "(chaine illisible : $($_.Exception.Message))" }
}
# Ajoute des lignes horodatees au journal ; une erreur d'ecriture ne change JAMAIS le code du gate (try/catch).
function Add-GateTrace([string]$Path, [string[]]$Lines) {
  try {
    $stamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $text = ($Lines | ForEach-Object { if ($_ -match '^\s') { $_ } else { "$stamp $_" } }) -join "`r`n"
    [IO.File]::AppendAllText($Path, $text + "`r`n")
  } catch { }
}
