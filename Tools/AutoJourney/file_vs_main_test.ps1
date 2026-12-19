# file_vs_main_test.ps1 (SAURON-1915, prio:316 + prio:317) : teste file_vs_main.ps1 sur un depot git TEMPORAIRE et un faux Auto_Journey_File.md.
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\file_vs_main_test.ps1   (code 0 = vert, 1 = rouge)
# Fichier ASCII seul. Le test lance le VRAI script sur un VRAI depot : les shas viennent de git, jamais recopies.
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$tool = Join-Path $here 'file_vs_main.ps1'
$tmp = Join-Path $env:TEMP ('file_vs_main_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $tmp | Out-Null
$fail = 0; $ok = 0
function Check([string]$Name, [bool]$Cond, [string]$Detail = '') {
    if ($Cond) { $script:ok++; Write-Output "  ok   $Name" } else { $script:fail++; Write-Output "  ROUGE $Name $Detail" }
}
function Invoke-TestGit([string[]]$GitArgs) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $o = & git -C $tmp -c user.name=t -c user.email=t@t -c commit.gpgsign=false @GitArgs 2>&1 | Out-String
    $ErrorActionPreference = $prev
    return $o.Trim()
}

Write-Output "file_vs_main_test : depot temporaire $tmp"
Invoke-TestGit @('init', '-q', '-b', 'main') | Out-Null
[IO.File]::WriteAllText((Join-Path $tmp 'a.txt'), "a`n")
Invoke-TestGit @('add', 'a.txt') | Out-Null
Invoke-TestGit @('commit', '-q', '-m', 'A in main') | Out-Null
$shaA = Invoke-TestGit @('rev-parse', '--short=9', 'HEAD')
Invoke-TestGit @('checkout', '-q', '-b', 'feat') | Out-Null
[IO.File]::WriteAllText((Join-Path $tmp 'b.txt'), "b`n")
Invoke-TestGit @('add', 'b.txt') | Out-Null
Invoke-TestGit @('commit', '-q', '-m', 'B only on feat') | Out-Null
$shaB = Invoke-TestGit @('rev-parse', '--short=9', 'HEAD')
Invoke-TestGit @('checkout', '-q', 'main') | Out-Null
Check 'fixture : shas A et B distincts et non vides' (($shaA.Length -ge 7) -and ($shaB.Length -ge 7) -and ($shaA -ne $shaB)) "A=$shaA B=$shaB"

$lines = @(
    'En-tete libre sans prio:99 ni sha 1234567',
    "- [ ] {prio:1 wt:X} (sans C++, outil) fait par ZED-1 : correctif $shaA",
    "- [ ] {prio:2 wt:X} (sans C++) branche prete, tip $shaB pas encore fusionne",
    '- [ ] {prio:3 wt:X} (sans C++) tout est fait, DANS main depuis hier',
    "- [x] {prio:4 wt:X} (sans C++) deja cochee, $shaA",
    '- [ ] {prio:5 wt:X} (C++, lot, Legions) un acteur de carte neuf',
    '- [ ] {prio:6 wt:X} (cartes, EDITEUR SEUL, sans C++) regenerer les cartes',
    '- [ ] {prio:7 wt:X} (outil, scripts) un outil PowerShell',
    '- [ ] {prio:8 wt:X} (C++ + editeur) lot C++ et regeneration',
    '- [ ] {prio:9 wt:X} (sans C++) date 20261219 et sha inconnu 1234abc9 : rien de perime',
    '- [ ] {prio:10 wt:X} (sans C++) le correctif est PAS DANS main, a integrer',
    "- [ ] {prio:11 wt:X} (sans C++) rouge $shaB, correctif $shaA seul dans main",
    '- [~] {prio:12 wt:X} (C++) en cours, DANS main ne compte pas'
)
$file = Join-Path $tmp 'Auto_Journey_File.md'
[IO.File]::WriteAllText($file, (($lines -join "`r`n") + "`r`n"))

