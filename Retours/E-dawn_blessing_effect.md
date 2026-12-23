# [LOGIQUE SEULEMENT] E-dawn_blessing_effect : la Benediction des armes de l'Aube fait frapper le Hallebardier plus fort sur un Zombie (Profane) : 8 -> 9.6

STATUT : LOGIQUE SEULEMENT   (le coup chiffre n'est qu'au journal ; a l'ecran on voit la melee et le bandeau "Recherche terminee")
GESTE: interne      (hol.Cheat.Technology BlessingOfArms, hol.Units.SpawnHere)
SON: non entendu   (-nosound)
branches: aucune   (main d24a5e022 ; branche arwen-v5-0125 = main + les scenarios, commit 053ac0a8b)

Pre-vol (2026-12-23 01:5x, agent ARWEN-0130, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Arwen, main d24a5e022) : `preflight.ps1 dawn_blessing_effect` PASS (40 s, 2 PNG), rejoue deux fois : memes valeurs.
PNG OUVERTS et vus :
- dawn_blessing_wave1 : 4 Hallebardiers bleus en bas, 6 Zombies rouges en haut (pas encore au contact), texte "Vague 1, SANS Benediction" ; la melee n'est pas encore engagee a ce cliche.
- dawn_blessing_wave2 : melee bleus/rouges au centre, bandeau "Recherche terminee" en haut a droite, note 2 "Benediction des armes acquise".
Journal (hol.Combat.LogHits) : Hallebardier -> Zombie = 8 (13 coups, vague 1) puis 9.6 (36 coups, vague 2) : +20 %, comme le tableau de Technologies.csv (BlessingOfArms, 20).
Hallebardes trempees (meme sequence, scenario ephemere ecrase par celui-ci) : Hallebardier -> Homme d'armes 12 (3 coups) puis 12.8 (42 coups) : +0.8 seulement (voir le rapport, RESTE).
NON VERIFIE : le Chevalier vertueux (autre beneficiaire) ; l'effet Benediction + Hallebardes sur un Guerrier damne (cumul +30 %) ; un combat joue a la souris ; le son.

Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 dawn_blessing_effect -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
Duree : environ 1 min. Reponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
RECETTE ARWEN-0900 (2026-12-23 09:01, worktree Arwen, main c2ed2d631) : preflight dawn_blessing_effect PASS puis play.ps1 dawn_blessing_effect -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen ; journal preflight : Halberdier hits Zombie for 8 (16 coups avant) puis for 9.6 (35 coups apres), Sanity OK 401 steps ; PNG dawn_blessing_wave1 (UN seul Hallebardier bleu distinct visible en bas, les 4 sont superposes : Population 7 / 110 ; groupe de Zombies rouges superposes en haut, note 1 Vague 1 SANS Benediction) et wave2 (melee bleus/rouges, bandeau Recherche terminee, note 2 Benediction acquise, Population 11 / 110) OUVERTS ; les unites se superposent au depart (lisibilite a l image faible) ; LOGIQUE SEULEMENT (coup chiffre au journal, geste interne).
