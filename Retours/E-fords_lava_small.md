# [À ESSAYER] E-fords_lava_small : sur Les Gues Petite, le relais du milieu est à l'écart des deux couloirs de lave et hors de la rivière, et les deux camps neutres ne sont plus dans l'eau

STATUT : VU À L'ÉCRAN
GESTE: interne      (commandes `hol.*` tapées par le scénario ; coup d'oeil, rien à jouer)
SON: non entendu    (lancé avec -nosound)
branches: glorfindel-v6-1100

Pré-vol (2026-12-23 11:43, agent GLORFINDEL-1101, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel, base main b1b3ba71b + ec383fefb) : `preflight.ps1 fords_lava_small -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel` PASS (30 s, 3 PNG, plus de 'born off the navmesh' au journal).
Cause du FAIL précédent : les deux camps neutres de Fords Small (4 unités mixtes chacun : Spearman, ManAtArms, Archer, Crossbowman) étaient posés en (0, ±18150), donc SUR la rivière (x = 0, axe de l'eau, NavArea_Null) : 8 unités nées hors navmesh. Ce n'était ni le Spearman du scénario ni le relais. Correctif : `fords.camp_zones` (l'eau entre dans `common.camp_avoid`) et `common.CAMP_TURNS` (tous les camps tournent du même angle, 10 degrés, quand aucun cercle n'est libre) ; carte régénérée : camps en (2865, -16249) et (-2865, 16249).
PNG OUVERTS et vus :
- fords_lava_small_relay : le cercle sombre de 12 m du relais du milieu, un Homme d'armes bleu dedans, les Paysans rouges du couloir de l'ouest en file à l'écart (le cercle ne touche pas la file) ; la rivière bleue et le pont avec l'autel en haut, hors du cercle.
- fords_lava_small_between : à mi-chemin du couloir de l'ouest, les deux rangées de Paysans rouges (bords de la coulée) de part et d'autre ; le pont et l'autel plus haut, le cercle du relais à droite à l'écart.
- fords_lava_small_crater : le centre de la carte : l'autel sur le pont au milieu de la rivière, les deux files de Paysans rouges qui partent en ligne droite ; le cercle du relais en bas à droite.
NON VÉRIFIÉ : la lave n'est pas dessinée (V9b, les Paysans rouges marquent ses bords) ; les nouveaux camps (2865, -16249) / (-2865, 16249) ne sont pas encore vus à l'écran (le scénario regarde le milieu) et leur nouvelle place (plus près d'une base, symétrique par rotation, équité testée) reste un choix de level design à valider ; `Content/Rendering/MI_Ground_Fords.uasset` a bougé à la régénération et a été rétabli (non commité) ; Fords Medium à Huge n'ont pas été régénérées (leurs camps n'étaient pas dans l'eau, `camp_sites_test.py` PASS pour les 30 cartes).

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel\Tools\Scenarios\play.ps1 fords_lava_small -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel`
Durée : environ 2 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Rejeu RECETTE-1300 (2026-12-23 13:05, worktree Arwen, main e8e0ee852 qui contient glorfindel-v6-1100) : preflight fords_lava_small PASS (22 s, 3 PNG, Sanity OK) ; PNG relay, between, crater rouverts et vus : cercle du relais en diagonale du centre avec un Homme d'armes bleu dedans, files de Paysans rouges des deux couloirs, rivière avec pont et autel au centre, sol turquoise. Les camps neutres déplacés ne sont toujours pas dans le cadre. A jouer depuis le worktree d'Arwen (binaire de main).
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 fords_lava_small -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
