# file_vs_main.ps1 (SAURON-1915, prio:316 + prio:317) : compare la file de travail a main, sans rien ecrire.
#  1. PERIMEE : chaque ligne ouverte "- [ ]" de Auto_Journey_File.md dont un sha cite est ancetre de main (git merge-base --is-ancestor)
#     ou dont le texte dit "DANS main" (ligne a cocher par la session principale ; l'outil ne modifie jamais la file).
#  2. CLASSE : chaque ligne ouverte est classee d'apres ses ETIQUETTES (le premier groupe entre parentheses apres {prio:N wt:X}) :
#     "C++" (etiquette C++ sans "sans C++"), "editeur" (etiquette editeur), "C++ et editeur", sinon "script seul" ;
#     un agent sans C++ ne recoit ni une ligne "C++" ni une ligne "editeur" (prio:317 : Haldir improductif des vagues 1 et 3).
#     prio:6 bis (ELROND-1625t) : une ligne qui cite un .uasset, un DA_Art_ ou un import Content/ sans etiquette (editeur) est classee editeur d office (ligne ETIQUETTE_MANQUANTE) ; (sans editeur) l en dispense.
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\file_vs_main.ps1 [-File <Auto_Journey_File.md>] [-Repo <depot>] [-Main main]
#   Sortie : une ligne "PERIMEE L<n> prio:<N> wt:<W> : ..." par ligne perimee, une ligne "CLASSE L<n> prio:<N> wt:<W> : <classe>" par
#   ligne ouverte, puis "file_vs_main : N ouverte(s), P perimee(s) ; C++=a editeur=b C++ et editeur=c script seul=d".
#   Code 0 ; code 2 + une ligne "ERREUR : ..." si le fichier, le depot ou la branche est introuvable.
#   -Prio N : ne regarde que la ligne ouverte prio:N (code 2 + ERREUR si aucune ligne ouverte n'a cette prio).
#   -Autonome (GALADRIEL-1025t, prio:6) : refuse seulement les lignes de classe "utilisateur" (etiquette (utilisateur) : validation / decision de l utilisateur), meme pour un agent C++ ; code 3 s il y en a une. -SansCpp les refuse aussi.
#   -SansCpp (SAURON-1950, prio:317 restes) : pour un agent sans C++, ajoute une ligne "REFUS L<n> prio:<N> wt:<W> : <classe> : ..." par ligne
#     ouverte classee C++, editeur ou C++ et editeur, et rend le code 3 s'il y en a une (ETAPE0 et le chef lancent "-SansCpp -Prio N" avant de
#     donner la ligne a un agent sans C++ : code 3 = ne pas la donner). Sans -SansCpp, le classement ne refuse rien (code 0).
#   DEJA_MAIN (HALDIR-1025, prio:7 : ETAPE0 verifie git log main, pas seulement les autres branches) : une ligne
#     "DEJA_MAIN L<n> prio:<N> wt:<W> : <k> commit(s) de main citent prio:<N> ... : <sha> <sujet> | ..." par ligne ouverte dont la prio est
#     citee dans le message d'un commit de main (git log main -E --grep, prio:20 ne prend pas prio:200) ; information, code inchange ;
#     la synthese ajoute deja_main=<n>. A lire AVANT de mettre la ligne au plan : une ligne deja dans main est cochee, pas lancee.
#   A_VERIFIER (FARAMIR-1625t, prio:7 bis : L53 donnee DEJA_MAIN alors que le test de liaison et le branchement manquaient) : un commit de main qui cite
#     prio:N ne prouve PAS que la ligne est livree. DEJA_MAIN exige ENCORE une preuve dans la ligne (un sha ancetre de main ou le texte DANS main) ET aucun
#     sous-point ouvert (reste, manque, a faire, pas encore, non fait, sous-point...) ; sinon la ligne est A_VERIFIER : une ligne
#     "A_VERIFIER L<n> prio:<N> wt:<W> : <raison> : <sha> <sujet> | ..." (raison = sous-point ouvert : <mot> | aucune preuve de livraison complete), meme code 0,
#     synthese a_verifier=<n>. Lis les commits et le texte de la ligne avant de la cocher ou de la lancer.
# Fichier ASCII seul (les accents de la file se lisent en UTF-8 ; "editeur" accepte aussi la forme accentuee via [char]0xE9).
param(
    [string]$File = 'C:\Users\baudo\Documents\MyCrusader\Auto_Journey_File.md',
    [string]$Repo = '',
    [string]$Main = 'main',
    [Alias('Prio')][int]$OnlyPrio = 0,
    [switch]$SansCpp,
    [switch]$Autonome
)
$ErrorActionPreference = 'Stop'

