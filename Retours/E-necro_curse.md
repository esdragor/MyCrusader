# [À ESSAYER] E-necro_curse : le Nécromancien lance sa Malédiction à la touche X, la case se grise et compte la recharge (40 s)

STATUT : VU À L'ÉCRAN   (RECETTE-1950, 3 PNG ouverts et vus : la case et le décompte se voient ; l'EFFET de la Malédiction (malus de 8 s sur les 2 Lanciers touchés) ne se voit PAS à l'écran : seule la ligne de journal « 2 enemies cursed » le prouve)
GESTE: réel      (hol.Select.Type Necromancer puis vraie touche X par hol.UI.Key = vrai événement clavier Slate, comme knight_defi)
SON: non entendu   (-nosound, aucun son de malédiction n'existe)
branches: aucune      (seul main f8a7e39b compte ; l'ancienne branche necro-0953 est dans main, le gate -Phase Essay le dit)

Pré-vol (2026-12-02 19:50, agent RECETTE-1950, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Haldir, branche integ-152, main f8a7e39b, sans C++) : `preflight.ps1 legions_necro_curse -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir` PASS (22 s, 3 PNG, audit Sanity passé, aucun HUD qui se recouvre).
PNG OUVERTS et vus (C:\Users\baudo\Documents\HeroesOfLiberty-Haldir\Saved_Tests\Screenshots\WindowsEditor\HOL\) :
- legions_necro_curse_before.png : le Nécromancien (silhouette bleue au centre, anneau de sélection blanc) avec 2 Lanciers rouges collés à lui ; le bloc du bas dit « Nécromancien », Points de vie 70 / 70 ; la case X de la 3e rangée porte « Malédiction », active (texte clair).
- legions_necro_curse_cast.png : après la touche X, le Nécromancien est toujours sélectionné ; la case X est devenue sombre et porte « Malédiction » puis « 40 s » dessous (la recharge démarre à 40 s). Rien de visible au sol.
- legions_necro_curse_cooldown.png : la case X est grisée et affiche « Malédiction » puis « 39 s » (le décompte descend) ; PV du Nécromancien 58 / 70 (les 2 Lanciers le frappent pendant le scénario).
Ce qui ne se voit pas : le ralentissement / malus de 8 s sur les ennemis maudits (aucun effet visuel ni icône : Placeholders.txt) ; pour le juger, il faudrait un scénario qui montre la vitesse ou les dégâts des Lanciers pendant 8 s : il n'existe pas (à écrire).
Écart du journal de lancement (vu en passant, non bloquant) : le journal du scénario imprime des lignes `Angelscript: Warning:` autour de `Script/Factions/HOLNecroTowerRules.as (35:2) CurseStrength(bool, int, int)` ; le pré-vol ne les compte pas (il ne filtre que les lignes LogHOL).
NON VÉRIFIÉ : le rejeu est masqué, l'agent n'a rien touché à la main ; l'effet réel de la Malédiction sur les Lanciers (8 s) n'est pas observé ; une 2e touche X pendant la recharge (la note 3 du scénario dit qu'elle ne relance rien) n'est pas jouée par le scénario.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Haldir\Tools\Scenarios\play.ps1 legions_necro_curse -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir`
Durée : environ 1 min. Regarder : la grille en bas à droite, case X (3e rangée, 2e colonne) : « Malédiction » active, puis grisée avec le décompte 40 s, 39 s... Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Reponse: BUG: à part le cooldown, rien ne se passe, même pas de ralentissement (utilisateur, 2026-12-02 ~20:15, main f8a7e39b) ; tâche prio:2 dans Docs\GDD\Factions\LegionsNoires\Necromancien.md ; la fiche reste