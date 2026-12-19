# releve_docs_test.ps1 (GLORFINDEL-1801, prio:16 "couts en tokens" partie 2) : teste releve_docs.ps1 sur un depot JETABLE. ASCII seulement.
# Le releve 7b ne relit que les documents de sujet (Docs\GDD, Docs\Sujets) qui ont gagne des lignes `- [x] {prio:` depuis le commit du debut.
# Cas : A docs commites + copie de travail : A.md (ligne [x] neuve), B.md ([ ] devenue [x]), D.md (non commite) listes avec leur compte ;
#   C.md (ligne [ ] reecrite seulement), E.md (hors Docs\GDD / Docs\Sujets) et F.md (intacte) ABSENTS ;
# B ligne [x] seulement deplacee dans le meme document : pas comptee ; C rien de neuf : `RIEN` et code 0 ; D ref inconnue : code 2 ;
# E -Groups 2 sur 3 documents : 2 lignes GROUPE, au plus 2 documents par groupe, tous les documents repartis.
# Usage : powershell -NoProfile -ExecutionPolicy Bypass -File <ce fichier> ; code 0 = vert.
$ErrorActionPreference = 'Continue'
$Script = Join-Path $PSScriptRoot 'releve_docs.ps1'
$Base = Join-Path ([IO.Path]::GetTempPath()) ('releve_docs_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Base -Force | Out-Null
$fail = 0
function Check([bool] $Ok, [string] $Name) { if ($Ok) { Write-Output "PASS $Name" } else { Write-Output "FAIL $Name"; $script:fail++ } }
function G([string] $Dir, [string[]] $GitArgs) { $o = & git.exe -C $Dir -c user.name=t -c user.email=t@t -c core.autocrlf=false @GitArgs 2>&1 | Out-String; return $o.Trim() }
function Put([string] $Repo, [string] $Rel, [string[]] $Lines) {
  $p = Join-Path $Repo $Rel
  New-Item -ItemType Directory -Path (Split-Path $p -Parent) -Force | Out-Null
  Set-Content -Path $p -Value $Lines -Encoding ASCII
}
function Run-Tool([string] $Repo, [string[]] $More) {
  $lines = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Script -Root $Repo @More 2>&1 | ForEach-Object { "$_" } | Where-Object { $_.Trim() })
  return @{ Lines = $lines; Code = $LASTEXITCODE; Text = ($lines -join "`n") }
}

$r = "$Base\A"
New-Item -ItemType Directory -Path $r -Force | Out-Null
G $r @('init', '-q', '-b', 'main') | Out-Null
$hdr = @('# Sujet', '## Avancement', '## Taches')
Put $r 'Docs/Sujets/A.md' ($hdr + '- [x] {prio:1 wt:libre} (script) ancienne ligne faite' + '## Journal')
Put $r 'Docs/Sujets/B.md' ($hdr + '- [ ] {prio:2 wt:libre} (script) ligne ouverte' + '## Journal')
Put $r 'Docs/GDD/C.md' ($hdr + '- [ ] {prio:3 wt:libre} (script) ligne a reecrire' + '## Journal')
Put $r 'Docs/Sujets/D.md' ($hdr + '- [x] {prio:4 wt:libre} (script) L1' + '- [x] {prio:5 wt:libre} (script) L2' + '## Journal')
Put $r 'Docs/Autre/E.md' ($hdr + '## Journal')
Put $r 'Docs/Sujets/F.md' ($hdr + '- [x] {prio:6 wt:libre} (script) intacte' + '## Journal')
G $r @('add', '-A') | Out-Null; G $r @('commit', '-q', '-m', 'base') | Out-Null
$base = G $r @('rev-parse', 'HEAD')
# commit 1 : A gagne une ligne [x], B passe [ ] -> [x], C reecrit sa ligne ouverte, E (hors perimetre) gagne une ligne [x]
Put $r 'Docs/Sujets/A.md' ($hdr + '- [x] {prio:1 wt:libre} (script) ancienne ligne faite' + '- [x] {prio:7 wt:libre} (script) neuve A' + '## Journal')
Put $r 'Docs/Sujets/B.md' ($hdr + '- [x] {prio:2 wt:libre} (script) ligne ouverte' + '## Journal')
Put $r 'Docs/GDD/C.md' ($hdr + '- [ ] {prio:3 wt:libre} (script) ligne reecrite, reste a faire' + '## Journal')
Put $r 'Docs/Autre/E.md' ($hdr + '- [x] {prio:8 wt:libre} (script) hors perimetre' + '## Journal')
G $r @('add', '-A') | Out-Null; G $r @('commit', '-q', '-m', 'seance') | Out-Null
# copie de travail NON commitee : D gagne deux lignes [x] neuves (la relecture doit les voir)
Put $r 'Docs/Sujets/D.md' ($hdr + '- [x] {prio:4 wt:libre} (script) L1' + '- [x] {prio:5 wt:libre} (script) L2' + '- [x] {prio:9 wt:libre} (script) L3 neuve' + '- [x] {prio:10 wt:libre} (script) L4 neuve' + '## Journal')

