# launch_agent.ps1 (L27-10, SAURON-1124si; TOOLS-1125a : un seul retour d'une ligne, duree 30 min) : amorce d'un agent Auto_Journey en UN appel.
# 1) session_gate -Phase Launch (NoCpp sauf -Cpp) ; FAIL = code 1, rien n'est ecrit
# 2) heure d'arret = maintenant + 30 min (Get-Date PowerShell) ; 3) ligne du tableau de la section "### Seance du soir" (ou "## Agents du <date>")
#    de Auto_Journey_Jour.md ; 4) ECRIT l'enonce de 8 lignes (+ -Tache) dans <copie principale>\Docs\Rapports\ENONCE-<AGENT>.txt au lieu de l'imprimer.
# Sortie : UNE ligne. `PASS <AGENT> arret HH:mm enonce <chemin>` (code 0) ou `FAIL <premiere ligne FAIL du gate / de l'erreur>` (code 1 gate, 2 erreur).
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier> -Agent <ID> -Root <worktree> -Task <texte> [-Tache <texte multi-ligne>] [-Cpp : agent C++ de 45 min / 60 appels (30 min / 45 appels sans -Cpp), plancher : un -Minutes plus court est releve a 45, un plus long reste] [-Bug : bug de cause inconnue, L29-3 ; agent de diagnostic dedie de 60 min, -Minutes explicite gagne] [-Recette : agent de recette de 45 min, deux agents = deux lancements, -Minutes explicite gagne] [-After : l'agent lance after_commit.ps1, brief_commun 3i] [-Diag : diagnostic delegue, brief_commun 3j] [-Integration : agent d'integration, 75 min, fusion puis passe suivante, brief_commun 3l ; -Minutes explicite gagne] [-Domain "<mots ou chemins>" : avertit si Docs\Domaines_pris.md les donne a un autre agent, brief_commun 3k ; -DomainsFile <chemin> pour les tests]
# SAURON-1010 : -Root d'un worktree d'integration (branche integ-N) = FAIL (code 1) sauf -FeuVert <fichier existant non vide portant l'accord ecrit de l'utilisateur>.
# Options de test : -JourFile <chemin> (defaut <copie principale>\Auto_Journey_Jour.md), -EnonceDir <dossier> (defaut <copie principale>\Docs\Rapports), -RapportDir <dossier> (defaut = -EnonceDir ; un <AGENT>.md qui y existe = FAIL nom pris, ELROND-1801),
#                   -Now 'HH:mm' (heure du lancement), -NoGate (saute session_gate), -GateScript <ps1> (remplace session_gate), -Minutes N (defaut 30).
param(
  [Parameter(Mandatory = $true)][string]$Agent,
  [Parameter(Mandatory = $true)][string]$Root,
  [Parameter(Mandatory = $true)][string]$Task,
  [string]$Tache = '',
  [switch]$Cpp,
  [switch]$Bug,
  [switch]$Recette,
  [switch]$After,
  [switch]$Diag,
  [switch]$Integration,
  [string]$Domain = '',
  [string]$DomainsFile = '',
  [string]$MainRoot = 'C:\Users\baudo\Documents\MyCrusader',
  [string]$JourFile = '',
  [string]$EnonceDir = '',
  [string]$RapportDir = '',
  [string]$GateScript = '',
  [string]$Now = '',
  [int]$Minutes = 30,
  [switch]$NoGate,
  [string]$GateLog = '',   # GLORFINDEL-0130 : journal des codes de gate hors contrat (STUB : pas encore utilise)
  [string]$FeuVert = '',
  [string]$ForeignFile = '',
  [int]$Prio = 0,
  [string]$QueueFile = '',
  [string]$QueueRepo = ''
)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $Here 'GateTrace.ps1')   # GLORFINDEL-0130 : journal des codes de gate hors contrat
if (-not $JourFile) { $JourFile = Join-Path $MainRoot 'Auto_Journey_Jour.md' }
if (-not $EnonceDir) { $EnonceDir = Join-Path $MainRoot 'Docs\Rapports' }
if (-not $GateScript) { $GateScript = Join-Path $Here 'session_gate.ps1' }
if (-not $DomainsFile) { $DomainsFile = Join-Path $MainRoot 'Docs\Domaines_pris.md' }
function Stop-Launch([string]$Message, [int]$Code) { Write-Output ('FAIL ' + $Message); exit $Code }
if (-not (Test-Path $Root)) { Stop-Launch "ERREUR : worktree introuvable : $Root" 2 }

# TOOLS-1100 : un worktree declare etranger (Docs\ForeignWorktrees.txt : cree par une autre session) n'est la base d'aucun agent, meme avec -NoGate, meme sur -Integration.
. (Join-Path $Here 'ForeignSession.ps1')
if (-not $ForeignFile) { $ForeignFile = Join-Path $MainRoot 'Docs\ForeignWorktrees.txt' }
$foreignHit = Get-ForeignWorktreeEntry $ForeignFile $Root
if ($foreignHit) { Stop-Launch "-Root $Root est un worktree ETRANGER declare ($($foreignHit.Reason)) : aucun agent dessus, ni remove / checkout / commit (Docs\ForeignWorktrees.txt)" 1 }

# GALADRIEL-0955 (prio:331, axes 16 et 17 de AXES-2026-12-19) : -Prio N (la ligne de file donnee a l'agent), sans -Cpp : file_vs_main.ps1 -SansCpp -Prio N AVANT tout le reste
#    (meme avec -NoGate, meme sur -Integration, brief_commun 3n) ; code 3 = la ligne est C++ ou editeur = FAIL, rien n'est ecrit ; code 2 = prio absente ou file illisible = FAIL ;
#    une ligne PERIMEE (sha dans main / texte DANS main) n'est qu'un WARN. -QueueFile / -QueueRepo : tests (defaut <copie principale>\Auto_Journey_File.md).
$fvmOn = $false; $fvmWarn = ''
#    GALADRIEL-1025t (prio:6) : avec -Cpp, -Prio lance file_vs_main.ps1 -Autonome -Prio N : une ligne etiquetee (utilisateur) (validation / decision de l'utilisateur) n'est donnee a aucun agent
#    (code 3 = FAIL code 1, rien d'ecrit) ; une prio absente (code 2) n'est pas un echec pour un agent -Cpp (aucun controle possible, comme avant) ; l'enonce ne change pas.
if ($Prio -gt 0) {
  $fvmOn = -not $Cpp
  if (-not $QueueFile) { $QueueFile = Join-Path $MainRoot 'Auto_Journey_File.md' }
  $fvmMode = if ($Cpp) { '-Autonome' } else { '-SansCpp' }
  $fvmArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $Here 'file_vs_main.ps1'), '-File', $QueueFile, $fvmMode, '-Prio', [string]$Prio)
  if ($QueueRepo) { $fvmArgs += @('-Repo', $QueueRepo) }
  $fvmOut = @(& powershell.exe @fvmArgs 2>&1 | ForEach-Object { "$_" })
  $fvmCode = $LASTEXITCODE
  if ($fvmCode -eq 3) {
    $fvmRefus = @($fvmOut | Where-Object { $_ -match '^REFUS' } | Select-Object -First 1)
    if ($Cpp) { Stop-Launch ('file_vs_main.ps1 -Autonome -Prio ' + $Prio + ' = REFUS (code 3), une ligne (utilisateur) n est donnee a aucun agent, elle attend la validation ou la decision de l utilisateur : ' + $(if ($fvmRefus.Count) { $fvmRefus[0] } else { 'voir file_vs_main.ps1' }) + ' ; donne-lui une autre ligne') 1 }
    Stop-Launch ('file_vs_main.ps1 -SansCpp -Prio ' + $Prio + ' = REFUS (code 3), pas de ligne C++, editeur ou utilisateur a un agent sans C++ : ' + $(if ($fvmRefus.Count) { $fvmRefus[0] } else { 'voir file_vs_main.ps1' }) + ' ; relance avec -Cpp (ligne C++ ou editeur seulement) ou donne-lui une autre ligne') 1
  }
  if ($fvmCode -ne 0 -and -not ($Cpp -and $fvmCode -eq 2)) {
    $fvmErr = @($fvmOut | Where-Object { $_ -match '^ERREUR' } | Select-Object -First 1)
    Stop-Launch ('file_vs_main.ps1 -SansCpp -Prio ' + $Prio + ' en echec (code ' + $fvmCode + ') : ' + $(if ($fvmErr.Count) { $fvmErr[0] } else { ($fvmOut | Select-Object -First 1) })) 2
  }
  if (@($fvmOut | Where-Object { $_ -match '^PERIMEE' }).Count) { $fvmWarn = ' WARN ligne prio:' + $Prio + ' PERIMEE selon file_vs_main (deja dans main ?)' }
  # HALDIR-1025 (prio:7) : un commit de main (hors Docs/Retours/Merge) cite deja prio:N = WARN, jamais un FAIL ; ETAPE0 coche la ligne au lieu de la lancer
  if (@($fvmOut | Where-Object { $_ -match '^DEJA_MAIN' }).Count) { $fvmWarn += ' WARN ligne prio:' + $Prio + ' DEJA dans main : un commit de main cite prio:' + $Prio + ' (git log main --grep ; file_vs_main.ps1 -Prio ' + $Prio + ')' }
  # FARAMIR-1625t (prio:7 bis) : un commit de main qui cite prio:N sans preuve de livraison complete (ni sha dans main ni DANS main, ou un sous-point ouvert) = WARN A_VERIFIER, jamais DEJA dans main
  if (@($fvmOut | Where-Object { $_ -match '^A_VERIFIER' }).Count) { $fvmWarn += ' WARN ligne prio:' + $Prio + ' A_VERIFIER : un commit de main cite prio:' + $Prio + ' mais rien ne prouve la livraison complete (sous-point ouvert ou aucune preuve) ; lis-le avant de la cocher (file_vs_main.ps1 -Prio ' + $Prio + ')' }
}

# 0) SAURON-1010 : un worktree d'integration (branche integ-N) n'est la base d'aucun agent : sa branche change sous l'agent
#    (ARWEN-1415 / CELEBORN-1415 : rejeux -Root Haldir non comptes). Refus sans feu vert ecrit : -FeuVert <fichier existant, non vide>.
# ELROND-1801 (prio:3, axe 3) : un nom d'agent dont Docs\Rapports\<AGENT>.md existe est refuse (GALADRIEL-1145 et ETAPE0-0945 avaient ecrase un rapport ancien) ;
#    avant le gate et meme avec -NoGate / -Integration : prends un autre nom (suffixe) ou archive l'ancien rapport.
if (-not $RapportDir) { $RapportDir = $EnonceDir }
$oldReport = Join-Path $RapportDir ($Agent + '.md')
if (Test-Path -LiteralPath $oldReport -PathType Leaf) { Stop-Launch "nom d'agent deja pris : $oldReport existe (rapport a ne pas ecraser) ; choisis un autre nom (suffixe, ex. $Agent-b) ou archive l'ancien rapport dans Docs\Rapports\_<date>" 1 }

$rootBranch = (& git.exe -C $Root branch --show-current 2>$null | Out-String).Trim()
if ($rootBranch -match '^integ-' -and -not $Integration) {
  $greenOk = $FeuVert -and (Test-Path -LiteralPath $FeuVert -PathType Leaf) -and ((Get-Item -LiteralPath $FeuVert).Length -gt 0)
  # AXE 5 (GALADRIEL-1801, RECETTE-1355 / CLOTURE-1612) : une branche integ-N DEJA DANS main (ff faite) dont l'integration a fini (Docs\Integrate_<branche>.txt dit PASS ;
  # une branche tout juste creee depuis main est aussi "dans main" et reste refusee) n'est plus une integration en cours : acceptee sans feu vert (meme regle dans session_gate.ps1)
  & git.exe -C $Root merge-base --is-ancestor $rootBranch main 2>$null
  if ($LASTEXITCODE -eq 0) {
    $integSum = Join-Path $Root "Docs\Integrate_$rootBranch.txt"
    $integHead = if (Test-Path -LiteralPath $integSum) { "$(Get-Content -LiteralPath $integSum -TotalCount 1)" } else { '' }
    if ($integHead -match ('^INTEGRATE ' + [regex]::Escape($rootBranch) + ' : PASS\b')) { $greenOk = $true }
  }
  if (-not $greenOk) { Stop-Launch "-Root $Root est un worktree d'integration (branche $rootBranch) : refuse sans feu vert ecrit (-FeuVert <fichier qui porte l'accord de l'utilisateur> ; INTEG-* : -Integration, feu vert de la seance Docs\Rapports\FEUVERT-integ-2026-12-07.txt)" 1 }
}

# 1) gate de lancement
if (-not $NoGate) {
  $gateArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $GateScript, '-Phase', 'Launch', '-Root', $Root)
  if (-not $Cpp) { $gateArgs += '-NoCpp' }
  if ($FeuVert) { $gateArgs += @('-FeuVert', $FeuVert) }
  if ($Integration) { $gateArgs += '-Integration' }
  $gateArgs += @('-AgentName', $Agent)   # SAURON-1108 (prio:24/25) : les agents 0a-* sont exemptes de L19-1 (check-list non lue), y compris sur le chemin -Integration
  $GateLogPath = Get-GateTracePath $GateLog
  $env:HOL_GATE_LOG = $GateLogPath   # le gate y ecrit GATE START / GATE END (GateTrace.ps1)
  $gateOut = & powershell.exe @gateArgs 2>&1 | Out-String
  $gateCode = $LASTEXITCODE
  # GLORFINDEL-0130 : le gate ne sort que par exit 0 / exit 1 ; un autre code (255, -196608 vus par CHEF-VAGUE4-2350) est HORS CONTRAT : une ligne de journal (code, hexa, agent, parents, fin de la sortie) + un FAIL lisible
  if ($gateCode -ne 0 -and $gateCode -ne 1) {
    $gateTail = @($gateOut -split "`r?`n" | Where-Object { $_.Trim() })
    $gateHex = '0x{0:X8}' -f [int]$gateCode
    $logLines = @("GATE HORS CONTRAT agent=$Agent root=$Root code=$gateCode hex=$gateHex integration=$([bool]$Integration) gate=$GateScript lignes=$($gateTail.Count)", "  parents (launch_agent pid=$PID) : $(Get-GateParentChain $PID)")
    $logLines += @($gateTail | Select-Object -Last 40 | ForEach-Object { "  | $_" })
    Add-GateTrace $GateLogPath $logLines
    $lastLine = if ($gateTail.Count) { $gateTail[-1].Trim() } else { '(aucune sortie)' }
    Stop-Launch "session_gate -Phase Launch code hors contrat $gateCode ($gateHex), derniere ligne : $lastLine ; journal : $GateLogPath" 1
  }
  if ($gateCode -ne 0) {
    $firstFail = @($gateOut -split "`r?`n" | Where-Object { $_ -match '^\s*FAIL' } | Select-Object -First 1)
    $msg = if ($firstFail.Count) { ([string]$firstFail[0]).Trim() -replace '^FAIL\s*:?\s*', '' } else { "session_gate -Phase Launch en echec (code $gateCode)" }
    Stop-Launch $msg 1
  }
}

# 2) heure d'arret
if ($Integration -and -not $PSBoundParameters.ContainsKey('Minutes')) { $Minutes = 75 }
# SAURON-0937 (prio:27, REPONSES-1640 axe 7) : -Bug = agent de diagnostic dedie de 60 min (au lieu de tranches de 30 min) ; -Minutes explicite gagne
if ($Bug -and -not $Integration -and -not $PSBoundParameters.ContainsKey('Minutes')) { $Minutes = 60 }
# SAURON-0937 (prio:28, REPONSES-1640 axe 8) : -Recette = agent de recette de 45 min (30 min = 5 scenarios sans PNG regardes) ; deux agents = deux lancements -Recette ; -Minutes explicite gagne
if ($Recette -and -not $Bug -and -not $Integration -and -not $PSBoundParameters.ContainsKey('Minutes')) { $Minutes = 45 }
# CELEBORN-1025t (prio:3, bilan du 2026-12-24 : 45 appels presque toujours depasses, le lot C++ reste au suivant) : -Cpp = agent de 45 min / 60 appels (30 min / 45 appels sans -Cpp) ; -Bug, -Integration, -Recette gardent leur duree, -Minutes explicite gagne
if ($Cpp -and -not $Bug -and -not $Recette -and -not $Integration -and -not $PSBoundParameters.ContainsKey('Minutes')) { $Minutes = 45 }
# SAURON-1625t (prio:4 bis, bilan du test 12:03-13:03 : le chef de vague passait -Minutes 35 a tous, HALDIR-1217 -Cpp n'a eu que 35 min) : un -Minutes plus court que le plancher -Cpp (45) ne reduit plus un agent -Cpp, le plancher gagne et la ligne PASS porte un WARN ; un -Minutes plus long reste
$floorWarn = ''
if ($Cpp -and $Minutes -lt 45) { $floorWarn = ' WARN -Minutes ' + $Minutes + ' plus court que le plancher -Cpp (45 min) : releve a 45'; $Minutes = 45 }
$callsMax = if ($Cpp) { 60 } else { 45 }
$start = if ($Now) { [datetime]::ParseExact($Now, 'HH:mm', $null) } else { Get-Date }
$stop = $start.AddMinutes($Minutes).ToString('HH:mm')
$date = (Get-Date).ToString('yyyy-MM-dd')
$short = (Split-Path $Root -Leaf) -replace '^HeroesOfLiberty-', ''
$branch = (& git.exe -C $Root branch --show-current 2>$null | Out-String).Trim()
if (-not $branch) { $branch = '?' }
$cppText = if ($Cpp) { 'C++ : raison dite dans la tache' } else { 'sans C++' }

# 3) ligne du tableau
$bytes = [IO.File]::ReadAllBytes($JourFile)
$bom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
$text = [IO.File]::ReadAllText($JourFile)
$eol = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
$lines = New-Object System.Collections.Generic.List[string]
foreach ($l in ($text -split "`r?`n")) { $lines.Add($l) }
$row = '| {0} | HeroesOfLiberty-{1} | {2} | - | {3} | {4} |' -f $Agent, $short, $branch, $Task.Replace('|', '/'), $cppText
$start0 = -1
# SAURON-0950 : la section du jour d'abord ('## Agents du <date>', puis son '### Seance du soir' s'il y en a un) ; un '### Seance du soir' d'un ancien jour n'est repris que si le jour n'a pas sa section
$day0 = -1
for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match ('^## Agents du ' + $date)) { $day0 = $i; break } }
if ($day0 -ge 0) {
  $start0 = $day0
  for ($i = $day0 + 1; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^## ') { break }; if ($lines[$i] -match '^### S.ance du soir') { $start0 = $i; break } }
}
else { for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^### S.ance du soir') { $start0 = $i; break } } }
if ($start0 -lt 0) { Stop-Launch "ERREUR : ni '### Seance du soir' ni '## Agents du $date' dans $JourFile" 2 }
$end0 = $lines.Count
for ($i = $start0 + 1; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^##+ ' -and $lines[$i] -notmatch '^### S.ance du soir') { if ($lines[$i] -match '^## ' ) { $end0 = $i; break } } }
$lastRow = -1
for ($i = $start0 + 1; $i -lt $end0; $i++) { if ($lines[$i] -match '^\|') { $lastRow = $i } }
if ($lastRow -ge 0) { $lines.Insert($lastRow + 1, $row) }
else {
  $ins = $end0; while ($ins -gt $start0 + 1 -and -not $lines[$ins - 1].Trim()) { $ins-- }
  $lines.Insert($ins, $row)
  $lines.Insert($ins, '| Agent | Worktree | Branche | Commits | Tache | C++ |')
  $lines.Insert($ins, '')
}
[IO.File]::WriteAllText($JourFile, ($lines -join $eol), (New-Object Text.UTF8Encoding $bom))

# 4) enonce, ecrit dans <EnonceDir>\ENONCE-<AGENT>.txt (UTF-8 sans BOM, chemin absolu)
$ar = 'ARR' + [char]0xCA + 'T DUR'
$tc = 'T' + [char]0xC2 + 'CHE'
$sc = if ($Cpp) { 'C++ : raison dite dans la tache ; binaire perime (Get-StaleBinaryProblem non vide) = Tools\AutoJourney\build_wait.ps1 <worktree> en premier (agent_rules.md, L15-6) ; avant le rapport, apres ton dernier commit : lance Tools\AutoJourney\machine_free.ps1 (outil de HALDIR-1915, branche haldir-v4-1910, Docs\Rapports\HALDIR-1915.md) : FREE = build incremental avant le rapport (brief_commun.md 3o), BUSY = pas de build, la commande a lancer va dans ton rapport (NON COMPILE) ; un seul lot C++ par build r' + [char]0xE9 + 'serv' + [char]0xE9 + ' (un lot = un sujet) : un 2e lot sur les m' + [char]0xEA + 'mes fichiers est laiss' + [char]0xE9 + ' ' + [char]0xE0 + ' l''agent suivant, apr' + [char]0xE8 + 's que la principale a compil' + [char]0xE9 + ' le 1er (prio:278)' } else { 'sans C++ (prouve par la chaine d''appel jusqu''au premier .cpp, brief_commun.md 3f, L29-2)' }
$a2 = [string][char]0xE0
$intText = if ($Integration) { ' Int' + [char]0xE9 + 'gration : deux passes d''int' + [char]0xE9 + 'gration ' + $a2 + ' encha' + [char]0xEE + 'ner d''une traite (fusion, puis la passe suivante), au lieu de deux t' + [char]0xE2 + 'ches (brief_commun.md 3l).' } else { '' }
$e = New-Object System.Collections.Generic.List[string]
$e.Add(('Tu es {0} ({1}). Lis {2}\Tools\AutoJourney\brief_commun.md puis agent_rules.md et applique-les.' -f $Agent, $Task, $MainRoot))
$e.Add("$ar $a2 $stop (Get-Date PowerShell lu juste avant ; $Minutes min ou $callsMax appels, deux t" + [char]0xE2 + "ches de ta file $a2 encha" + [char]0xEE + "ner ; le premier seuil atteint).$intText")
$e.Add(('Worktree {0} (branche {1}) ; {2}.' -f $Root, $branch, $sc))
# ELROND-1801 (prio:10, axe 10) : 0a-JOUR-0935 et RECETTE-1355 n'avaient pas de ligne de file donc aucun document de sujet : ces agents recoivent Docs/Sujets/OutilsEtProcessus.md par defaut
$defaultDocText = if ($Agent -imatch '^(0a|ETAPE0|RECETTE|ESSAIS|INTEG|CLOTURE)-') { ' Si la file n''a aucune ligne de file a ton nom, ton document de sujet par defaut est Docs/Sujets/OutilsEtProcessus.md : ton avancement et ton journal s''y ecrivent.' } else { '' }
# ELROND-1813 (prio:313, axe 13) : la regle "premier Edit avant le 6e appel" ne va pas aux agents de lecture (0a, ETAPE0, recette, cloture, integration, essais : 9e a ~24e appel
#    avant le premier Edit) : par le nom, ou par -Recette / -Integration ; leur enonce garde 8 lignes, la clause de la ligne 5 est remplacee par une phrase
$isReader = ($Agent -imatch '^(0a|ETAPE0|RECETTE|ESSAIS|INTEG|CLOTURE)-') -or $Recette -or $Integration
$e.Add(('Lis ta ligne de {0}\Auto_Journey_File.md, puis dans {0} le document de sujet nomme a la fin (" -> Docs/...") : regles, "## Avancement", fin de "## Journal" ; ta tache, ton avancement et ton journal s''y ecrivent (edit_line.ps1).{1}' -f $MainRoot, $defaultDocText))
$bugText = if ($Bug) { ' Agent de diagnostic d' + [char]0xE9 + 'di' + [char]0xE9 + ' (' + $Minutes + ' min) : tu reprends le journal du bug (fin de "## Journal" du document de sujet), une seule t' + [char]0xE2 + 'che, le bug. Bug de cause inconnue : run instrumente (journaux, compteurs) d''abord, aucun correctif avant une cause vue au journal (brief_commun.md 3g, L29-3).' } else { '' }
$recText = if ($Recette) { ' Recette (' + $Minutes + ' min) : joue les sc' + [char]0xE9 + 'narios de ta part, ouvre chaque PNG avec Read et dis ce que tu y vois (un sc' + [char]0xE9 + 'nario sans PNG regard' + [char]0xE9 + ' = non recett' + [char]0xE9 + ').' } else { '' }
$afterText = if ($After) { (' Apres ton dernier commit vert : lance powershell -ExecutionPolicy Bypass -File {0}\Tools\AutoJourney\after_commit.ps1 {0} (un appel bloquant, une ligne PASS/FAIL) et colle cette ligne dans le champ AFTER_COMMIT de ton rapport (brief_commun.md 3i).' -f $Root) } else { '' }
$diagText = if ($Diag) { ' Diagnostic d' + [char]0xE9 + 'l' + [char]0xE9 + 'gu' + [char]0xE9 + ' : tu lis toi-meme la sortie de gate_test / status.ps1 ; la principale ne la lit jamais, ton rapport donne la cause en une ligne (brief_commun.md 3j).' } else { '' }
$firstEditText = if ($isReader) { 'Agent de lecture (0a, ETAPE0, RECETTE, ESSAIS, INTEG, CLOTURE) : la regle du premier Edit ne t''est pas imposee, lis ce que ta tache demande puis ecris ton journal et ton rapport' } else { 'premier Edit avant le 6e appel' }
# ELROND-1824 (prio:281, AX-1) : le budget de 45 appels est depasse presque a chaque fois ; ligne 5 de TOUT enonce : etape VERIFIER avant la 2e tache (un seul appel de test apres le dernier commit) et ce qui n'a pas ete verifie va dans NON VERIFIE du rapport
$verifText = ' Etape VERIFIER avant toute 2e tache : relis ton diff et lance le test UNE fois apres ton dernier commit (' + $callsMax + ' appels presque toujours depasses : pas un appel de test par fichier) ; ce que tu n''as PAS verifie faute d''appels s''ecrit dans NON VERIFIE du rapport, jamais en silence.'
if ($fvmOn) { $verifText += (' Avant la tache : powershell -ExecutionPolicy Bypass -File {0}\Tools\AutoJourney\file_vs_main.ps1 -SansCpp -Prio {1} (code 3 = REFUS : la ligne est C++ ou editeur, ne la fais pas, dis-le au rapport ; PERIMEE = deja dans main).' -f $MainRoot, $Prio) }
$e.Add(('{0} : {1} ; {6} ; rouge VU puis correctif en deux commits.{2}{3}{4}{5}{7}' -f $tc, $Task, $bugText, $afterText, $diagText, $recText, $firstEditText, $verifText))
# ELROND-1824 (prio:277, L15-9) : un agent de CODE (ni lecture ni -Bug) dont la tache ne donne ni fichier:ligne ni test rouge (modele ELROND-1123pd : l'enonce donne fichiers, lignes et le test rouge exact) = WARN en queue de la ligne PASS
$briefWarn = ''
if (-not $isReader -and -not $Bug) {
  $briefText = $Task + "`n" + $Tache
  if ($briefText -notmatch '(?i)\.(ps1|as|cpp|h|md|csv|ini|json|txt|py)\b\s*(:|\bL|\blignes?\b)\s*\d+') { $briefWarn += ' WARN enonce sans fichier:ligne (prio:277, modele ELROND-1123pd)' }
  if ($briefText -notmatch '(?i)rouge') { $briefWarn += ' WARN enonce sans test rouge (prio:277, modele ELROND-1123pd)' }
}
$taken = @()
if ($Domain.Trim() -and (Test-Path -LiteralPath $DomainsFile)) { . (Join-Path $Here 'domaines_pris.ps1'); $taken = @(Get-DomainConflict -TableLines (Get-Content -LiteralPath $DomainsFile -Encoding UTF8) -Domain $Domain -Agent $Agent) }
$takenText = if ($taken.Count) { ' ATTENTION, domaine deja pris (Domaines_pris.md) : ' + ($taken -join ', ') + ' ; ne touche pas leurs fichiers.' } else { '' }
$e.Add(('Fichiers d{0}j{1} pris par un autre agent de la vague : voir Auto_Journey_Jour.md (L21-2).{2}' -f [char]0xE9, [char]0xE0, $takenText))
$e.Add(('Commits en anglais, derniere ligne "Agent: {0}", jamais de push ni de fusion dans main. Apres un git merge main, rejoue tes tests (comptes dans le rapport) avant le rapport : integrate.ps1 signale un tip qui est la fusion de main sans rien apres (prio:315).' -f $Agent))
$e.Add(('Rapport : {0}\Docs\Rapports\{1}.md (13 champs d''agent_rules.md, puis DIAGNOSTICS_AS et EDITS_REFUSES), reponse finale de 3 lignes.' -f $MainRoot, $Agent))
if ($Tache.Trim()) { foreach ($t in ($Tache.TrimEnd() -split "`r?`n")) { $e.Add($t) } }
try {
  if (-not (Test-Path -LiteralPath $EnonceDir)) { New-Item -ItemType Directory -Path $EnonceDir -Force | Out-Null }
  $enonce = Join-Path (Resolve-Path -LiteralPath $EnonceDir).Path ('ENONCE-' + $Agent + '.txt')
  [IO.File]::WriteAllText($enonce, (($e -join "`r`n") + "`r`n"), (New-Object Text.UTF8Encoding $false))
}
catch { Stop-Launch "ERREUR : enonce non ecrit : $($_.Exception.Message)" 2 }
$warn = if ($taken.Count) { ' WARN domaine pris par ' + ($taken -join ', ') } else { '' }
Write-Output ('PASS {0} arret {1} enonce {2}{3}{4}{5}{6}' -f $Agent, $stop, $enonce, $floorWarn, $warn, $briefWarn, $fvmWarn)
exit 0
