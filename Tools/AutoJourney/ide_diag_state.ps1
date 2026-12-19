# ide_diag_state.ps1 : dit si les diagnostics clang de l'IDE sont coupes (L32-2, OutilsEtProcessus.md prio:271).
# Lecture seule : ne change AUCUN reglage (le plugin se coupe a la main par /plugins puis /reload-plugins).
# Lit enabledPlugins de settings.json et compte les clangd.exe vivants ; une ligne, code de sortie.
#   verdict=OFF   plugin clangd coupe (false ou absent) et aucun clangd.exe
#   verdict=STALE plugin coupe mais clangd.exe encore vivant (/reload-plugins ne l'a pas arrete)
#   verdict=ON    plugin clangd actif
#   KEEP_LOST     le plugin Angelscript (a garder) n'est pas actif
# -Expect Off|On : code 1 si le verdict n'est pas celui attendu (ou KEEP_LOST) ; code 2 si settings.json est introuvable.
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\ide_diag_state.ps1 -Expect Off
# Test : ide_diag_state_test.ps1
param(
  [string]$Settings = (Join-Path $env:USERPROFILE '.claude\settings.json'),
  [string]$Plugin = 'clangd-shiva@shiva-lsp',
  [string]$Keep = 'unreal-angelscript-shiva@shiva-lsp',
  [string]$LocalSettings = 'C:\Users\baudo\Documents\MyCrusader\.claude\settings.local.json',
  [int]$ClangdCount = -1,
  [ValidateSet('', 'Off', 'On')][string]$Expect = ''
)
if (-not (Test-Path -LiteralPath $Settings)) {
  Write-Output "IDE_DIAG: NO_SETTINGS ($Settings)"
  exit 2
}
$json = [IO.File]::ReadAllText($Settings) | ConvertFrom-Json
$plugins = $json.enabledPlugins
# FARAMIR-1813 : le reglage LOCAL du projet (ide_diag_session.ps1 ecrit .claude\settings.local.json) l'emporte sur le global.
$localPlugins = $null
if ($LocalSettings -and (Test-Path -LiteralPath $LocalSettings -PathType Leaf)) {
  $lt = [IO.File]::ReadAllText($LocalSettings)
  if ($lt.Trim()) { $localPlugins = (ConvertFrom-Json -InputObject $lt).enabledPlugins }
}
function Get-Enabled($Name) {
  if ($null -ne $localPlugins) {
    $lp = $localPlugins.PSObject.Properties[$Name]
    if ($null -ne $lp) { return ($lp.Value -eq $true) }
  }
  if ($null -eq $plugins) { return $false }
  $prop = $plugins.PSObject.Properties[$Name]
  return ($null -ne $prop -and $prop.Value -eq $true)
}
$pluginOn = Get-Enabled $Plugin
$keepOn = Get-Enabled $Keep
if ($ClangdCount -lt 0) { $ClangdCount = @(Get-Process -Name clangd -ErrorAction SilentlyContinue).Count }

if ($pluginOn) { $verdict = 'ON' }
elseif ($ClangdCount -gt 0) { $verdict = 'STALE' }
else { $verdict = 'OFF' }

$line = "IDE_DIAG: verdict=$verdict plugin_clangd=$pluginOn clangd=$ClangdCount plugin_angelscript=$keepOn"
if (-not $keepOn) { $line += ' KEEP_LOST' }
Write-Output $line

if ($Expect -ne '' -and ($verdict -ne $Expect.ToUpper() -or -not $keepOn)) { exit 1 }
exit 0
