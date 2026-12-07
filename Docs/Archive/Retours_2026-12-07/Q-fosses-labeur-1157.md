# [RÉPONDU 2026-12-07 : A] Fosses de labeur (palier 1 des Légions) : de combien le Zombie collecte plus vite et se forme plus vite ?

Contexte : D1006 (option B, « ok, pousse et comme recommandé ») : la technologie Fosses de labeur (D126, D682) fait collecter plus vite
ET former les Zombies plus vite, valeurs à proposer. Aujourd'hui le Zombie est gratuit (UnitTypes.csv:7), forme en 20 s (BuildTime) et
collecte à 0,49 par seconde par ressource (GatherRates). Ces valeurs ne sont pas choisies par l'agent : le défaut codé est l'option A, deux cvar.

Cvar (script, une ligne à changer) : `hol.Legions.LaborPits.GatherPercentMore` (collecte, en % de plus) et
`hol.Legions.LaborPits.ZombieTrainSeconds` (durée de formation du Zombie avec les Fosses, secondes ; 0 = pas d'effet). Sans le choix des
Fosses de labeur, le jeu reste exactement comme aujourd'hui (20 s, collecte de base) : rien n'est retiré au joueur.

| Option | Collecte | Zombie formé en | Conséquence en jeu |
|---|---|---|---|
| **A (défaut codé, recommandée)** | +25 % (0,49 -> 0,61) | 15 s (-25 %) | Effet net mais lisible : 4 Zombies en 60 s au lieu de 3, une Légion qui gonfle un peu plus vite que celle sans les Fosses. Même ordre de grandeur que la Tour (+25 %, D933). |
| B | +40 % (0,49 -> 0,69) | 12 s (-40 %) | Les Fosses deviennent le choix de l'économie : 5 Zombies en 60 s, mais le palier 1 face à l'Autel de sang (cadavres) pèse plus lourd pour l'agresseur. |
| C | +15 % (0,49 -> 0,56) | 17 s (-15 %) | Discret : on le remarque surtout sur la durée ; le choix reste proche de l'Autel de sang en puissance. |
| Autre | à préciser | à préciser | |

Recommandation : A (même échelle que les +25 % de la Tour, D933 ; le Zombie reste gratuit, donc la vitesse suffit comme avantage).
Valeur par défaut codée : A (+25 % collecte, 15 s), derrière les deux cvar ci-dessus, une ligne chacune.
Reponse: A (2026-12-07 16:4x, citation : « Reponse: A ») : +25 % collecte, Zombie formé en 15 s, déjà le défaut codé. Reporté dans Docs\GDD\Factions\LegionsNoires.md (D1040).
