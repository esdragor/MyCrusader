# ide_diag_state.ps1 : STUB (red step, ARWEN-1320) - does nothing yet.
param(
  [string]$Settings = (Join-Path $env:USERPROFILE '.claude\settings.json'),
  [string]$Plugin = 'clangd-shiva@shiva-lsp',
  [string]$Keep = 'unreal-angelscript-shiva@shiva-lsp',
  [int]$ClangdCount = -1,
  [ValidateSet('', 'Off', 'On')][string]$Expect = ''
)
Write-Output 'IDE_DIAG: stub'
exit 0
