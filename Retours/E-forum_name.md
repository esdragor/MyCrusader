# [À ESSAYER] E-forum_name : sélectionne ton Forum ; son nom est « Forum » en français, « Forum » en anglais et 町の中心 en japonais (jamais « Centre principal » ni « Main Center »)

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, les 3 PNG ouverts et vus par l'agent RECETTE-1155 sur main 1c9f6c563 ; rien joué à la souris par un humain)
GESTE: réel      (vrai clic gauche sur le Forum hol.Select.Click 0.5 0.5, journal « Selection: MainCentre of slot 0 (own) » ; réserve : la langue est changée par la commande hol.UI.Language, pas par le menu Options)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: aucune      (VOIES-1110 / GLORFINDEL-1046 : déjà dans main)

Pré-vol (2026-12-21 12:05, agent RECETTE-1155, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Sauron, HEAD détaché sur main 1c9f6c563) : `preflight.ps1 forum_name -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron` PASS (3 PNG, 3 notes, HUD overlap OK ; WARN seulement : pas de ligne « Sanity: »), binaire à jour (Get-StaleBinaryProblem vide à 11:59).
PNG OUVERTS et vus :
- forum_name_fr : le Forum (grand bâtiment à 4 tours, cadre blanc de sélection) et 5 Paysans devant ; bloc du bas « Forum », Points de vie 2400 / 2400, Vies 2, « 0 / 10 » ; la case A de la grille = « Paysan » ; HUD en français.
- forum_name_en : même scène, bloc « Forum », Health 2400 / 2400, Lives 2 ; case A « Peasant » ; HUD en anglais ; pas « Main Center ».
- forum_name_ja : même scène, bloc « 町の中心 », 耐久力 2400 / 2400, ライフ 2 ; case A « 農民 » ; HUD en japonais.
Défaut vu en cherchant à le faire échouer : la case X du Forum affiche « Levée de » (+ « Bientôt » / « Coming soon » / 近日公開) dans les trois langues : le nom de la technologie GarrisonLevy (« Levée de la garnison », Tools\Data\Technologies.csv l.46) n'est pas traduit en anglais ni en japonais ; en anglais la case W affiche « Improved » (+ Coming soon), coupé.
NON VÉRIFIÉ : le nom entier de la case W en anglais ; le son ; aucun humain n'a joué le geste.

CE QU'IL FAUT REGARDER (3 min au plus) :
1. Ton Forum est sélectionné : le bloc du bas dit « Forum » (puis Forum en anglais, puis 町の中心 en japonais), jamais la clé MainCentre.
2. La case A du Forum propose le Paysan dans la langue du moment.
3. Regarde la case X en anglais et en japonais : « Levée de » reste en français (défaut connu ci-dessus).

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Scenarios\play.ps1 forum_name -Root C:\Users\baudo\Documents\MyCrusader`
Durée : environ 1 min (le scénario dure environ 30 s). Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`

Réponse:
