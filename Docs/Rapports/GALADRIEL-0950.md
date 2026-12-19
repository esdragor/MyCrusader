# GALADRIEL-0950 (prio:61 D1081, capacites de heros generiques reservees au Paladin)

APPELS_DECLARES: 42 (arret a 45 vus ; seuil 80 juge sur tool_uses de la principale)
HEURE_DEBUT/HEURE_FIN: 09:55 / 10:21 (arret dur 11:08 non atteint ; 1 seule tache : une 2e ne tenait pas dans les 45 appels)
PREMIER_BUILD: 09:58 (bouchon, PASS 334 s)   BUILD: PASS (2e build 10:16, 93 s)   LAUNCHCHECK_DEBUT: binaire plus vieux que HOLFactionRulesReadLibrary.cpp (DLL 00:36 contre source 09:57) : build lance, resolu
TEST_ROUGE: ad516092c + assertit l'effet : oui (les cellules A et Z de la vraie grille, par HOLCommandGridRules::GetCommand sur un contexte dont bHero vient de FTable::CarriesHeroAbilities sur le vrai Factions.csv)   TEST_ROUGE_SEPARE: oui (ad516092c bouchon + test, a40cef94b correctif)
COMMITS: 2, dernier a 10:20 (galadriel-heros-0950), merge_main_fait: non (branche creee depuis main 33a7998c8, DLL a jour avec elle)
TESTS: quick_check -Parts tests rouge 10:13 = 3044/3046 FAIL (Test_DamnedLordGridHasNoGenericHeroAbilities, Test_GenericHeroAbilitiesFollowTheFactionsRow) ; vert 10:20 = 3046/3046 PASS (Match.Factions.Tables et Sweeps inclus) ; TESTS_TAUTOLOGIQUES: 0 ; TESTS_SCRIPT_AJOUTES: 2 (Test_DamnedLordGridHasNoGenericHeroAbilities, Test_GenericHeroAbilitiesFollowTheFactionsRow, dans HOLDamnedLordAbilities_Test.as) ; BUILDS_DEMANDES: 0 (deja compile et teste ici) ; TYPES_A_EXPOSER: aucun (UHOLFactionRulesReadLibrary::CarriesHeroAbilities ajoute et utilise)
ESSAIS: aucun (rien joue, pas de scenario : le branchement AHOLPlayerController::GetCommandHero n'est couvert par aucun test, la regle qu'il appelle l'est)
QUESTIONS: aucune neuve (Retours\Q-seigneur-damne-capacites-heros-2240.md deja repondue C = Paladin seul) ; RETRAIT_CAPACITE: Serrez les rangs (A) et Etendard (Z) du Seigneur Damne (Legions), derriere la donnee par faction (ligne HeroAbilities de Tools/Data/Factions.csv + copie BuiltInRoles de HOLFactionRules.cpp) ; branche galadriel-heros-0950, reponse utilisateur D1081.
FAIT / RESTE:
- Role HeroAbilities ajoute a Factions.csv (Dawn et Templars = Hero ; Legions aucune ligne = aucun porteur), copie integree, parseur (role connu), HOLFactionRules::Roles::HeroAbilities.
- FTable::CarriesHeroAbilities(Key, UnitType) (ligne de la faction resolue, pas de repli sur l'Aube) + wrapper script ; GetCommandHero (HOLPlayerController.cpp:2582) exige categorie Hero ET porteur.
- Ligne prio:3 Galadriel de SeigneurDamne.md cochee (7387631f0 et 0cbf04b4c sont ancetres de HEAD, donc dans main). Avancement et Journal ecrits (edit_line.ps1).
- RESTE : fusion de galadriel-heros-0950 par l'integrateur ; la tache prio:61 reste [ ] jusqu'a la fusion ; un Seigneur Damne n'aura ses capacites qu'avec son kit (D681 (2)) ; un rejeu a l'ecran (selectionner le Seigneur Damne, A et Z vides) n'a pas ete fait.
NON VERIFIE: rendu a l'ecran ; HOLGameScreen (bHeroCellsShown) lit les commandes de la grille donc suit, non rejoue ; Templiers : seulement par le test de donnees (leur heros du role Hero = Hero). Fichiers non suivis GALADRIEL0950_build1/build2/qc_red/qc_green.txt laisses dans le worktree. Une attente par boucle (Start-Sleep 15, un seul appel) a servi a attendre le quick_check lance en arriere-plan (contraire a 3d).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
ANOMALIES_PROCESSUS: editeur occupe par un autre agent au premier quick_check (file de 2, attente 15 s), sans suite.
GIT_STATUS_PRINCIPALE: docs seuls modifies par moi (SeigneurDamne.md, EtapeDefini.md et Auto_Journey_File.md regeneres) ; le reste du status etait deja la : oui
