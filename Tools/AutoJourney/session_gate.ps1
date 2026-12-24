# session_gate.ps1 : les controles mecaniques d'une seance Auto_Journey (lecture seule, ne modifie rien).
# Usage : powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\AutoJourney\session_gate.ps1 -Phase Launch -End 13:30
#   -Phase Launch : avant CHAQUE lancement d'agent (heure, temps restant, agents C++, tableau des agents, docs non suivis)
#   -Phase Merge  : avant l'agent de fusion (pre-vol de chaque branche : -Branches ai-ia1,fog,...)
#   -Phase Close  : avant le bilan (worktrees propres et a jour, reponses non traitees, bilan des lecons) ; L15-1 : FAIL pour chaque worktree du tableau
#                   '## Agents du <date>' (-JourFile ; la copie principale -MainRoot si elle y figure) pas a main (+0/-0), avec des commits Source plus
#                   recents que sa DLL, ou dont Get-StaleBinaryProblem (Tools\Scenarios\LaunchCheck.ps1) n'est pas vide
# Sortie : une ligne PASS / WARN / FAIL par controle, code de sortie 1 s'il y a un FAIL.
#   -Phase Essay  : avant de donner une commande play.ps1 a l'utilisateur (-Root <worktree> : contient main, propre, build plus recent que le dernier commit de code ; -Essay <nom> : contient aussi le tip de chaque branche citee dans Retours\E-<nom>.md, ligne "branches: a, b" (L8-1))
#   -Phase Report : a la RECEPTION du rapport de chaque agent (-Root <worktree de l'agent>) : la copie principale n'a que des docs voulus modifies, le worktree contient main, est propre, et son binaire n'est pas plus vieux que le dernier code (sinon build.ps1 AVANT tout quick_check : binaire perime = faux rouges)
#   Launch verifie aussi la file : au moins 3 lignes '[ ]' etiquetees 'sans C++' dans Auto_Journey_File.md (de quoi relancer sans toucher au plafond de 3 agents C++)
[CmdletBinding(PositionalBinding=$false)]   # 2026-11-23 : un nom apres un switch (-Scenarios faction_click) etait lu comme -End (1er positionnel libre)
param(
  [Parameter(Mandatory=$true,Position=0)][ValidateSet('Launch','Merge','Close','Essay','Report')][string]$Phase,
  [string]$End = '',                       # L8-3 : prioritaire ; absent = la ligne de Docs\SessionEnd.txt ('2026-11-07 12:00', creee une fois par la session principale), sinon 13:30 avec un WARN
  [string]$SessionEndFile = '',            # L8-3 : defaut <copie principale>\Docs\SessionEnd.txt
  [string]$QueueFile = '',                 # L8-7 : defaut <copie principale>\Auto_Journey_File.md (la file des lignes '[ ]')
  [string[]]$Branches = @(),
  [string]$Root = '',
  [string]$MainRoot = '',                  # Merge (L9-5) : la copie principale a controler (defaut : C:\Users\baudo\Documents\MyCrusader) ; docs seuls modifies = WARN (commit_docs.ps1), CODE modifie = FAIL
  [switch]$Scenarios,                     # Launch : la tache de l'agent joue des scenarios (donc exige un binaire du worktree a jour, -Root) ; sans -Scenarios un binaire perime n'est qu'un WARN
  [switch]$NoCpp,                         # Launch (L11-7) : la tache est declaree 'sans C++' : le plafond de 3 agents C++ atteint n'est plus qu'un WARN (l'agent ne compile rien)
  [string]$QueueDir = '',                 # Launch : dossier de tickets de build.ps1 (defaut <copie principale>\Docs\BuildQueue.state) ; sert aux tests
  [string]$WorktreesDir = 'C:\Users\baudo\Documents',   # dossier qui contient les HeroesOfLiberty-* (IN_USE.txt) ; sert aux tests
  [string[]]$Exclude = @(),                # Close : worktrees hors perimetre (nom court 'Haldir' ou complet 'HeroesOfLiberty-Haldir')
  [string]$RetoursDir = '',                # Close, Essay : dossier des Retours\ (defaut : la copie principale)
  [string]$JourFile = '',                  # Launch, Close (L15-1) : Auto_Journey_Jour.md a lire (defaut <copie principale>\Auto_Journey_Jour.md) ; sert aux tests
  [string]$EtapeFile = '',                 # Close (L90 / L12-6) : EtapeDefini.md a relire (defaut <copie principale>\EtapeDefini.md) ; son dossier est le depot git qui porte main
  [string]$MainDir = '',                   # Report : copie principale a controler (defaut = la vraie ; sert aux tests de gate_test)
  [string]$ReportFile = '',               # Report (L14-6) : rapport de l'agent (Docs\Rapports\<AGENT>.md) dont le champ TEST_ROUGE est controle
  [switch]$ByBranch,                     # Essay (GLORFINDEL-1025t, prio:8) : une fiche E-*.md appartient a ses BRANCHES (ligne 'branches:'), pas au worktree de son -Root : le -Root de la commande play.ps1 peut etre celui d'un autre worktree (integrate.ps1 le passe) ; tip des branches, play.ps1 du meme -Root que la commande et scenario present dans -Root restent controles
  [string]$Essay = '',                   # Essay : nom de l'essai (E-<nom>.md de Retours\) dont les branches citees doivent etre dans le worktree ; defaut : tous les E-*.md ouverts
  [double]$MinFreeVirtualGB = 8,           # Launch (L12-1c) : memoire virtuelle libre sous ce seuil = WARN (2026-11-12 : builds et jeux qui echouent faute de memoire)
  [string]$EngineRoot = 'C:\UE\UE_5.8_HOL', # Launch (L12-1c) : un cl.exe dont aucun ancetre ne cite ce moteur = compilation d'un AUTRE moteur (ProjectShiva sur AS_3...) = WARN
  [int]$MaxMainCodeCommits = 3,           # Close (L19-1) : plus de N commits de code de la session principale = FAIL (1 a N = WARN)
  [string]$WorktreeRepo = '',             # Launch (L28-8) : depot dont on compte les worktrees (defaut : la copie principale) ; sert aux tests
  [int]$MaxBuilds = 2,                   # Launch (L28-1) : builds en file au-dela desquels, si le dernier tourne depuis plus de $MaxBuildMinutes min, FAIL
  [int]$MaxBuildMinutes = 5,
  [string]$ForeignFile = '',              # Launch (L28-8, TOOLS-1100) : worktrees declares etrangers a la seance (defaut <copie principale>\Docs\ForeignWorktrees.txt) : non comptes par L28-8 (WARN nomme) ; -Root etranger = FAIL
  [int]$MaxWorktrees = 8,                # Launch (L28-8) : worktrees hors copie principale connus ; au-dela = FAIL (SAURON-1124sf en avait cree un neuf)
  [string]$FakePublishFile = '',          # Launch (CELEBORN-1801) : test seulement, une ligne de commande par ligne a la place des vrais processus (PublishCheck.ps1)
  [switch]$Isolated,                      # Launch (L32-1, FARAMIR-0932c) : ce lancement est ISOLE (pas dans un lot de relance) ; voir -At
  [string]$At = '',                       # Launch (L32-1) : heure 'HH:mm' a la place de l'horloge (sert aux tests)
  [switch]$Integration,                  # Launch (SAURON-1240) : agent d'integration (INTEG-*) : exempte du refus integ-N, le feu vert de la seance est Docs\Rapports\FEUVERT-integ-2026-12-07.txt
  [string]$FeuVert = '',                  # Launch (SAURON-1105) : fichier existant non vide portant l'accord ecrit de l'utilisateur ; sans lui, -Root d'un worktree integ-N = FAIL (meme regle que launch_agent.ps1)
  [string]$AgentName = '',                # Launch (L19-1) : nom de l'agent a lancer ; NETTOYAGE-* et ETAPE0-* (lances avant la lecture de la check-list) = WARN au lieu de FAIL
  [int]$MaxEditors = 3,                  # Launch (CELEBORN-1320, prio:11) : UnrealEditor.exe ouverts au-dela desquels FAIL (une 4e est refusee)
  [string]$EditorCmdLines = '',          # Launch (TOOLS-1505) : lignes de commande d'editeurs factices separees par '|||' a la place des vrais processus (tests)
  [int]$EditorCount = -1,              # Launch (CELEBORN-1320) : nombre d'editeurs a la place du compte reel (tests) ; -1 = compter les processus
  [string]$EnonceDir = '',                # Launch (CELEBORN-1255, prio:12) : dossier des ENONCE-<AGENT>.txt (defaut <copie principale>\Docs\Rapports) ; sert aux tests
  [int]$StartWaitMin = 2,                 # Launch (CELEBORN-1255) : minutes apres l'ENONCE au-dela desquelles une ligne du Jour sans agent demarre = FAIL VAGUE-DEMARRAGE
  [Parameter(ValueFromRemainingArguments=$true)][string[]]$ScenarioNames = @(),   # noms de scenarios apres -Scenarios : acceptes et ignores (jamais pris pour une heure)
  [int]$MinMinutes = 5  # 2026-11-05 : l'utilisateur prefere finir 15 min APRES l'heure que 15 min avant (sauf consigne contraire dans le prompt de lancement) ; l'ancien seuil de 20 min laissait la seance vide
)
$ErrorActionPreference = 'Continue'
# GLORFINDEL-0130 : journal du gate de lancement (GateTrace.ps1) : GATE START ici, GATE END a la sortie normale ; un START sans END = processus tue ou plante
. (Join-Path $PSScriptRoot 'GateTrace.ps1')
$GateTraceOn = ($Phase -eq 'Launch')
$GateTraceLog = Get-GateTracePath ''
if ($GateTraceOn) { Add-GateTrace $GateTraceLog @("GATE START pid=$PID agent=$AgentName root=$Root integration=$([bool]$Integration) parents=$(Get-GateParentChain $PID)") }
$Branches = @($Branches | ForEach-Object { $_ -split ',' } | Where-Object { $_ })   # -File passe "a,b" comme une seule chaine
$Main = 'C:\Users\baudo\Documents\MyCrusader'
if ($MainDir) { $Main = $MainDir }
$Exclude = @($Exclude | ForEach-Object { $_ -split ',' } | Where-Object { $_ } | ForEach-Object { $_ -replace '^HeroesOfLiberty-', '' })
if (-not $RetoursDir) { $RetoursDir = "$Main\Retours" }
if (-not $JourFile) { $JourFile = "$Main\Auto_Journey_Jour.md" }
$Fails = 0
function Say([string]$Level, [string]$Msg) { if ($Level -eq 'FAIL') { $script:Fails++ }; Write-Output ("{0,-4} {1}" -f $Level, $Msg) }
# prio:339 (GALADRIEL-1845, CLOTURE-1655) : worktree d'une AUTRE session = meme detection que sync_worktrees.ps1 (ForeignSession.ps1) : declare dans Docs\ForeignWorktrees.txt (-ForeignFile),
# nomme par -Exclude (nom court, dossier ou BRANCHE), ou IN_USE.txt qui nomme un agent sans ENONCE-<agent>.txt dans -EnonceDir. Renvoie une phrase, ou $null (worktree de la seance).
. (Join-Path $PSScriptRoot 'ForeignSession.ps1')
function Get-GateForeignNote([string]$Dir) {
  $ff = if ($ForeignFile) { $ForeignFile } else { Join-Path $Main 'Docs\ForeignWorktrees.txt' }
  $ed = if ($EnonceDir) { $EnonceDir } else { Join-Path $Main 'Docs\Rapports' }
  $decl = Get-ForeignWorktreeEntry $ff $Dir
  if ($decl) { return ("declare ({0}) [Docs\ForeignWorktrees.txt]" -f $decl.Reason) }
  $br = [string](git -C $Dir rev-parse --abbrev-ref HEAD 2>$null)
  $note = Get-ExcludedWorktreeNote (@($Exclude) -join ',') $Dir $br
  if (-not $note) { $note = Get-InUseForeignAgentNote $Dir $ed }
  return $note
}
# Suivi genere (2026-12-01) : blocs de la file et d'EtapeDefini.md a jour avec les documents de sujet ; FAIL seulement (aucune ligne PASS).
function Test-Tracking([string]$Copy) {
  $tk = (& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'make_tracking.ps1') -Root $Copy -Check 2>&1 | Out-String).Trim()
  if ($LASTEXITCODE -ne 0) { Say 'FAIL' $tk }
}
# Elrond-8 (2026-11-07) : le plus recent des fichiers C++/config d'un worktree (heure d'ECRITURE). Une fusion ecrit les fichiers qu'elle apporte a l'heure
# de la fusion alors que leur commit garde sa date d'auteur : comparer le binaire a la DATE DE COMMIT laisse passer un binaire compile AVANT la fusion
# (faux rouges comme 'camera 2p/8p right edge got 0 m', 2026-11-06). On compare donc aussi a l'heure d'ecriture des fichiers.
function Get-NewestCode([string]$Root) {
  $f = @(); foreach ($d in 'Source', 'Config') { $p = Join-Path $Root $d; if (Test-Path $p) { $f += Get-ChildItem $p -Recurse -File -Include '*.cpp', '*.h', '*.cs', '*.ini' -ErrorAction SilentlyContinue } }
  $f | Sort-Object LastWriteTime -Descending | Select-Object -First 1
}
function Say-StaleBySource([string]$Root, $Bin, [string]$Level) {
  $n = Get-NewestCode $Root
  if ($n -and $Bin -and $n.LastWriteTime -gt $Bin.LastWriteTime.AddSeconds(5)) { Say $Level ("binaire du {0} plus ANCIEN que {1} ecrit le {2} (fusion ou checkout apres la compilation) : Source modifiee apres le binaire, build.ps1 AVANT tout quick_check ou essai" -f $Bin.LastWriteTime.ToString('MM-dd HH:mm'), $n.Name, $n.LastWriteTime.ToString('MM-dd HH:mm')) }
}