function Stop-Erreur([string]$Message) {
    Write-Output "ERREUR : $Message"
    exit 2
}

if (-not (Test-Path -LiteralPath $File)) { Stop-Erreur "fichier absent : $File" }
if (-not $Repo) { $Repo = Split-Path -Parent (Resolve-Path -LiteralPath $File).Path }
if (-not (Test-Path -LiteralPath $Repo)) { Stop-Erreur "depot absent : $Repo" }

function Invoke-RepoGit([string[]]$GitArgs) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    & git -C $Repo @GitArgs 2>&1 | Out-Null
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    return $code
}

if ((Invoke-RepoGit @('rev-parse', '--verify', '-q', "$Main^{commit}")) -ne 0) { Stop-Erreur "branche $Main introuvable dans $Repo" }

$shaCache = @{}
function Get-ShaState([string]$Sha) {
    # 'main' = ancetre de main ; 'hors' = commit connu mais pas dans main ; 'inconnu' = pas un commit de ce depot.
    if ($shaCache.ContainsKey($Sha)) { return $shaCache[$Sha] }
    $state = 'inconnu'
    if ((Invoke-RepoGit @('cat-file', '-e', "$Sha^{commit}")) -eq 0) {
        if ((Invoke-RepoGit @('merge-base', '--is-ancestor', $Sha, $Main)) -eq 0) { $state = 'main' } else { $state = 'hors' }
    }
    $shaCache[$Sha] = $state
    return $state
}

function Get-Labels([string]$Line) {
    # Le premier groupe de parentheses (equilibre) apres l'accolade {prio:N wt:X}.
    $close = $Line.IndexOf('}')
    if ($close -lt 0) { return '' }
    $i = $close + 1
    while ($i -lt $Line.Length -and $Line[$i] -eq ' ') { $i++ }
    if ($i -ge $Line.Length -or $Line[$i] -ne '(') { return '' }
    $depth = 0
    for ($j = $i; $j -lt $Line.Length; $j++) {
        if ($Line[$j] -eq '(') { $depth++ }
        elseif ($Line[$j] -eq ')') { $depth--; if ($depth -eq 0) { return $Line.Substring($i + 1, $j - $i - 1) } }
    }
    return $Line.Substring($i + 1)
}

function Test-EditorOptOut([string]$Labels) {
    # (sans editeur) : la tache cite un asset sans en dependre (ex. verifier qu aucun .uasset n est touche)
    return ($Labels -match ('(?i)\bsans\s+[e' + [char]0xE9 + ']diteur'))
}

function Test-ImplicitEditor([string]$Labels, [string]$Line) {
    # prio:6 bis (ELROND-1625t) : une tache ouverte qui cite un .uasset, un DA_Art_ ou un import Content/ SANS etiquette editeur est une tache d editeur
    # (bilan 2026-12-24 : la L11 d import d icones .uasset n avait pas l etiquette, ETAPE0 l a lancee a un agent sans C++). (sans editeur) l en dispense.
    if ($Labels -match ('(?i)\b[e' + [char]0xE9 + ']diteur')) { return $false }   # etiquette ecrite : rien a ajouter (un (sans editeur) la rend aussi inutile)
    if (Test-EditorOptOut $Labels) { return $false }
    return ($Line -match '(?i)\.uasset\b|\bDA_Art_|\bimport\w*\b[^.;|]{0,60}\bContent[\\/]')
}

