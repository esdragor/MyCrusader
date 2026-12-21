# REPONSES-1755 : reponse de l utilisateur sur sites_gesture (apres la cloture de l Auto_Journey du 2026-12-21)

Sans C++, aucun push, aucun message a une autre session, aucun stray_processes -Stop. Entree : sites_gesture rejoue par l utilisateur a 17:5x sur le worktree Celeborn (bug-sites-1620) sans toucher souris ni clavier : OK. Conclusion : pas de bug du jeu ; la selection videe venait du clic de l utilisateur, demande a tort par la fiche E (Fais Ctrl+A puis clic droit alors que le script fait les deux seul).

## 1. Texte d essai corrige
- Fiche E : Retours\E-sites_gesture.md (titre, etape 2 : Ne touche ni souris ni clavier, ligne Reponse), puis archivee.
- Scenario : Tools\Scenarios\sites_gesture.txt, ligne `note 1.` : « Ne touche ni souris ni clavier : le script selectionne (Ctrl+A) et donne l ordre (clic droit) seul ». Seule ligne de Tools\Scenarios\sites_gesture.* qui demandait un geste (le .look et le .json n en demandent aucun).
- Fichier de Tools\Scenarios : corrige dans une branche du worktree libre Faramir (sites-note-1755, commit 56699d482), fusionnee --no-ff dans main (3095b087c, avance rapide de main en place dans la copie principale), branche supprimee, Faramir remis sur faramir-0955 = main. Sans C++, rien de pousse.

## 2. OK enregistre
- Docs\GDD\Systemes\08_Carte.md par edit_line.ps1 : Journal (ligne REPONSES-1755), tache {prio:2 wt:Celeborn} cochee [x] avec la cause, ligne d Avancement sur la branche gardee.
- git mv (rien supprime) vers Docs\Archive\Retours_2026-12-21\ : E-sites_gesture.md (titre [REPONDU OK ...], Reponse: OK) et BUG-sites_gesture-timeout.md (titre [REPONDU OK ... CLOS], section CLOS).
- Retours\ESSAIS-A-JOUER.md : ligne CLOTURE-1655 remplacee par REPONSES-1755 (aucun essai a rejouer), item 3 marque REPONDU OK, ARCHIVE.
- Auto_Journey_Retours.md : ligne Mise a jour 18:3x en en-tete, ligne [REPONDU] des 6 essais completee.
- Auto_Journey_Jour.md : une ligne REPONSES-1755 sous ## Agents du 2026-12-21 (agents_table -Add).

## 3. Branche bug-sites-1620
Non fusionnee (instrumentation C++ hol.Select.TraceClear, c30553243). Notee dans 08_Carte.md (Avancement, tache, Journal) comme « GARDEE, NON FUSIONNEE, utile si le cas revient ». IN_USE.txt du worktree Celeborn remis a `libre : ...` (fichier ignore par git, CPP: non).

## Constats
- Le worktree Celeborn n a pas ete touche hors IN_USE.txt.
- Placeholders.txt : aucun provisoire ajoute ni remplace.

NON VERIFIE : aucun rejeu du scenario apres la correction du texte (seule la note affichee change ; pas de preflight lance).