$now = Get-Date
if ($At -match '^\d{1,2}:\d{2}$') { $now = [datetime]::ParseExact(((Get-Date).ToString('yyyy-MM-dd') + ' ' + $At), 'yyyy-MM-dd H:mm', [Globalization.CultureInfo]::InvariantCulture) }   # L32-1 : heure injectee (tests)
if (-not $SessionEndFile) { $SessionEndFile = "$Main\Docs\SessionEnd.txt" }
if (-not $QueueFile) { $QueueFile = "$Main\Auto_Journey_File.md" }
# L8-3 : l'heure de fin vient de -End, sinon de la 1re ligne de SessionEnd.txt ('2026-11-07 12:00' ou 'HH:mm'), sinon 13:30 + WARN
$endNote = $null
$endText = $End
if (-not $endText -and (Test-Path $SessionEndFile)) { $endText = ([string](Get-Content $SessionEndFile -ErrorAction SilentlyContinue | Select-Object -First 1)).Trim([char]0xFEFF).Trim() }
if (-not $endText) { $endText = '13:30'; $endNote = "ni -End ni $SessionEndFile : fin dure 13:30 par defaut (ecrire 'AAAA-MM-JJ HH:mm' dans Docs\SessionEnd.txt, une fois par seance)" }
if ($endText -notmatch '^\d{4}-\d{2}-\d{2} ') { $endText = $now.ToString('yyyy-MM-dd') + ' ' + $endText }   # 'HH:mm' seul = aujourd'hui
$endText = $endText -replace ' (\d):', ' 0$1:'
$endAt = [datetime]::MinValue
# DIAG-GATETEST-1127m : un contenu illisible ('b', date impossible) ne leve plus d'exception ParseExact : WARN + fin dure 13:30 par defaut
if (-not [datetime]::TryParseExact($endText, 'yyyy-MM-dd HH:mm', [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$endAt)) {
  $endNote = "heure de fin illisible ('$endText' lue dans $SessionEndFile) : fin dure 13:30 par defaut (ecrire 'AAAA-MM-JJ HH:mm' dans Docs\SessionEnd.txt)"
  $endText = $now.ToString('yyyy-MM-dd') + ' 13:30'
  $endAt = [datetime]::ParseExact($endText, 'yyyy-MM-dd HH:mm', [Globalization.CultureInfo]::InvariantCulture)
}
# L14-13 (2026-11-14) : une fin datee du LENDEMAIN (seance prolongee apres minuit, '2026-11-15 01:00', ecrite par extend_session.ps1) est valable ;
# seules une date d'avant aujourd'hui (fichier perime) ou une fin a plus de 24 h donnent le WARN. Test : extend_session_test.ps1.
if ($endAt.Date -lt $now.Date -or $endAt -gt $now.AddHours(24)) { $endNote = "l'heure de fin lue ($endText) n'est ni d'aujourd'hui ni des 24 h a venir : mettre Docs\SessionEnd.txt a jour (extend_session.ps1 <HH:MM>)" }
$left = [int]($endAt - $now).TotalMinutes
Write-Output ("Heure PowerShell : {0}  fin dure {1}  reste {2} min" -f $now.ToString('HH:mm:ss'), $endAt.ToString('HH:mm'), $left)
if ($endNote) { Say 'WARN' "SessionEnd : $endNote" }

if (-not $QueueDir) { $QueueDir = "$Main\Docs\BuildQueue.state" }
$wts = Get-ChildItem $WorktreesDir -Directory -Filter 'HeroesOfLiberty-*' | Select-Object -ExpandProperty FullName

# SAURON-1105 : un worktree d'integration (branche integ-N) n'est la base d'aucun agent : refus sans feu vert ecrit (-FeuVert), comme launch_agent.ps1
if ($Phase -eq 'Launch' -and -not $Integration -and $Root -and (Test-Path -LiteralPath $Root)) {
  $s1105Branch = (& git.exe -C $Root branch --show-current 2>$null | Out-String).Trim()
  if ($s1105Branch -match '^integ-') {
    $s1105Ok = $FeuVert -and (Test-Path -LiteralPath $FeuVert -PathType Leaf) -and ((Get-Item -LiteralPath $FeuVert).Length -gt 0)
    # AXE 5 (GALADRIEL-1801) : une branche integ-N DEJA DANS main (ff faite) dont l'integration a fini (Docs\Integrate_<branche>.txt dit PASS) n'est plus une integration en cours
    & git.exe -C $Root merge-base --is-ancestor $s1105Branch main 2>$null
    if ($LASTEXITCODE -eq 0) {
      $s1105Sum = Join-Path $Root "Docs\Integrate_$s1105Branch.txt"
      $s1105Head = if (Test-Path -LiteralPath $s1105Sum) { "$(Get-Content -LiteralPath $s1105Sum -TotalCount 1)" } else { '' }
      if ($s1105Head -match ('^INTEGRATE ' + [regex]::Escape($s1105Branch) + ' : PASS\b')) { $s1105Ok = $true }
    }
    if (-not $s1105Ok) { Say 'FAIL' "-Root $Root est un worktree d'integration (branche $s1105Branch) : refuse sans feu vert ecrit (-FeuVert <fichier qui porte l'accord de l'utilisateur> ; INTEG-* : -Integration, feu vert de la seance Docs\Rapports\FEUVERT-integ-2026-12-07.txt)" }
  }
}
# L28-8 (SAURON-1125ma) : `git worktree list` ne doit pas depasser les worktrees connus (hors copie principale)
if ($Phase -eq 'Launch') {
  $l288Repo = if ($WorktreeRepo) { $WorktreeRepo } else { $Main }
  # SAURON-1125me : blocs `--porcelain` separes par une ligne vide ; le 1er bloc = copie principale (non comptee) ; un bloc `prunable` ou `bare` non plus
  $l288Lines = @(git -C $l288Repo worktree list --porcelain 2>$null)
  $l288Blocks = @(($l288Lines -join "`n") -split "(?:\r?\n){2,}" | Where-Object { $_ -match '(?m)^worktree ' })
  $l288Wts = @($l288Blocks | Select-Object -Skip 1 | Where-Object { $_ -notmatch '(?m)^(prunable|bare)(\s|$)' })
  # TOOLS-1100 : un worktree declare etranger (Docs\ForeignWorktrees.txt, ForeignSession.ps1) n'est pas compte : WARN nomme (jamais FAIL), la declaration porte la raison
  . (Join-Path $PSScriptRoot 'ForeignSession.ps1')
  if (-not $ForeignFile) { $ForeignFile = Join-Path $Main 'Docs\ForeignWorktrees.txt' }
  $l288Foreign = @(Get-ForeignWorktrees $ForeignFile)
  $l288Own = @()
  foreach ($l288B in $l288Wts) {
    $l288Path = ([regex]::Match($l288B, '(?m)^worktree (.+?)\r?$')).Groups[1].Value
    $l288Hit = @($l288Foreign | Where-Object { $_.Key -eq (ConvertTo-WorktreeKey $l288Path) } | Select-Object -First 1)
    if ($l288Hit.Count -gt 0) { Say 'WARN' "L28-8 : worktree etranger declare, non compte : $l288Path ($($l288Hit[0].Reason)) [Docs\ForeignWorktrees.txt] : ne pas y lancer d'agent ni y toucher" }
    else { $l288Own += $l288B }
  }
  $l288N = $l288Own.Count
  $l288Skipped = $l288Wts.Count - $l288N
  if ($l288N -gt $MaxWorktrees) { Say 'FAIL' "L28-8 : $l288N worktrees (hors copie principale et hors $l288Skipped etrangers declares) pour un plafond de $MaxWorktrees : un agent en a cree un neuf ; reutiliser un worktree existant ou 'git worktree remove' (worktree d'une autre session : le declarer dans Docs\ForeignWorktrees.txt)" } else { Say 'PASS' "L28-8 : $l288N worktrees (plafond $MaxWorktrees ; $l288Skipped etranger(s) declare(s) non compte(s))" }
  # TOOLS-1100 : -Root = worktree declare etranger : aucun agent ne part dessus
  $l288RootHit = if ($Root) { Get-ForeignWorktreeEntry $ForeignFile $Root } else { $null }
  if ($l288RootHit) { Say 'FAIL' "L28-8 : -Root $Root est un worktree etranger declare ($($l288RootHit.Reason)) : aucun agent dessus (Docs\ForeignWorktrees.txt)" }
}
if ($Phase -eq 'Launch') {
  if ($left -lt $MinMinutes) { Say 'FAIL' ("il reste {0} min (< {1}) : AUCUN lancement d'agent" -f $left, $MinMinutes) }
  else { Say 'PASS' ("temps restant {0} min ; arret dur des agents = {1} (jusqu'a +15 min toleres, jamais 15 min trop tot)" -f $left, $endAt.ToString('HH:mm')) }
  # CELEBORN-1801 (prio:2) : une publication en cours (publish.ps1 / RunUAT BuildCookRun, PublishCheck.ps1) = WARN (rien n'est arrete) : attendre sa fin avant sync_worktrees.ps1 ou un lancement ; meme sur le chemin -Integration et pour tout -AgentName
  . (Join-Path $PSScriptRoot 'PublishCheck.ps1')
  $pubRun = @(Get-PublishInProgress $FakePublishFile)
  if ($pubRun.Count -gt 0) { Say 'WARN' ("publication en cours ({0}) : ne rien arreter ; sync_worktrees.ps1 l'attend, attendre sa fin avant de lancer un agent qui compile" -f ($pubRun -join ' ; ')) }
  else { Say 'PASS' 'aucune publication (publish.ps1 / BuildCookRun) en cours' }
  # SAURON-1304 (prio:29, axe 9) : les essais [A ESSAYER] de Retours\ non rejoues depuis la derniere integration (essay_pending.ps1) : WARN, jamais FAIL (aucun design tranche), meme sur le chemin -Integration et pour tout -AgentName
  $epTool = Join-Path $PSScriptRoot 'essay_pending.ps1'
  if ((Test-Path $epTool) -and (Test-Path -LiteralPath $RetoursDir -PathType Container)) {
    $epRepo = if ($WorktreeRepo) { $WorktreeRepo } else { $Main }
    $epOut = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $epTool -Retours $RetoursDir -Repo $epRepo 2>&1 | ForEach-Object { "$_" })
    $epSum = @($epOut | Where-Object { $_ -match '^essay_pending : \d+ a rejouer' } | Select-Object -First 1)
    if ($epSum.Count -eq 0) { Say 'PASS' ("essay_pending : " + (($epOut | Select-Object -First 1) -replace '^essay_pending : ', '')) }
    elseif ($epSum[0] -match '^essay_pending : 0 a rejouer') { Say 'PASS' ("essay_pending : tous les essais [A ESSAYER] rejoues depuis " + ($epSum[0] -replace '^.* rejoues depuis ', '')) }
    else {
      $epN = [regex]::Match($epSum[0], '^essay_pending : (\d+) ').Groups[1].Value
      $epNames = @($epOut | Where-Object { $_ -match '^A_REJOUER ' } | ForEach-Object { ([IO.Path]::GetFileNameWithoutExtension(($_ -replace '^A_REJOUER (.*?) : dernier rejeu .*$', '$1'))) -replace '^E-', '' })
      Say 'WARN' ("essay_pending : $epN essais [A ESSAYER] non rejoues depuis " + ($epSum[0] -replace '^.* rejoues depuis ', '') + " : " + ($epNames -join ', ') + " (rejouer apres chaque integration, regle 19 : un autre agent, sur le build de main fusionne ; essay_pending.ps1 -Retours <dossier> donne le detail)")
    }
  }

  # L32-1 (2026-11-28, FARAMIR-0932c) : la principale relance UNIQUEMENT aux passages du veilleur (:07 et :37, tolerance 4 min) ; un lancement ISOLE (-Isolated,
  # pas dans un lot de relance) hors de ces minutes est refuse. Sans -Isolated (lot) la regle ne dit rien. Fenetres : les 2 listes ci-dessous, une ligne a changer.
  if ($Isolated) {
    $l321Starts = @(7, 37); $l321Tol = 4
    $l321Min = $now.Minute
    $l321In = @($l321Starts | Where-Object { $l321Min -ge $_ -and $l321Min -le ($_ + $l321Tol) }).Count -gt 0
    if ($l321In) { Say 'PASS' ("L32-1 : lancement isole a :{0:00}, dans la fenetre de passage du veilleur (:07-:11 / :37-:41)" -f $l321Min) }
    else { Say 'FAIL' ("L32-1 : lancement isole a :{0:00}, hors fenetre de passage du veilleur (:07-:11 / :37-:41) : attends le prochain passage et lance en lot (une fin d'agent hors passage = un message d'une ligne)" -f $l321Min) }
  }
  # L19-1 (2026-11-20) : la session principale lit Auto_Journey_Checklist.md AVANT le premier agent de travail ; preuve = la ligne 'check-list lue (L<N>)' dans la section du jour
  # (N = plus grand numero L<N>- de la check-list). NETTOYAGE-* et ETAPE0-* sont lances avant la lecture : WARN.
  $clFile = Join-Path (Split-Path -Parent $JourFile) 'Auto_Journey_Checklist.md'
  $clN = 0
  if (Test-Path $clFile) { foreach ($cm in [regex]::Matches((Get-Content $clFile -Raw -Encoding UTF8), '\bL(\d+)-\d+')) { if ([int]$cm.Groups[1].Value -gt $clN) { $clN = [int]$cm.Groups[1].Value } } }
  if ($clN -gt 0) {
    $clRead = $false; $clIn = $false
    foreach ($crow in @(Get-Content $JourFile -Encoding UTF8 -ErrorAction SilentlyContinue)) {
      if ($crow -match '^##\s') { $clIn = ($crow.Trim() -eq ('## Agents du ' + $now.ToString('yyyy-MM-dd'))); continue }
      if ($clIn -and $crow -match ('check-list lue (?:par ETAPE0 )?\(L' + $clN + '\)')) { $clRead = $true; break }   # 2026-11-25 (DOCS-1125b) : la principale ne lit plus la check-list, l'agent de l'etape 0 la lit
    }
    $clMsg = "fais lire Auto_Journey_Checklist.md (derni{0}re le{1}on L{2}) par l'agent ETAPE0 et {3}cris 'check-list lue par ETAPE0 (L{2})' (ou l'ancienne ligne 'check-list lue (L{2})') dans Auto_Journey_Jour.md avant le premier agent de travail" -f [char]0xE8, [char]0xE7, $clN, [char]0xE9
    # SAURON-1108 (prio:24) : les agents 0a-* (FILE, JOUR, PROC, RETOURS...) tournent avant la check-list du jour : WARN comme NETTOYAGE / ETAPE0
    if ($clRead) { Say 'PASS' "L19-1 : check-list lue (L$clN) presente dans la section du jour" }
    elseif ($AgentName -match '^(NETTOYAGE|ETAPE0|0a)-') { Say 'WARN' ("L19-1 : $AgentName lance avant la lecture de la check-list (exempte) ; " + $clMsg) }
    else { Say 'FAIL' ("L19-1 : " + $clMsg) }
  }

  # 2026-11-08 : aucun script d'outil ne lance un UnrealEditor visible (pop sur l'ecran de l'utilisateur, vole le focus) : no_window_test.ps1, WARN
  $nwTest = Join-Path $PSScriptRoot 'no_window_test.ps1'
  if ((Test-Path $nwTest) -and $env:HOL_GATE_SKIP_NW -ne '1') {   # HOL_GATE_SKIP_NW=1 : gate_test.ps1 (appels en masse) ne relance pas no_window_test
    $nwOut = (& powershell -NoProfile -ExecutionPolicy Bypass -File $nwTest 2>&1 | Out-String)
    if ($LASTEXITCODE -eq 0) { Say 'PASS' 'no_window_test : aucun script d outil ne lance d editeur fenetre' }
    else { Say 'WARN' ("no_window_test ROUGE (un outil ouvre un editeur visible) : " + (($nwOut -split "`n" | Where-Object { $_ -match '^FAIL|\.ps1:\d+' } | Select-Object -First 3 | ForEach-Object { $_.Trim() }) -join ' ; ')) }
    # L14-8 (2026-11-14) : le compte des attentes par images (FrameWaits, defaut Warn) de no_window_test, sinon invisible ici
    $fwLine = $nwOut -split "`n" | Where-Object { $_ -match '^(WARN|FAIL) frames waits:' } | Select-Object -First 1
    if ($fwLine) { Say 'WARN' ("no_window_test : " + ($fwLine.Trim() -replace '^(WARN|FAIL) ', '')) }
  }

  # L11-1 (2026-11-10) : python/pythonw detaches d'un worktree (7 glade_budget.py orphelins = machine ralentie 30 min) : WARN avec le PID, jamais d'arret ici
  # (stray_processes.ps1 -Root <worktree> -PythonOnly -Stop). Avec -Root : ce worktree seul ; sans : la copie principale et tous les worktrees.
  $pyAlive = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(py|pythonw?[\d.]*)(\.exe)?$' }).Count
  $pyRoots = @(); if ($Root) { $pyRoots = @($Root) } else { $pyRoots = @($Main) + @($wts) }
  $pyWarn = 0
  if ($pyAlive -gt 0) {
    foreach ($pr in $pyRoots) {
      if (-not (Test-Path $pr)) { continue }
      if ($Exclude -contains ((Split-Path $pr -Leaf) -replace '^HeroesOfLiberty-', '')) { continue }
      $pyOut = & powershell -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\stray_processes.ps1" -Root $pr -PythonOnly 2>&1 | Out-String
      if ($LASTEXITCODE -ne 0) {
        $pyWarn++
        Say 'WARN' ("python/pythonw orphelin(s) pour $pr (stray_processes.ps1 -Root $pr -PythonOnly -Stop) : " + (($pyOut -split "`n" | Where-Object { $_ -match 'PID' } | Select-Object -First 3 | ForEach-Object { ($_ -replace '\s+', ' ').Trim() }) -join ' | '))
      }
    }
  }
  if ($pyWarn -eq 0) { Say 'PASS' 'aucun python/pythonw orphelin' }

  # L12-1c (2026-11-12) : memoire virtuelle libre (mesure reelle) sous le seuil = WARN ; build.ps1 attend lui-meme tant qu'elle est sous 8 Go
  $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
  $vmFree = if ($os) { [math]::Round($os.FreeVirtualMemory / 1MB, 1) } else { -1 }
  if ($vmFree -ge 0 -and $vmFree -lt $MinFreeVirtualGB) { Say 'WARN' ("memoire virtuelle libre {0} Go < {1} Go : attendre (Start-Sleep 120) ou finir des tests avant tout lancement de jeu ou de build" -f $vmFree, $MinFreeVirtualGB) }
  elseif ($vmFree -ge 0) { Say 'PASS' ("memoire virtuelle libre {0} Go >= {1} Go" -f $vmFree, $MinFreeVirtualGB) }
  # L12-1c : cl.exe d'un AUTRE moteur (aucun ancetre, lui compris, ne cite $EngineRoot) : il prend la machine sans passer par la file de build.ps1
  $allProcs = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue)
  $byPid = @{}; foreach ($pp in $allProcs) { $byPid[[int]$pp.ProcessId] = $pp }
  $engNorm = $EngineRoot.Replace('/', '\').TrimEnd('\')
  $foreignCl = @()
  foreach ($c in @($allProcs | Where-Object { $_.Name -ieq 'cl.exe' })) {
    $cur = $c; $ours = $false; $seen = 0
    while ($cur -and $seen -lt 6) {
      if ($cur.CommandLine -and $cur.CommandLine.Replace('/', '\') -like "*$engNorm\*") { $ours = $true; break }
      $seen++; $par = [int]$cur.ParentProcessId; $cur = if ($par -and $par -ne [int]$cur.ProcessId) { $byPid[$par] } else { $null }
    }
    if (-not $ours) { $foreignCl += $c.ProcessId }
  }
  if ($foreignCl.Count) { Say 'WARN' ("cl.exe d'un autre moteur que {0} en cours (PID {1}) : la machine compile hors de la file de build.ps1, builds et jeux plus lents" -f $engNorm, ($foreignCl -join ', ')) }
  else { Say 'PASS' "aucun cl.exe d'un autre moteur" }

  # L8-9 : au DEBUT de chaque Auto_Journey tous les worktrees sont remis a jour (sync_worktrees.ps1) ; WARN par worktree en retard (les agents deja lances en cours de seance retardent apres chaque fusion : normal)
  foreach ($w in $wts) {
    $n9 = Split-Path $w -Leaf
    if ($Exclude -contains ($n9 -replace '^HeroesOfLiberty-', '')) { continue }
    $fgn9 = Get-GateForeignNote $w
    if ($fgn9) { Say 'WARN' "$n9 : SAUTE (ETRANGER : $fgn9) : retard sur main non controle (worktree d'une autre session)"; continue }
    $b9 =[int](git -C $w rev-list --count 'HEAD..main' 2>$null)
    if ($b9 -gt 0) { Say 'WARN' "$n9 : retard de $b9 commit(s) sur main : au debut de la seance lancer Tools\AutoJourney\sync_worktrees.ps1 AVANT le premier lancement" }
  }

  # L28-1 (SAURON-1125mb) : charge de la machine = builds en file (tickets vivants de build.ps1) + quick_check + preflight en cours ; FAIL au-dela de $MaxBuilds builds
  # quand le dernier (le plus recent) tourne depuis plus de $MaxBuildMinutes min (la file est bouchee : un agent de plus la ralentit encore)
  $l281Ages = @()
  foreach ($l281f in @(Get-ChildItem $QueueDir -Filter '*.json' -ErrorAction SilentlyContinue)) {
    try {
      $l281t = Get-Content $l281f.FullName -Raw | ConvertFrom-Json
      $l281ok = $false
      try { $l281p = Get-Process -Id ([int]$l281t.pid) -ErrorAction Stop; $l281ok = (-not $l281t.pidStart) -or ([math]::Abs($l281p.StartTime.Ticks - [int64]$l281t.pidStart) -lt 20000000) } catch { }
      if (-not $l281ok) { continue }
      $l281s = if ($l281t.started) { [datetime]$l281t.started } elseif ($l281t.requested) { [datetime]$l281t.requested } else { $null }
      if ($l281s) { $l281Ages += ,[double]((Get-Date) - $l281s).TotalMinutes }
    } catch { }
  }
  $l281Procs = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessId -ne $PID -and $_.CommandLine })
  $l281Qc = @($l281Procs | Where-Object { $_.CommandLine -match 'quick_check\.ps1' }).Count
  $l281Pf = @($l281Procs | Where-Object { $_.CommandLine -match '(?<![\w])preflight\.ps1' }).Count
  $l281N = $l281Ages.Count
  $l281Last = if ($l281N) { [int](($l281Ages | Measure-Object -Minimum).Minimum) } else { 0 }
  $l281Msg = "$l281N build(s) en file (dernier demarre il y a $l281Last min), $l281Qc quick_check, $l281Pf preflight en cours"
  if ($l281N -gt $MaxBuilds -and $l281Last -gt $MaxBuildMinutes) { Say 'FAIL' "L28-1 : $l281Msg : plus de $MaxBuilds builds et le dernier tourne depuis plus de $MaxBuildMinutes min, la machine est saturee ; attendre la fin d'un build avant de lancer un agent" }
  else { Say 'PASS' "L28-1 : $l281Msg (plafond $MaxBuilds builds / $MaxBuildMinutes min)" }
  # CELEBORN-1320 (prio:11, axe 1 du 2026-12-11) : plus de $MaxEditors UnrealEditor.exe ouverts (une 4e fenetre de moteur) = FAIL, sur le chemin ordinaire ET sur -Integration
  # (2026-12-11 : 4 editeurs, memoire virtuelle 22,9 Go, BUILD LENT 2295 s au lieu de 148 s). -EditorCount remplace le compte reel (tests).
  # TOOLS-1505 (2026-12-15 13:36 : 5 editeurs de C:\ShivaProject, autre projet, ont refuse 3 lancements) : seuls les editeurs dont la ligne de commande cite un
  # .uproject HeroesOfLiberty comptent ; ceux d'un autre projet ne font qu'un WARN nomme (PID + projet), jamais un FAIL. Ligne illisible (acces refuse) = comptee (prudence).
  # -EditorCmdLines (tests) : lignes de commande factices separees par '|||' a la place des vrais processus.
  $l1320Foreign = @()
  if ($EditorCount -ge 0) { $l1320N = $EditorCount }
  else {
    $l1320Procs = if ($EditorCmdLines) { @($EditorCmdLines -split '\|\|\|' | ForEach-Object -Begin { $i1505 = 0 } -Process { $i1505++; [pscustomobject]@{ ProcessId = "fake$i1505"; CommandLine = $_ } }) }
                  else { @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -ieq 'UnrealEditor.exe' }) }
    $l1320N = 0
    foreach ($l1320p in $l1320Procs) {
      if ((-not $l1320p.CommandLine) -or ($l1320p.CommandLine -match 'HeroesOfLiberty[^\s"]*\.uproject')) { $l1320N++ }
      else {
        $l1320pj = if ($l1320p.CommandLine -match '([^\\/"\s]+)\.uproject') { $Matches[1] } else { 'projet inconnu' }
        $l1320Foreign += "PID $($l1320p.ProcessId) ($l1320pj)"
      }
    }
  }
  if ($l1320N -gt $MaxEditors) { Say 'FAIL' "EDITEURS (CELEBORN-1320) : $l1320N UnrealEditor.exe ouverts pour un plafond de $MaxEditors : une 4e fenetre de moteur sature la memoire et allonge les builds ; attendre la fin d'un editeur (quick_check, jeu, tests) avant ce lancement" }
  else { Say 'PASS' "EDITEURS (CELEBORN-1320) : $l1320N UnrealEditor.exe HeroesOfLiberty ouverts (plafond $MaxEditors)" }
  if ($l1320Foreign.Count -gt 0) { Say 'WARN' "EDITEURS (TOOLS-1505) : $($l1320Foreign.Count) UnrealEditor.exe d'un autre projet, non comptes dans le plafond (ils pesent quand meme sur la memoire de la machine) : $($l1320Foreign -join ', ')" }
  # Plafond de 3 agents C++ (regle 10) : worktrees DISTINCTS qui ont un ticket vivant dans la file de build.ps1 (proprietaire en vie ; un -Wait peut en poser deux)
  # + worktrees dont IN_USE.txt est OCCUPE (1re ligne non vide contient 'OCCUPE') ET porte la ligne 'CPP: oui' (L13-2, 2026-11-13 : le TEXTE libre
  # citant 'C++' faisait compter Haldir et Sauron, sans C++, faux FAIL vu 3 fois). FAIL pour un agent C++, WARN avec -NoCpp (L11-7).
  $cppAgents = @{}
  foreach ($tf in @(Get-ChildItem $QueueDir -Filter '*.json' -ErrorAction SilentlyContinue)) {
    try {
      $tk = Get-Content $tf.FullName -Raw | ConvertFrom-Json
      $alive = $false
      try { $pp = Get-Process -Id ([int]$tk.pid) -ErrorAction Stop; $alive = (-not $tk.pidStart) -or ([math]::Abs($pp.StartTime.Ticks - [int64]$tk.pidStart) -lt 20000000) } catch { }
      if ($alive -and $tk.worktree) { $cppAgents[[string]$tk.worktree] = 'file de build' }
    } catch { }
  }
  foreach ($w in $wts) {
    $iu = Join-Path $w 'IN_USE.txt'
    if (-not (Test-Path $iu)) { continue }
    if ((Get-Item $iu).LastWriteTime -lt (Get-Date).AddHours(-12)) { continue }   # une fiche vieille de plus de 12 h n'est plus un agent en cours
    $iuText = (Get-Content $iu -Raw -ErrorAction SilentlyContinue)
    if (-not $iuText) { continue }
    $iuFirst = ($iuText -split "`n" | Where-Object { $_.Trim() } | Select-Object -First 1)
    if ($iuFirst -match '^\s*(libre|sorti)' -or $iuFirst -notmatch '\bOCCUPE\b' -or $iuText -notmatch '(?im)^\s*CPP\s*:\s*oui\s*$') { continue }
    $nm = Split-Path $w -Leaf
    if (-not $cppAgents.ContainsKey($nm)) { $cppAgents[$nm] = 'IN_USE.txt' }
  }
  $ceilLevel = if ($NoCpp) { 'WARN' } else { 'FAIL' }
  $cppList = (($cppAgents.GetEnumerator() | Sort-Object Name | ForEach-Object { "$($_.Name) ($($_.Value))" }) -join ', ')
  if ($cppAgents.Count -ge 3) { Say $ceilLevel ("{0} agents C++ (plafond de 3 atteint : {1}) : le nouvel agent demarre SANS C++{2}" -f $cppAgents.Count, $cppList, $(if ($NoCpp) { ' (tache declaree sans C++ : WARN seulement)' } else { '' })) }
  else { Say 'PASS' ("{0} agent(s) C++ (file de build + IN_USE.txt), plafond de 3 respecte{1}" -f $cppAgents.Count, $(if ($cppList) { " : $cppList" } else { '' })) }

  $jour = Get-Content $JourFile -Raw -ErrorAction SilentlyContinue
  $marker = '## Agents du ' + $now.ToString('yyyy-MM-dd')
  if ($jour -and $jour.Contains($marker)) { Say 'PASS' "tableau agent -> id -> worktree present ($marker)" }
  else { Say 'FAIL' "pas de tableau '$marker' dans Auto_Journey_Jour.md : l'ecrire AVANT de lancer ou d'envoyer un message (colonnes : nom, id, worktree, branche, tache, heure de lancement)" }
  # CELEBORN-1255 (prio:12, axe 2 du 2026-12-11 ; 5 agents prepares jamais lances en vague 1, 29 min) : une ligne du Jour dont l'ENONCE a plus de $StartWaitMin min et dont l'agent n'a pas demarre
  # (ni IN_USE.txt 'OCCUPE par <AGENT>' / 'libre : <AGENT>' dans son worktree, ni commit 'Agent: <AGENT>', ni rapport <AGENT>.md, ni nombre de commits au tableau) = FAIL VAGUE-DEMARRAGE.
  # Meme controle sur le chemin ordinaire et sur -Integration (brief_commun 3n) ; pendant launch_wave.ps1 (HOL_WAVE_PREPARING=1) les lignes de la vague en preparation ne sont qu'un WARN.
  if (-not $EnonceDir) { $EnonceDir = "$Main\Docs\Rapports" }
  if ($jour -and $jour.Contains($marker) -and (Test-Path -LiteralPath $EnonceDir -PathType Container)) {
    $vgLevel = if ($env:HOL_WAVE_PREPARING) { 'WARN' } else { 'FAIL' }
    $vgIn = $false; $vgSeen = 0
    foreach ($vl in ($jour -split "`r?`n")) {
      if ($vl -match '^## ') { $vgIn = $vl.StartsWith($marker); continue }
      if (-not $vgIn -or $vl -notmatch '^\|') { continue }
      $vc = @($vl.Trim().Trim('|') -split '\|' | ForEach-Object { $_.Trim() })
      $va = $vc[0]
      if (-not $va -or $va -match '^(Agent|:?-+:?)$' -or $va -eq $AgentName) { continue }
      $ve = Join-Path $EnonceDir "ENONCE-$va.txt"
      if (-not (Test-Path -LiteralPath $ve -PathType Leaf)) { continue }
      $vt = (Get-Item -LiteralPath $ve).LastWriteTime
      if ($vt.Date -ne $now.Date -or ($now - $vt).TotalMinutes -le $StartWaitMin) { continue }
      $vgSeen++
      $vStarted = (Test-Path -LiteralPath (Join-Path $EnonceDir "$va.md")) -or (@(Get-ChildItem -LiteralPath $EnonceDir -Filter "$va-*.md" -File -ErrorAction SilentlyContinue).Count -gt 0)
      if (-not $vStarted -and $vc.Count -ge 4 -and $vc[3] -and $vc[3] -ne '-') { $vStarted = $true }
      if (-not $vStarted -and $vc.Count -ge 2 -and $vc[1] -match '^HeroesOfLiberty-[A-Za-z0-9_-]+$') {
        $vw = Join-Path $WorktreesDir $vc[1]
        $viu = Join-Path $vw 'IN_USE.txt'
        if (Test-Path -LiteralPath $viu) { $vi1 = [string](Get-Content -LiteralPath $viu -TotalCount 1 -ErrorAction SilentlyContinue); if ($vi1 -match ('(OCCUPE par|libre :)\s+' + [regex]::Escape($va) + '\b')) { $vStarted = $true } }
        if (-not $vStarted -and (Test-Path -LiteralPath (Join-Path $vw '.git'))) { if (@(git -C $vw log -1 --fixed-strings "--grep=Agent: $va" --format=%h 2>$null).Count -gt 0) { $vStarted = $true } }
      }
      # FARAMIR-1801 (prio:4) : a row listed in a WAVE-*.txt (written by launch_wave.ps1) only blocks a launcher of THAT wave ; a launcher outside it (main session : integration, essay, close) gets a WARN.
      $vgRowLevel = $vgLevel
      if ($vgRowLevel -eq 'FAIL') {
        $vgWaves = @(Get-ChildItem -LiteralPath $EnonceDir -Filter 'WAVE-*.txt' -File -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime.Date -eq $now.Date } | ForEach-Object { , @([IO.File]::ReadAllLines($_.FullName) | ForEach-Object { $_.Trim() } | Where-Object { $_ }) } | Where-Object { $_ -contains $va })
        if ($vgWaves.Count -gt 0 -and -not ($AgentName -and @($vgWaves | Where-Object { $_ -contains $AgentName }).Count -gt 0)) { $vgRowLevel = 'WARN' }
      }
      if (-not $vStarted) { Say $vgRowLevel ("VAGUE-DEMARRAGE : {0} : ENONCE du {1} (il y a {2} min, seuil {3}) mais l'agent n'a pas demarre (ni IN_USE.txt OCCUPE, ni commit 'Agent: {0}', ni rapport {0}.md) : lance TOUS les Agent d'une vague dans UN message apres launch_wave.ps1, ou retire la ligne du Jour" -f $va, $vt.ToString('HH:mm'), [int]($now - $vt).TotalMinutes, $StartWaitMin) }
    }
  }

  $st = git -C $Main status --short 2>$null
  Test-Tracking $Main
  $untracked = @($st | Where-Object { $_ -match '^\?\? (.*InProgress\.md|"?Docs/(GDD|Sujets)/)' })
  if ($untracked.Count -gt 0) { Say 'FAIL' ("dossiers non suivis dans la copie principale (bloquent la fusion) : " + (($untracked | ForEach-Object { $_.Substring(3) }) -join ', ') + ' -> demander l''accord de les commiter') } else { Say 'PASS' 'aucun *InProgress.md ni document de sujet non suivi' }
  $dirty = @($st | Where-Object { $_ -match '^ ?M ' })
  if ($dirty.Count -gt 0) { Say 'WARN' ("fichiers suivis modifies dans la copie principale : " + (($dirty | ForEach-Object { $_.Substring(3) }) -join ', ')) } else { Say 'PASS' 'copie principale propre' }
  $file = Get-Content $QueueFile -ErrorAction SilentlyContinue
  $noCppLines = @($file | Where-Object { $_ -match '^\s*- \[ \]' -and $_ -match 'sans C\+\+' }).Count
  if ($noCppLines -ge 3) { Say 'PASS' "$noCppLines ligne(s) '[ ]' sans C++ en file (relance possible sans toucher au plafond)" }
  else { Say 'FAIL' "seulement $noCppLines ligne(s) '[ ]' etiquetee(s) 'sans C++' dans $(Split-Path $QueueFile -Leaf) (< 3) : en ecrire AVANT de lancer, sinon les agents finis ne pourront pas etre relances (2026-11-05 : 30 min vides ; L8-7 : FAIL et non plus WARN)" }

  # L7-2 : la DLL du worktree de l'agent doit etre plus recente que le dernier commit de code de main (sinon faux rouges, appels perdus)
  if (-not $Root -or -not (Test-Path $Root)) {
    if ($Scenarios) { Say 'FAIL' "tache avec scenarios : donner -Root <worktree de l'agent> pour verifier sa DLL (-Root absent ou introuvable)" }
  } else {
    $lastMain = git -C $Main log -1 --format=%ct main -- Source Script Content Tools/Data 2>$null
    $bin = Get-ChildItem (Join-Path $Root 'Binaries\Win64') -Filter '*.dll' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $bin -or -not $lastMain) { Say $(if ($Scenarios) { 'FAIL' } else { 'WARN' }) "DLL du worktree ou commit de code de main introuvable ($Root) : build.ps1 avant de lancer" }
    else {
      $codeTime = [DateTimeOffset]::FromUnixTimeSeconds([int64]$lastMain).LocalDateTime
      if ($bin.LastWriteTime -ge $codeTime) { Say 'PASS' ("DLL du worktree du {0} >= dernier commit de code de main du {1}" -f $bin.LastWriteTime.ToString('MM-dd HH:mm'), $codeTime.ToString('MM-dd HH:mm')) }
      else { Say $(if ($Scenarios) { 'FAIL' } else { 'WARN' }) ("DLL du worktree du {0} plus ANCIENNE que le dernier commit de code de main du {1} : build.ps1 (sync) AVANT de lancer un agent qui joue des scenarios" -f $bin.LastWriteTime.ToString('MM-dd HH:mm'), $codeTime.ToString('MM-dd HH:mm')) }
    }
    # L11-1 : binaire plus vieux que les SOURCES du worktree (fusion ou checkout apres la compilation) : FAIL seulement si l'agent va y tester (-Scenarios), sinon WARN
    if ($bin) { Say-StaleBySource $Root $bin $(if ($Scenarios) { 'FAIL' } else { 'WARN' }) }
    # L87 (L12-2, 2026-11-12) : plus de 5 commits touchant Source posterieurs (date de commit) a la DLL principale du worktree = FAIL, meme sans -Scenarios
    $mainDll = Join-Path $Root 'Binaries\Win64\UnrealEditor-HeroesOfLiberty.dll'
    $lagBin = if (Test-Path $mainDll) { Get-Item $mainDll } else { $bin }
    if ($lagBin) {
      $since = [DateTimeOffset]::new($lagBin.LastWriteTime).ToUnixTimeSeconds()
      $lag = @(git -C $Root log --format=%ct "--since=@$since" HEAD -- Source 2>$null | Where-Object { $_ -match '^\d+$' -and [int64]$_ -gt $since }).Count
      if ($lag -gt 5) { Say 'FAIL' ("{0} : {1} commit(s) Source de retard sur sa DLL {2} du {3} (> 5) : Tools\AutoJourney\sync_worktrees.ps1 SANS -NoBuild (ou build.ps1 dans ce worktree) avant le lancement" -f (Split-Path $Root -Leaf), $lag, $lagBin.Name, $lagBin.LastWriteTime.ToString('MM-dd HH:mm')) }
      else { Say 'PASS' ("{0} commit(s) Source de retard sur la DLL du worktree (<= 5)" -f $lag) }
    }
  }
}