function Get-Class([string]$Labels, [bool]$ForceEditor = $false) {
    $eacute = [string][char]0xE9
    $sansCpp = [regex]::Replace($Labels, '(sans|pas de|aucun)\s+C\+\+', '', 'IgnoreCase')
    $cpp = $sansCpp -match 'C\+\+'
    $edit = $ForceEditor -or (($Labels -replace ('(?i)\bsans\s+[e' + $eacute + ']diteur'), '') -match ('(?i)\b[e' + $eacute + ']diteur'))
    # prio:6 (GALADRIEL-1025t) : (utilisateur) = attend une validation / decision de l utilisateur ; la classe domine (C++, editeur ou rien d autre)
    if ($Labels -match '(?i)\butilisateur') { return 'utilisateur' }
    if ($cpp -and $edit) { return 'C++ et editeur' }
    if ($cpp) { return 'C++' }
    if ($edit) { return 'editeur' }
    return 'script seul'
}

function Get-MainCommits([string]$Prio) {
    # HALDIR-1025 (prio:7) : commits de main dont le message cite prio:<Prio> ("<sha> <sujet>", 5 au plus), pas seulement les autres
    # branches (3 lancements perdus le 2026-12-24 : lignes deja dans main). Le motif refuse prio:200 pour prio:20.
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $o = & git -C $Repo log $Main -E ('--grep=prio:' + $Prio + '([^0-9]|$)') --format='%h %s' 2>$null
    $ErrorActionPreference = $prev
    if ($LASTEXITCODE -ne 0) { return @() }
    # Les commits de suivi ("Docs:", "Retours:", fusions) citent des prio sans les livrer : ecartes (bruit : 43 lignes sur 100 sinon).
    return @($o | Where-Object { $_ -and ($_ -notmatch '^\S+ (Docs|Retours|Merge)\b') } | Select-Object -First 5)
}

