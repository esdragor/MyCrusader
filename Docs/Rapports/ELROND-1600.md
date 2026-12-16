# ELROND-1600 (2026-12-13, arret dur 16:32)

Impact joueur : un Autel de sang pose AVANT la mort tient bien le corps affiche plus de 76 s (84,1 s vus), mais le Necromancien ne peut PAS lever ce corps apres 76 s dans ce rejeu (levee refusee a 92,9 s) ; le corps de l'ennemi ne beneficie pas de l'Autel (D952, par regle).

APPELS_DECLARES: ~36 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 2026-12-13 16:03:01 / ~16:26
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (rien a compiler)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: aucun test neuf (tache de rejeu et de diagnostic ; cause en C++ a livrer au lot C++) + assertit l'effet : sans objet   TEST_ROUGE_SEPARE: non (aucun correctif dans cet agent : le correctif est C++)
COMMITS: 1 sur autel-corps-1530 (e743bd068, 16:21, scenario seul), merge_main_fait: non (DLL de corps-necro-1445)
TESTS: aucun quick_check lance ; TESTS_TAUTOLOGIQUES: 0 ; TESTS_SCRIPT_AJOUTES: 0 ; BUILDS_DEMANDES: 1 (lot C++ : voir CAUSE) ; TYPES_A_EXPOSER: aucun
ESSAIS: legions_necro_raise_altar : 3 lancements -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond ; echec au pas 37 (waitlog channels a raise) donc aucun PNG "done" ; PNG before/late NON ouverts => LOGIQUE SEULEMENT, pas de Retours\E-*.md. Commande : play.ps1 legions_necro_raise_altar -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond -TimeoutSec 200
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune

## Resultats des rejeux (journal Saved\Logs\HeroesOfLiberty.log)
1. Run A (Autel du siege 0 a (-12400, 400), corps = Lancier du siege 1) : `Corpse report: 0 corpses ... 1 removed, longest kept 76.0 s` : le corps part a 76 s. PAS un bug : D952 (LegionsNoires.md, note de lecture L74) limite l'allongement aux cadavres du PROPRIETAIRE de l'Autel ; `CorpseHoldExtraOf(World, Seed.Corpse.OwnerPlayer=1, ...)` ne voit que les Autels du siege 1 (HOLSpecializationSubsystem.cpp:60-79 ; script HOLSpecializationBoardScript.as:141-149). Le scenario ELROND-1530 etait donc faux (Autel du mauvais siege) ; correction (commit e743bd068) : `hol.Cheat.SpawnBuilding BloodAltar 1 4000 400`, pose avant la mort.
2. Run B (Autel du siege 1, avant la mort) : AFFICHAGE OK : `Corpse report: 1 corpses (Spearman x1) ... oldest 84.1 s; 0 removed` (donc HoldExtraSeconds > 0 vu : le C++ trouve l'Autel). LEVEE KO : `RpcUnitAbility: raise refused for Necromancer 9: no body within range` a 92,9 s.
3. Run C (journal instrumente, script seulement, retire apres : `git checkout` de HOLRpcPlayer.as) dans `PickRaiseSequence` :
   `ELROND1600 building 0: type MainCentre owner 0 finished true` / `building 1: type MainCentre owner 1 finished true` / `PickRaise: 2 buildings, 0 finished Altars, 1 deaths, now 92.85 ... first death owner 1 born 7.40 ... extra 0.0`.

## CAUSE (une ligne)
Le script ne voit pas l'Autel pose par cheat : `HOLConstructionRead::GetStandingBuildingCells` (appele par HOLRpcPlayer.as:1307, `PickRaiseSequence`) ne rend que les 2 MainCentre, donc `AltarHoldExtra` = 0 et le corps de 7,4 s de naissance est perime a 75 s (92,9 - 7,4 = 85,5 > 75) ; alors que `CorpseHoldExtraOf` (TActorIterator, HOLSpecializationSubsystem.cpp:69-76) trouve l'Autel.
Chaine d'appel jusqu'au premier .cpp : HOLRpcPlayer.as:1307 -> HOLConstructionRead::GetStandingBuildingCells (liaison de UHOLConstructionReadLibrary::GetStandingBuildingCells) -> Source\HeroesOfLiberty\Buildings\HOLConstructionReadLibrary.cpp:581-607 (boucle FHOLBuildingIterator, `if (!It->GetType()) continue;` L596) -> HOLBuilding.cpp:762-783 (FHOLBuildingIterator::Advance sur `AHOLBuilding::Registry`, rempli par RegisterBuilding L722). Le correctif, s'il est la, vit dans ce .cpp : tache C++.
Raison exacte NON distinguee entre (a) `GetType()` nul pour la ligne BloodAltar (FindType) et (b) Autel absent de `AHOLBuilding::Registry` quand il est pose par le cheat (SpawnActorDeferred + Setup + FinishSpawning, HOLPlayerController.cpp:4273-4281, sans passer par la construction) ; (a)/(b) se tranche par un UE_LOG dans HOLConstructionReadLibrary.cpp:596 (lot C++). Un Autel CONSTRUIT normalement n'a pas ete rejoue : le defaut peut etre propre au cheat.

## LIGNE DE FILE proposee (pour la principale)
`- [ ] {prio:60 wt:libre} (C++, lot, ELROND-1600) Autel de sang : le script ne voit pas l'Autel pose par hol.Cheat.SpawnBuilding (GetStandingBuildingCells : 2 MainCentre, 0 Autel) donc la levee d'un corps de plus de 75 s est refusee ; UE_LOG a HOLConstructionReadLibrary.cpp:596 (GetType nul ?) puis HOLBuilding.cpp:722 (registre) ; rejeu : play.ps1 legions_necro_raise_altar (scenario deja corrige, e743bd068) ; test rouge d'abord : Autel pose -> GetStandingBuildingCells le contient. -> Docs/GDD/Factions/LegionsNoires.md`

## FAIT / RESTE
FAIT : cause de "parti a 76 s" = Autel du mauvais siege (D952, par regle) ; scenario corrige ; affichage 84,1 s prouve ; levee refusee, cause vue au journal (instrumentation retiree) ; ligne de journal ELROND-1600 dans LegionsNoires.md.
RESTE : lot C++ ci-dessus ; rejeu apres correctif (200 s) jusqu'a `raised body` ; note 3 de legions_necro_raise (perimee, voir ELROND-1530) ; rejouer avec un Autel construit (non cheat) pour savoir si le defaut est propre au cheat.
NON VERIFIE : un Autel construit normalement ; la raison exacte (a)/(b) ; aucun PNG ouvert ; `premier Edit avant le 6e appel` non tenu (premier Edit a l'appel ~24 : 3 rejeux et 8 lectures de chaine avant).
PROCESSUS_DETACHES: voir derniere ligne (stray_processes lance en dernier geste)
ANOMALIES_PROCESSUS: play.ps1 -TimeoutSec : un echec au pas 37 attend tout le timeout (200 s) ; 3 rejeux x 3-5 min ont consomme l'essentiel des 30 min ; Corpse report a 84,1 s tombe a l'heure de wait 40+40 (pas de rejeu plus court possible).
GIT_STATUS_PRINCIPALE: modifications de docs uniquement (LegionsNoires.md, EtapeDefini.md, Auto_Journey_*.md, Docs/Rapports) : oui
