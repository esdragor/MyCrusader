# make_tracking.ps1 : genere le bloc balise d'Auto_Journey_File.md (taches) et d'EtapeDefini.md (avancement) depuis les documents de sujet. ASCII seulement.
# Usage : powershell -ExecutionPolicy Bypass -File <copie>\Tools\AutoJourney\make_tracking.ps1 [-Root C:\Users\baudo\Documents\MyCrusader] [-Check]
# Documents de sujet : Docs\GDD\**\*.md (sauf Historique) et Docs\Sujets\**\*.md. Deux sections lues, jusqu'au titre de niveau 1 ou 2 suivant :
#   "## Avancement" : chaque ligne "- ..." (et ses lignes en retrait) -> EtapeDefini.md, dans l'ordre des documents ;
#   "## Taches" (avec l'accent) : "- [ ] {prio:10 wt:libre} (etiquettes) texte" -> Auto_Journey_File.md, par priorite croissante.
#     Etats comme dans la file ; les [x] ne sont pas reprises ; {prio:N wt:Nom} est obligatoire sur une tache ouverte (wt:libre = aucun worktree).
# Chaque ligne generee finit par " -> <document>" : c'est la qu'on la modifie. Le reste du document (dont "## Journal") n'est pas repris.
# Hors des balises, les fichiers generes n'ont qu'un en-tete ; une ligne ecrite APRES le bloc n'est jamais effacee, mais -Check la signale
# (code 1) : la mettre dans un document de sujet, puis l'enlever. Les balises ne sont jamais posees par ce script.
# -Check : n'ecrit rien ; code 1 si un bloc est perime ou modifie a la main, ou si une ligne suit le bloc. Codes : 0 a jour / ecrit / rien a generer ; 1 -Check perime ;
# 2 erreur (balises absentes ou en double, tache sans {prio wt}) : aucun fichier ecrit. Test : make_tracking_test.ps1.
param([string]$Root = 'C:\Users\baudo\Documents\MyCrusader', [switch]$Check)
$ErrorActionPreference = 'Stop'
trap { Write-Output ('make_tracking : ERREUR : ' + $_.Exception.Message); exit 2 }
$Root = (Resolve-Path -LiteralPath $Root).ProviderPath.TrimEnd('\')
$utf8 = New-Object Text.UTF8Encoding($false)
$begin = '<!-- GENERE debut : make_tracking.ps1'; $end = '<!-- GENERE fin -->'
$taskTitle = '## T' + [char]0xE2 + 'ches'

$docs = @()
foreach ($d in 'Docs\GDD', 'Docs\Sujets') {
  if (Test-Path -LiteralPath "$Root\$d") { $docs += @(Get-ChildItem -LiteralPath "$Root\$d" -Recurse -Filter '*.md' -File | Where-Object { $_.FullName -notmatch '\\Docs\\GDD\\Historique\\' } | ForEach-Object { $_.FullName }) }
}
[Array]::Sort($docs, [StringComparer]::Ordinal)
# prio:333 : la fleche de source n'est ajoutee que si la ligne ne finit pas deja par " -> <document>" (sinon elle etait doublee).
function Add-Arrow([string]$Line, [string]$Rel) { if ($Line.TrimEnd() -match ' -> Docs/\S+$') { return $Line } return "$Line -> $Rel" }
$tasks = New-Object Collections.Generic.List[object]; $steps = New-Object Collections.Generic.List[string]
$errors = New-Object Collections.Generic.List[string]; $sections = 0; $order = 0
foreach ($doc in $docs) {
  $rel = $doc.Substring($Root.Length + 1).Replace('\', '/')
  $mode = ''; $cur = $null; $n = 0
  foreach ($line in [IO.File]::ReadAllLines($doc, $utf8)) {
    $n++
    if ($line -match '^#{1,2}\s') {
      $cur = $null; $title = $line.TrimEnd()
      $mode = if ($title -ceq '## Avancement') { 'step' } elseif ($title -ceq $taskTitle) { 'task' } else { '' }
      if ($mode) { $sections++ }
      continue
    }
    if (-not $mode -or -not $line.Trim()) { continue }
    if ($mode -eq 'step') {
      if ($line -match '^- ') { $steps.Add((Add-Arrow $line $rel)) } elseif ($line -match '^\s') { $steps.Add($line) }
      continue
    }
    if ($line -match '^- \[(.)\] ') {
      $cur = $null
      if ($Matches[1] -eq 'x') { continue }
      if ($line -notmatch '^- \[.\] \{prio:(\d+) wt:[^\s}]+\} ') { $errors.Add("${rel}:$n : tache ouverte sans {prio:N wt:Nom}"); continue }
      $order++
      $cur = [pscustomobject]@{ Prio = [int]$Matches[1]; Order = $order; Rel = $rel; Line = $n; Lines = New-Object Collections.Generic.List[string] }
      $cur.Lines.Add((Add-Arrow $line $rel)); $tasks.Add($cur)
    } elseif ($line -match '^\s' -and $null -ne $cur) { $cur.Lines.Add($line) }
    elseif ($line -match '^\S') { $cur = $null }
  }
}
$queue = @($tasks | Sort-Object Prio, Order | ForEach-Object { $_.Lines })

# prio:6 (GALADRIEL-1025t) : etiquettes de tache. (editeur) = depend de l'editeur (.uasset, DA_Art_*), (utilisateur) = attend une validation ou une decision de l'utilisateur ;
# le chef de vague ne les lance pas en seance autonome (file_vs_main.ps1 -SansCpp / -Autonome, launch_agent.ps1 -Prio). Les lignes generees gardent l'etiquette telle quelle ;
# ici : un decompte, et un WARN (jamais un echec) pour une tache qui cite un .uasset ou un DA_Art_ sans l'une des deux etiquettes dans son premier groupe de parentheses.
function Get-TaskLabels([string]$Line) {
  $close = $Line.IndexOf('}'); if ($close -lt 0) { return '' }
  $i = $close + 1; while ($i -lt $Line.Length -and $Line[$i] -eq ' ') { $i++ }
  if ($i -ge $Line.Length -or $Line[$i] -ne '(') { return '' }
  $depth = 0
  for ($j = $i; $j -lt $Line.Length; $j++) { if ($Line[$j] -eq '(') { $depth++ } elseif ($Line[$j] -eq ')') { $depth--; if ($depth -eq 0) { return $Line.Substring($i + 1, $j - $i - 1) } } }
  return $Line.Substring($i + 1)
}
$tagEditor = 0; $tagUser = 0; $tagWarn = New-Object Collections.Generic.List[string]
foreach ($tk in $tasks) {
  $labels = Get-TaskLabels $tk.Lines[0]
  $isEd = $labels -match ('(?i)\b[e' + [char]0xE9 + ']diteur'); $isUs = $labels -match '(?i)\butilisateur'
  if ($isEd) { $tagEditor++ }
  if ($isUs) { $tagUser++ }
  if (-not $isEd -and -not $isUs -and (($tk.Lines -join ' ') -match '\.uasset|DA_Art_')) { $tagWarn.Add(("WARN ETIQUETTE {0}:{1} prio:{2} : cite un .uasset ou un DA_Art_ sans (editeur) ni (utilisateur)" -f $tk.Rel, $tk.Line, $tk.Prio)) }
}
function Write-TagReport { $tagWarn | ForEach-Object { Write-Output "make_tracking : $_" }; Write-Output ("make_tracking : etiquettes : editeur={0} utilisateur={1}" -f $tagEditor, $tagUser) }

# Nouveau texte d'un fichier : seul l'interieur du bloc change. Le fichier est relu ici, juste avant l'ecriture (plusieurs sessions y ecrivent).
function Get-Generated([string]$Name, [string[]]$Content) {
  $path = Join-Path $Root $Name
  if (-not (Test-Path -LiteralPath $path)) { return [pscustomobject]@{ Name = $Name; Markers = 0; Bad = $false; Old = ''; New = '' } }
  $bytes = [IO.File]::ReadAllBytes($path)
  $bom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
  $skip = if ($bom) { 3 } else { 0 }
  $text = $utf8.GetString($bytes, $skip, $bytes.Length - $skip)
  $b = [regex]::Matches($text, '(?m)^' + [regex]::Escape($begin) + '[^\r\n]*(\r?\n)')
  $f = [regex]::Matches($text, '(?m)^' + [regex]::Escape($end))
  $bad = ($b.Count -ne 1 -or $f.Count -ne 1 -or $f[0].Index -lt $b[0].Index)
  $new = $text; $after = ''
  if (-not $bad) {
    $after = $text.Substring($f[0].Index + $end.Length).Trim()
    $eol = $b[0].Groups[1].Value; $from = $b[0].Index + $b[0].Length
    $body = if (@($Content).Count) { (@($Content) -join $eol) + $eol } else { '' }
    $new = $text.Substring(0, $from) + $body + $text.Substring($f[0].Index)
  }
  [pscustomobject]@{ Name = $Name; Path = $path; Bom = $bom; Markers = $b.Count + $f.Count; Bad = $bad; Old = $text; New = $new; After = $after }
}
$plan = @(@('Auto_Journey_File.md', $queue), @('EtapeDefini.md', $steps.ToArray()))
$state = @($plan | ForEach-Object { Get-Generated $_[0] $_[1] })
if ($sections -eq 0 -and -not @($state | Where-Object { $_.Markers -gt 0 }).Count) { Write-Output 'make_tracking : rien a generer (aucun document de sujet migre, aucune balise)'; exit 0 }
foreach ($s in @($state | Where-Object { $_.Bad })) { $errors.Add("$($s.Name) : il faut une balise debut puis une balise fin, une seule fois chacune") }
if ($errors.Count) { $errors | ForEach-Object { Write-Output "make_tracking : ERREUR : $_" }; exit 2 }
if ($Check) {
  $stale = @($state | Where-Object { $_.Old -cne $_.New } | ForEach-Object { $_.Name })
  if ($stale.Count) { Write-Output ('make_tracking : PERIME ou modifie a la main : ' + ($stale -join ', ') + ' ; modifier le document de sujet, puis lancer make_tracking.ps1'); exit 1 }
  $extra = @($state | Where-Object { $_.After } | ForEach-Object { $_.Name })
  if ($extra.Count) { Write-Output ('make_tracking : LIGNES HORS DU BLOC (apres la balise de fin) : ' + ($extra -join ', ') + ' ; les mettre dans un document de sujet'); exit 1 }
  Write-Output 'make_tracking : a jour'; Write-TagReport; exit 0   # le rapport d'etiquettes vient APRES : en echec, la premiere ligne reste PERIME / LIGNES HORS DU BLOC (session_gate Test-Tracking)
}
$written = @()
foreach ($p in $plan) {
  $s = Get-Generated $p[0] $p[1]
  if ($s.Bad) { throw "$($s.Name) : balises changees pendant la generation" }
  if ($s.Old -cne $s.New) { [IO.File]::WriteAllText($s.Path, $s.New, (New-Object Text.UTF8Encoding($s.Bom))); $written += $s.Name }
}
Write-TagReport
Write-Output ('make_tracking : {0} tache(s) ouverte(s), {1} ligne(s) d avancement ; ecrit : {2}' -f $tasks.Count, $steps.Count, $(if ($written.Count) { $written -join ', ' } else { 'rien (deja a jour)' }))
exit 0
