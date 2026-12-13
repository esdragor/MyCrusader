# ARWEN-1330 : mesh provisoire des 7 DA_Art vides (prio:5)

**NON COMPILÉ** : binaire périmé (Get-StaleBinaryProblem non vide), ni build ni éditeur ; le script n'a pas tourné dans l'éditeur. Seconde tâche (prio:129) non commencée : moins de 15 appels restaient.

APPELS_DECLARES: 34 (arrêt à 45 vus)
HEURE_DEBUT/HEURE_FIN: 13:26:48 / 13:30:33
PREMIER_BUILD: sans C++   BUILD: NON COMPILÉ   LAUNCHCHECK_DEBUT: binaire UnrealEditor-HeroesOfLiberty.dll (2026-12-11T17:51) plus ancien que HOLTestWorldLibrary.h ; UnrealEditor-HeroesOfLibertyUI.dll plus ancien que HOLGameNamesTests.cpp (donc pas d'éditeur, pas de build : plafond de 3 C++)
TEST_ROUGE: de5f0e800 (Tools/Tests/make_art_placeholder_meshes_test.py + bouchon, 3 problèmes à 13:28:48) ; assertit l'effet : oui (le Mesh du DA_Art ressort de art_visual_io.set_art_field, la valeur n'est pas recopiée)   TEST_ROUGE_SEPARE: oui (correctif 73e816f9b)
COMMITS: 2, dernier à 13:29, merge_main_fait: oui (branche art-placeholders-1330 créée depuis main b5a6fdb82 ; « Already up to date »)
TESTS: make_art_placeholder_meshes_test.py PASS 0 problème (3 avant) ; make_art_visuals_status_test.py PASS ; art_visual_io_test.ps1 PASS ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun (pas d'éditeur)
QUESTIONS: Retours\Q-art-mesh-batiments-1330.md (défaut codé A : BUILDING_MESH = None dans make_art_placeholder_meshes.py) ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT : Tools/Editor/make_art_placeholder_meshes.py : pose /Engine/BasicShapes/Cylinder dans DA_Art_Abomination par art_visual_io.set_art_field (un Mesh existant n'est jamais écrasé) et inscrit Fields=Mesh dans ArtVisuals.csv.
- FAIT : les 6 bâtiments NON traités volontairement : AHOLBuilding::BuildFinalMesh (HOLBuilding.cpp ~L1343) ne met pas le mesh du DA_Art à l'échelle de l'empreinte (800 à 1600 cm) ; un cube de 100 cm remplacerait la forme bloc et tour par une petite boîte. Défaut A + question.
- FAIT : Placeholders.txt (ligne Abomination réécrite, script non lancé), VisuelEtAnimations.md (tâche prio:5 réécrite et gardée ouverte, Avancement, Journal).
- RESTE : après un build, lancer `UnrealEditor-Cmd.exe <projet> -ExecutePythonScript=Tools\Editor\make_art_placeholder_meshes.py -unattended -nullrhi -nosplash -Multiprocess` (masqué, file de build vide) ; le script met aussi à jour ArtVisuals.csv (ligne Abomination, Fields) ; puis preflight.ps1 forum_garrison (FAIL avant / PASS après) ; commit des .uasset.
- RESTE : l'erreur LogMassRepresentation de forum_garrison vient peut-être d'un type autre que l'Abomination : à confirmer au pré-vol.
NON VÉRIFIÉ : le script dans l'éditeur (nom de propriété `mesh`, chargement du cylindre, échelle de l'Abomination : 100 cm, le MeshScale n'est pas posé) ; le pré-vol forum_garrison ; que l'Abomination soit la source de l'erreur LogMassRepresentation.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Arwen
ANOMALIES_PROCESSUS: aucune ; deux appels Bash/PowerShell bloqués une fois par le classifieur (hook qui réécrit la commande), relancés. L'option -InsertAfter de edit_line.ps1 a gardé l'ancienne ligne prio:5 en doublon ; supprimée par -Delete (la ligne de tâche d'origine a été remplacée par une version qui reprend son texte).
GIT_STATUS_PRINCIPALE: M Auto_Journey_File.md, Auto_Journey_Jour.md (préexistant), Docs/GDD/Factions/OrdreDeLAube.md (autre session), Docs/Sujets/VisuelEtAnimations.md, EtapeDefini.md, Placeholders.txt ; ?? .vscode/, Docs/Rapports, Retours : inchangée hors docs voulus : oui
