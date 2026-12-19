# ide_diag_session.ps1 : couper / remettre les diagnostics clang de l'IDE pendant une Auto Journey, SANS toucher aux settings globaux (FARAMIR-1813, prio:271).
# Ecrit seulement <Root>\.claude\settings.local.json (reglage local du projet, ignore par git) : enabledPlugins."clangd-shiva@shiva-lsp" = false ; le plugin Angelscript n'est pas touche.
# -Mode Off     : coupe le plugin clangd pour ce projet ; l'ancienne valeur (absente / true / false) est gardee dans <Root>\.claude\ide_diag_session.prev.
# -Mode Restore : remet l'ancienne valeur (absente = la cle disparait ; fichier cree par nous et devenu vide = supprime) et efface le .prev.
# Le reglage ne vaut qu'apres /reload-plugins (ou une session neuve) : verifier ensuite par ide_diag_state.ps1 -Expect Off (il lit ce reglage local ; STALE = un clangd.exe vit encore).
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\ide_diag_session.ps1 -Mode Off [-Root C:\Users\baudo\Documents\MyCrusader]
# Sortie : une ligne IDE_DIAG_SESSION: ... ; code 0 fait, 2 dossier .claude introuvable. Test : ide_diag_session_test.ps1
param(
  [Parameter(Mandatory = $true)][ValidateSet('Off', 'Restore')][string]$Mode,
  [string]$Root = 'C:\Users\baudo\Documents\MyCrusader',
  [string]$Plugin = 'clangd-shiva@shiva-lsp'
)
$claude = Join-Path $Root '.claude'
if (-not (Test-Path -LiteralPath $claude -PathType Container)) {
  Write-Output "IDE_DIAG_SESSION: NO_CLAUDE_DIR ($claude)"
  exit 2
}
$loc = Join-Path $claude 'settings.local.json'
$prevFile = Join-Path $claude 'ide_diag_session.prev'
$utf8 = New-Object Text.UTF8Encoding $false

function Read-Local {
  if (Test-Path -LiteralPath $loc -PathType Leaf) {
    $t = [IO.File]::ReadAllText($loc)
    if ($t.Trim()) { return (ConvertFrom-Json -InputObject $t) }
  }
  return [pscustomobject]@{}
}
function Get-Value($j) {
  $ep = $j.PSObject.Properties['enabledPlugins']
  if ($null -eq $ep -or $null -eq $ep.Value) { return $null }
  $pr = $ep.Value.PSObject.Properties[$Plugin]
  if ($null -eq $pr) { return $null }
  return [bool]$pr.Value
}
function Set-Value($j, $v) {
  # $v = $null : la cle disparait (et enabledPlugins s'il devient vide) ; sinon true / false
  $ep = $j.PSObject.Properties['enabledPlugins']
  if ($null -eq $v) {
    if ($null -ne $ep -and $null -ne $ep.Value -and $null -ne $ep.Value.PSObject.Properties[$Plugin]) { $ep.Value.PSObject.Properties.Remove($Plugin) }
    if ($null -ne $ep -and $null -ne $ep.Value -and @($ep.Value.PSObject.Properties).Count -eq 0) { $j.PSObject.Properties.Remove('enabledPlugins') }
    return
  }
  if ($null -eq $ep) { $j | Add-Member -NotePropertyName enabledPlugins -NotePropertyValue ([pscustomobject]@{}); $ep = $j.PSObject.Properties['enabledPlugins'] }
  if ($null -ne $ep.Value.PSObject.Properties[$Plugin]) { $ep.Value.PSObject.Properties[$Plugin].Value = $v }
  else { $ep.Value | Add-Member -NotePropertyName $Plugin -NotePropertyValue $v }
}
function Write-Local($j) { [IO.File]::WriteAllText($loc, ((ConvertTo-Json -InputObject $j -Depth 20) + "`r`n"), $utf8) }

if ($Mode -eq 'Off') {
  $fileExisted = Test-Path -LiteralPath $loc -PathType Leaf
  $j = Read-Local
  if (-not (Test-Path -LiteralPath $prevFile)) {
    $old = Get-Value $j
    $rec = [pscustomobject]@{ fileExisted = $fileExisted; value = $old }
    [IO.File]::WriteAllText($prevFile, (ConvertTo-Json -InputObject $rec -Compress), $utf8)
  }
  Set-Value $j $false
  Write-Local $j
  Write-Output "IDE_DIAG_SESSION: Off $loc (plugin $Plugin = false ; /reload-plugins puis ide_diag_state.ps1 -Expect Off)"
  exit 0
}

# Restore
if (-not (Test-Path -LiteralPath $prevFile)) {
  Write-Output 'IDE_DIAG_SESSION: Restore rien a remettre (pas de .prev)'
  exit 0
}
$rec = ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($prevFile))
$j = Read-Local
$v = if ($null -eq $rec.value) { $null } else { [bool]$rec.value }
Set-Value $j $v
if (-not [bool]$rec.fileExisted -and @($j.PSObject.Properties).Count -eq 0) { Remove-Item -LiteralPath $loc -Force -ErrorAction SilentlyContinue }
else { Write-Local $j }
Remove-Item -LiteralPath $prevFile -Force
Write-Output "IDE_DIAG_SESSION: Restore $loc (plugin $Plugin = $(if ($null -eq $v) { 'absent' } else { $v }))"
exit 0
