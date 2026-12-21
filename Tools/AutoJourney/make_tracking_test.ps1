# make_tracking_test.ps1 : test de make_tracking.ps1 (blocs generes de la file et d'EtapeDefini) dans un dossier temporaire. ASCII seulement.
# Usage : powershell -ExecutionPolicy Bypass -File <wt>\Tools\AutoJourney\make_tracking_test.ps1 ; code 0 = tout PASS.
$ErrorActionPreference = 'Stop'
$script = Join-Path $PSScriptRoot 'make_tracking.ps1'
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('make_tracking_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$utf8 = New-Object Text.UTF8Encoding($false)
$T = 'T' + [char]0xE2 + 'ches'; $e = [string][char]0xE9
$script:fails = 0
function Ok([string]$Name, [bool]$Cond, [string]$More = '') { if ($Cond) { Write-Output "PASS $Name" } else { $script:fails++; Write-Output "FAIL $Name $More" } }
function Put([string]$Rel, [string[]]$Lines) { $p = Join-Path $tmp $Rel; [void][IO.Directory]::CreateDirectory((Split-Path -Parent $p)); [IO.File]::WriteAllText($p, ($Lines -join "`r`n") + "`r`n", $utf8) }
function Get([string]$Rel) { [IO.File]::ReadAllText((Join-Path $tmp $Rel), $utf8) }
function Run([string[]]$More) { $ErrorActionPreference = 'Continue'; $script:out = & powershell -NoProfile -ExecutionPolicy Bypass -File $script -Root $tmp @More 2>&1 | Out-String; $script:code = $LASTEXITCODE }
$begin = '<!-- GENERE debut : make_tracking.ps1'; $end = '<!-- GENERE fin -->'
try {
  Put 'Auto_Journey_File.md' @('# File', '- [ ] (manuel)')
  Put 'EtapeDefini.md' @('# Etapes', '- manuel')
  Run @()
  Ok 'aucun document de sujet, aucune balise : rien a generer, code 0' ($code -eq 0 -and $out -match 'rien a generer') $out

  Put 'Docs/GDD/Factions/T.md' @('# T', '## R', '- [ ] {prio:1 wt:libre} pas une tache', '## Avancement', "- cr$($e)ation (branche x, pas dans main)", "## $T",
    '- [ ] {prio:20 wt:Elrond} (sans C++) deux', '  - suite de deux', '- [x] {prio:1 wt:libre} faite', '  - suite de faite', '- [?] {prio:30 wt:libre} question', '## Suite', '- [ ] hors')
  Put 'Docs/Sujets/S.md' @('# S', "## $T", '- [ ] {prio:10 wt:libre} (C++) un')
  Run @()
  Ok 'sections sans balises : code 2' ($code -eq 2) "code $code $out"
  Ok 'sections sans balises : file intacte' ((Get 'Auto_Journey_File.md') -ceq "# File`r`n- [ ] (manuel)`r`n")

  Put 'Auto_Journey_File.md' @('# File', $begin, $end, '- [ ] (manuel)')
  Put 'EtapeDefini.md' @('# Etapes', $begin, $end, '- manuel')
  Run @('-Check')
  Ok '-Check perime : code 1, rien ecrit' ($code -eq 1 -and (Get 'Auto_Journey_File.md') -notmatch 'deux') "code $code $out"
  Run @()
  $q = Get 'Auto_Journey_File.md'
  $want = "# File`r`n$begin`r`n- [ ] {prio:10 wt:libre} (C++) un -> Docs/Sujets/S.md`r`n- [ ] {prio:20 wt:Elrond} (sans C++) deux -> Docs/GDD/Factions/T.md`r`n  - suite de deux`r`n- [?] {prio:30 wt:libre} question -> Docs/GDD/Factions/T.md`r`n$end`r`n- [ ] (manuel)`r`n"
  Ok 'file : ouvertes seulement, triees par priorite, suites gardees, lignes manuelles intactes' ($code -eq 0 -and $q -ceq $want) ("code $code`n" + $q)
  Ok 'EtapeDefini : avancement (accents), lignes manuelles intactes' ((Get 'EtapeDefini.md') -ceq "# Etapes`r`n$begin`r`n- cr$($e)ation (branche x, pas dans main) -> Docs/GDD/Factions/T.md`r`n$end`r`n- manuel`r`n") (Get 'EtapeDefini.md')
  Run @('-Check')
  Ok 'ligne ecrite apres le bloc : -Check code 1, fichier nomme, rien efface' ($code -eq 1 -and $out -match 'HORS DU BLOC.*Auto_Journey_File\.md' -and (Get 'Auto_Journey_File.md') -ceq $q) "code $code $out"
  Put 'Auto_Journey_File.md' @($q.Replace('- [ ] (manuel)', '').TrimEnd() -split "`r`n"); Put 'EtapeDefini.md' @((Get 'EtapeDefini.md').Replace('- manuel', '').TrimEnd() -split "`r`n")
  $q = Get 'Auto_Journey_File.md'
  Run @('-Check')
  Ok '-Check a jour : code 0' ($code -eq 0) "code $code $out"
  Run @()
  Ok 'deuxieme generation : aucun octet change' ((Get 'Auto_Journey_File.md') -ceq $q)

  Put 'Auto_Journey_File.md' @('# File', $begin, '- [ ] ajoutee a la main', $end)
  Run @('-Check')
  Ok 'bloc modifie a la main : -Check code 1 et nomme le fichier' ($code -eq 1 -and $out -match 'Auto_Journey_File\.md') "code $code $out"
  Run @()
  Ok 'bloc modifie a la main : regenere' ($code -eq 0 -and (Get 'Auto_Journey_File.md') -notmatch 'a la main')

  Put 'Auto_Journey_File.md' @('# File', $begin, $end, $begin, $end)
  Run @()
  Ok 'balises en double : code 2' ($code -eq 2) "code $code"
  Put 'Auto_Journey_File.md' @('# File', $begin, $end)
  Put 'Docs/Sujets/S.md' @('# S', "## $T", '- [ ] (C++) sans priorite')
  Run @()
  Ok 'tache sans {prio wt} : code 2, document et ligne nommes' ($code -eq 2 -and $out -match 'Docs/Sujets/S\.md:3') "code $code $out"
  # prio:333 : une ligne source qui finit deja par sa fleche ne recoit pas une 2e fleche (tache, avancement, suite en retrait).
  Put 'Auto_Journey_File.md' @('# File', $begin, $end)
  Put 'EtapeDefini.md' @('# Etapes', $begin, $end)
  Put 'Docs/GDD/Factions/T.md' @('# T')
  Put 'Docs/Sujets/S.md' @('# S', '## Avancement', '- en cours -> Docs/Sujets/S.md', '- sans fleche', "## $T", '- [ ] {prio:5 wt:libre} (sans C++) deja fleche -> Docs/Sujets/S.md', '  - suite en retrait', '- [ ] {prio:6 wt:libre} (sans C++) sans fleche')
  Run @()
  $q2 = Get 'Auto_Journey_File.md'; $s2 = Get 'EtapeDefini.md'
  Ok 'fleche deja presente (tache) : UNE fleche, pas deux' ($code -eq 0 -and $q2 -cmatch '(?m)^- \[ \] \{prio:5 wt:libre\} \(sans C\+\+\) deja fleche -> Docs/Sujets/S\.md\r?$') ("code $code`n" + $q2)
  Ok 'fleche deja presente (avancement) : UNE fleche, pas deux' ($s2 -cmatch '(?m)^- en cours -> Docs/Sujets/S\.md\r?$') $s2
  Ok 'ligne sans fleche : la fleche est ajoutee une fois' ($q2 -cmatch '(?m)^- \[ \] \{prio:6 wt:libre\} \(sans C\+\+\) sans fleche -> Docs/Sujets/S\.md\r?$' -and $s2 -cmatch '(?m)^- sans fleche -> Docs/Sujets/S\.md\r?$') ($q2 + $s2)
  Ok 'aucune double fleche generee' (($q2 + $s2) -notmatch '-> Docs/\S+ -> Docs/') ($q2 + $s2)
} finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
if ($script:fails) { Write-Output "make_tracking_test : $($script:fails) FAIL"; exit 1 }
Write-Output 'make_tracking_test : PASS'; exit 0
