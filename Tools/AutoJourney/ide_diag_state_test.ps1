# ide_diag_state_test.ps1 : ide_diag_state.ps1 dit si les diagnostics clang de l'IDE sont coupes (L32-2, prio:271).
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\ide_diag_state_test.ps1
# Aucun vrai reglage lu : des settings.json factices et -ClangdCount injecte. Code 0 = vert, 1 = rouge.
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$script = Join-Path $here 'ide_diag_state.ps1'
$tmp = Join-Path $env:TEMP ('ide_diag_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $tmp | Out-Null

function New-Settings([string]$Name, [string]$Json) {
  $p = Join-Path $tmp $Name
  [IO.File]::WriteAllText($p, $Json, (New-Object Text.UTF8Encoding $false))
  return $p
}
function Run([string[]]$ScriptArgs) {
  # hermetique : jamais le vrai reglage local de la copie principale (FARAMIR-1813)
  $ScriptArgs = @('-LocalSettings', (Join-Path $tmp 'nolocal.json')) + $ScriptArgs
  $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $script @ScriptArgs
  return [pscustomobject]@{ Code = $LASTEXITCODE; Line = (@($out) -join ' ') }
}
$fail = 0
function Check([string]$Name, [bool]$Ok, [string]$Got) {
  if ($Ok) { Write-Output "  ok    $Name" } else { Write-Output "  ROUGE $Name -> $Got"; $script:fail++ }
}

try {
  $off = New-Settings 'off.json' '{"enabledPlugins":{"clangd-shiva@shiva-lsp":false,"unreal-angelscript-shiva@shiva-lsp":true}}'
  $on = New-Settings 'on.json' '{"enabledPlugins":{"clangd-shiva@shiva-lsp":true,"unreal-angelscript-shiva@shiva-lsp":true}}'
  $absent = New-Settings 'absent.json' '{"enabledPlugins":{"unreal-angelscript-shiva@shiva-lsp":true}}'
  $lost = New-Settings 'lost.json' '{"enabledPlugins":{"clangd-shiva@shiva-lsp":false,"unreal-angelscript-shiva@shiva-lsp":false}}'

  $r = Run @('-Settings', $off, '-ClangdCount', '0', '-Expect', 'Off')
  Check 'plugin false + 0 clangd = OFF, code 0' ($r.Code -eq 0 -and $r.Line -match 'verdict=OFF') "$($r.Code) $($r.Line)"

  $r = Run @('-Settings', $absent, '-ClangdCount', '0', '-Expect', 'Off')
  Check 'plugin absent + 0 clangd = OFF, code 0' ($r.Code -eq 0 -and $r.Line -match 'verdict=OFF') "$($r.Code) $($r.Line)"

  $r = Run @('-Settings', $on, '-ClangdCount', '0', '-Expect', 'Off')
  Check 'plugin true = ON, refuses -Expect Off (code 1)' ($r.Code -eq 1 -and $r.Line -match 'verdict=ON') "$($r.Code) $($r.Line)"

  $r = Run @('-Settings', $on, '-ClangdCount', '1', '-Expect', 'On')
  Check 'plugin true + clangd = ON, accepts -Expect On (code 0)' ($r.Code -eq 0 -and $r.Line -match 'verdict=ON') "$($r.Code) $($r.Line)"

  $r = Run @('-Settings', $off, '-ClangdCount', '2', '-Expect', 'Off')
  Check 'plugin false but 2 clangd.exe alive = STALE (reload did not stop them), code 1' ($r.Code -eq 1 -and $r.Line -match 'verdict=STALE' -and $r.Line -match 'clangd=2') "$($r.Code) $($r.Line)"

  $r = Run @('-Settings', $lost, '-ClangdCount', '0', '-Expect', 'Off')
  Check 'angelscript plugin also off = KEEP_LOST, code 1' ($r.Code -eq 1 -and $r.Line -match 'KEEP_LOST') "$($r.Code) $($r.Line)"

  $r = Run @('-Settings', (Join-Path $tmp 'missing.json'))
  Check 'missing settings file = NO_SETTINGS, code 2' ($r.Code -eq 2 -and $r.Line -match 'NO_SETTINGS') "$($r.Code) $($r.Line)"
}
finally {
  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
if ($fail -gt 0) { Write-Output "ide_diag_state_test: $fail ROUGE"; exit 1 }
Write-Output 'ide_diag_state_test: vert'
exit 0
