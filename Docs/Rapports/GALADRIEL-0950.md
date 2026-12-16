# GALADRIEL-0950 (prio:60 Autel de sang, D1007) - rapport

APPELS_DECLARES: ~28 (arret a 10:02, 30 min atteintes : 2 rejeux de 7 et 8 min)
HEURE_DEBUT/HEURE_FIN: 09:41 / 10:02
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun build, script seulement)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: aucun (CAUSE non vue, 3g : instrumentation seule) ; assertit l'effet : non   TEST_ROUGE_SEPARE: non (pas de test livre, cause inconnue)
COMMITS: 1 (d817e8b50, instrumentation + scenario), dernier a ~10:01, merge_main_fait: non (branche palier3-legions-1530 au niveau de main 65e1d801b, DLL non verifiee)
TESTS: aucun quick_check lance ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: legions_necro_raise_altar rejoue 2 fois (play.ps1 legions_necro_raise_altar -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel) : LOGIQUE SEULEMENT, aucun PNG ouvert, preflight non lance. Run 1 : timeout au pas 29 (wait 40, machine lente). Run 2 (waits 4 x 22 s) : arrive a la levee, REFUSEE, puis timeout au pas 39 (waitlog channels a raise).
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Cout d'affichage des corps : deja MESURE par ELROND-1530 (~3,5 us GPU par corps, 1441 corps +5 ms, pas de plafond) ; non refait.
- Chaine d'appel (3f) : PickRaiseSequence (HOLRpcPlayer.as:1303) -> HOLConstructionRead::GetStandingBuildingCells -> UHOLConstructionReadLibrary::GetStandingBuildingCells (HOLConstructionReadLibrary.cpp:581) -> FHOLBuildingIterator / AHOLBuilding::Registry (HOLBuilding.cpp:699-740) : le correctif, s'il est dans la bibliotheque, est C++.
- CAUSE PARTIELLE (journal du run 2, 08:54:55 UTC) : "library list 2 buildings, world actors 2" ; les 2 acteurs sont HOLBuilding_0 (-16400,0) et HOLBuilding_1 (16400,0), les MainCentre, tous deux dans la liste de la bibliotheque. L'Autel n'est PAS dans le monde (GetAllActorsOfClass) a 92 s : le registre n'est donc PAS en cause, ce qui CORRIGE l'hypothese d'ELROND-1600. Le corps etait encore la a 90,7 s ("Corpse report ... oldest 90.7 s, 0 removed").
- Cheat de pose : HOLControllerCommands.as:227 -> ServerCheatSpawnBuilding (HOLRpcPlayer.as:1686) -> HOLRpcBridge::CheatSpawnBuilding -> AHOLPlayerController::DoCheatSpawnBuilding (HOLPlayerController.cpp:4263, journal "Cheat: spawned BloodAltar of slot 1 at (-12400, 400)" vu au run 2).
- RESTE (prochain agent) : trouver quand l'Autel quitte le monde (detruit ? PV a 0 ? ; les 3 Lanciers du siege 0 sont a 1,5 m du lieu, ils peuvent le frapper) : journal a l'ajout et a la mort (script : lire la vie, ou test avec les Lanciers du siege 0 poses loin) ; puis le test rouge (HOLRaiseOrder avec Autel du siege du corps) et le correctif.
- Instrumentation temporaire : 15 lignes Log "GALADRIEL-0950" dans PickRaiseSequence (a retirer au correctif).
NON VERIFIE : la raison de la disparition de l'Autel ; que le scenario passe avec 4 x 22 s ; la levee avec un Autel CONSTRUIT (non cheat) ; DIAGNOSTICS_AS non relus (le script a compile, vu par le journal du run 2).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
ANOMALIES_PROCESSUS: 1er run fait par un play.ps1 de 7 min (shaders, ShaderCompileWorker fermes par play.ps1) ; premier Edit au 19e appel (regle "avant le 6e" non tenue : lecture de la chaine d'appel demandee par 3f d'abord).
GIT_STATUS_PRINCIPALE: hors docs voulus : modifications docs d'autres sessions (Auto_Journey_File.md, LegionsNoires.md, etc.) ; mon seul ajout = ligne GALADRIEL-0950 dans Docs/GDD/Factions/LegionsNoires.md : oui
