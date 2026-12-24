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
Invoke-TestGit @('commit', '-q', '-m', 'B only on feat prio:9') | Out-Null
$shaB = Invoke-TestGit @('rev-parse', '--short=9', 'HEAD')
Invoke-TestGit @('checkout', '-q', 'main') | Out-Null
[IO.File]::WriteAllText((Join-Path $tmp 'c.txt'), "c`n")
Invoke-TestGit @('add', 'c.txt') | Out-Null
Invoke-TestGit @('commit', '-q', '-m', 'C tool done prio:7 ; unrelated prio:200 prio:100 ; prio:13 prio:14 prio:15 prio:16') | Out-Null
$shaC = Invoke-TestGit @('rev-parse', '--short=9', 'HEAD')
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
# prio:7 (HALDIR-1025) : ETAPE0 voit un commit de main qui cite deja prio:N (git log main --grep), pas seulement les autres branches
# FARAMIR-1625t (prio:7 bis) : un commit qui cite prio:N ne suffit PAS (L53 donnee DEJA_MAIN a tort) : sans preuve de livraison complete = A_VERIFIER
Check 'a verifier : prio:7 cite par un commit de main mais la ligne reste ouverte sans preuve = A_VERIFIER avec le sha, pas DEJA_MAIN' ((Row 'A_VERIFIER' 7).Count -eq 1 -and (Row 'DEJA_MAIN' 7).Count -eq 0 -and ((RowTxt 'A_VERIFIER' 7) -match [regex]::Escape($shaC.Substring(0, 7)))) ((RowTxt 'A_VERIFIER' 7))
[IO.File]::WriteAllText((Join-Path $tmp 'd.txt'), "d`n")
Invoke-TestGit @('add', 'd.txt') | Out-Null
Invoke-TestGit @('commit', '-q', '-m', 'Docs: tracking line only prio:5 ; Merge noise') | Out-Null
$outD = (& powershell -NoProfile -ExecutionPolicy Bypass -File $tool -File $file -Repo $tmp 2>&1 | Out-String)
Check 'deja main : un commit "Docs:" qui cite prio:5 ne compte pas (bruit de suivi)' (($outD -split "`r?`n" | Where-Object { $_ -match '^(DEJA_MAIN|A_VERIFIER)\b.*\bprio:5\b' }).Count -eq 0)
Check 'deja main : prio:9 cite seulement sur une autre branche = rien' ((Row 'DEJA_MAIN' 9).Count -eq 0 -and (Row 'A_VERIFIER' 9).Count -eq 0)
Check 'deja main : prio:2 ne prend pas prio:200, prio:1 et prio:10 ne prennent pas prio:100' (((Row 'DEJA_MAIN' 2).Count + (Row 'DEJA_MAIN' 1).Count + (Row 'DEJA_MAIN' 10).Count + (Row 'A_VERIFIER' 2).Count + (Row 'A_VERIFIER' 1).Count + (Row 'A_VERIFIER' 10).Count) -eq 0)
Check 'a verifier : exactement une ligne A_VERIFIER (prio:7), aucune DEJA_MAIN, la synthese les compte' ((@($rows | Where-Object { $_ -match '^A_VERIFIER\b' }).Count -eq 1) -and (@($rows | Where-Object { $_ -match '^DEJA_MAIN\b' }).Count -eq 0) -and ($out -match 'deja_main=0') -and ($out -match 'a_verifier=1'))
# prio:317 restes (SAURON-1950) : -SansCpp refuse une ligne C++ / editeur pour un agent sans C++ ; -Prio N ne regarde que cette ligne
function Invoke-Tool([string[]]$ToolArgs) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $o = (& powershell -NoProfile -ExecutionPolicy Bypass -File $tool -File $file -Repo $tmp @ToolArgs 2>&1 | Out-String)
    $c = $LASTEXITCODE
    $ErrorActionPreference = $prev
    return [pscustomobject]@{ Out = $o; Code = $c; Rows = @($o -split "`r?`n") }
}
function RefusRows($R, [int]$P) { return @($R.Rows | Where-Object { $_ -match '^REFUS\b' -and $_ -match ('\bprio:' + $P + '\b') }) }
function OtherRows($R, [int]$P) { return @($R.Rows | Where-Object { $_ -match '^(CLASSE|REFUS|PERIMEE)\b' -and $_ -notmatch ('\bprio:' + $P + '\b') }) }
$r5 = Invoke-Tool @('-SansCpp', '-Prio', '5')
Check 'sans C++ : ligne C++ (prio:5) refusee, code 3' (($r5.Code -eq 3) -and ((RefusRows $r5 5).Count -eq 1)) "code=$($r5.Code)"
Check 'sans C++ : REFUS nomme la classe C++ et -Prio 5 ne liste que prio:5' (((RefusRows $r5 5) -join ' ') -match 'C\+\+' -and ((OtherRows $r5 5).Count -eq 0)) ($r5.Out)
$r6 = Invoke-Tool @('-SansCpp', '-Prio', '6')
Check 'sans C++ : ligne editeur (prio:6) refusee, code 3' (($r6.Code -eq 3) -and ((RefusRows $r6 6).Count -eq 1) -and (((RefusRows $r6 6) -join ' ') -match 'editeur')) "code=$($r6.Code)"
$r8 = Invoke-Tool @('-SansCpp', '-Prio', '8')
Check 'sans C++ : ligne C++ et editeur (prio:8) refusee, code 3' (($r8.Code -eq 3) -and ((RefusRows $r8 8).Count -eq 1)) "code=$($r8.Code)"
$r7 = Invoke-Tool @('-SansCpp', '-Prio', '7')
Check 'sans C++ : ligne script seul (prio:7) acceptee, code 0, aucun REFUS' (($r7.Code -eq 0) -and ((RefusRows $r7 7).Count -eq 0) -and (@($r7.Rows | Where-Object { $_ -match '^CLASSE\b.*prio:7\b' }).Count -eq 1)) "code=$($r7.Code)"
$r1 = Invoke-Tool @('-SansCpp', '-Prio', '1')
Check 'sans C++ : ligne "sans C++" (prio:1) acceptee, code 0' (($r1.Code -eq 0) -and ((RefusRows $r1 1).Count -eq 0)) "code=$($r1.Code)"
$r99 = Invoke-Tool @('-SansCpp', '-Prio', '99')
Check 'sans C++ : prio absente de la file ouverte = code 2 et ERREUR' (($r99.Code -eq 2) -and ($r99.Out -match 'ERREUR')) "code=$($r99.Code)"
$r4 = Invoke-Tool @('-SansCpp', '-Prio', '4')
Check 'sans C++ : ligne cochee [x] (prio:4) = introuvable, code 2' ($r4.Code -eq 2) "code=$($r4.Code)"
$rAll = Invoke-Tool @('-SansCpp')
Check 'sans C++ sans -Prio : code 3 et un REFUS par ligne C++ / editeur (prio:5, 6, 8)' (($rAll.Code -eq 3) -and (@($rAll.Rows | Where-Object { $_ -match '^REFUS\b' }).Count -eq 3)) "code=$($rAll.Code)"
$rInfo = Invoke-Tool @('-Prio', '5')
Check '-Prio seul (sans -SansCpp) : information, code 0, aucun REFUS, une CLASSE pour prio:5' (($rInfo.Code -eq 0) -and (@($rInfo.Rows | Where-Object { $_ -match '^REFUS\b' }).Count -eq 0) -and ((OtherRows $rInfo 5).Count -eq 0) -and (@($rInfo.Rows | Where-Object { $_ -match '^CLASSE\b.*prio:5\b' }).Count -eq 1)) "code=$($rInfo.Code)"
# prio:6 (GALADRIEL-1025t) : etiquette (utilisateur) = tache qui attend une validation / decision de l'utilisateur : classe 'utilisateur', refusee a tout agent sans C++ (-SansCpp)
#   ET a un agent C++ (-Autonome : seule la classe utilisateur est refusee, une ligne C++ ou editeur reste donnee a un agent -Cpp) ; le mot dans le texte (hors etiquettes) ne compte pas
$lines2 = @(
    '- [ ] {prio:20 wt:X} (sans C++, utilisateur) valider la planche',
    '- [ ] {prio:21 wt:X} (Interface, UTILISATEUR : decision) choisir entre A et B',
    '- [ ] {prio:22 wt:X} (sans C++) le mot utilisateur est dans le texte seulement',
    '- [ ] {prio:23 wt:X} (C++, utilisateur) lot C++ qui attend une validation',
    '- [ ] {prio:24 wt:X} (cartes, editeur, utilisateur) regenerer puis valider',
    '- [ ] {prio:25 wt:X} (C++, lot) une ligne C++ sans utilisateur',
    '- [ ] {prio:26 wt:X} (sans C++, editeur) un .uasset a regenerer'
)
$file2 = Join-Path $tmp 'Auto_Journey_File_utilisateur.md'
[IO.File]::WriteAllText($file2, (($lines2 -join "`r`n") + "`r`n"))
$file1 = $file
$file = $file2
$u0 = Invoke-Tool @()
$rows = $u0.Rows
Check 'utilisateur : classe utilisateur (prio:20, 21 casse haute, 23 avec C++, 24 avec editeur)' (((RowTxt 'CLASSE' 20) -match 'utilisateur\s*$') -and ((RowTxt 'CLASSE' 21) -match 'utilisateur\s*$') -and ((RowTxt 'CLASSE' 23) -match 'utilisateur\s*$') -and ((RowTxt 'CLASSE' 24) -match 'utilisateur\s*$')) $u0.Out
Check 'utilisateur : le mot dans le texte seulement = script seul (prio:22)' ((RowTxt 'CLASSE' 22) -match 'script seul\s*$') $u0.Out
Check 'utilisateur : synthese avec utilisateur=4 editeur=1 C++=1 script seul=1' (($u0.Out -match 'utilisateur=4') -and ($u0.Out -match 'editeur=1') -and ($u0.Out -match 'C\+\+=1') -and ($u0.Out -match 'script seul=1')) $u0.Out
$u20 = Invoke-Tool @('-SansCpp', '-Prio', '20')
Check 'utilisateur : -SansCpp refuse la ligne (prio:20), code 3, REFUS nomme utilisateur' (($u20.Code -eq 3) -and ((RefusRows $u20 20).Count -eq 1) -and (((RefusRows $u20 20) -join ' ') -match 'utilisateur')) "code=$($u20.Code) $($u20.Out)"
$u22 = Invoke-Tool @('-SansCpp', '-Prio', '22')
Check 'utilisateur : -SansCpp accepte la ligne dont seul le texte dit utilisateur (prio:22), code 0' (($u22.Code -eq 0) -and ((RefusRows $u22 22).Count -eq 0)) "code=$($u22.Code)"
foreach ($up in @(20, 21, 23, 24)) {
    $ua = Invoke-Tool @('-Autonome', '-Prio', [string]$up)
    Check "utilisateur : -Autonome refuse la ligne utilisateur (prio:$up), code 3" (($ua.Code -eq 3) -and ((RefusRows $ua $up).Count -eq 1)) "code=$($ua.Code) $($ua.Out)"
}
foreach ($up in @(22, 25, 26)) {
    $ua = Invoke-Tool @('-Autonome', '-Prio', [string]$up)
    Check "utilisateur : -Autonome laisse passer une ligne sans etiquette utilisateur (prio:$up : texte, C++, editeur), code 0, aucun REFUS" (($ua.Code -eq 0) -and ((RefusRows $ua $up).Count -eq 0)) "code=$($ua.Code) $($ua.Out)"
}
$uAll = Invoke-Tool @('-Autonome')
Check 'utilisateur : -Autonome sans -Prio = un REFUS par ligne utilisateur (4), code 3' (($uAll.Code -eq 3) -and (@($uAll.Rows | Where-Object { $_ -match '^REFUS\b' }).Count -eq 4)) "code=$($uAll.Code)"
# prio:6 bis (ELROND-1625t) : une tache ouverte qui cite un .uasset, un DA_Art_ ou un import Content SANS etiquette (editeur) est classee editeur d office (ligne ETIQUETTE_MANQUANTE) ;
#   (sans editeur) la laisse en script seul ; une etiquette utilisateur ou editeur explicite domine ; le chemin refuse comme une etiquette editeur ecrite (-SansCpp code 3, -Autonome code 0)
$lines3 = @(
    '- [ ] {prio:30 wt:X} (sans C++, outil) importer les icones .uasset dans la grille',
    '- [ ] {prio:31 wt:X} (sans C++) lier DA_Art_Skeleton au squelette',
    '- [ ] {prio:32 wt:X} (sans C++) import des icones depuis Content/UI vers le jeu',
    '- [ ] {prio:33 wt:X} (sans C++, sans editeur) verifier qu aucun .uasset n est touche',
    '- [ ] {prio:34 wt:X} (C++, lot) lot qui lit un fichier .uasset de la carte',
    '- [ ] {prio:35 wt:X} (sans C++, editeur) un .uasset a regenerer',
    '- [ ] {prio:36 wt:X} (sans C++, utilisateur) valider le .uasset de l icone',
    '- [ ] {prio:37 wt:X} (sans C++) import de la liste des unites depuis le CSV',
    '- [ ] {prio:38 wt:X} (sans C++) le dossier Content est decrit dans le guide'
)
$file3 = Join-Path $tmp 'Auto_Journey_File_implicite.md'
[IO.File]::WriteAllText($file3, (($lines3 -join "`r`n") + "`r`n"))
$file = $file3
$i0 = Invoke-Tool @()
$rows = $i0.Rows
foreach ($ip in @(30, 31, 32)) { Check "implicite : prio:$ip cite un asset sans etiquette = classe editeur" ((RowTxt 'CLASSE' $ip) -match 'editeur\s*$') $i0.Out }
Check 'implicite : (sans editeur) garde la ligne en script seul (prio:33)' ((RowTxt 'CLASSE' 33) -match 'script seul\s*$') $i0.Out
Check 'implicite : ligne C++ qui cite un asset = C++ et editeur (prio:34)' ((RowTxt 'CLASSE' 34) -match 'C\+\+ et editeur\s*$') $i0.Out
Check 'implicite : etiquette editeur ecrite = editeur, pas de ligne ETIQUETTE_MANQUANTE (prio:35)' (((RowTxt 'CLASSE' 35) -match 'editeur\s*$') -and (Row 'ETIQUETTE_MANQUANTE' 35).Count -eq 0) $i0.Out
Check 'implicite : etiquette utilisateur domine (prio:36), pas de ligne ETIQUETTE_MANQUANTE' (((RowTxt 'CLASSE' 36) -match 'utilisateur\s*$') -and (Row 'ETIQUETTE_MANQUANTE' 36).Count -eq 0) $i0.Out
Check 'implicite : import sans Content et dossier Content sans import restent script seul (prio:37, 38)' (((RowTxt 'CLASSE' 37) -match 'script seul\s*$') -and ((RowTxt 'CLASSE' 38) -match 'script seul\s*$')) $i0.Out
Check 'implicite : une ligne ETIQUETTE_MANQUANTE par ligne classee d office (prio:30, 31, 32, 34 et pas d autre)' ((@($i0.Rows | Where-Object { $_ -match '^ETIQUETTE_MANQUANTE\b' }).Count -eq 4) -and ((Row 'ETIQUETTE_MANQUANTE' 30).Count -eq 1) -and ((Row 'ETIQUETTE_MANQUANTE' 34).Count -eq 1)) $i0.Out
Check 'implicite : synthese editeur=4 C++ et editeur=1 utilisateur=1 script seul=3' (($i0.Out -match 'editeur=4') -and ($i0.Out -match 'C\+\+ et editeur=1') -and ($i0.Out -match 'utilisateur=1') -and ($i0.Out -match 'script seul=3')) $i0.Out
foreach ($ip in @(30, 31, 32, 34)) {
    $ia = Invoke-Tool @('-SansCpp', '-Prio', [string]$ip)
    Check "implicite : -SansCpp refuse la ligne prio:$ip, code 3, REFUS nomme editeur" (($ia.Code -eq 3) -and ((RefusRows $ia $ip).Count -eq 1) -and (((RefusRows $ia $ip) -join ' ') -match 'editeur')) "code=$($ia.Code) $($ia.Out)"
}
foreach ($ip in @(33, 37, 38)) {
    $ia = Invoke-Tool @('-SansCpp', '-Prio', [string]$ip)
    Check "implicite : -SansCpp laisse passer la ligne prio:$ip, code 0" (($ia.Code -eq 0) -and ((RefusRows $ia $ip).Count -eq 0)) "code=$($ia.Code) $($ia.Out)"
}
$ib = Invoke-Tool @('-Autonome', '-Prio', '30')
Check 'implicite : -Autonome (agent C++) laisse passer la ligne editeur implicite (prio:30), code 0' (($ib.Code -eq 0) -and ((RefusRows $ib 30).Count -eq 0)) "code=$($ib.Code) $($ib.Out)"
$file = $file1
# DEJA_MAIN exige plus qu'un grep d'identifiant : commit de main qui cite prio:N ET preuve (sha dans main ou texte DANS main) ET aucun sous-point ouvert (reste, manque...)
$lines3 = @(
    "- [ ] {prio:13 wt:X} (sans C++) livre, correctif $shaC",
    '- [ ] {prio:14 wt:X} (sans C++) DANS main le correctif, mais le test de liaison manque',
    '- [ ] {prio:15 wt:X} (sans C++) rien a dire ici',
    "- [ ] {prio:16 wt:X} (sans C++) correctif $shaC dans main ; RESTE le branchement",
    "- [ ] {prio:17 wt:X} (sans C++) correctif $shaC dans main, jamais cite par un commit"
)
$file3 = Join-Path $tmp 'Auto_Journey_File_verdict.md'
[IO.File]::WriteAllText($file3, (($lines3 -join "`r`n") + "`r`n"))
$fileSave = $file; $file = $file3
$v0 = Invoke-Tool @()
$file = $fileSave
Check 'verdict : prio:13 (commit cite + sha dans main + aucun sous-point) = DEJA_MAIN' ((($v0.Rows | Where-Object { $_ -match '^DEJA_MAIN L\d+ prio:13 ' }).Count -eq 1) -and (($v0.Rows | Where-Object { $_ -match '^A_VERIFIER L\d+ prio:13 ' }).Count -eq 0)) $v0.Out
Check 'verdict : prio:14 (DANS main mais le test de liaison manque) = A_VERIFIER, pas DEJA_MAIN' ((($v0.Rows | Where-Object { $_ -match '^A_VERIFIER L\d+ prio:14 ' }).Count -eq 1) -and (($v0.Rows | Where-Object { $_ -match '^DEJA_MAIN L\d+ prio:14 ' }).Count -eq 0)) $v0.Out
Check 'verdict : prio:15 (commit cite, aucune preuve) = A_VERIFIER' ((($v0.Rows | Where-Object { $_ -match '^A_VERIFIER L\d+ prio:15 ' }).Count -eq 1) -and (($v0.Rows | Where-Object { $_ -match '^DEJA_MAIN L\d+ prio:15 ' }).Count -eq 0)) $v0.Out
Check 'verdict : prio:16 (sha dans main mais RESTE le branchement) = A_VERIFIER' ((($v0.Rows | Where-Object { $_ -match '^A_VERIFIER L\d+ prio:16 ' }).Count -eq 1) -and (($v0.Rows | Where-Object { $_ -match '^DEJA_MAIN L\d+ prio:16 ' }).Count -eq 0)) $v0.Out
Check 'verdict : prio:17 (aucun commit ne la cite) = ni DEJA_MAIN ni A_VERIFIER' ((($v0.Rows | Where-Object { $_ -match '^(DEJA_MAIN|A_VERIFIER) L\d+ prio:17 ' }).Count -eq 0)) $v0.Out
Check 'verdict : la ligne A_VERIFIER dit pourquoi (sous-point ou aucune preuve)' (((($v0.Rows | Where-Object { $_ -match '^A_VERIFIER L\d+ prio:14 ' }) -join ' ') -match 'sous-point') -and ((($v0.Rows | Where-Object { $_ -match '^A_VERIFIER L\d+ prio:15 ' }) -join ' ') -match 'aucune preuve')) $v0.Out
Check 'verdict : synthese deja_main=1 a_verifier=3, code 0 (information)' (($v0.Out -match 'deja_main=1') -and ($v0.Out -match 'a_verifier=3') -and ($v0.Code -eq 0)) $v0.Out
$rDm = Invoke-Tool @('-Prio', '7')
Check 'a verifier : -Prio 7 rend la ligne A_VERIFIER, code 0 (information)' (($rDm.Code -eq 0) -and (@($rDm.Rows | Where-Object { $_ -match '^A_VERIFIER\b.*prio:7\b' }).Count -eq 1)) "code=$($rDm.Code)"
$rDm2 = Invoke-Tool @('-SansCpp', '-Prio', '7')
Check 'a verifier : -SansCpp -Prio 7 garde la ligne A_VERIFIER et le code 0' (($rDm2.Code -eq 0) -and (@($rDm2.Rows | Where-Object { $_ -match '^A_VERIFIER\b.*prio:7\b' }).Count -eq 1)) "code=$($rDm2.Code)"
# erreurs
$ErrorActionPreference = 'Continue'
$out2 = (& powershell -NoProfile -ExecutionPolicy Bypass -File $tool -File (Join-Path $tmp 'absent.md') -Repo $tmp 2>&1 | Out-String)
$code2 = $LASTEXITCODE
$ErrorActionPreference = 'Stop'
Check 'fichier absent : code 2 et message ERREUR' (($code2 -eq 2) -and ($out2 -match 'ERREUR')) "code=$code2 $out2"

Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
Write-Output "file_vs_main_test : $ok ok, $fail rouge(s)"
if ($fail -gt 0) { exit 1 } else { exit 0 }
