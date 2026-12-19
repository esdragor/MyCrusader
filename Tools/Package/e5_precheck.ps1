# e5_precheck.ps1 - veille de l'essai reseau E5 (prio:227, GLORFINDEL-1300) : controle SANS essai reseau reel.
# Lit (jamais n'ecrit) le dossier du gestionnaire (Saved\Manager) et le kit des amis :
#   1. kit : HOLLauncher.exe, hpatchz.exe, servers.json (url + cle) presents ; cle == Saved\Manager\access_key.txt ;
#      HOLLauncher.exe du kit == Versions\launcher\<latest>\HOLLauncher.exe (kit non perime)
#   2. version publiee : Versions\latest.txt -> published.txt, manifest.json, notes.txt / .en / .ja non vides ;
#      chaque fichier du manifest present en .gz et de sha256 egal ; Servers\<version>\HeroesOfLibertyServer.exe
#   3. (sauf -SkipNet) DuckDNS == IP publique ; regles de pare-feu TCP 7700 + UDP 7777-7799 ; gestionnaire a l'ecoute (WARN)
# Derniere ligne : "PASS ..." (code 0) ou "FAIL n ..." (code 1). Un WARN ne fait pas echouer.
param(
    [string]$Manager,
    [string]$Kit,
    [switch]$SkipNet
)
$ErrorActionPreference = 'Stop'
$script:fails = 0
$script:warns = 0
function Ok([string]$m)   { Write-Host "ok   $m" }
function Bad([string]$m)  { Write-Host "FAIL $m"; $script:fails++ }
function Warn([string]$m) { Write-Host "WARN $m"; $script:warns++ }

if (-not $Manager) {
    $cands = @()
    if ($env:HOL_MANAGER_DIR) { $cands += $env:HOL_MANAGER_DIR }
    $cands += (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'Saved\Manager')
    $cands += 'C:\Users\baudo\Documents\MyCrusader\Saved\Manager'
    $Manager = ($cands | Where-Object { Test-Path -LiteralPath (Join-Path $_ 'access_key.txt') } | Select-Object -First 1)
    if (-not $Manager) { Write-Host 'FAIL 1 dossier du gestionnaire introuvable (-Manager)'; exit 1 }
}
if (-not $Kit) { $Kit = Join-Path (Split-Path -Parent $Manager) 'Kit\HOLLauncher-kit.zip' }
Write-Host "Manager = $Manager"
Write-Host "Kit     = $Kit"

function Sha256Hex([byte[]]$bytes) {
    $h = New-Object Security.Cryptography.SHA256Managed
    try { return (($h.ComputeHash($bytes) | ForEach-Object { $_.ToString('x2') }) -join '') } finally { $h.Dispose() }
}
function Read-Trim([string]$p) { if (Test-Path -LiteralPath $p) { return ([IO.File]::ReadAllText($p)).Trim() } else { return $null } }

# ---------- 1. kit ----------
Add-Type -AssemblyName System.IO.Compression.FileSystem
$accessKey = Read-Trim (Join-Path $Manager 'access_key.txt')
if (-not $accessKey) { Bad 'cle d acces : Saved\Manager\access_key.txt absent ou vide' }
if (-not (Test-Path -LiteralPath $Kit)) {
    Bad "kit absent : $Kit"
} else {
    $zip = [IO.Compression.ZipFile]::OpenRead($Kit)
    try {
        $byName = @{}
        foreach ($e in $zip.Entries) { $byName[$e.Name] = $e }
        foreach ($n in 'HOLLauncher.exe', 'hpatchz.exe', 'servers.json') {
            if ($byName.ContainsKey($n) -and $byName[$n].Length -gt 0) { Ok "kit contient $n ($($byName[$n].Length) o)" } else { Bad "kit : $n absent ou vide" }
        }
        if ($byName.ContainsKey('servers.json')) {
            $sr = New-Object IO.StreamReader($byName['servers.json'].Open())
            try { $sjText = $sr.ReadToEnd() } finally { $sr.Dispose() }
            try {
                $sj = $sjText | ConvertFrom-Json
                $srv = $sj.servers | Select-Object -First 1
                if ($srv.url -match '^https?://[^/\s]+:\d+') { Ok "kit servers.json url = $($srv.url)" } else { Bad "kit servers.json : url invalide ($($srv.url))" }
                if ($accessKey -and $srv.key -eq $accessKey) { Ok 'kit servers.json : cle identique a access_key.txt' } else { Bad 'cle du kit differente de access_key.txt (ou absente)' }
            } catch { Bad "kit servers.json illisible : $($_.Exception.Message)" }
        }
        # lanceur du kit == lanceur courant
        $lv = Read-Trim (Join-Path $Manager 'Versions\launcher\latest.txt')
        $cur = if ($lv) { Join-Path $Manager "Versions\launcher\$lv\HOLLauncher.exe" } else { $null }
        if ($cur -and (Test-Path -LiteralPath $cur) -and $byName.ContainsKey('HOLLauncher.exe')) {
            $ms = New-Object IO.MemoryStream
            $es = $byName['HOLLauncher.exe'].Open()
            try { $es.CopyTo($ms) } finally { $es.Dispose() }
            $kitHash = Sha256Hex $ms.ToArray(); $ms.Dispose()
            $curHash = Sha256Hex ([IO.File]::ReadAllBytes($cur))
            if ($kitHash -eq $curHash) { Ok "kit : HOLLauncher.exe == lanceur $lv (sha256 $($kitHash.Substring(0,8)))" } else { Bad "kit PERIME : HOLLauncher.exe du kit ($($kitHash.Substring(0,8))) != lanceur $lv ($($curHash.Substring(0,8))) : refaire make_kit.ps1" }
        } else { Bad "lanceur courant introuvable (Versions\launcher\latest.txt = '$lv')" }
    } finally { $zip.Dispose() }
}

