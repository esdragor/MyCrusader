# ide_diag_session_test.ps1 : ide_diag_session.ps1 coupe / remet le plugin clangd par le reglage LOCAL du projet, et ide_diag_state.ps1 le voit (FARAMIR-1813, prio:271).
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\ide_diag_session_test.ps1
# Aucun vrai reglage touche : dossier temporaire, settings globaux factices, -ClangdCount injecte. Code 0 = vert, 1 = rouge.
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$session = Join-Path $here 'ide_diag_session.ps1'
$state = Join-Path $here 'ide_diag_state.ps1'
$tmp = Join-Path $env:TEMP ('ide_diag_session_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path (Join-Path $tmp 'root\.claude') -Force | Out-Null
$root = Join-Path $tmp 'root'
$loc = Join-Path $root '.claude\settings.local.json'
$prev = Join-Path $root '.claude\ide_diag_session.prev'
$glob = Join-Path $tmp 'global.json'
[IO.File]::WriteAllText($glob, '{"enabledPlugins":{"clangd-shiva@shiva-lsp":true,"unreal-angelscript-shiva@shiva-lsp":true}}', (New-Object Text.UTF8Encoding $false))
$fail = 0
function Check([string]$Name, [bool]$Ok, [string]$Got) {
  if ($Ok) { Write-Output "  ok    $Name" } else { Write-Output "  ROUGE $Name -> $Got"; $script:fail++ }
}
function Sess([string]$Mode) { $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $session -Mode $Mode -Root $root; return [pscustomobject]@{ Code = $LASTEXITCODE; Line = (@($o) -join ' ') } }
function State() { $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $state -Settings $glob -LocalSettings $loc -ClangdCount 0; return (@($o) -join ' ') }
function Plugins() { if (Test-Path -LiteralPath $loc) { return ([IO.File]::ReadAllText($loc) | ConvertFrom-Json).enabledPlugins } else { return $null } }
try {
  Check 'avant : le reglage global laisse le plugin ON' ((State) -match 'verdict=ON') (State)

  # 1. pas de fichier local : Off le cree, garde les autres cles, ide_diag_state voit OFF
  $r = Sess 'Off'
  $p = Plugins
  Check 'Off (pas de fichier) : settings.local.json cree, clangd = false' ($r.Code -eq 0 -and $null -ne $p -and $p.'clangd-shiva@shiva-lsp' -eq $false) "$($r.Code) $($r.Line)"
  Check 'Off : ide_diag_state lit le reglage local = OFF' ((State) -match 'verdict=OFF') (State)
  Check 'Off : le plugin Angelscript n est pas touche (pas de cle ajoutee)' ($null -ne $p -and $null -eq $p.PSObject.Properties['unreal-angelscript-shiva@shiva-lsp']) "p=$p"
  $r = Sess 'Restore'
  Check 'Restore (fichier cree par nous) : settings.local.json supprime, .prev efface' ($r.Code -eq 0 -and -not (Test-Path -LiteralPath $loc) -and -not (Test-Path -LiteralPath $prev)) "$($r.Code) $($r.Line)"
  Check 'Restore : ide_diag_state revient a ON' ((State) -match 'verdict=ON') (State)

  # 2. fichier local existant avec d autres reglages : ils survivent a Off puis Restore
  [IO.File]::WriteAllText($loc, '{"permissions":{"allow":["Bash(git status)"]},"enabledPlugins":{"clangd-shiva@shiva-lsp":true}}', (New-Object Text.UTF8Encoding $false))
  $r = Sess 'Off'
  $j = [IO.File]::ReadAllText($loc) | ConvertFrom-Json
  Check 'Off (fichier existant) : clangd false et permissions gardees' ($j.enabledPlugins.'clangd-shiva@shiva-lsp' -eq $false -and $j.permissions.allow[0] -eq 'Bash(git status)') ([IO.File]::ReadAllText($loc))
  $r = Sess 'Restore'
  $j = [IO.File]::ReadAllText($loc) | ConvertFrom-Json
  Check 'Restore (fichier existant) : clangd true remis, permissions gardees, fichier garde' ($j.enabledPlugins.'clangd-shiva@shiva-lsp' -eq $true -and $j.permissions.allow[0] -eq 'Bash(git status)' -and -not (Test-Path -LiteralPath $prev)) ([IO.File]::ReadAllText($loc))

  # 3. Restore sans Off : rien a faire, code 0, aucun fichier cree
  Remove-Item -LiteralPath $loc -Force
  $r = Sess 'Restore'
  Check 'Restore sans Off : code 0, rien cree' ($r.Code -eq 0 -and -not (Test-Path -LiteralPath $loc)) "$($r.Code) $($r.Line)"

  # 4. dossier invalide : code 2
  $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $session -Mode Off -Root (Join-Path $tmp 'absent'); $c = $LASTEXITCODE
  Check 'dossier .claude absent : code 2, rien cree' ($c -eq 2 -and -not (Test-Path -LiteralPath (Join-Path $tmp 'absent'))) "$c $(@($o) -join ' ')"
}
finally {
  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
if ($fail -gt 0) { Write-Output "ide_diag_session_test: $fail ROUGE"; exit 1 }
Write-Output 'ide_diag_session_test: vert'
exit 0