$lines = [IO.File]::ReadAllLines((Resolve-Path -LiteralPath $File).Path, (New-Object Text.UTF8Encoding $false))
$shaRx = [regex]'(?<![0-9A-Za-z_])[0-9a-f]{7,40}(?![0-9A-Za-z_])'
$open = 0; $stale = 0; $refus = 0; $dejaMain = 0; $aVerifier = 0
# FARAMIR-1625t : mots qui disent qu'un sous-point reste ouvert dans le texte de la ligne (le verdict DEJA_MAIN les refuse) ; ASCII + a accentue via \u00e0
$openRx = [regex]'(?i)\b(restes?|restent|manqu\w*|[a\u00e0] faire|non fait\w*|pas (encore )?fait\w*|pas encore|sous-points?|en suspens|incomplet\w*)\b'
$count = @{ 'C++' = 0; 'editeur' = 0; 'C++ et editeur' = 0; 'script seul' = 0; 'utilisateur' = 0 }
for ($n = 0; $n -lt $lines.Length; $n++) {
    $line = $lines[$n]
    if ($line -notmatch '^- \[ \]') { continue }
    $prio = '?'; $wt = '?'
    if ($line -match '\{prio:(\d+)\s+wt:([^}\s]*)') { $prio = $Matches[1]; $wt = $Matches[2] }
    if ($OnlyPrio -gt 0 -and $prio -ne [string]$OnlyPrio) { continue }
    $open++
    $ln = $n + 1

    $inMain = New-Object System.Collections.Generic.List[string]
    $outMain = New-Object System.Collections.Generic.List[string]
    foreach ($m in $shaRx.Matches($line)) {
        $s = $m.Value
        if (($s -notmatch '[0-9]') -or ($s -notmatch '[a-f]')) { continue }   # une date ou un mot, pas un sha
        $st = Get-ShaState $s
        if ($st -eq 'main' -and -not $inMain.Contains($s)) { $inMain.Add($s) }
        elseif ($st -eq 'hors' -and -not $outMain.Contains($s)) { $outMain.Add($s) }
    }
    $texte = $line -cmatch '(?<!PAS )(?<!NON )\bDANS main'
    if ($inMain.Count -gt 0 -or $texte) {
        $stale++
        $why = @()
        if ($inMain.Count -gt 0) { $why += ('sha dans main : ' + ($inMain -join ' ')) }
        if ($texte) { $why += 'texte DANS main' }
        if ($outMain.Count -gt 0) { $why += ('sha hors main : ' + ($outMain -join ' ')) }
        Write-Output ("PERIMEE L$ln prio:$prio wt:$wt : " + ($why -join ' ; '))
    }

    if ($prio -ne '?') {
        $hits = @(Get-MainCommits $prio)
        if ($hits.Count -gt 0) {
            # FARAMIR-1625t : le commit cite prio:N ; DEJA_MAIN seulement avec une preuve (sha dans main ou texte DANS main) ET aucun sous-point ouvert
            $openWord = $openRx.Match($line)
            $proof = ($inMain.Count -gt 0 -or $texte)
            if ($proof -and -not $openWord.Success) {
                $dejaMain++
                Write-Output ("DEJA_MAIN L$ln prio:$prio wt:$wt : " + $hits.Count + ' commit(s) de ' + $Main + ' citent prio:' + $prio + ' et la ligne porte une preuve (sha dans main ou DANS main) sans sous-point ouvert (a lire avant de lancer cette ligne) : ' + ($hits -join ' | '))
            }
            else {
                $aVerifier++
                $raison = if ($openWord.Success) { 'sous-point ouvert : ' + $openWord.Value } else { 'aucune preuve de livraison complete (ni sha dans main ni DANS main dans la ligne)' }
                Write-Output ("A_VERIFIER L$ln prio:$prio wt:$wt : " + $raison + ' ; ' + $hits.Count + ' commit(s) de ' + $Main + ' citent prio:' + $prio + ' sans prouver la livraison (ne pas cocher ni lancer avant lecture) : ' + ($hits -join ' | '))
            }
        }
    }
    $labels = Get-Labels $line
    $implicit = Test-ImplicitEditor $labels $line
    $class = Get-Class $labels $implicit
    $count[$class]++
    if ($implicit -and $class -ne 'utilisateur') {
        Write-Output "ETIQUETTE_MANQUANTE L$ln prio:$prio wt:$wt : cite un .uasset, un DA_Art_ ou un import Content/ sans etiquette (editeur) : classee $class d office ; ajoute (editeur) ou (sans editeur) a la ligne"
    }
    Write-Output "CLASSE L$ln prio:$prio wt:$wt : $class"
    if ($SansCpp -and $class -ne 'script seul') {
        $refus++
        Write-Output "REFUS L$ln prio:$prio wt:$wt : $class : un agent sans C++ ne recoit pas cette ligne (ni C++ ni editeur ni utilisateur)"
    }
    elseif ($Autonome -and $class -eq 'utilisateur') {
        $refus++
        Write-Output "REFUS L$ln prio:$prio wt:$wt : $class : aucun agent autonome ne recoit cette ligne (elle attend l utilisateur)"
    }
}
if ($OnlyPrio -gt 0 -and $open -eq 0) { Stop-Erreur "prio:$OnlyPrio absente des lignes ouvertes de $File" }
Write-Output ("file_vs_main : $open ouverte(s), $stale perimee(s) ; C++=" + $count['C++'] + ' editeur=' + $count['editeur'] + ' C++ et editeur=' + $count['C++ et editeur'] + ' script seul=' + $count['script seul'] + ' utilisateur=' + $count['utilisateur'] + ' deja_main=' + $dejaMain + ' a_verifier=' + $aVerifier)
if (($SansCpp -or $Autonome) -and $refus -gt 0) { exit 3 }
exit 0
