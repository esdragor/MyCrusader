# CELEBORN-1321 : autel du volcan caché sans Catastrophe (D1017, option A)

Impact joueur : sans l'option Catastrophe, l'autel du volcan n'est plus dessiné (le site endormi et ses gisements restent) ; avec l'option, il est dessiné comme avant.

APPELS_DECLARES: ~30 (arrêt à 45 vus)
HEURE_DEBUT/HEURE_FIN: 13:22 / 13:32
PREMIER_BUILD: 13:27 (after_commit)   BUILD: PASS   LAUNCHCHECK_DEBUT: non lancé (le build est celui d'after_commit)
TEST_ROUGE: a422b7ec (HeroesOfLiberty.Volcano.LayoutAltarHiddenWithoutCatastrophe) + assertit l'effet : oui (nombre de meshes d'autel de la vraie chaîne AHOLVolcanoLayout + AHOLGameState::InitVictory)   TEST_ROUGE_SEPARE: oui pour les commits ; rouge NON VU à l'exécution (un seul build, lancé après les deux commits ; le test n'a besoin d'aucun bouchon, il compile contre l'API existante et les cas "Catastrophe off" échouent sur le code d'avant)
COMMITS: 2 (a422b7ec test, 5f174209 correctif), dernier à 13:24, merge_main_fait: non (branche walls-1520 déjà à jour de main au départ : ed92f29d)
TESTS: after_commit PASS build 200 s, tests 2745/2745 ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun (LOGIQUE SEULEMENT, aucun scénario)
QUESTIONS: aucune ; RETRAIT_CAPACITE: l'autel n'est plus dessiné sans Catastrophe (D1017 réponse de l'utilisateur, option A) ; il ne réveillait déjà rien (HOLVolcanoSubsystem.cpp l. 198/274/339), pas de branche à part
FAIT / RESTE:
- AHOLVolcanoLayout : ShouldShowAltar (game state absent = dessiné, sinon bCatastrophe), RefreshAltarMeshes, EndPlay ; suit World->GameStateSetEvent et AHOLGameState::OnLaunchConfigChanged (nouveau, émis par InitVictory et OnRep_LaunchConfig) car la config arrive après le BeginPlay de la carte sur client et sur serveur.
- Test : 4 cas (option off/on x config connue avant/après le BeginPlay du layout). Le test existant LayoutAltarMesh (sans game state, 4 pièces) reste vert.
- Reste : fusion de walls-1520 dans main par la session principale ; 2e tâche non prise (moins de 15 appels restants).
NON VÉRIFIÉ: rouge à l'exécution ; rendu à l'écran sur une carte réelle en partie standard (jamais essayé) ; partie réseau client (réplication de LaunchConfig) non rejouée.
PROCESSUS_DETACHES: aucun processus detache
ANOMALIES_PROCESSUS: aucune ; edit_line a rendu le code de sortie 255 alors que les deux écritures de Volcan.md (tâche cochée, journal) sont faites.
GIT_STATUS_PRINCIPALE: inchangée hors docs voulus : oui (Volcan.md et fichiers générés Auto_Journey_File.md seulement de mon fait ; les autres lignes M viennent d'autres sessions)
AFTER_COMMIT: PASS build 200 s, tests 2745/2745