if ($Phase -eq 'Report') {
  Test-Tracking $Main
  $docOk = '^(Auto_Journey.*\.md|EtapeDefini\.md|GDD\.md|Docs/(GDD|Sujets)/.+\.md|[A-Za-z0-9_]+InProgress\.md|Retours/.*|Placeholders[^/]*\.(txt|md)|Docs/SessionEnd\.txt|Docs/Rapports/[^/.][^/]*\.(md|txt))$'   # + Placeholders / SessionEnd / rapports d'agents nommes comme $mdocOk de Merge (regle CLAUDE.md, SAURON-1824)
  $bad = @(git -C $Main status --short 2>$null | Where-Object { $_ -match '^ ?[MADR]' } | ForEach-Object { $_.Substring(3).Trim('"') } | Where-Object { $_ -notmatch $docOk })
  if ($bad.Count -gt 0) { Say 'FAIL' ("la copie principale porte des fichiers modifies hors docs voulus (ecriture au mauvais endroit ?) : " + ($bad -join ', ')) } else { Say 'PASS' 'copie principale : seulement des docs voulus' }
  if (-not $Root -or -not (Test-Path $Root)) { Say 'FAIL' 'donner -Root <worktree de l agent>' }
  else {
    $dirty = @(git -C $Root status --short 2>$null | Where-Object { $_ -notmatch 'IN_USE\.txt' -and $_ -match '^ ?[MADR]' })
    if ($dirty.Count -gt 0) { Say 'FAIL' "$Root : $($dirty.Count) fichier(s) suivi(s) non commite(s)" } else { Say 'PASS' "$Root : propre" }
    $behind = [int](git -C $Root rev-list --count 'HEAD..main' 2>$null)
    if ($behind -gt 0) { Say 'WARN' "$Root : retard de $behind commit(s) sur main (git merge main avant le rapport)" } else { Say 'PASS' 'contient main' }
    # L7-4 : aucun processus detache du worktree (chain/loop/UnrealEditor) ; un build en cours est liste mais ne compte pas
    $stray = & powershell -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\stray_processes.ps1" -Root $Root 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { Say 'WARN' ("processus detaches restants pour $Root (stray_processes.ps1 -Root ... -Stop) : " + (($stray -split "`n" | Where-Object { $_ -match 'PID' } | Select-Object -First 3) -join ' | ')) } else { Say 'PASS' 'aucun processus detache' }
    $lastCode = git -C $Root log -1 --format=%ct -- Source Script Content Tools/Data 2>$null
    $bin = Get-ChildItem (Join-Path $Root 'Binaries\Win64') -Filter '*.dll' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($bin -and $lastCode) {
      $codeTime = [DateTimeOffset]::FromUnixTimeSeconds([int64]$lastCode).LocalDateTime
      if ($bin.LastWriteTime -ge $codeTime) { Say 'PASS' ("binaire du {0} >= dernier code du {1}" -f $bin.LastWriteTime.ToString('HH:mm'), $codeTime.ToString('HH:mm')) }
      else { Say 'WARN' ("binaire du {0} plus ANCIEN que le dernier code du {1} : build.ps1 AVANT tout quick_check (sinon faux rouges CommandGrid/Technologies/Map.Table)" -f $bin.LastWriteTime.ToString('HH:mm'), $codeTime.ToString('HH:mm')) }
      Say-StaleBySource $Root $bin 'WARN'
    } else { Say 'WARN' 'binaire ou commit de code introuvable' }
  }
  # L14-6 (BILAN-1123pm) : un TEST_ROUGE « suppose » (rouge C++ jamais vu a l'execution) sans justification est refuse ; avec justification = WARN.
  if ($ReportFile) {
    if (-not (Test-Path $ReportFile)) { Say 'FAIL' "L14-6 : rapport introuvable : $ReportFile" }
    else {
      $trLine = @(Get-Content $ReportFile -Encoding UTF8 | Where-Object { $_ -match '^\s*TEST_ROUGE\s*:' }) | Select-Object -First 1
      if (-not $trLine) { Say 'WARN' 'L14-6 : champ TEST_ROUGE absent du rapport' }
      elseif (($trLine -replace '(?i)\b(pas|non|jamais|ni)\s+suppos\w*', '') -match '(?i)suppos') {   # « vu a 10:00 (pas suppose) » n'est pas un rouge suppose
        $trShort = $trLine.Trim(); if ($trShort.Length -gt 140) { $trShort = $trShort.Substring(0, 140) }
        if ($trLine -match '(justification|raison)\s*:\s*\S.{9,}') { Say 'WARN' "L14-6 : TEST_ROUGE suppose (justifie) : $trShort" }
        else { Say 'FAIL' "L14-6 : TEST_ROUGE suppose sans justification (ecris 'vu a HH:MM : <compte>' ou 'justification : <raison>') : $trShort" }
      } else { Say 'PASS' 'L14-6 : TEST_ROUGE non suppose (vu a l execution)' }
    }
  }}

# L28-3 (SAURON-1125mb) : Report FAIL si une ligne Sanity / waitlog / capture est retiree d'un scenario (diff main...HEAD de -Root sur *.scn et Tools/Scenarios/*.ps1 ;
# une ligne seulement modifiee, dont le texte reparait dans les lignes ajoutees, n'est pas retiree) et si le champ TESTS du rapport vaut 0/0
if ($Phase -eq 'Report' -and $Root -and (Test-Path $Root)) {
  $l283Diff = @(git -C $Root diff 'main...HEAD' -U0 -- '*.scn' 'Tools/Scenarios/*.ps1' 2>$null)
  $l283Add = @($l283Diff | Where-Object { $_ -match '^\+(?!\+\+)' } | ForEach-Object { $_.Substring(1).Trim() })
  $l283Gone = @($l283Diff | Where-Object { $_ -match '^-(?!--)' } | ForEach-Object { $_.Substring(1).Trim() } | Where-Object { $_ -match '(?i)\b(sanity|waitlog|capture)\b' -and ($l283Add -notcontains $_) })
  if ($l283Gone.Count -gt 0) { Say 'FAIL' ("L28-3 : ligne(s) Sanity / waitlog / capture retiree(s) d'un scenario (le test ne verifie plus rien) : " + (($l283Gone | Select-Object -First 3) -join ' ; ')) }
  else { Say 'PASS' 'L28-3 : aucune ligne Sanity / waitlog / capture retiree des scenarios' }
}
if ($Phase -eq 'Report' -and $ReportFile -and (Test-Path $ReportFile)) {
  $l283T = @(Get-Content $ReportFile -Encoding UTF8 | Where-Object { $_ -match '^\s*TESTS\s*:' }) | Select-Object -First 1
  if ($l283T -and $l283T -match '(?<![\d/])0\s*/\s*0(?![\d/])') { Say 'FAIL' ("L28-3 : TESTS vaut 0/0 (aucun test lance) : " + $l283T.Trim()) }
  elseif ($l283T) { Say 'PASS' 'L28-3 : TESTS ne vaut pas 0/0' }
}
# prio:5 (FARAMIR-1025t, 2026-12-24 ; elrond-v12-0115 verte chez son agent, regression 'net hero return' vue seulement a INTEG-0222) : une branche qui touche Net/, la replication,
# les RPC (partie quick_check `net`) ou le heros (partie `hero`) n'est prete que si le rapport porte `PARTIES_RESEAU: net vert N/N a HH:MM ; hero vert N/N a HH:MM` (chaque partie requise).
# Champ absent, partie rouge / sans compte ou `NON VU : <raison>` sur un diff reseau / heros = FAIL (prio:5 bis, HALDIR-1217) ; WARN gardé pour un NON VU hors reseau. Meme regle pour tout agent, integration comprise. Test : gate_test.ps1 -Only netparts.
if ($Phase -eq 'Report' -and $Root -and (Test-Path $Root)) {
  $npFiles = @(git -C $Root diff --name-only 'main...HEAD' 2>$null | Where-Object { $_ })
  $npNeed = @()
  if (@($npFiles | Where-Object { $_ -cmatch '^(Source|Script)/' -and $_ -cmatch '(^|/)Net/|/Net[A-Z]|Replic|Rpc|RPC' }).Count -gt 0) { $npNeed += 'net' }
  if (@($npFiles | Where-Object { $_ -cmatch '^(Source|Script)/.*Hero(?!esOfLiberty)' }).Count -gt 0) { $npNeed += 'hero' }
  if ($npNeed.Count -eq 0) {
    # prio:5 bis (CELEBORN-1625t) : hors reseau / heros le WARN reste pour un champ « NON VU » (dit, jamais en silence), jamais un FAIL
    $npOutLine = if ($ReportFile -and (Test-Path $ReportFile)) { @(Get-Content $ReportFile -Encoding UTF8 | Where-Object { $_ -match 'PARTIES_RESEAU\s*:.*non\s+vu' }) | Select-Object -First 1 } else { $null }
    if ($npOutLine) { Say 'WARN' ("RESEAU-PARTIES : le diff main...HEAD ne touche ni Net/, ni replication / RPC, ni heros, mais le rapport dit NON VU : " + $npOutLine.Trim()) }
    else { Say 'PASS' 'RESEAU-PARTIES : le diff main...HEAD ne touche ni Net/, ni replication / RPC, ni heros' }
  }
  elseif (-not $ReportFile -or -not (Test-Path $ReportFile)) { Say 'WARN' ("RESEAU-PARTIES : le diff touche " + ($npNeed -join ' + ') + " : donner -ReportFile (champ PARTIES_RESEAU) pour le controle") }
  else {
    $npLine = @(Get-Content $ReportFile -Encoding UTF8 | Where-Object { $_ -match 'PARTIES_RESEAU\s*:' }) | Select-Object -First 1
    if (-not $npLine) { Say 'FAIL' ("RESEAU-PARTIES : le diff touche " + ($npNeed -join ' + ') + " : champ PARTIES_RESEAU absent du rapport (quick_check -Parts " + ($npNeed -join ',') + " vu vert, ou 'NON VU : <raison>')") }
    else {
      $npVal = ($npLine -replace '^.*?PARTIES_RESEAU\s*:\s*', '').Trim()
      $npBad = @()
      foreach ($npPart in $npNeed) {
        $npSeg = @($npVal -split '[;|]' | Where-Object { $_ -match ('(?i)^\s*' + $npPart + '\b') }) | Select-Object -First 1
        $npOk = $false
        if ($npSeg -and $npSeg -match '(?i)\bvert\b' -and $npSeg -match '(\d+)\s*/\s*(\d+)') { $npOk = ([int]$Matches[1] -gt 0 -and $Matches[1] -eq $Matches[2]) }
        if (-not $npOk) { $npBad += $npPart }
      }
      if ($npBad.Count -eq 0) { Say 'PASS' ("RESEAU-PARTIES : " + ($npNeed -join ' + ') + " vu vert au rapport : " + $npVal) }
      elseif ($npVal -match '(?i)non\s+vu\s*:\s*\S.{9,}') { Say 'FAIL' ("RESEAU-PARTIES : " + ($npBad -join ' + ') + " NON VU : branche non prete, le diff touche " + ($npNeed -join ' + ') + " (relancer quick_check -Parts " + ($npNeed -join ',') + " apres build) : " + $npVal) }
      else { Say 'FAIL' ("RESEAU-PARTIES : partie(s) " + ($npBad -join ' + ') + " pas vue(s) verte(s) avec un compte N/N (le diff touche " + ($npNeed -join ' + ') + ") : " + $npVal) }
    }
  }
}
# L28-4 (SAURON-1125ma) : le rapport de l'agent (Docs\Rapports\<AGENT>.md) et sa ligne d'EtapeDefini doivent exister, sinon FAIL (l'agent suivant commencerait par le rattrapage)
if ($Phase -eq 'Report' -and $AgentName) {
  $l284Rap = Join-Path $Main ('Docs\Rapports\' + $AgentName + '.md')
  if ((Test-Path $l284Rap) -and (Get-Item $l284Rap).Length -gt 0) { Say 'PASS' "L28-4 : rapport present : $l284Rap" } else { Say 'FAIL' "L28-4 : rapport absent ou vide : $l284Rap (ecrire les 13 champs de agent_rules.md)" }
  $l284Etape = if ($EtapeFile) { $EtapeFile } else { Join-Path $Main 'EtapeDefini.md' }
  $l284Hit = if (Test-Path $l284Etape) { @(Get-Content $l284Etape -Encoding UTF8 | Where-Object { $_ -match ('(?i)' + [regex]::Escape($AgentName)) }) } else { @() }
  if ($l284Hit.Count -gt 0) { Say 'PASS' "L28-4 : ligne EtapeDefini de $AgentName presente" } else { Say 'FAIL' "L28-4 : aucune ligne EtapeDefini pour $AgentName dans $l284Etape (ajouter la ligne avant le rapport)" }
}
if ($Phase -eq 'Merge') {
  # L9-5 : des docs non commites de la copie principale ont bloque l'avance rapide deux fois ; du CODE modifie dans la copie principale ne doit jamais s'y trouver
  $mr = if ($MainRoot) { $MainRoot } else { $Main }
  Test-Tracking $mr
  $mdocOk = '^(Auto_Journey.*\.md|EtapeDefini\.md|Docs/(GDD|Sujets)/.+\.md|Retours/.*|Placeholders[^/]*\.(txt|md)|[A-Za-z0-9_]+InProgress\.md|Docs/SessionEnd\.txt|Docs/Priorite_[A-Za-z0-9_]+\.md|Docs/Rapports/[^/.][^/]*\.(md|txt))$'   # = Specs de commit_docs.ps1 (+ rapports d'agents nommes, SAURON-1801)
  $mst = @(git -C $mr -c core.quotepath=false status --short 2>$null | Where-Object { $_ -match '^ ?[MADR]' } | ForEach-Object { $_.Substring(3).Trim('"') })
  $mcode = @($mst | Where-Object { $_ -notmatch $mdocOk })
  $mdocs = @($mst | Where-Object { $_ -match $mdocOk })
  if ($mcode.Count -gt 0) { Say 'FAIL' ("copie principale $mr : du CODE ou des fichiers hors docs sont modifies (lecon L9-5, ne pas fusionner par-dessus) : " + ($mcode -join ', ')) }
  elseif ($mdocs.Count -gt 0) { Say 'WARN' ("copie principale $mr : $($mdocs.Count) doc(s) modifie(s) non commite(s) : lancer Tools\AutoJourney\commit_docs.ps1 AVANT la fusion (sinon l'avance rapide est bloquee)") }
  else { Say 'PASS' "copie principale $mr : propre" }
  if ($Branches.Count -eq 0 -and -not $MainRoot) { Say 'FAIL' 'donner -Branches <b1,b2,...>' }
  foreach ($b in $Branches) {
    # AGTABLE-1155 : -Integration (agent d'integration) : le retard sur main est un WARN (l'integration sert a l'ajouter) ; chemin ordinaire inchange (FAIL)
    $pmArgs = @('-Branch', $b, '-Main', $Main); if ($Integration) { $pmArgs += '-Integration' }
    $out = & powershell -ExecutionPolicy Bypass -File "$Main\Tools\AutoJourney\preflight_merge.ps1" @pmArgs 2>&1 | Out-String
    # L27 prio:19 (FARAMIR-1925) : la sortie de preflight_merge imprime le SUJET des commits (« Power refused on cooldown » faisait FAIL a tort) : seule la ligne
    # « RESULTAT : ... » decide (BLOQUE = FAIL, cause = la 1re ligne de numero « (N) REFUSE ») ; pas de ligne RESULTAT (script plante) = FAIL, jamais un faux PASS.
    $pmLines = @($out -split "`r?`n")
    $pmRes = @($pmLines | Where-Object { $_ -cmatch '^RESULTAT :' } | Select-Object -First 1)
    $pmRefuse = @($pmLines | Where-Object { $_ -cmatch '^\(\d\) REFUSE' } | Select-Object -First 1)
    $pmWarn = @($pmLines | Where-Object { $_ -cmatch '^\(1\) WARN' } | Select-Object -First 1)
    if ($pmRes.Count -eq 0) { Say 'FAIL' ("$b : preflight_merge.ps1 n'a imprime aucune ligne RESULTAT : " + (($pmLines | Where-Object { $_.Trim() } | Select-Object -Last 1) + '').Trim()) }
    elseif ($pmRes[0] -cmatch 'BLOQUE') { Say 'FAIL' ("$b : " + $(if ($pmRefuse.Count -gt 0) { $pmRefuse[0].Trim() } else { $pmRes[0].Trim() })) }
    elseif ($pmWarn.Count -gt 0) { Say 'WARN' ("$b : " + $pmWarn[0].Trim()) }
    else { Say 'PASS' "$b : pre-vol de fusion OK" }
  }
  Say 'WARN' "rappel : rien n'entre dans main sans build.ps1 PASS ET quick_check -Parts tests tout vert SUR LE RESULTAT DE LA FUSION ; un .uasset en conflit se REGENERE, jamais 'theirs'"
}

if ($Phase -eq 'Essay') {
  if (-not $Root -or -not (Test-Path $Root)) { Say 'FAIL' 'donner -Root <worktree qui porte le build>' }
  else {
    $mainHead = (git -C $Main rev-parse HEAD 2>$null)
    $codeDiff = @(git -C $Root diff --name-only $mainHead HEAD -- Source Script Content Tools/Data Config 2>$null)
    if ($ByBranch) { Say 'PASS' "$Root : ecart de code avec main non controle (-ByBranch : un worktree d'integration a de l'avance sur main par construction, $($codeDiff.Count) fichier(s) de code ; les branches de la fiche sont controlees plus bas)" }
    elseif ($codeDiff.Count -eq 0) { Say 'PASS' "$Root : aucun ecart de code avec main ($($mainHead.Substring(0,7)))" } else { Say 'FAIL' "$Root : $($codeDiff.Count) fichier(s) de code different de main (ex. $($codeDiff[0])) : l'essai ne compte pas comme integre (git merge main + build)" }
    $dirty = @(git -C $Root status --short 2>$null | Where-Object { $_ -notmatch 'IN_USE\.txt' -and $_ -match '^ ?[MADR]' })
    if ($dirty.Count -gt 0) { Say 'FAIL' "$Root : $($dirty.Count) fichier(s) non commite(s) : le build ne correspond pas a un commit" } else { Say 'PASS' 'worktree propre' }
    $lastCode = git -C $Root log -1 --format=%ct -- Source Config 2>$null  # the DLL only goes stale with C++ (Source) or Config changes; a Script/ (Angelscript) or Content commit never needs a DLL rebuild (false FAIL seen 2026-11-06 with the audio .as commit)
    $bin = Get-ChildItem (Join-Path $Root 'Binaries\Win64') -Filter '*.dll' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($bin -and $lastCode) {
      $codeTime = [DateTimeOffset]::FromUnixTimeSeconds([int64]$lastCode).LocalDateTime
      if ($bin.LastWriteTime -ge $codeTime) { Say 'PASS' ("binaire du {0} >= dernier commit de code du {1}" -f $bin.LastWriteTime.ToString('HH:mm'), $codeTime.ToString('HH:mm')) }
      else { Say 'FAIL' ("binaire du {0} PLUS ANCIEN que le dernier commit de code du {1} : rebuild (build.ps1) avant l'essai" -f $bin.LastWriteTime.ToString('HH:mm'), $codeTime.ToString('HH:mm')) }
      Say-StaleBySource $Root $bin 'FAIL'
    } else { Say 'WARN' 'binaire ou commit de code introuvable : verifier le build a la main' }
    # L8-1 : le worktree doit contenir le tip de CHAQUE branche citee dans le E-*.md de l'essai (ligne "branches: a, b", a defaut les noms
    # de branches locales trouves dans le texte). 2026-11-06 : qground joue depuis Elrond sans les correctifs de melee de Celeborn.
    $eFiles = @()
    if ($Essay) {
      $en = [IO.Path]::GetFileNameWithoutExtension($Essay) -replace '^E-', ''
      $eFiles = @(Get-ChildItem $RetoursDir -Filter 'E-*.md' -ErrorAction SilentlyContinue | Where-Object { $_.BaseName -eq "E-$en" })
      if ($eFiles.Count -eq 0) {
        # 2026-11-09 : -Essay accepte aussi le NOM DU SCENARIO (celui de la commande play.ps1) : on retrouve la ou les fiches qui le citent.
        $scn = [regex]::Escape($en)
        $eFiles = @(Get-ChildItem $RetoursDir -Filter 'E-*.md' -ErrorAction SilentlyContinue | Where-Object {
          (Get-Content $_.FullName -Raw -Encoding UTF8) -match "(?i)play\.ps1\s+['""]?$scn(?![A-Za-z0-9_])" })
        if ($eFiles.Count -gt 0) { Say 'PASS' ("scenario '{0}' : fiche(s) retrouvee(s) par sa commande play.ps1 : {1}" -f $en, (($eFiles | ForEach-Object { $_.Name }) -join ', ')) }
      }
      if ($eFiles.Count -eq 0) { Say 'FAIL' "Retours\E-$en.md introuvable dans $RetoursDir, et aucune fiche E-*.md ne cite 'play.ps1 $en' : les branches de l'essai ne sont pas verifiees" }
    } else {
      $eFiles = @(Get-ChildItem $RetoursDir -Filter 'E-*.md' -ErrorAction SilentlyContinue | Where-Object {
        $t0 = Get-Content $_.FullName -Raw -Encoding UTF8
        $t0 -match '(?m)^#.*ESSAYER\]' -and $t0 -notmatch '(?m)^\s*\**R[^\s:]*ponse[^:\n]*:\**\s*\S' })
      if ($eFiles.Count -eq 0) { Say 'WARN' "aucun E-*.md ouvert dans $RetoursDir (ou donner -Essay <nom>) : branches de l'essai non verifiees" }
    }
    $localBranches = @(git -C $Root branch --format='%(refname:short)' 2>$null)
    foreach ($ef in $eFiles) {
      $etxt = Get-Content $ef.FullName -Raw -Encoding UTF8
      # AX-9 (2026-11-24, HALDIR-1124j ; regle 13 de l'utilisateur 2026-11-14) : une ligne de commande ABREGEE (« meme commande avec », idem, comme ci-dessus)
      # sans `play.ps1 <nom>` complet = FAIL ; une phrase qui cite l'abreviation pour l'interdire (« jamais ... ») ne compte pas.
      foreach ($abLine in ($etxt -split "`r?`n")) {
        if ($abLine -match '(?i)m[e\u00EA]me commande avec|\bidem\b|comme ci-dessus' -and $abLine -match '(?i)commande|lancer|play' -and $abLine -notmatch 'play\.ps1\s+\S+' -and $abLine -notmatch '(?i)jamais') {
          $abShow = $abLine.Trim(); if ($abShow.Length -gt 70) { $abShow = $abShow.Substring(0, 70) + '...' }
          Say 'FAIL' ("{0} : commande abregee ({1}) : ecrire la commande play.ps1 <nom> -Root <worktree> EN ENTIER, copiable telle quelle (regle 13)" -f $ef.Name, $abShow); break
        }
      }
      # FARAMIR-1126m, L29-5 (BUG deploy_far, 2026-11-25 : « le scenario ne s'est jamais lance », play.ps1 d'un worktree en rebuild) : on valide la commande EXACTE de la fiche
      # (derniere ligne "Lancer UNE commande :") : play.ps1 du MEME worktree que son -Root, -Root de la commande = -Root du gate, scenario present dans ce worktree.
      $cmdLines = @(($etxt -split "`r?`n") | Where-Object { $_ -match '^\s*Lancer UNE commande\s*:' })
      if ($cmdLines.Count -gt 0) {
        $cmd = $cmdLines[-1]
        $cmdPlay = [regex]::Match($cmd, '(?i)-File\s+["'']?([^\s"'']+play\.ps1)')
        $cmdName = [regex]::Match($cmd, '(?i)play\.ps1["'']?\s+(?:-Name\s+)?["'']?([A-Za-z0-9_]+)')
        $cmdRoot = [regex]::Match($cmd, '(?i)-Root\s+["'']?([^\s"''`]+)')
        $normP = { param($p) if ($p) { ($p.Trim().TrimEnd('\', '/', '`') -replace '/', '\').ToLowerInvariant() } else { '' } }
        $rootGate = & $normP ((Resolve-Path $Root).Path)
        if (-not $cmdPlay.Success -or -not $cmdRoot.Success -or -not $cmdName.Success) { Say 'FAIL' ("{0} : commande illisible (attendu : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\Scenarios\play.ps1 <nom> -Root <worktree>)" -f $ef.Name) }
        else {
          $cr = & $normP $cmdRoot.Groups[1].Value
          $cp = & $normP $cmdPlay.Groups[1].Value
          $cmdOk = $true
          if ($cr -ne $rootGate -and -not $ByBranch) { $cmdOk = $false; Say 'FAIL' ("{0} : le -Root de la commande differe du -Root du gate ({1} / {2}) : la commande donnee n'est pas celle du worktree verifie" -f $ef.Name, $cmdRoot.Groups[1].Value, $Root) }
          if ($cp -ne ($cr + '\tools\scenarios\play.ps1')) { $cmdOk = $false; Say 'FAIL' ("{0} : play.ps1 d'un autre worktree que son -Root ({1} avec -Root {2}) : un worktree en rebuild ne lance rien (deploy_far 2026-11-25)" -f $ef.Name, $cmdPlay.Groups[1].Value, $cmdRoot.Groups[1].Value) }
          if (-not (Test-Path (Join-Path $Root ('Tools\Scenarios\' + $cmdName.Groups[1].Value + '.txt')))) { $cmdOk = $false; Say 'FAIL' ("{0} : scenario {1} introuvable dans {2}\Tools\Scenarios : la commande ne lancerait rien" -f $ef.Name, $cmdName.Groups[1].Value, $Root) }
          # L29-5 (HALDIR-1127m1) : la ligne doit etre CELLE QUE GENERE essay_command.ps1 (un seul outil ecrit la commande : ordre, -ExecutionPolicy Bypass, -Hidden / -TimeoutSec en fin).
          if ($cmdOk) {
            $genTool = Join-Path $PSScriptRoot 'essay_command.ps1'
            # -ByBranch : la forme de la commande est verifiee contre le -Root DE LA COMMANDE (un autre worktree, qui peut ne plus exister : alors pas de controle de forme)
            $genRoot = $(if ($ByBranch -and $cr -ne $rootGate) { $cmdRoot.Groups[1].Value } else { $Root })
            $genArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $genTool, '-Name', $cmdName.Groups[1].Value, '-Root', $genRoot, '-Check', $cmd)
            if ($cmd -match '(?i)\s-Hidden(\s|`|$)') { $genArgs += '-Hidden' }
            $genTo = [regex]::Match($cmd, '(?i)\s-TimeoutSec\s+(\d+)')
            if ($genTo.Success) { $genArgs += @('-TimeoutSec', $genTo.Groups[1].Value) }
            if ((Test-Path $genTool) -and (Test-Path -LiteralPath $genRoot -PathType Container)) {
              $genOut = @(& powershell.exe @genArgs 2>&1 | ForEach-Object { "$_" })
              if ($LASTEXITCODE -ne 0) { $cmdOk = $false; Say 'FAIL' ("{0} : la commande n'est pas celle que genere Tools\AutoJourney\essay_command.ps1 -Name {1} -Root <worktree> (L29-5) : {2}" -f $ef.Name, $cmdName.Groups[1].Value, (($genOut -join ' | ') -replace '\s+', ' ')) }
            }
          }
          if ($cmdOk -and $ByBranch -and $cr -ne $rootGate) { Say 'PASS' ("{0} : fiche rattachee a sa branche, pas a un worktree : commande d'un autre -Root ({1}) acceptee (-ByBranch), scenario {2} present dans {3}" -f $ef.Name, $cmdRoot.Groups[1].Value, $cmdName.Groups[1].Value, $Root) }
          elseif ($cmdOk) { Say 'PASS' ("{0} : commande exacte valide ({1} -Root {2}, scenario {3} present, generee par essay_command.ps1)" -f $ef.Name, 'play.ps1', $Root, $cmdName.Groups[1].Value) }
        }
      }
      $named = $true
      $cited = @()
      $bm = [regex]::Match($etxt, '(?mi)^\s*\**branches\s*:\**\s*(.+)$')
      if ($bm.Success) {
        # 2026-11-08 : seule la LISTE compte, pas le commentaire qui suit (fiches "branches: heal-sleep   (le scenario vient de ...)" : 17 faux FAIL) :
        # on coupe a la premiere parenthese et a deux espaces ou plus, puis on ne garde que des noms de branche plausibles.
        $listText = ($bm.Groups[1].Value -replace '\s*[\(\[].*$', '') -replace '\s{2,}.*$', ''
        $cited = @($listText -split '[,;\s`]+' | Where-Object { $_ -and $_ -ne '-' -and $_ -ne 'aucune' -and $_ -match '^[A-Za-z0-9][A-Za-z0-9._/-]*$' })
      }
      else {
        # 2026-11-09 : seule la ligne 'branches:' compte. Plus de lecture de la PROSE (le mot « branches », « maps », « tiers »... dans le texte
        # d'une fiche n'est pas une liste de branches) : sans la ligne, c'est un WARN plus bas, pas un FAIL.
        $named = $false
      }
      if ($cited.Count -eq 0 -and $bm.Success -and $listText.Trim() -eq 'aucune') { Say 'PASS' ("{0} : branches: aucune (seul main compte)" -f $ef.Name); continue }
      if ($cited.Count -eq 0) { Say 'WARN' ("{0} : aucune branche citee : ajouter la ligne 'branches: a, b' (les branches dont le correctif est joue ; gabarit E_template.md)" -f $ef.Name); continue }
      foreach ($cb in $cited) {
        # FARAMIR-1121a : un mot qui n'est pas une branche locale mais se resout en commit (sha) est accepte, puis controle comme ancetre de HEAD
        if ($localBranches -notcontains $cb) {
          git -C $Root rev-parse --verify --quiet "${cb}^{commit}" 2>$null | Out-Null
          if ($LASTEXITCODE -ne 0) { Say 'FAIL' ("{0} : branche '{1}' citee mais inconnue de git (ni branche ni commit ; faute de frappe ?)" -f $ef.Name, $cb); continue }
        }
        git -C $Root merge-base --is-ancestor $cb HEAD 2>$null
        if ($LASTEXITCODE -eq 0) { Say 'PASS' ("{0} : le worktree contient le tip de la branche {1}" -f $ef.Name, $cb) }
        else { Say 'FAIL' ("{0} : branche '{1}' ABSENTE du worktree (son tip n'est pas ancetre de HEAD){2} : la fusionner ici (git merge {1}) puis build.ps1, ou jouer l'essai dans un worktree qui la contient" -f $ef.Name, $cb, $(if ($named) { '' } else { ' [deduite du texte, pas d une ligne branches:]' })) }
      }
    }
    Say 'WARN' "rappel : l'essai d'un REGLAGE/BUG est rejoue par l'integrateur (geste reel + PNG avant/apres) AVANT cette commande"
  }
}

