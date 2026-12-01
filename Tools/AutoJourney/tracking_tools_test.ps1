# tracking_tools_test.ps1 : edit_line, commit_docs et session_gate avec les documents de sujet (Docs\GDD, Docs\Sujets). Depot jetable. ASCII seulement.
# Usage : powershell -ExecutionPolicy Bypass -File <wt>\Tools\AutoJourney\tracking_tools_test.ps1 ; code 0 = tout PASS.
$ErrorActionPreference = 'Continue'
$base = Join-Path ([IO.Path]::GetTempPath()) ('tracking_tools_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$r = "$base\main"; $w = "$base\wt"
$utf8 = New-Object Text.UTF8Encoding($false)
$T = 'T' + [char]0xE2 + 'ches'
$script:fails = 0
function Ok([string]$Name, [bool]$Cond, [string]$More = '') { if ($Cond) { Write-Output "PASS $Name" } else { $script:fails++; Write-Output "FAIL $Name $More" } }
function G { & git.exe -c user.name=t -c user.email=t@t -c core.autocrlf=false @args 2>&1 | Out-Null }
function Put([string]$Path, [string[]]$Lines) { [void][IO.Directory]::CreateDirectory((Split-Path -Parent $Path)); [IO.File]::WriteAllText($Path, ($Lines -join "`r`n") + "`r`n", $utf8) }
function Tool([string]$Name, [string[]]$More) { $script:out = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot $Name) @More 2>&1 | Out-String; $script:code = $LASTEXITCODE }
$begin = '<!-- GENERE debut : make_tracking.ps1'; $end = '<!-- GENERE fin -->'
$q = "$r\Auto_Journey_File.md"; $s = "$r\Docs\GDD\S.md"
try {
  G init -q -b main $r; G -C $r config user.name t; G -C $r config user.email t@t; G -C $r config core.autocrlf false
  Put $q @('# File', 'avant', $begin, $end)
  Put "$r\EtapeDefini.md" @('# Etapes', $begin, $end)
  Put $s @('# S', '## Avancement', '- pilote', "## $T", '- [ ] {prio:1 wt:libre} (sans C++) un')
  Tool 'make_tracking.ps1' @('-Root', $r); G -C $r add -A; G -C $r commit -q -m a; G -C $r worktree add -q -b autre $w

  $before = [IO.File]::ReadAllText($q)
  Tool 'edit_line.ps1' @('-File', $q, '-Match', '(sans C++) un', '-NewLine', 'x')
  Ok 'edit_line refuse de remplacer une ligne generee et nomme le document' ($code -eq 1 -and $out -match 'gener' -and $out -match 'document de sujet') "code $code $out"
  Tool 'edit_line.ps1' @('-File', $q, '-Append', 'x', '-After', '(sans C++) un')
  Ok 'edit_line refuse un ajout dans le bloc' ($code -eq 1) "code $code $out"
  Tool 'edit_line.ps1' @('-File', $q, '-Match', 'GENERE fin', '-Delete')
  Ok 'edit_line refuse de supprimer une balise' ($code -eq 1 -and [IO.File]::ReadAllText($q) -ceq $before) "code $code $out"
  Tool 'edit_line.ps1' @('-File', $q, '-Append', '- [ ] apres le bloc', '-After', 'GENERE fin')
  Ok 'edit_line refuse une ligne juste apres le bloc' ($code -eq 1) "code $code $out"
  Tool 'edit_line.ps1' @('-File', $q, '-Append', '- [ ] en fin de fichier')
  Ok 'edit_line refuse un ajout en fin de fichier' ($code -eq 1 -and $out -match 'document de sujet' -and [IO.File]::ReadAllText($q) -ceq $before) "code $code $out"
  Tool 'edit_line.ps1' @('-File', $q, '-Match', 'avant', '-NewLine', 'entete')
  Ok 'edit_line accepte l en-tete, avant le bloc' ($code -eq 0) "code $code $out"
  Tool 'edit_line.ps1' @('-File', $s, '-Append', '- [ ] {prio:2 wt:libre} (C++) deux', '-After', 'un')
  Ok 'edit_line sur un document de sujet regenere la file' ($code -eq 0 -and [IO.File]::ReadAllText($q) -match 'deux -> Docs/GDD/S\.md') "code $code $out"
  $wq = [IO.File]::ReadAllText("$w\Auto_Journey_File.md")
  Tool 'edit_line.ps1' @('-File', "$w\Docs\GDD\S.md", '-Match', 'un', '-NewLine', '- [ ] {prio:1 wt:libre} (C++) change')
  Ok 'edit_line dans un worktree : ecrit, avertit, ne regenere pas' ($code -eq 0 -and $out -match 'copie principale' -and [IO.File]::ReadAllText("$w\Auto_Journey_File.md") -ceq $wq) "code $code $out"

  Put "$r\Docs\Sujets\N.md" @('# N', "## $T", '- [ ] {prio:3 wt:libre} (C++) trois')
  Tool 'session_gate.ps1' @('-Phase', 'Merge', '-MainRoot', $r)
  Ok 'gate Merge : bloc perime = FAIL' ($out -match 'FAIL.*PERIME') $out
  Ok 'gate Merge : un document de sujet modifie n est pas du code' ($out -notmatch 'du CODE') $out
  Tool 'commit_docs.ps1' @('-Root', $r, '-DryRun')
  Ok 'commit_docs -DryRun ne regenere pas' ([IO.File]::ReadAllText($q) -notmatch 'trois') $out
  Tool 'commit_docs.ps1' @('-Root', $r)
  $show = (& git.exe -C $r show --name-only --format= HEAD) -join ' '
  Ok 'commit_docs regenere puis commite les documents de sujet, meme neufs, et la file' ($code -eq 0 -and $show -match 'Docs/GDD/S\.md' -and $show -match 'Docs/Sujets/N\.md' -and $show -match 'Auto_Journey_File\.md' -and [IO.File]::ReadAllText($q) -match 'trois') "code $code $show $out"
  Tool 'session_gate.ps1' @('-Phase', 'Merge', '-MainRoot', $r)
  Ok 'gate Merge : bloc a jour, pas de FAIL PERIME' ($out -notmatch 'PERIME') $out
  Put "$r\GDD.md" @('D1')
  Tool 'commit_docs.ps1' @('-Root', $r, '-Only', 'GDD.md')
  Ok 'commit_docs refuse toujours GDD.md' ($code -eq 3) "code $code $out"
  Put $s @('# S', "## $T", '- [ ] sans prio')
  $h = & git.exe -C $r rev-parse HEAD
  Tool 'commit_docs.ps1' @('-Root', $r, '-Only', 'Docs/GDD/S.md')
  Ok 'commit_docs : generation en erreur = code 6, aucun commit' ($code -eq 6 -and (& git.exe -C $r rev-parse HEAD) -eq $h) "code $code $out"
} finally { Remove-Item -Recurse -Force $base -ErrorAction SilentlyContinue }
if ($script:fails) { Write-Output "tracking_tools_test : $($script:fails) FAIL"; exit 1 }
Write-Output 'tracking_tools_test : PASS'; exit 0
