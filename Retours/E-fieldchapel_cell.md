# [À ESSAYER] E-fieldchapel_cell : sélectionne tes Paysans ; la case V de la page I est la Chapelle de campagne, avec son nom en français, en anglais puis en japonais

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, les 3 PNG ouverts et vus par l'agent RECETTE-1155 sur main 1c9f6c563 ; rien joué à la souris par un humain)
GESTE: réel      (vrai clic gauche hol.Mouse.Click 0.5 0.66 sur le groupe de Paysans, journal « Selection: Peasant » ; réserve : le changement de langue fr, en, ja est fait par la commande hol.UI.Language, pas par le menu Options)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: aucune      (VOIES-1110 : déjà dans main)

Pré-vol (2026-12-21 12:03, agent RECETTE-1155, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Sauron, HEAD détaché sur main 1c9f6c563) : `preflight.ps1 fieldchapel_cell -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron` PASS (37 s, 3 PNG, 3 notes, HUD overlap OK ; WARN seulement : pas de ligne « Sanity: »), binaire à jour (Get-StaleBinaryProblem vide à 11:59). Journal : « HUD cells: ... I V: Chapelle de campagne » (fr), « I V: Field Chapel » (en), « I V: 野戦礼拝堂 » (ja).
PNG OUVERTS et vus :
- fieldchapel_cell_fr : 5 Paysans bleus devant le Forum, un sélectionné (cercle blanc) ; bloc « Paysan » en bas à gauche ; page I de la grille de construction avec la rangée technologie W X C V ; la case V (dernière, en bas à droite de la page I) affiche « Chapelle de campagne » sur 3 lignes, la 3e ligne (« campagne ») est COUPÉE par le bas de la case.
- fieldchapel_cell_en : même scène, bloc « Peasant » ; la case V affiche « Field Chapel » (2 lignes, entier), pas la clé FieldChapel ; la case est plus sombre que ses voisines (page I W X C V : Farm, Sanctuary of the Dawn, Palisade gate, Field Chapel).
- fieldchapel_cell_ja : bloc « 農民 » ; la case V affiche « 野戦礼拝堂 » (2 lignes, entier) ; textes du HUD en japonais.
Défauts vus en cherchant à le faire échouer : (1) fr : « Chapelle de campagne » déborde de la case V (3 lignes, la dernière coupée) ; (2) le journal « HUD tooltips » reste en français (« Arrêt | Annule les ordres... ») après hol.UI.Language en puis ja, alors que les cases passent en anglais puis en japonais : les infobulles ne suivent peut-être pas la langue (à confirmer avec lay_brother_name, qui survole une infobulle en en et ja).
NON VÉRIFIÉ : pourquoi la case V est plus sombre que ses voisines (grisée par un prérequis, ou simple fond) ; l'infobulle de la case V ; le son ; aucun humain n'a joué le geste.

CE QU'IL FAUT REGARDER (3 min au plus) :
1. Ton groupe de 5 Paysans est sélectionné (clic gauche) : la grille de construction montre la page I.
2. Case V, en bas à droite de la page I (rangée W X C V) : « Chapelle de campagne » en français (vérifie si le texte est coupé), puis « Field Chapel » en anglais, puis le nom japonais.
3. Aucune clé brute (FieldChapel) nulle part.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Scenarios\play.ps1 fieldchapel_cell -Root C:\Users\baudo\Documents\MyCrusader`
Durée : environ 1 min (le scénario dure 37 s). Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`

Réponse:
