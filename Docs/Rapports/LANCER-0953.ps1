# LANCER-0953.ps1 : premiere vague de l'Auto_Journey du 2026-11-30 (ecrit par ETAPE0-0953, NON execute par lui).
# La principale le lance AU PASSAGE DU VEILLEUR (:07 / :37) : powershell -ExecutionPolicy Bypass -File <ce fichier>
# Il appelle Tools\AutoJourney\launch_agent.ps1 UNE fois par agent, par `&` avec un splat (le texte de -Tache vient du fichier
# Docs\Rapports\TACHE-<AGENT>.txt : passer ce texte par `powershell -File ... -Tache "..."` casse l'appel a cause des guillemets, vu a 09:58).
# Jamais -NoGate. Sortie : UNE ligne PASS / FAIL par agent. Haldir (integration) n'est PAS dans cette vague : voir ETAPE0-0953.md, vague 2.
$ErrorActionPreference = 'Continue'
$R = 'C:\Users\baudo\Documents\MyCrusader'
$Launch = Join-Path $R 'Tools\AutoJourney\launch_agent.ps1'
$Reports = Join-Path $R 'Docs\Rapports'
$W = 'C:\Users\baudo\Documents\HeroesOfLiberty-'

$agents = @(
  @{ Agent = 'SAURON-0953a';     Root = $W + 'Sauron';     Cpp = $true;  After = $true; Domain = 'piege Piegeur HOLTrapProcessor HOLTrapRules HOLSimulationFragments';
     Task = 'Piegeur : touches en jeu (vitesse, revelation, poison) puis pose joueur ServerPlaceTrap, un lot C++' },
  @{ Agent = 'FARAMIR-0953a';    Root = $W + 'Faramir';    Cpp = $true;  After = $true; Domain = 'HOLHeroLibrary HasEffect Renforts colonne';
     Task = 'Aube : HasEffect(9,1) puis rendu de la colonne des Renforts, un lot C++' },
  @{ Agent = 'CELEBORN-0953a';   Root = $W + 'Celeborn';   Cpp = $false; After = $false; Domain = 'wall_fine_block wall_fine_ghost murs';
     Task = 'Murs sans C++ : cause de l arret du Paysan 14 (wall_fine_block), puis wall_fine_ghost au geste reel' },
  @{ Agent = 'GALADRIEL-0953a';  Root = $W + 'Galadriel';  Cpp = $false; After = $false; Domain = 'legions_necro_curse necromancien Technologies';
     Task = 'Legions sans C++ : scenario legions_necro_curse au geste reel, puis RaiseTimeMs et Tour recherchable (part script)' },
  @{ Agent = 'ELROND-0953a';     Root = $W + 'Elrond';     Cpp = $false; After = $false; Domain = 'FieldChapel specialisation voie Game.po';
     Task = 'Voies sans C++ : noms de la Chapelle de campagne en en et ja, puis branchement du choix de voie au palier 1' },
  @{ Agent = 'ARWEN-0953a';      Root = $W + 'Arwen';      Cpp = $false; After = $false; Domain = 'ESSAIS-A-JOUER LISEZ-MOI wall_diag_smooth_cross';
     Task = 'Essais : trier les fiches A ESSAYER a 6, remettre a jour ESSAIS-A-JOUER et LISEZ-MOI, wall_diag_smooth_cross au geste reel' },
  @{ Agent = 'GLORFINDEL-0953a'; Root = $W + 'Glorfindel'; Cpp = $false; After = $false; Domain = 'follow HOLFollowOrders ai_tower_sw follow_crowd';
     Task = 'Suivi sans C++ : cout de follow_crowd avant et apres la cadence 4,5 Hz, puis ai_tower_sw0 et sw1 (cadre, mesure)' }
)

foreach ($a in $agents) {
  $name = $a.Agent
  $line = ''
  try {
    $tf = Join-Path $Reports ('TACHE-' + $name + '.txt')
    if (-not (Test-Path -LiteralPath $tf)) { $line = 'FAIL ' + $name + ' : fichier de tache absent ' + $tf }
    else {
      $splat = @{ Agent = $name; Root = $a.Root; Task = $a.Task; Domain = $a.Domain }
      $splat['Tache'] = [IO.File]::ReadAllText($tf, [Text.Encoding]::UTF8)
      if ($a.Cpp)   { $splat['Cpp'] = $true }
      if ($a.After) { $splat['After'] = $true }
      $out = @(& $Launch @splat 2>&1 | ForEach-Object { "$_" })
      $hit = @($out | Where-Object { $_ -match '^(PASS|FAIL)\b' } | Select-Object -Last 1)
      if ($hit.Count -eq 0) { $line = 'FAIL ' + $name + ' : sortie sans PASS/FAIL (' + (($out | Select-Object -Last 1) -as [string]) + ')' }
      elseif ($hit[0] -match '^PASS') { $line = $hit[0] }
      else { $line = 'FAIL ' + $name + ' : ' + ($hit[0] -replace '^FAIL\s*', '') }
    }
  } catch { $line = 'FAIL ' + $name + ' : exception ' + $_.Exception.Message }
  Write-Output $line
}
