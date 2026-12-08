# merge_build_gate.ps1 (SAURON-1108, prio:23) : STUB (rouge) ; l'implementation vient au commit suivant.
param(
  [Parameter(Mandatory = $true)][string]$Root,
  [string]$MainBranch = 'main',
  [string]$BuildScript = '',
  [string]$GateScript = '',
  [string]$AgentName = '',
  [switch]$Integration,
  [string]$FeuVert = '',
  [switch]$Cpp
)
Write-Output 'FAIL merge_build_gate : non implemente'
exit 2