# ---------- 2. version publiee ----------
$ver = Read-Trim (Join-Path $Manager 'Versions\latest.txt')
if (-not $ver) {
    Bad 'Versions\latest.txt absent ou vide'
} else {
    $vd = Join-Path $Manager "Versions\$ver"
    if (-not (Test-Path -LiteralPath $vd)) {
        Bad "latest.txt = $ver mais Versions\$ver n existe pas (l ami ne pourra pas installer)"
    } else {
        Ok "latest.txt = $ver"
        if (Test-Path -LiteralPath (Join-Path $vd 'published.txt')) { Ok "Versions\$ver\published.txt present" } else { Bad "Versions\$ver\published.txt absent (publication non terminee)" }
        foreach ($n in 'notes.txt', 'notes.en.txt', 'notes.ja.txt') {
            $p = Join-Path $vd $n
            if ((Test-Path -LiteralPath $p) -and ((Get-Item -LiteralPath $p).Length -gt 0)) { Ok "$n non vide" } else { Bad "Versions\$ver\$n absent ou vide" }
        }
        $mf = Join-Path $vd 'manifest.json'
        if (-not (Test-Path -LiteralPath $mf)) {
            Bad "Versions\$ver\manifest.json absent"
        } else {
            $man = Get-Content -LiteralPath $mf -Raw -Encoding UTF8 | ConvertFrom-Json
            $files = @($man.files)
            if ($man.version -ne $ver) { Bad "manifest.version = $($man.version) != latest.txt $ver" }
            $missing = 0; $corrupt = 0; $checked = 0
            foreach ($f in $files) {
                $gzp = Join-Path $vd ('files\' + ($f.path -replace '/', '\') + '.gz')
                if (-not (Test-Path -LiteralPath $gzp)) { $missing++; Bad "fichier du manifest absent : $($f.path)"; continue }
                $fs = [IO.File]::OpenRead($gzp)
                try {
                    $g = New-Object IO.Compression.GZipStream($fs, [IO.Compression.CompressionMode]::Decompress)
                    $h = New-Object Security.Cryptography.SHA256Managed
                    $hex = (($h.ComputeHash($g) | ForEach-Object { $_.ToString('x2') }) -join '')
                    $h.Dispose(); $g.Dispose()
                } catch { $hex = 'illisible' } finally { $fs.Dispose() }
                $checked++
                if ($hex -ne $f.sha256) { $corrupt++; Bad "sha256 different du manifest : $($f.path)" }
            }
            if ($missing -eq 0 -and $corrupt -eq 0) { Ok "manifest : $($files.Count) fichiers presents, sha256 egaux ($checked verifies)" }
        }
        $srvExe = Join-Path $Manager "Servers\$ver\HeroesOfLibertyServer.exe"
        if (Test-Path -LiteralPath $srvExe) { Ok "Servers\$ver\HeroesOfLibertyServer.exe present" } else { Bad "Servers\$ver\HeroesOfLibertyServer.exe absent (aucun salon ne pourra demarrer en $ver)" }
    }
}

# ---------- 3. reseau (lecture seule, aucun ecouteur, aucun paquet UDP) ----------
if (-not $SkipNet) {
    $hostName = $null
    if ($srv -and $srv.url -match '^https?://([^/:]+)') { $hostName = $Matches[1] }
    if ($hostName) {
        try {
            $dns = [Net.Dns]::GetHostAddresses($hostName) | ForEach-Object { $_.IPAddressToString } | Select-Object -First 1
            $pub = (Invoke-RestMethod 'https://api.ipify.org' -TimeoutSec 10).ToString().Trim()
            if ($dns -eq $pub) { Ok "$hostName = $dns = IP publique" } else { Bad "$hostName = $dns mais IP publique = $pub (DuckDNS a mettre a jour)" }
        } catch { Warn "DNS / IP publique non verifiables : $($_.Exception.Message)" }
    }
    try {
        $rules = Get-NetFirewallRule -Direction Inbound -Action Allow -Enabled True -ErrorAction Stop
        $tcp7700 = $false; $udpOk = $false
        foreach ($r in $rules) {
            $pf = $r | Get-NetFirewallPortFilter
            if ($pf.Protocol -eq 'TCP' -and (@($pf.LocalPort) -contains '7700')) { $tcp7700 = $true }
            if ($pf.Protocol -eq 'UDP' -and (@($pf.LocalPort) -contains '7777-7799')) { $udpOk = $true }
        }
        if ($tcp7700) { Ok 'pare-feu : TCP 7700 entrant autorise' } else { Bad 'pare-feu : aucune regle entrante TCP 7700' }
        if ($udpOk) { Ok 'pare-feu : UDP 7777-7799 entrant autorise' } else { Bad 'pare-feu : aucune regle entrante UDP 7777-7799' }
    } catch { Warn "pare-feu non lisible : $($_.Exception.Message)" }
    $listen = Get-NetTCPConnection -LocalPort 7700 -State Listen -ErrorAction SilentlyContinue
    if ($listen) { Ok 'gestionnaire a l ecoute sur TCP 7700' } else { Warn 'gestionnaire PAS lance (rien sur TCP 7700) : lancer "Gestionnaire HOL.bat" avant l essai' }
}

if ($script:fails -gt 0) { Write-Host "FAIL $script:fails ($script:warns WARN)"; exit 1 }
Write-Host "PASS e5_precheck ($script:warns WARN)"
exit 0