if ($Phase -eq 'Close') {
  # L90 (L12-6, 2026-11-12) : une ligne d'EtapeDefini.md qui dit « pas dans main » alors que sa branche (1er mot entre parentheses) ou TOUS les
  # commits qu'elle cite sont deja ancetres de main = doc perimee (la fusion doit la passer « dans main » dans son propre commit) : WARN par ligne.
  if (-not $EtapeFile) { $EtapeFile = "$Main\EtapeDefini.md" }
  # L19-1 (redefini le 2026-11-20 par la session principale) : commits faits DIRECTEMENT par la session principale = entrees de reflog `commit:`, `commit (amend):` ou
  # `cherry-pick:` (ni merge, ni branch:, reset:, checkout:) de main et des branches integ-*, datees d'aujourd'hui, qui touchent du code (Script/, Source/, Tools/) ; filtre L20-3 : MainCodeFilter.ps1.
  . (Join-Path $PSScriptRoot 'MainCodeFilter.ps1')   # Test-MainCodeCommit (L20-3 : code Source/Script/Tools seuls ; ni Merge, ni Docs:, ni .uasset seuls)
  $mcRepo = Split-Path -Parent $EtapeFile
  $mcSince = [datetime]::ParseExact($now.ToString('yyyy-MM-dd'), 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
  # une branche integ-* extraite dans un worktree HeroesOfLiberty-* AUTRE qu'Arwen est une branche de travail d'agent : son reflog n'est pas lu
  $mcAgentInteg = @(); $mcWt = ''
  foreach ($wl in @(git -C $mcRepo worktree list --porcelain 2>$null)) {
    if ($wl -match '^worktree (.+)$') { $mcWt = Split-Path $Matches[1] -Leaf }
    elseif ($wl -match '^branch refs/heads/(integ-.+)$' -and $mcWt -like 'HeroesOfLiberty-*' -and $mcWt -ne 'HeroesOfLiberty-Arwen') { $mcAgentInteg += $Matches[1] }
  }
  $mcBranches = @('main') + @(git -C $mcRepo for-each-ref --format='%(refname:short)' 'refs/heads/integ-*' 2>$null | Where-Object { $_ -and $mcAgentInteg -notcontains $_ })
  $mcSeen = @{}; $mcMine = @()
  foreach ($mb in $mcBranches) {
    foreach ($rl in @(git -C $mcRepo reflog show --date=iso --format='%H %gd %gs' "refs/heads/$mb" 2>$null)) {
      if ($rl -notmatch '^([0-9a-f]{40}) \S+@\{(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d) [+-]\d{4}\} (commit|commit \(amend\)): (.*)$') { continue }
      $mcSha = $Matches[1]; $mcTitle = $Matches[4]
      if ([datetime]::ParseExact($Matches[2], 'yyyy-MM-dd HH:mm:ss', [Globalization.CultureInfo]::InvariantCulture) -lt $mcSince) { break }   # reflog : du plus recent au plus ancien
      if ($mcSeen.ContainsKey($mcSha)) { continue }
      $mcSeen[$mcSha] = $true
      # L22-6 (2026-11-23, reponse B) : seul un commit portant la ligne de fin 'Agent: <nom>' (trailer) est exempte (travail d'agent) ; les autres comptent
      if ((@(git -C $mcRepo show -s --format=%B $mcSha 2>$null) -join "`n") -match '(?m)^Agent: \S') { continue }
      if (Test-MainCodeCommit $mcTitle @(git -C $mcRepo show --name-only --format= $mcSha 2>$null)) { $mcMine += ("     {0} {1}" -f $mcSha.Substring(0, 7), $mcTitle) }
    }
  }
  $mcStart = "reflog de main et integ-* depuis $($now.ToString('yyyy-MM-dd'))"
  $mcWhy = $mcStart
  if ($mcMine.Count -eq 0) { Say 'PASS' "L19-1 : aucun commit de code de la session principale ($mcWhy)" }
  else {
    if ($mcMine.Count -gt $MaxMainCodeCommits) { Say 'FAIL' ("L19-1 : la session principale a cod{0} elle-m{1}me {2} fois : {3} confier {4} des agents (L19-1) (seuil {5}, {6})" -f [char]0xE9, [char]0xEA, $mcMine.Count, [char]0xE0, [char]0xE0, $MaxMainCodeCommits, $mcWhy) }
    else { Say 'WARN' ("L19-1 : la session principale a cod{0} elle-m{1}me {2} fois (<= {3}) : {4} confier {5} des agents (L19-1) ({6})" -f [char]0xE9, [char]0xEA, $mcMine.Count, $MaxMainCodeCommits, [char]0xE0, [char]0xE0, $mcWhy) }
    foreach ($ml in $mcMine) { Write-Output $ml }
  }
  if (Test-Path $EtapeFile) {
    $etRepo = Split-Path -Parent $EtapeFile; $etWarn = 0
    foreach ($el in @(Get-Content $EtapeFile -Encoding UTF8 | Where-Object { $_ -match 'pas dans main' })) {
      $why = ''
      $shas = @([regex]::Matches($el, '\b[0-9a-f]{7,40}\b') | ForEach-Object { $_.Value } | Where-Object { git -C $etRepo cat-file -e "$_^{commit}" 2>$null; $LASTEXITCODE -eq 0 })
      if ($shas.Count -gt 0) {
        $out = @($shas | Where-Object { git -C $etRepo merge-base --is-ancestor $_ main 2>$null; $LASTEXITCODE -ne 0 })
        if ($out.Count -eq 0) { $why = 'commits ' + ($shas -join ', ') }
      } elseif ($el -match '^\s*-\s*[^(]*\(([A-Za-z0-9._/-]+)[,)]') {
        $br = $Matches[1]
        git -C $etRepo rev-parse --verify -q "refs/heads/$br" 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) { git -C $etRepo merge-base --is-ancestor $br main 2>$null; if ($LASTEXITCODE -eq 0) { $why = "branche $br" } }
      }
      if ($why) { $etWarn++; Say 'WARN' ("EtapeDefini dit 'pas dans main' mais {0} deja dans main : passer la ligne a 'dans main' (agent de fusion, meme commit) : {1}" -f $why, $el.Substring(0, [Math]::Min(120, $el.Length))) }
    }
    if ($etWarn -eq 0) { Say 'PASS' "EtapeDefini : aucune ligne 'pas dans main' deja fusionnee" }
  }
  # L9-4 (branche le 2026-11-12) : fichiers suivis aux fins de ligne MELEES dans l'arbre de travail (eol_check.ps1, L8-6) : Edit multi-lignes refuse,
  # conflit total a la fusion (Auto_Journey_File.md, 3 fois). WARN qui nomme les fichiers et la commande -Fix (aucun diff git), PASS sinon.
  $EolCheck = Join-Path $PSScriptRoot 'eol_check.ps1'
  function Say-Eol([string]$Dir, [string]$Label) {
    if (-not (Test-Path $EolCheck)) { Say 'WARN' "$Label : fins de ligne non controlees ($EolCheck introuvable)"; return }
    $eolOut = @(& $EolCheck -Root $Dir 2>$null); $eolCode = $LASTEXITCODE
    $eolErr = @($eolOut | Where-Object { $_ -match '^ERREUR ' })
    # ligne 99 (recette 2026-11-12) : git ls-files en echec = rien releve, jamais PASS
    if ($eolCode -eq 2 -or $eolErr.Count) { Say 'WARN' ("$Label : fins de ligne non controlees (" + (($eolErr | Select-Object -First 1) -replace '^ERREUR ', '') + ")"); return }
    $mx = @($eolOut | Where-Object { $_ -match '^MIXTE ' } | ForEach-Object { $_.Substring(6) })
    if ($mx.Count -gt 0) { Say 'WARN' ("{0} : fins de ligne melees dans {1} fichier(s) suivi(s) : {2} -> powershell -ExecutionPolicy Bypass -File {3} -Root {4} -Fix (aucun diff git)" -f $Label, $mx.Count, (($mx | Select-Object -First 5) -join ', '), $EolCheck, $Dir) }
    else { Say 'PASS' "$Label : fins de ligne propres (eol_check)" }
  }
  foreach ($w in $wts) {
    $n = Split-Path $w -Leaf
    if ($Exclude -contains ($n -replace '^HeroesOfLiberty-', '')) { Say 'WARN' "$n : exclu du perimetre (-Exclude), non controle" ; continue }
    # prio:339 (GALADRIEL-1845, CLOTURE-1655) : meme detection que sync_worktrees.ps1 (ForeignSession.ps1) : le worktree d'une AUTRE session n'est pas du perimetre de la seance
    $fgn = Get-GateForeignNote $w
    if ($fgn) { Say 'WARN' "$n : SAUTE (ETRANGER : $fgn) : retard sur main et fichiers non commites non controles (worktree d'une autre session)" ; continue }
    $dirty =@(git -C $w status --short 2>$null | Where-Object { $_ -notmatch 'IN_USE\.txt' -and $_ -match '^ ?[MADR]' })
    if ($dirty.Count -gt 0) { Say 'FAIL' "$n : $($dirty.Count) fichier(s) suivi(s) NON commite(s) (commiter sur la branche, jamais laisser en l'air)" } else { Say 'PASS' "$n : propre" }
    $behind = [int](git -C $w rev-list --count 'HEAD..main' 2>$null)
    if ($behind -gt 0) { Say 'FAIL' "$n : retard de $behind commit(s) sur main : L8-9, lancer Tools\AutoJourney\sync_worktrees.ps1 -NoBuild (ou avec build) avant le bilan, aucun agent ne tourne" } else { Say 'PASS' "$n : a jour avec main" }
    Say-Eol $w $n
  }
  # L15-1 (2026-11-15, demande de l'utilisateur) : en FIN de seance, chaque worktree du tableau '## Agents du <date>' (colonne worktree, noms
  # HeroesOfLiberty-<X> ; la copie principale si 'copie principale' ou 'MyCrusader' y figure) est a main (+0/-0), n'a aucun commit Source plus
  # recent que sa DLL UnrealEditor-HeroesOfLiberty.dll, et Get-StaleBinaryProblem est vide ; sinon FAIL (sync_worktrees.ps1 SANS -NoBuild, puis
  # attendre les builds). Les worktrees absents du tableau du jour (ForeignSession, autre session) ne sont pas controles ici. Test : gate_test.ps1.
  # D808 (2026-11-15, Q-close-gate-l15-1 = B + B) : commits Source plus recents que la DLL = WARN si Get-StaleBinaryProblem est vide (FAIL sinon) ;
  # la copie principale n'est controlee que sur 'a main' (+0/-0), pas sur sa DLL.
  $jMarker = '## Agents du ' + $now.ToString('yyyy-MM-dd')
  $jLines = @(Get-Content $JourFile -Encoding UTF8 -ErrorAction SilentlyContinue)
  $jStart = -1
  for ($k = 0; $k -lt $jLines.Count; $k++) { if ($jLines[$k].Trim() -eq $jMarker) { $jStart = $k; break } }
  if ($jStart -lt 0) { Say 'WARN' "L15-1 : pas de section '$jMarker' dans $JourFile : worktrees de fin de seance non controles (main, DLL)" }
  else {
    $jRoots = [ordered]@{}; $wCol = -1
    for ($k = $jStart + 1; $k -lt $jLines.Count -and $jLines[$k] -notmatch '^##\s'; $k++) {
      $row = $jLines[$k]
      if ($row -notmatch '^\s*\|' -or $row -match '^[\s|:-]+$') { continue }
      $cells = @($row.Trim().Trim('|') -split '\|' | ForEach-Object { $_.Trim() })
      $hdr = @(0..($cells.Count - 1) | Where-Object { $cells[$_] -match '^(?i)worktree$' })
      if ($hdr.Count) { $wCol = $hdr[0]; continue }
      $cell = if ($wCol -ge 0 -and $wCol -lt $cells.Count) { $cells[$wCol] } else { $row }
      foreach ($mm in [regex]::Matches($cell, 'HeroesOfLiberty-[A-Za-z0-9_]+')) { if (-not $jRoots.Contains($mm.Value)) { $jRoots[$mm.Value] = Join-Path $WorktreesDir $mm.Value } }
      if ($cell -match '(?i)copie principale|MyCrusader' -and -not $jRoots.Contains('copie principale')) { $jRoots['copie principale'] = $(if ($MainRoot) { $MainRoot } else { $Main }) }
    }
    $lcScript = Join-Path (Split-Path -Parent $PSScriptRoot) 'Scenarios\LaunchCheck.ps1'
    foreach ($jn in @($jRoots.Keys)) {
      $jr = $jRoots[$jn]
      if ($Exclude -contains ($jn -replace '^HeroesOfLiberty-', '')) { continue }
      # prio:339 : un worktree d'une autre session figure parfois au tableau du jour (ARWEN-0944) : jamais FAIL « pas a main » dessus (meme detection que sync_worktrees.ps1)
      if ($jn -ne 'copie principale' -and (Test-Path $jr)) { $jfn = Get-GateForeignNote $jr; if ($jfn) { Say 'WARN' "$jn : L15-1 SAUTE (ETRANGER : $jfn) : position par rapport a main et binaire non controles"; continue } }
      if (-not (Test-Path $jr)) { Say 'WARN' "$jn : L15-1 worktree du tableau du jour introuvable ($jr) : non controle"; continue }
      $jBad = 0
      $lr = (@(git -C $jr rev-list --left-right --count 'main...HEAD' 2>$null) -join ' ')
      if ($lr -match '^\s*(\d+)\s+(\d+)\s*$') {
        $jBehind = [int]$Matches[1]; $jAhead = [int]$Matches[2]
        if ($jBehind -ne 0 -or $jAhead -ne 0) { $jBad++; Say 'FAIL' ("{0} : L15-1 pas a main (+{1}/-{2}) : fusionner sa branche dans main, puis Tools\AutoJourney\sync_worktrees.ps1 SANS -NoBuild et attendre la fin des builds" -f $jn, $jAhead, $jBehind) }
      } else { $jBad++; Say 'FAIL' "$jn : L15-1 git rev-list main...HEAD illisible ($jr) : position par rapport a main inconnue" }
      # D808 Q2 B : la copie principale (docs seulement) n'est controlee que sur 'a main' (+0/-0), jamais sur sa DLL.
      $jDocsOnly = ($jn -eq 'copie principale')
      $jDll = Join-Path $jr 'Binaries\Win64\UnrealEditor-HeroesOfLiberty.dll'
      $jWarn = 0
      if ($jDocsOnly) { }
      elseif (-not (Test-Path $jDll)) { $jBad++; Say 'WARN' "$jn : L15-1 DLL UnrealEditor-HeroesOfLiberty.dll introuvable : fraicheur du binaire non controlee (build.ps1 dans ce worktree)" }
      else {
        $jBin = Get-Item $jDll
        $jSince = [DateTimeOffset]::new($jBin.LastWriteTime).ToUnixTimeSeconds()
        $jLag = @(git -C $jr log --format=%ct "--since=@$jSince" HEAD -- Source 2>$null | Where-Object { $_ -match '^\d+$' -and [int64]$_ -gt $jSince }).Count
        $jStale = $null; $jStaleKnown = $false
        if (-not (Test-Path $lcScript)) { $jBad++; Say 'WARN' "$jn : L15-1 $lcScript introuvable : Get-StaleBinaryProblem non lance" }
        else { $jStale = & { param($s, $r) . $s; Get-StaleBinaryProblem $r } $lcScript $jr; $jStaleKnown = $true }
        # D808 Q1 B : des commits Source plus recents que la DLL ne font FAIL que si Get-StaleBinaryProblem est aussi non vide (un fichier plus
        # recent que la DLL prouve un build manquant) ou n'a pas pu etre lance ; sinon WARN (commit pose apres un build qui avait deja ces fichiers).
        if ($jLag -gt 0) {
          if ($jStale -or -not $jStaleKnown) { $jBad++; Say 'FAIL' ("{0} : L15-1 {1} commit(s) Source plus recents que sa DLL du {2} : Tools\AutoJourney\sync_worktrees.ps1 SANS -NoBuild (ou build.ps1 dans ce worktree) et attendre la fin du build" -f $jn, $jLag, $jBin.LastWriteTime.ToString('MM-dd HH:mm')) }
          else { $jWarn++; Say 'WARN' ("{0} : L15-1 {1} commit(s) Source plus recents que sa DLL du {2}, mais Get-StaleBinaryProblem vide (aucun fichier Source plus recent que la DLL) : rien a recompiler a priori (D808)" -f $jn, $jLag, $jBin.LastWriteTime.ToString('MM-dd HH:mm')) }
        }
        if ($jStale) { $jBad++; Say 'FAIL' ("{0} : L15-1 Get-StaleBinaryProblem : {1}" -f $jn, $jStale) }
      }
      if ($jBad -eq 0 -and $jWarn -eq 0) {
        if ($jDocsOnly) { Say 'PASS' "$jn : L15-1 a main (+0/-0) (docs seulement : DLL non controlee, D808)" }
        else { Say 'PASS' "$jn : L15-1 a main (+0/-0), aucun commit Source plus recent que la DLL, Get-StaleBinaryProblem vide" }
      }
    }
  }
  # prio:332 (FARAMIR-0955, suite de prio:312 / ARWEN-1813) : les rapports NON SUIVIS de Docs\Rapports naissent aux fins de ligne melees (Write en LF, puis
  # Add-Content en CRLF). La cloture les nomme (WARN) puis lance eol_check -Fix -ReportsOnly sur eux (CRLF, jamais git add) AVANT le controle des fichiers
  # suivis ci-dessous ; les fichiers suivis mixtes restent a la charge de Say-Eol (WARN + commande). Teste : gate_test.ps1 -Only rapports (chemin ordinaire et -Integration).
  if (Test-Path $EolCheck) {
    $rpMx = @(& $EolCheck -Root $Main -ReportsOnly 2>$null | Where-Object { $_ -match '^MIXTE ' } | ForEach-Object { $_.Substring(6) })
    if ($rpMx.Count -gt 0) {
      Say 'WARN' ("copie principale : {0} rapport(s) non suivi(s) de Docs\Rapports aux fins de ligne melees : {1} -> eol_check -Fix lance par la cloture (CRLF, aucun git add)" -f $rpMx.Count, (($rpMx | Select-Object -First 5) -join ', '))
      & $EolCheck -Root $Main -ReportsOnly -Fix 2>$null | Out-Null
      $rpLeft = @(& $EolCheck -Root $Main -ReportsOnly 2>$null | Where-Object { $_ -match '^MIXTE ' })
      if ($rpLeft.Count -eq 0) { Say 'PASS' ("copie principale : {0} rapport(s) non suivi(s) remis en CRLF (eol_check -Fix)" -f $rpMx.Count) }
      else { Say 'WARN' ("copie principale : {0} rapport(s) encore mixtes apres eol_check -Fix (verrouilles par un agent ?) : {1}" -f $rpLeft.Count, (($rpLeft | Select-Object -First 5) -join ', ')) }
    }
  }
  Say-Eol $Main 'copie principale'
  $dm = @(git -C $Main status --short 2>$null | Where-Object { $_ -match '^ ?[MADR]' })
  if ($dm.Count -gt 0) { Say 'FAIL' ("copie principale : fichiers suivis non commites : " + (($dm | ForEach-Object { $_.Substring(3) }) -join ', ')) } else { Say 'PASS' 'copie principale propre' }
  # ligne 100 (recette 2026-11-12) : les fiches Retours\ jamais ajoutees a git (statut ??) echappaient au controle ci-dessus
  $ru = @(git -C $Main status --short --untracked-files=all -- Retours 2>$null | Where-Object { $_ -match '^\?\? ' } | ForEach-Object { $_.Substring(3) })
  if ($ru.Count -gt 0) { Say 'WARN' ("copie principale : {0} fichier(s) de Retours\ non suivi(s) par git (a commiter ou supprimer) : {1}" -f $ru.Count, (($ru | Select-Object -First 8) -join ', ')) } else { Say 'PASS' 'copie principale : aucun fichier non suivi dans Retours\' }
  # L7-6 : chaque E-*.md ouvert ([... ESSAYER]) porte GESTE: reel|interne et SON: entendu|non entendu
  $gInterne = @()
  foreach ($e in @(Get-ChildItem $RetoursDir -Filter 'E-*.md' -ErrorAction SilentlyContinue)) {
    $txt = Get-Content $e.FullName -Raw -Encoding UTF8
    if ($txt -notmatch '(?m)^#.*ESSAYER\]') { continue }
    if ($txt -match '(?m)^\s*\**R[^\s:]*ponse[^:\n]*:\**\s*\S') { continue }   # deja repondu par l'utilisateur : plus a corriger
    $miss = @()
    if ($txt -notmatch '(?m)^\s*\**GESTE\s*:\**\s*(r.el|interne)') { $miss += 'GESTE: reel|interne' }
    if ($txt -notmatch '(?m)^\s*\**SON\s*:\**\s*(entendu|non entendu|sans objet)') { $miss += 'SON: entendu|non entendu|sans objet' }
    if ($miss.Count -gt 0) { Say 'WARN' ("Retours\{0} : ligne(s) de statut manquante(s) : {1} (gabarit Tools\AutoJourney\E_template.md)" -f $e.Name, ($miss -join ' ; ')) }
    if ($txt -match '(?m)^\s*\**GESTE\s*:\**\s*interne') { $gInterne += $e.Name }
  }
  # L14-5 (SAURON-1124sc) : les essais ouverts au GESTE interne (commande hol.*) ne comptent pas comme essayes au geste reel : le bilan les liste
  if ($gInterne.Count -gt 0) { Say 'WARN' ("L14-5 : {0} essai(s) [A ESSAYER] au geste interne (LOGIQUE SEULEMENT tant que GESTE: interne ; rejouer au clic reel, modele neutrals_qground / hol.Mouse.Click) : {1}" -f $gInterne.Count, ($gInterne -join ', ')) }
  $ret = @(Get-ChildItem "$Main\Retours" -Filter '*.md' -ErrorAction SilentlyContinue | Where-Object { (Get-Content $_.FullName -Raw) -match '(?m)^\s*\**R[ée]ponse[^:\n]*:\**\s*\S' })
  if ($ret.Count -gt 0) { Say 'WARN' ("reponses de l'utilisateur encore dans Retours\ (a reporter dans le chantier puis supprimer) : " + (($ret | ForEach-Object { $_.Name }) -join ', ')) } else { Say 'PASS' 'aucune reponse non traitee dans Retours\' }
  # 2026-12-10 (PENDING-1508) : questions jamais presentees (fiches Q archivees sans Reponse, lignes [?] dont la fiche est introuvable) = FAIL.
  # Test : pending_answers_test.ps1.
  $paOut = @(& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'pending_answers.ps1') -Root $Main -Strict 2>&1 | ForEach-Object { [string]$_ })
  if ($LASTEXITCODE -ne 0) {
    Say 'FAIL' ("pending_answers -Strict : " + (($paOut | Where-Object { $_ -match '^STRICT FAIL' }) -join ' '))
    foreach ($pl in @($paOut | Where-Object { $_ -cmatch 'INTROUVABLE \(|REPONDUE \(|^\[\?\] .*SANS FICHE|^ARCHIVEE SANS REPONSE |^NON COMPILE .* ANCIEN ' })) { Write-Output ("     " + $pl) }
  } else { Say 'PASS' ("pending_answers -Strict : " + (($paOut | Where-Object { $_ -match '^pending_answers :' }) -join ' ')) }
  $jour = Get-Content $JourFile -Raw -ErrorAction SilentlyContinue
  $m2 = '### Lecons appliquees ' + $now.ToString('yyyy-MM-dd')
  if ($jour -and $jour.Contains($m2)) { Say 'PASS' "bilan des lecons present ($m2)" } else { Say 'FAIL' "pas de '$m2' dans Auto_Journey_Jour.md : une ligne par regle de Auto_Journey_Checklist.md, 'appliquee' ou 'non appliquee' + la preuve" }
  # L27-12 (2026-11-24) : le bilan porte une ligne 'version launcher' (version publiee du jeu / du launcher) ; sans elle, WARN qui donne le releve
  # (Saved\Manager\Versions\latest.txt, published.txt s'il existe) a y recopier. Le bilan = Auto_Journey_Jour.md (-JourFile). Test : gate_test.ps1 (L27-12).
  # SAURON-1124sb : on ne lit QUE la section '## Bilan du <date du jour>' (jusqu'au prochain '## '), pas tout le fichier : une vieille ligne d'un autre jour ne compte pas.
  $vlSec = [regex]::Match([string]$jour, '(?ms)^## Bilan du ' + [regex]::Escape($now.ToString('yyyy-MM-dd')) + '\b.*?(?=^## |\z)').Value
  $vlHit = @(@($vlSec -split "`r?`n") | Where-Object { $_ -match '(?i)version launcher' })
  if ($vlHit.Count -gt 0) { Say 'PASS' ("L27-12 : ligne 'version launcher' presente au bilan : " + $vlHit[0].Trim().Substring(0, [Math]::Min(100, $vlHit[0].Trim().Length))) }
  else {
    $vlNote = @()
    foreach ($vlF in 'latest.txt', 'published.txt') {
      $vlP = Join-Path $Main ('Saved\Manager\Versions\' + $vlF)
      if (Test-Path $vlP) { $vlNote += ("{0} = {1}" -f $vlF, ((Get-Content $vlP -TotalCount 1 -ErrorAction SilentlyContinue) -join '').Trim()) }
    }
    Say 'WARN' ("L27-12 : pas de ligne 'version launcher' au bilan (Auto_Journey_Jour.md) : ecrire 'version launcher : <version> (publiee ou non, commits de main depuis)' ; releve : " + $(if ($vlNote.Count) { $vlNote -join ' ; ' } else { 'Saved\Manager\Versions introuvable' }))
  }
}

if ($GateTraceOn) { Add-GateTrace $GateTraceLog @("GATE END pid=$PID agent=$AgentName code=$(if ($Fails -gt 0) { 1 } else { 0 }) fails=$Fails") }
if ($Fails -gt 0) { Write-Output "=> $Fails FAIL"; exit 1 } else { Write-Output '=> aucun FAIL'; exit 0 }
