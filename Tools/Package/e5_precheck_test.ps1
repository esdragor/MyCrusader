# e5_precheck_test.ps1 - tests e5_precheck.ps1 on a fixture Manager tree (no network, no firewall, no real kit).
# Code 0 = green. GLORFINDEL-1300 (prio:227, essai reseau E5 du 2026-12-20).
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$script = Join-Path $here 'e5_precheck.ps1'
$work = Join-Path $env:TEMP ('e5_precheck_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$fails = 0
function Check([string]$name, [bool]$ok) {
    if ($ok) { Write-Host "ok   $name" } else { Write-Host "FAIL $name"; $script:fails++ }
}
function New-Fixture([string]$dir) {
    $mgr = Join-Path $dir 'Manager'
    $ver = Join-Path $mgr 'Versions\1.2.3'
    New-Item -ItemType Directory -Force (Join-Path $ver 'files\Game') | Out-Null
    New-Item -ItemType Directory -Force (Join-Path $mgr 'Servers\1.2.3') | Out-Null
    New-Item -ItemType Directory -Force (Join-Path $mgr 'Versions\launcher\7') | Out-Null
    [IO.File]::WriteAllText((Join-Path $mgr 'access_key.txt'), "KEY-abc123-secret`r`n")
    [IO.File]::WriteAllText((Join-Path $mgr 'Versions\latest.txt'), '1.2.3')
    [IO.File]::WriteAllText((Join-Path $mgr 'Versions\launcher\latest.txt'), '7')
    [IO.File]::WriteAllBytes((Join-Path $mgr 'Versions\launcher\7\HOLLauncher.exe'), [byte[]](1..200))
    [IO.File]::WriteAllText((Join-Path $ver 'published.txt'), '2026-12-19T09:00:38Z')
    foreach ($n in 'notes.txt', 'notes.en.txt', 'notes.ja.txt') { [IO.File]::WriteAllText((Join-Path $ver $n), 'notes') }
    # one game file stored gzipped, as publish.ps1 does
    $raw = [Text.Encoding]::ASCII.GetBytes('hello game file')
    $fs = [IO.File]::Create((Join-Path $ver 'files\Game\a.bin.gz'))
    $gz = New-Object IO.Compression.GZipStream($fs, [IO.Compression.CompressionMode]::Compress)
    $gz.Write($raw, 0, $raw.Length); $gz.Dispose(); $fs.Dispose()
    $sha = (New-Object Security.Cryptography.SHA256Managed).ComputeHash($raw)
    $hex = ($sha | ForEach-Object { $_.ToString('x2') }) -join ''
    $manifest = @{ format = 1; version = '1.2.3'; files = @(@{ path = 'Game/a.bin'; size = $raw.Length; sha256 = $hex }) }
    [IO.File]::WriteAllText((Join-Path $ver 'manifest.json'), ($manifest | ConvertTo-Json -Depth 5))
    [IO.File]::WriteAllBytes((Join-Path $mgr 'Servers\1.2.3\HeroesOfLibertyServer.exe'), [byte[]](1..50))
    # kit zip
    $kitDir = Join-Path $dir 'kitsrc'
    New-Item -ItemType Directory -Force $kitDir | Out-Null
    Copy-Item (Join-Path $mgr 'Versions\launcher\7\HOLLauncher.exe') $kitDir
    [IO.File]::WriteAllBytes((Join-Path $kitDir 'hpatchz.exe'), [byte[]](1..20))
    [IO.File]::WriteAllText((Join-Path $kitDir 'LISEZMOI.txt'), 'lisez-moi')
    [IO.File]::WriteAllText((Join-Path $kitDir 'servers.json'), '{"servers":[{"name":"HOL","url":"http://example.invalid:7700","key":"KEY-abc123-secret"}]}')
    $kit = Join-Path $dir 'kit.zip'
    Compress-Archive -Path (Join-Path $kitDir '*') -DestinationPath $kit -Force
    return @{ Manager = $mgr; Kit = $kit; Version = $ver; KitSrc = $kitDir }
}
function Run-Precheck($fx) {
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $script -Manager $fx.Manager -Kit $fx.Kit -SkipNet 2>&1 | Out-String
    return @{ Code = $LASTEXITCODE; Out = $out }
}
try {
    # 1. good fixture passes
    $fx = New-Fixture (Join-Path $work 'good')
    $r = Run-Precheck $fx
    Check 'good fixture: exit 0' ($r.Code -eq 0)
    Check 'good fixture: last line starts with PASS' (($r.Out.Trim() -split "`r?`n")[-1] -like 'PASS*')

    # 2. kit key different from access_key.txt
    $fx = New-Fixture (Join-Path $work 'badkey')
    [IO.File]::WriteAllText((Join-Path $fx.Manager 'access_key.txt'), 'OTHER-KEY')
    $r = Run-Precheck $fx
    Check 'key mismatch: exit 1' ($r.Code -eq 1)
    Check 'key mismatch: names the kit key' ($r.Out -match 'FAIL.*cle')

    # 3. a game file missing from the published version
    $fx = New-Fixture (Join-Path $work 'missing')
    Remove-Item (Join-Path $fx.Version 'files\Game\a.bin.gz')
    $r = Run-Precheck $fx
    Check 'missing game file: exit 1' ($r.Code -eq 1)
    Check 'missing game file: names Game/a.bin' ($r.Out -match 'Game/a\.bin')

    # 4. game file corrupted (hash differs from manifest)
    $fx = New-Fixture (Join-Path $work 'corrupt')
    $raw = [Text.Encoding]::ASCII.GetBytes('tampered content')
    $fs = [IO.File]::Create((Join-Path $fx.Version 'files\Game\a.bin.gz'))
    $gz = New-Object IO.Compression.GZipStream($fs, [IO.Compression.CompressionMode]::Compress)
    $gz.Write($raw, 0, $raw.Length); $gz.Dispose(); $fs.Dispose()
    $r = Run-Precheck $fx
    Check 'corrupt game file: exit 1' ($r.Code -eq 1)

    # 5. latest.txt points to a version that is not published
    $fx = New-Fixture (Join-Path $work 'nolatest')
    [IO.File]::WriteAllText((Join-Path $fx.Manager 'Versions\latest.txt'), '9.9.9')
    $r = Run-Precheck $fx
    Check 'latest.txt unpublished: exit 1' ($r.Code -eq 1)
    Check 'latest.txt unpublished: names 9.9.9' ($r.Out -match '9\.9\.9')

    # 6. kit launcher older than the current launcher
    $fx = New-Fixture (Join-Path $work 'oldlauncher')
    [IO.File]::WriteAllBytes((Join-Path $fx.Manager 'Versions\launcher\7\HOLLauncher.exe'), [byte[]](5..99))
    $r = Run-Precheck $fx
    Check 'kit launcher stale: exit 1' ($r.Code -eq 1)

    # 7. server exe absent for the published version
    $fx = New-Fixture (Join-Path $work 'noserver')
    Remove-Item (Join-Path $fx.Manager 'Servers\1.2.3\HeroesOfLibertyServer.exe')
    $r = Run-Precheck $fx
    Check 'server exe missing: exit 1' ($r.Code -eq 1)
}
finally {
    if (Test-Path $work) { Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue }
}
if ($fails -gt 0) { Write-Host "e5_precheck_test: $fails FAIL"; exit 1 }
Write-Host 'e5_precheck_test: PASS'
exit 0
