# ELROND-1304 : templiers-1520 : quick_check tests COMPLET + plan du lot prio:60 (pierre = siege seul, bois = melee reduite)

**NON COMPILE (tache 2)** : le bouchon et le test C++ de la tache 2 ne sont pas compiles ; le lot suivant les compile. La tache 1 a tourne sur le binaire de 9e4942cf4 (avant le bouchon).

APPELS_DECLARES: 22 (arret a 45 vus ; le seuil de 80 se juge sur `tool_uses`)
HEURE_DEBUT/HEURE_FIN: 13:13:46 / 13:21 (Get-Date PowerShell ; arret dur reel 13:36, la ligne 13:21 / 13:34 de l'enonce est perimee)
PREMIER_BUILD: sans C++ (tache 1) ; aucun build lance (tache 2 NON COMPILEE)   BUILD: NON COMPILE (stub + test)   LAUNCHCHECK_DEBUT: sortie vide a 13:14 (`Get-StaleBinaryProblem C:\Users\baudo\Documents\HeroesOfLiberty-Elrond` = `[]`, chaque dll plus recente que ses sources)
TEST_ROUGE: 29d261538 (stub qui compile + test FHOLBuildingMeleeVersusMaterialTest "HeroesOfLiberty.Buildings.MeleeVersusMaterial", dans le meme commit) ; assertit l'effet : oui (PV lus apres DamageBuilding sur StoneWall et TowerWood finis) ; rouge NON VU a l'execution (pas de build, consigne de la tache) ; TEST_ROUGE_SEPARE: non (le correctif est le lot suivant, pas ce rapport ; raison : NON COMPILE)
COMMITS: 1 (29d261538 a 13:15), merge_main_fait: non (templiers-1520 non fusionnee, pas de C++ compile)
TESTS: `quick_check.ps1 -Parts tests` DU WORKTREE Elrond sur 9e4942cf4 : **tests 2810/2810 : PASS, quick_check PASS in 260 s** (sortie : `Docs\Rapports\0-ELROND-1304-qc.txt`, UTF-16) ; aucune REGRESSION, known_reds.txt vide. MangonelSplashBuildings dedans. ; TESTS_TAUTOLOGIQUES: 0 (les PV assertis sont calcules par DamageBuilding ; la valeur du bois = `Blow * Wood->MeleeDamagePercent / 100` lit la colonne mais le chemin passe par GetBuildingDamage ; les 3 lignes "rule:" du test sont des valeurs a la main, doublees par la chaine)
ESSAIS: aucun
QUESTIONS: aucune fichier cree ; valeurs par defaut a coder dans la CSV : MeleeDamagePercent = 0 StoneWall, 50 TowerWood / Palisade / PalisadeGate (le 50 n'est PAS tranche par le GDD : D692 dit "reduite" sans chiffre ; a poser en `Retours\Q-bois-melee-reduite.md` par l'agent du lot C++, defaut 50 en CSV) ; RETRAIT_CAPACITE: aucune (le lot en retire une : la melee et le heros ne blessent plus le mur de pierre ; voir risque 1, branche templiers-1520, reglable par la colonne)
FAIT / RESTE:
- FAIT tache 1 : quick_check -Parts tests complet 2810/2810 PASS sur 9e4942cf4.
- FAIT tache 2 (plan + test rouge) : commit 29d261538 sur templiers-1520, 4 fichiers (HOLBuildingTypes.h : champ `MeleeDamagePercent = 100` apres RangedArmor l.85 ; HOLConstructionRules.h/.cpp : surcharge a 4 arguments qui ignore le pourcentage ; Tests/HOLBuildingTests.cpp : FHOLBuildingMeleeVersusMaterialTest avant FHOLBuildingDamageTest).
- RESTE : le lot C++ (plan ci-dessous), un build, vert, un commit.

## Plan du lot C++ (prio:60 de 06_ConstructionEtBase.md:104, D692 + D1001)

Lecture : l'enonce cite HOLCombatProcessor.cpp mais `DamageBuilding` est dans `Source\HeroesOfLiberty\Buildings\HOLConstructionSubsystem.cpp:706-737` ; la regle des degats est `HOLConstruction::GetBuildingDamage` (`HOLConstructionRules.cpp:431`, armure d'arc seulement : `Max(1, Damage - (Ranged ? RangedArmor : 0))`, donc la melee, le siege et le heros font TOUS leurs degats, 1 au moins). La table n'a aucune notion de materiau : `RangedArmor` (40) est la seule colonne de defense.

Colonne de table (une, data pilotee, sans codage par nom de type) : `MeleeDamagePercent` (int, 100 = tout passe, 0 = le siege seul, entre = melee reduite), dans `BuildingTypes.csv` apres `RangedArmor` (colonne 6 ; les lignes StoneWall 0, TowerWood / Palisade / PalisadeGate 50 par defaut, les autres 100). Siege : toujours plein. Arc : `RangedArmor` inchange.

