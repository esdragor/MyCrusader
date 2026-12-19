# cancel_hint_gathered_test.ps1 : the cancel hint of the running specialization option (Script/UI/HOLSpecializationSlot.as,
# namespace HOLSpecializationSlot, key CancelHint, OptionLabelOf; CELEBORN-1300) must be GATHERED and COMPILED, not only typed in the
# .po files: Game.manifest and the three Game.archive know the key, and each language's Game.locres (what the game reads) holds the
# .po's translation of it. Without a GatherText run the key sits in the .po (typed by hand) but the game shows the French source in en / ja.
# The check counts the "HOLSpecializationSlot,CancelHint" entry of the manifest (namespace + key together, not the HOLGameScreen one).
# Usage : powershell -ExecutionPolicy Bypass -File <this file> [-Root <worktree>]   (output: PASS/FAIL per case, exit 1 on any FAIL)
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path)

$dir = Join-Path $Root 'Content\Localization\Game'
$ns = 'HOLSpecializationSlot'
$key = 'CancelHint'
$fail = 0

function Test-Case([string]$Name, [bool]$Ok) {
    if ($Ok) { "PASS $Name" } else { "FAIL $Name"; $script:fail++ }
}

function Test-Contains([byte[]]$Haystack, [string]$Needle) {
    # locres stores a string as UTF-16LE when it has non-ASCII characters, as single bytes otherwise: try both.
    foreach ($enc in [Text.Encoding]::Unicode, [Text.Encoding]::ASCII) {
        $n = $enc.GetBytes($Needle)
        if ($enc -eq [Text.Encoding]::ASCII -and $Needle -match '[^\x00-\x7F]') { continue }
        for ($i = 0; $i -le $Haystack.Length - $n.Length; $i++) {
            if ($Haystack[$i] -ne $n[0]) { continue }
            $same = $true
            for ($j = 1; $j -lt $n.Length; $j++) { if ($Haystack[$i + $j] -ne $n[$j]) { $same = $false; break } }
            if ($same) { return $true }
        }
    }
    return $false
}

function Read-PoEntry([string]$Path, [string]$Context) {
    # msgstr of "Namespace,Key" (msgid when msgstr is empty, the native language), $null when absent.
    $text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
    foreach ($m in [regex]::Matches($text, 'msgctxt "([^"]+)"\r?\nmsgid "((?:[^"\\]|\\.)*)"\r?\nmsgstr "((?:[^"\\]|\\.)*)"')) {
        if ($m.Groups[1].Value -ne $Context) { continue }
        $value = $m.Groups[3].Value
        if ($value -eq '') { $value = $m.Groups[2].Value }
        return [regex]::Unescape($value)
    }
    return $null
}

function Has-NamespaceKey([string]$Json, [string]$Namespace, [string]$KeyName) {
    # In the manifest / archive JSON the namespace opens a "Namespace": "<ns>" block that holds "Key": "<key>" entries up to the next namespace.
    $start = $Json.IndexOf("`"Namespace`": `"$Namespace`"")
    if ($start -lt 0) { return $false }
    $next = $Json.IndexOf('"Namespace":', $start + 10)
    if ($next -lt 0) { $next = $Json.Length }
    return $Json.Substring($start, $next - $start).Contains("`"Key`": `"$KeyName`"")
}

$manifest = [IO.File]::ReadAllText((Join-Path $dir 'Game.manifest'), [Text.Encoding]::UTF8)
Test-Case "manifest knows $ns,$key" (Has-NamespaceKey $manifest $ns $key)

foreach ($lang in 'fr', 'en', 'ja') {
    $archive = [IO.File]::ReadAllText((Join-Path $dir "$lang\Game.archive"), [Text.Encoding]::UTF8)
    $locres = [IO.File]::ReadAllBytes((Join-Path $dir "$lang\Game.locres"))
    $expected = Read-PoEntry (Join-Path $dir "$lang\Game.po") "$ns,$key"
    Test-Case "$lang archive knows $ns,$key" (Has-NamespaceKey $archive $ns $key)
    Test-Case "$lang po translates $ns,$key" ($null -ne $expected -and $expected -ne '')
    Test-Case "$lang locres holds the .po text of $ns,$key" ($null -ne $expected -and (Test-Contains $locres $expected))
}

if ($fail -gt 0) { "cancel_hint_gathered_test: $fail FAIL"; exit 1 }
"cancel_hint_gathered_test: all PASS"
exit 0