$x = Run-Tool $r @('-Since', $base)
Check ($x.Code -eq 0) "A code 0 (code vu : $($x.Code))"
Check ($x.Text -match 'Docs/Sujets/A\.md\s*:\s*1\b') "A A.md liste avec 1 ligne neuve (vu : $($x.Text -replace "`n",' | ')"
Check ($x.Text -match 'Docs/Sujets/B\.md\s*:\s*1\b') 'A B.md ([ ] devenue [x]) liste avec 1 ligne'
Check ($x.Text -match 'Docs/Sujets/D\.md\s*:\s*2\b') 'A D.md (non commite) liste avec 2 lignes'
Check ($x.Text -notmatch 'C\.md') 'A C.md (ligne [ ] reecrite, aucune [x] neuve) absent'
Check ($x.Text -notmatch 'E\.md') 'A E.md (hors Docs/GDD et Docs/Sujets) absent'
Check ($x.Text -notmatch 'F\.md') 'A F.md (intacte) absent'
Check ($x.Text -match 'TOTAL 3 documents, 4 lignes') 'A total : 3 documents, 4 lignes'

# B : une ligne [x] seulement deplacee (meme texte retire et ajoute) ne compte pas
$rb = "$Base\B"
New-Item -ItemType Directory -Path $rb -Force | Out-Null
G $rb @('init', '-q', '-b', 'main') | Out-Null
Put $rb 'Docs/Sujets/M.md' ($hdr + '- [x] {prio:1 wt:libre} (script) premiere' + '- [x] {prio:2 wt:libre} (script) seconde' + '## Journal')
G $rb @('add', '-A') | Out-Null; G $rb @('commit', '-q', '-m', 'base') | Out-Null
$baseB = G $rb @('rev-parse', 'HEAD')
Put $rb 'Docs/Sujets/M.md' ($hdr + '- [x] {prio:2 wt:libre} (script) seconde' + '- [x] {prio:1 wt:libre} (script) premiere' + '## Journal')
$x = Run-Tool $rb @('-Since', $baseB)
Check ($x.Code -eq 0 -and $x.Text -match '^RIEN' -and $x.Text -notmatch 'M\.md') "B ligne deplacee : RIEN, code 0 (vu : code $($x.Code), $($x.Text -replace "`n",' | '))"

# C : rien de neuf depuis HEAD
$x = Run-Tool $rb @('-Since', 'HEAD')
Check ($x.Code -eq 0 -and $x.Text -match 'RIEN') 'C aucune nouveaute : RIEN, code 0'

# D : ref inconnue
$x = Run-Tool $r @('-Since', 'ref-qui-nexiste-pas')
Check ($x.Code -eq 2) "D ref inconnue : code 2 (code vu : $($x.Code))"

# E : -Groups 2 sur les 3 documents de A
$x = Run-Tool $r @('-Since', $base, '-Groups', '2')
$groupLines = @($x.Lines | Where-Object { $_ -match '^GROUPE\s+\d+' })
$docsInGroups = @($groupLines | ForEach-Object { ($_ -replace '^GROUPE\s+\d+\s*:\s*', '') -split '\s*,\s*' } | Where-Object { $_ })
Check ($groupLines.Count -eq 2) "E 2 lignes GROUPE (vues : $($groupLines.Count))"
Check ($docsInGroups.Count -eq 3 -and @($docsInGroups | Select-Object -Unique).Count -eq 3) 'E les 3 documents sont repartis, une seule fois chacun'
Check (@($groupLines | Where-Object { (($_ -replace '^GROUPE\s+\d+\s*:\s*', '') -split '\s*,\s*').Count -gt 2 }).Count -eq 0) 'E au plus 2 documents par groupe'

Remove-Item -Recurse -Force $Base -ErrorAction SilentlyContinue
if ($fail -gt 0) { Write-Output "releve_docs_test : $fail FAIL"; exit 1 }
Write-Output 'releve_docs_test : tout PASS'
exit 0