Fichiers et lignes :
1. `Tools\Data\BuildingTypes.csv` : en-tete (l.1) + colonne dans chaque ligne (StoneWall l.20, TowerWood l.17, Palisade l.18, PalisadeGate l.19, toutes les autres a 100) ; le `.uasset` de la table se regenere depuis le CSV (regle : jamais `theirs` a l'aveugle).
2. `Buildings\HOLBuildingTypes.h:85+` : champ `MeleeDamagePercent` (FAIT dans le bouchon, commentaire a reecrire sans "STUB").
3. `Buildings\HOLConstructionRules.cpp:431-441` : la surcharge a 4 arguments (bouchon) calcule : Ranged -> comme avant ; Siege -> `Max(1, Damage)` ; Melee et Hero -> `Percent <= 0 ? 0 : Max(1, Damage * Percent / 100)` (le plancher de 1 saute a 0 %). `HOLConstructionRules.h:270` : doc a mettre a jour ("melee, siege and hero attacks meet no armour" devient faux).
4. `Buildings\HOLConstructionSubsystem.cpp:723` : `GetBuildingDamage(Damage, AttackType, Type->RangedArmor, Type->MeleeDamagePercent)`. Le journal l.725 reste (Dealt 0 pour la pierre).
5. `Buildings\HOLConstructionReadLibrary.cpp:190-192` + `.h:199-201` : meme argument pour le script (`GetBuildingDamage(int Damage, int AttackType, int RangedArmor)` : ajouter `MeleeDamagePercent`), puis les appels script (grep `GetBuildingDamage` dans `Script\`) ; `HOLProductionTablesLibrary.cpp:26` / `.h:35` (ligne exposee au script : copier le champ) ; `AI\HOLAIOrders.cpp:326` et `Siege\HOLSiegeCheckLibrary.cpp:138` copient `RangedArmor` : copier aussi le pourcentage si l'IA ou la verification de siege estiment les degats.
6. `Tests\HOLBuildingTests.cpp` : le test rouge de ce commit passe au vert ; verifier `HOLCombatTests.cpp:499,868-870,1283-1284` (appels a 3 arguments, inchanges, restent verts).
7. Appelants de `DamageBuilding` (aucun a changer, tous gardent leur type d'attaque) : melee `HOLCombatProcessor.cpp:2904` (Constants.BuildingAttackType), fleche `:1689`, zone du Mangonneau `:1813` (Siege : la pierre reste abimee, MangonelSplashBuildings reste vert), `HOLVolcanoSubsystem.cpp:505` (Siege), cheat `HOLPlayerController.cpp:5174`, forum `:4337` (Melee, PV a 0 : a verifier, voir risque 2).

Risques a regarder dans le lot :
1. **Boucle inutile** : `HOLCombatProcessor.cpp:2904-2915` : une unite de melee qui frappe un mur de pierre fait `Dealt = 0` a chaque coup et ne s'arrete jamais (`MarkBuildingGone` faux) ; l'IA et les ordres d'attaque doivent ecarter une cible de pierre qu'une unite sans siege ne peut pas blesser (la regle de choix de cible / `PickSiegeTarget`), sinon l'armee reste plantee devant le mur. A decider sans trancher le design : question `Retours\Q-melee-sur-pierre.md` (A : l'unite ignore le mur, B : elle le frappe pour 0, C : 1 PV), defaut A recommande.
2. `HOLPlayerController.cpp:4337` fait tomber le Forum par `DamageBuilding(*Forum, Health, Melee)` : si un type avait 0 % le Forum ne tomberait plus ; le Forum garde 100 (a ne pas changer).
3. `HOLBuildingCrowdTest.cpp:795` (cheat Melee 1000000 sur un batiment) : verifier que le batiment cible n'est pas de pierre.
4. Heros : l'enonce dit "siege seul" pour la pierre : le heros est traite comme la melee (0 %) ; le x0.3 du heros contre les batiments n'a toujours pas de porteur (`HOLConstructionRules.h:268`).

## Etat des tests (tache 1)
`tests 2810/2810 : PASS`, 260 s, `known_reds.txt` vide, aucune REGRESSION. Premier appel du build : le binaire est a jour (`Get-StaleBinaryProblem` vide).

NON VERIFIE: le bouchon et le test C++ ne sont pas compiles (NON COMPILE) ; rouge a l'execution non vu ; la colonne CSV et le `.uasset` n'existent pas encore (le test echoue d'abord sur `Stone->MeleeDamagePercent == 0` puis sur les PV) ; les 50 % du bois ne sont pas une decision du GDD.
PROCESSUS_DETACHES: `aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Elrond` (stray_processes.ps1 -Stop, 13:21)
ANOMALIES_PROCESSUS: aucune
GIT_STATUS_PRINCIPALE: non releve (aucune ecriture hors les docs voulus : ce rapport, `0-ELROND-1304-qc.txt`, Fortifications.md Avancement / Journal) : oui
