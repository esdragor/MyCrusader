# [RÉPONDU 2026-12-24] Anneau « tenir la ruine » : garder ou retirer le filtre C++ de vision (SAURON-1925b, D353, D518)

Contexte : `HOLSelectionMarkers.cpp` (`UpdateForumRings`, commit a0855d992) cache l'anneau à qui n'a ni le forum, ni son tenant pour allié, ni la vision du forum. Mesuré le 2026-12-23 en 2 clients (suite `Tools\Tests\SAURON-1925b_seq.txt`) : le camp 1 voit le forum tomber (0 puis 129 bandes), le perd de vue (0 bande 20 ms après), **identique avec et sans le filtre** (mutation `bFiltered = false &&`). Cause : `HOLFogNetSubsystem` (groupes Iris par camp) retire l'acteur du forum du client dès que son camp ne le voit plus, donc `FindPrimaryForum` est nul et rien ne se dessine. Le filtre ne joue donc que là où l'acteur reste présent sans vision (hôte d'écoute, réplication non Iris), jamais en match dédié.
Découvert aussi : D353 dit « l'allié de celui qui rase voit l'anneau », mais sans vision du forum l'acteur n'arrive pas chez cet allié, donc son anneau ne se dessine pas non plus (non rejoué : il faut une partie en équipes).

Options :
- **A (défaut codé)** : garder le filtre tel quel (défense en profondeur, aucun effet visible en dédié, non testable par net_match).
- **B** : retirer le filtre (une seule source : le filtre réseau par camp) ; l'anneau suit alors seulement la réplication.
- **C** : garder le filtre et ajouter un test C++ de la logique (hors réseau) ; plus de code pour un cas sans effet en jeu.
- **Autre** : à dire.

Recommandation : B si le jeu n'a jamais d'hôte d'écoute, sinon A. Valeur par défaut : A (rien ne change).
Réponse (utilisateur, 2026-12-24, REPONSES-1020) : A (défaut codé) : garder le filtre tel quel ; aucun travail. Décision D1128 (`Docs\GDD\Systemes\14_VictoireModesEtMomentum.md`). Fiche archivée dans `Docs\Archive\Retours_2026-12-24\`.
