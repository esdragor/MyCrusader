# [À ESSAYER] E-faction_aim_free : viser la Lumière sacrée à la souris, près des soldats blessés (le lancer soigne) puis très loin (refusé en silence)

STATUT : VU À L'ÉCRAN
GESTE: réel
SON: non entendu
branches: ai-tower-replay-1127m

Prévol (2026-11-27 18:12, agent GLORFINDEL-1127m3, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel, main 8e3350d) : `preflight.ps1 faction_aim_free -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel` PASS (63 s, 4 PNG ; les Hommes d'armes naissent en (-17284, ±360) faute de navmesh au point visé, le scénario cadre la caméra dessus : hol.Camera.FocusNear -884 0, journal « Camera near: (-17284 », avant le clic au centre 533,300). Rouge vu avant : adaa87e (clic 533,300 sans recadrage : step 67 « slot gauge 8 » en timeout, Honneur 75). Vert : 24c1022.
PNG OUVERTS et vus :
- faction_aim_free_ready : forum de l'Aube, 5 Hommes d'armes et le héros devant lui, panneau « 100 / 100, Lumière sacrée : coût 25, prêt », « PV 180 / 450 » ; panneau du scénario « en préparation »
- faction_aim_free_aim : pendant la visée, cercle de visée de 6 m VERT sous le curseur, devant les soldats, cercle blanc de portée autour du héros
- faction_aim_free_aim_far : curseur à droite, cercle de 6 m ORANGE (hors portée), cercle blanc de portée ; pas de zone dorée
- faction_aim_free_after : double cercle DORÉ centré sur les soldats, jauge « 85 / 100 », « recharge 18 s », PV du héros « 245 / 450 » (remontés de 180)
NON VÉRIFIÉ : le son ; la visée libre à la main de l'utilisateur (les rounds 1 à 3 par waitkey n'ont tourné qu'en auto) ; les barres de vie des 5 soldats ne se lisent pas à cette taille (seule la barre du héros le montre).

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Haldir\Tools\Scenarios\play.ps1 faction_aim_free -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir`
Durée : environ 3 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Reponse: OK (2026-11-28, joué par l'utilisateur)