$ErrorActionPreference = 'Continue'
$out = (& powershell -NoProfile -ExecutionPolicy Bypass -File $tool -File $file -Repo $tmp 2>&1 | Out-String)
$code = $LASTEXITCODE
$ErrorActionPreference = 'Stop'
Write-Output $out
$rows = $out -split "`r?`n"
function RowTxt([string]$Kind, [int]$Prio) { return ((Row $Kind $Prio) -join ' / ') }
function Row([string]$Kind, [int]$Prio) { return @($rows | Where-Object { $_ -match ('^' + $Kind + '\b') -and $_ -match ('\bprio:' + $Prio + '\b') }) }

Check 'code de sortie 0' ($code -eq 0) "code=$code"
# prio:316 : lignes perimees
Check 'perimee : sha ancetre de main (prio:1)' ((Row 'PERIMEE' 1).Count -eq 1)
Check 'perimee : la sortie nomme le sha trouve dans main' ((RowTxt 'PERIMEE' 1) -match [regex]::Escape($shaA))
Check 'perimee : texte DANS main (prio:3)' ((Row 'PERIMEE' 3).Count -eq 1)
Check 'perimee : sha hors main seul = pas perimee (prio:2)' ((Row 'PERIMEE' 2).Count -eq 0)
Check 'perimee : ligne cochee [x] ignoree (prio:4)' ((Row 'PERIMEE' 4).Count -eq 0)
Check 'perimee : date et sha inconnu ne comptent pas (prio:9)' ((Row 'PERIMEE' 9).Count -eq 0)
Check 'perimee : PAS DANS main ne compte pas (prio:10)' ((Row 'PERIMEE' 10).Count -eq 0)
Check 'perimee : un sha dans main parmi d autres = perimee (prio:11)' ((Row 'PERIMEE' 11).Count -eq 1)
Check 'perimee : ligne [~] ignoree (prio:12)' ((Row 'PERIMEE' 12).Count -eq 0)
Check 'perimee : exactement 3 lignes perimees (prio:1, 3, 11)' (@($rows | Where-Object { $_ -match '^PERIMEE\b' }).Count -eq 3)
# prio:317 : classement
Check 'classe : C++ (prio:5)' ((RowTxt 'CLASSE' 5) -match 'C\+\+\s*$' -and (Row 'CLASSE' 5).Count -eq 1)
Check 'classe : editeur (prio:6, sans C++ ne rend pas la ligne C++)' ((RowTxt 'CLASSE' 6) -match 'editeur\s*$')
Check 'classe : script seul (prio:7)' ((RowTxt 'CLASSE' 7) -match 'script seul\s*$')
Check 'classe : C++ et editeur (prio:8)' ((RowTxt 'CLASSE' 8) -match 'C\+\+ et editeur\s*$')
Check 'classe : sans C++ seul = script seul (prio:1)' ((RowTxt 'CLASSE' 1) -match 'script seul\s*$')
Check 'classe : une ligne ouverte par tache, aucune pour [x] ni [~]' ((Row 'CLASSE' 4).Count -eq 0 -and (Row 'CLASSE' 12).Count -eq 0 -and @($rows | Where-Object { $_ -match '^CLASSE\b' }).Count -eq 10)
Check 'synthese : ligne file_vs_main avec les comptes' (($out -match 'file_vs_main : 10 ouverte\(s\), 3 perimee\(s\)') -and ($out -match 'C\+\+=1') -and ($out -match 'editeur=1') -and ($out -match 'C\+\+ et editeur=1') -and ($out -match 'script seul=7'))
# erreurs
$ErrorActionPreference = 'Continue'
$out2 = (& powershell -NoProfile -ExecutionPolicy Bypass -File $tool -File (Join-Path $tmp 'absent.md') -Repo $tmp 2>&1 | Out-String)
$code2 = $LASTEXITCODE
$ErrorActionPreference = 'Stop'
Check 'fichier absent : code 2 et message ERREUR' (($code2 -eq 2) -and ($out2 -match 'ERREUR')) "code=$code2 $out2"

Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
Write-Output "file_vs_main_test : $ok ok, $fail rouge(s)"
if ($fail -gt 0) { exit 1 } else { exit 0 }
