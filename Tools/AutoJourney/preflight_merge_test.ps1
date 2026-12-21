# preflight_merge_test.ps1 (AGTABLE-1155, brief_commun 3n) : session_gate -Phase Merge sur une branche EN RETARD sur main.
# Chemin ordinaire (-AgentName FARAMIR-1) : FAIL (preflight_merge REFUSE) ; chemin -Integration (-Integration -AgentName INTEG-1) : WARN, jamais FAIL
# (INTEG-1045 et INTEG-1110 ont fusionne quand meme). Le reste du pre-vol ne s'assouplit pas : un fichier suivi sale qui bloque l'avance rapide reste un FAIL
# meme avec -Integration. Depot temporaire (jamais la copie principale). Code 0 = vert, 1 = rouge. Fichier ASCII.
$ErrorActionPreference = 'Continue'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Gate = Join-Path $here 'session_gate.ps1'
$Pre = Join-Path $here 'preflight_merge.ps1'
$Tmp = Join-Path $env:TEMP ('preflight_merge_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$FM = Join-Path $Tmp 'main'
New-Item -ItemType Directory -Path (Join-Path $FM 'Tools\AutoJourney') -Force | Out-Null
Copy-Item -LiteralPath $Pre -Destination (Join-Path $FM 'Tools\AutoJourney\preflight_merge.ps1')
$ok = 0; $fail = 0
function Check([string]$Name, [bool]$Cond, [string]$Detail = '') { if ($Cond) { $script:ok++; Write-Output "  ok   $Name" } else { $script:fail++; Write-Output "  ROUGE $Name $Detail" } }
function G { param([string[]]$GitArgs) & git.exe -C $FM -c user.name=t -c user.email=t@t @GitArgs 2>&1 | Out-Null }
G @('init', '-q', '-b', 'main')
Set-Content -Path (Join-Path $FM 'a.txt') -Value 'a'; Set-Content -Path (Join-Path $FM 'b.txt') -Value 'b'
G @('add', '.'); G @('commit', '-q', '-m', 'base')
G @('checkout', '-q', '-b', 'feat')
Set-Content -Path (Join-Path $FM 'b.txt') -Value 'b feat'; G @('add', 'b.txt'); G @('commit', '-q', '-m', 'feat work')
G @('checkout', '-q', 'main')
Set-Content -Path (Join-Path $FM 'a.txt') -Value 'a main'; G @('add', 'a.txt'); G @('commit', '-q', '-m', 'main moved on')
G @('add', '.'); G @('commit', '-q', '-m', 'tools copy') 2>$null
$behind = (& git.exe -C $FM rev-list --count 'feat..main' 2>$null)
Write-Output "preflight_merge_test : depot $FM, feat en retard de $behind commit(s) sur main"
Check 'montage : feat en retard sur main' ([int]$behind -ge 1) "behind=$behind"

# preflight_merge direct
$o1 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Pre -Branch feat -Main $FM | Out-String; $c1 = $LASTEXITCODE
Check 'preflight_merge ordinaire : REFUSE + code 1' (($c1 -eq 1) -and ($o1 -match '\(1\) REFUSE')) "code=$c1 $o1"
$o2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Pre -Branch feat -Main $FM -Integration | Out-String; $c2 = $LASTEXITCODE
Check 'preflight_merge -Integration : WARN + code 0, pas de REFUSE' (($c2 -eq 0) -and ($o2 -match '\(1\) WARN') -and ($o2 -notmatch 'REFUSE|BLOQUE')) "code=$c2 $o2"

# session_gate -Phase Merge, chemin ordinaire ET chemin -Integration, -AgentName transmis (brief_commun 3n)
$g1 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Gate -Phase Merge -MainDir $FM -MainRoot $FM -Branches feat -AgentName 'FARAMIR-1' | Out-String
Check 'gate Merge chemin ordinaire : FAIL feat (retard sur main)' ($g1 -match '(?m)^FAIL feat : .*\(1\) REFUSE') $g1
$g2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Gate -Phase Merge -MainDir $FM -MainRoot $FM -Branches feat -Integration -AgentName 'INTEG-1' | Out-String
Check 'gate Merge -Integration : WARN feat, aucun FAIL feat' (($g2 -match '(?m)^WARN feat : .*\(1\) WARN') -and ($g2 -notmatch '(?m)^FAIL feat')) $g2

# un fichier suivi sale que la branche change bloque l'avance rapide : FAIL meme avec -Integration
Set-Content -Path (Join-Path $FM 'b.txt') -Value 'b dirty'
$g3 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Gate -Phase Merge -MainDir $FM -MainRoot $FM -Branches feat -Integration -AgentName 'INTEG-1' | Out-String
Check 'gate Merge -Integration : fichier sale qui bloque l''avance rapide = toujours FAIL' ($g3 -match '(?m)^FAIL feat : .*\(2\) REFUSE') $g3

Remove-Item -LiteralPath $Tmp -Recurse -Force -ErrorAction SilentlyContinue
Write-Output "preflight_merge_test : $ok ok, $fail rouge(s)"
if ($fail -eq 0) { Write-Output 'preflight_merge_test : VERT'; exit 0 } else { Write-Output 'preflight_merge_test : ROUGE'; exit 1 }
