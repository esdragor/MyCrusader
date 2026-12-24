# launch_wave.ps1 (CELEBORN-1255, prio:12, axe 2 du 2026-12-11) : prepares EVERY enonce of a wave in ONE call and returns the list to launch.
# Measure that led to it : 5 agents prepared but never launched in wave 1 (29 min), blocking Agent calls of 14-22 min in wave 2. The chief now runs this script once,
# then sends ALL the Agent calls in ONE message (one prompt per LANCER line below). session_gate Launch fails a Jour row whose agent did not start 2 min after its
# ENONCE (VAGUE-DEMARRAGE) ; while this script prepares the wave it sets HOL_WAVE_PREPARING=1 so the rows of the wave itself are only a WARN.
# Spec file (UTF-8), one agent per line, blank lines and lines starting with # ignored :  AGENT | ROOT | TASK | FLAGS | TACHE
#   FLAGS (optional) = launch_agent.ps1 switches/values : -Cpp -Bug -Recette -After -Diag -Integration -Minutes N -Domain "<words>" -Prio N (GALADRIEL-0955, prio:331 : the agent's file line ; without -Cpp launch_agent runs file_vs_main.ps1 -SansCpp -Prio N and a C++ / editor line is a FAIL for that agent, the others are still prepared ; always give -Prio N for an agent without C++)
#   TACHE (optional) = extra enonce lines, "\n" separates lines.
# Output : the launch_agent.ps1 line of each agent (PASS ... / FAIL ...), then one `LANCER <AGENT> : <prompt>` line per prepared agent, then `VAGUE n/m prets`.
# Exit : 0 every line prepared ; 1 at least one FAIL (the others are still prepared) ; 2 spec unusable. A FAIL line never stops the others.
# Usage : launch_wave.ps1 -Spec <file> [-FeuVert <file>] [-MainRoot <copie principale>]   (tests : -JourFile -EnonceDir -GateScript -Now -NoGate -DomainsFile). Test : launch_wave_test.ps1.
param(
  [Parameter(Mandatory = $true)][string]$Spec,
  [string]$FeuVert = '',
  [string]$MainRoot = 'C:\Users\baudo\Documents\MyCrusader',
  [string]$JourFile = '',
  [string]$EnonceDir = '',
  [string]$GateScript = '',
  [string]$DomainsFile = '',
  [string]$QueueFile = '',
  [string]$QueueRepo = '',
  [string]$Now = '',
  [switch]$NoGate
)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Launch = Join-Path $Here 'launch_agent.ps1'
if (-not (Test-Path -LiteralPath $Spec -PathType Leaf)) { Write-Output "FAIL spec introuvable : $Spec"; exit 2 }
$specLines = @([IO.File]::ReadAllLines($Spec, (New-Object Text.UTF8Encoding $false)) | Where-Object { $_.Trim() -and $_.TrimStart() -notmatch '^#' })
if ($specLines.Count -eq 0) { Write-Output "FAIL spec vide : $Spec"; exit 2 }
$env:HOL_WAVE_PREPARING = '1'
$ok = 0
$floored = 0
$prompts = New-Object System.Collections.Generic.List[string]
try {
  foreach ($ln in $specLines) {
    $f = @($ln -split '\|' | ForEach-Object { $_.Trim() })
    if ($f.Count -lt 3 -or -not $f[0] -or -not $f[1] -or -not $f[2]) { Write-Output "FAIL ligne illisible (AGENT | ROOT | TASK | FLAGS) : $ln"; continue }
    $agent = $f[0]
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Launch, '-Agent', $agent, '-Root', $f[1], '-Task', $f[2], '-MainRoot', $MainRoot)
    if ($f.Count -ge 4 -and $f[3]) {
      foreach ($tok in [regex]::Matches($f[3], '"([^"]*)"|(\S+)')) { $a += $(if ($tok.Groups[1].Success) { $tok.Groups[1].Value } else { $tok.Groups[2].Value }) }
    }
    if ($f.Count -ge 5 -and $f[4]) { $a += @('-Tache', $f[4].Replace('\n', "`r`n")) }
    if ($FeuVert) { $a += @('-FeuVert', $FeuVert) }
    if ($JourFile) { $a += @('-JourFile', $JourFile) }
    if ($EnonceDir) { $a += @('-EnonceDir', $EnonceDir) }
    if ($GateScript) { $a += @('-GateScript', $GateScript) }
    if ($DomainsFile) { $a += @('-DomainsFile', $DomainsFile) }
    if ($QueueFile) { $a += @('-QueueFile', $QueueFile) }
    if ($QueueRepo) { $a += @('-QueueRepo', $QueueRepo) }
    if ($Now) { $a += @('-Now', $Now) }
    if ($NoGate) { $a += '-NoGate' }
    $res = (@(& powershell.exe @a 2>&1 | ForEach-Object { "$_" }) -join ' ').Trim()
    if ($LASTEXITCODE -eq 0 -and $res -match '^PASS \S+ arret \S+ enonce (.+?)( WARN .*)?$') {
      $ok++
      Write-Output $res
      if ($res -match 'WARN -Minutes \d+ plus court que le plancher -Cpp') { $floored++ }
      $prompts.Add(('LANCER {0} : Lis {1} et ex{2}cute-le. Ne contacte aucune autre session Claude.' -f $agent, $Matches[1], [char]0xE9))
    }
    else { Write-Output ("FAIL $agent : " + ($res -replace '^FAIL\s*', '')) }
  }
}
finally { $env:HOL_WAVE_PREPARING = '' }
# FARAMIR-1801 (prio:4) : the wave member list, so session_gate Launch only FAILs a launcher of THIS wave (the main session launching an integration / essay / close only gets a WARN).
if ($ok -gt 0) {
  $wvDir = if ($EnonceDir) { $EnonceDir } else { Join-Path $MainRoot 'Docs\Rapports' }
  $wvNames = @($prompts | ForEach-Object { ($_ -split ' ')[1] })
  if (Test-Path -LiteralPath $wvDir -PathType Container) { [IO.File]::WriteAllText((Join-Path $wvDir ('WAVE-' + $(if ($Now) { ($Now -replace ':', '') + '00' } else { (Get-Date).ToString('HHmmss') }) + '.txt')), (($wvNames -join "`r`n") + "`r`n"), (New-Object Text.UTF8Encoding $false)) }
}
foreach ($p in $prompts) { Write-Output $p }
# FARAMIR-1813 (prio:4 a) : the chief's Agent call BLOQUE until the last agent of the message ends, run_in_background or not (CHEF-V1-1205, V1-1325, V2-1315, V3-1627, V4-1520, VAGUE1-1012, VAGUE2-2102 ...).
# Said here because the chief reads this output right before sending the calls. Ascii only (the script runs under Windows PowerShell 5.1).
if ($ok -gt 0) { Write-Output 'NOTE-CHEF : l appel Agent BLOQUE le chef jusqu a la fin du DERNIER agent du message (run_in_background sans effet, ~20 rapports CHEF-*) : envoie tous les LANCER dans UN message, donne le meme arret a tous (-Minutes ; sans -Minutes un agent -Cpp a 45 min et les autres 30 min : arrets differents), ne promets pas de relance a chaque fin d agent (relance par tour, apres le retour du message).' }
# SAURON-1625t (prio:4 bis) : launch_agent.ps1 raises a -Cpp agent given a -Minutes shorter than 45 to the -Cpp floor (45 min) and says so on its PASS line ; the chief must know the stops of the wave differ.
if ($floored -gt 0) { Write-Output ('NOTE-CHEF : ' + $floored + ' agent(s) -Cpp releve(s) a 45 min (plancher -Cpp, un -Minutes plus court ne le reduit plus) : leur arret est plus tard que celui des autres agents de la vague (voir WARN sur leur ligne PASS).') }
Write-Output ('VAGUE {0}/{1} prets' -f $ok, $specLines.Count)
exit $(if ($ok -eq $specLines.Count) { 0 } else { 1 })
