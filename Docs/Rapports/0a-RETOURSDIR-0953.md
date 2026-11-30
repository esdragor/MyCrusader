# 0a-RETOURSDIR-0953 (Auto_Journey, 2026-11-30 09:53, bloc : dossier Retours\)

Resultat : RIEN ARCHIVE (meme conclusion que 0a-RETOURSDIR-1435). Retours\ : 43 fichiers avant, 44 apres (ajout de `Q-0a-retoursdir-0953.md`, le delta des doutes). Aucun `git mv`, aucune suppression.

Methode : lecture de toutes les lignes `Reponse` / `Réponse` des 43 fichiers (Select-String), des 3 dernieres lignes de chaque fiche Q, de l'historique git du dossier depuis 14:00 le 11-29, puis `git grep -F` de chaque nom de fiche hors Retours\, Docs\Archive\ et Docs\Rapports\ (controle des chemins attendus). Critere : archiver seulement une fiche repondue ET traitee.

## Fiches archivees
Aucune.

## Fiches ouvertes (toutes gardees)
- Essais E-* (12) : E-ai_knight_defi, E-art_editor_menus, E-art_gallery, E-art_icon, E-art_lab, E-crusade_call, E-gather_follow, E-legions_warrior, E-necro_curse, E-playtest_hero_army, E-specialization_slot_templars, E-wall_fine_block, E-wall_fine_ghost, E-wall_gate_replace : essai non joue (aucune Reponse) ; E-deploy : Reponse BUG traitee mais rejeu OK non donne. (14 fiches E au total avec E-deploy.)
- BUG-* (3) : BUG-ai_peasant-spin (correctif 17e7722 dans main, le rejeu Sanity de GALADRIEL-1126m2 montre un vrai bug restant #19, C++ au lot : EtapeDefini.md l.1408), BUG-melee-spin-sanity, BUG-playtest_hero_army-spin (D641, le jeu garde le defaut).
- Q-* de fond (14), toutes sans Reponse, defaut code applique : Q-altar-cadavres-0932e, Q-aube-batiments-valeurs-1435d, Q-aube-ia-defi-1435a, Q-aube-renforts-valeurs-0932e, Q-aube-valeurs-1329d, Q-crusade-bouton-grille, Q-curses-0932f, Q-curses-1435b, Q-gate-refund-arrondi (defaut A deja dans main : b87e7a3, mais pas de Reponse), Q-preacher-voie-foi-1329b, Q-voies-effets-valeurs-1329c, Q-wall-smooth-default, Q-retours-doutes-1126m, Q-file-reste-1127m.
- Q-0a-* (doutes de nettoyages, 12) : Q-0a-file-0932, Q-0a-file-1128, Q-0a-file-1329, Q-0a-FILE-1435, Q-0a-jour-0932, Q-0a-jour-1329, Q-0a-JOUR-1435, Q-0a-proc-0932, Q-0a-PROC-1435, Q-0a-retoursdir-0932, Q-0a-retoursdir-1435, Q-0a-retoursdir-0953 : aucune Reponse.
- LISEZ-MOI.md, ESSAIS-A-JOUER.md : index (dates du 2026-11-26, perimes), hors perimetre d'archivage, non touches.
- Aucun script ni fichier vivant ne pouvait bloquer un deplacement : le controle montre que quasi toutes les fiches sont citees par des fichiers vivants (Auto_Journey_Retours.md, EtapeDefini.md, *InProgress.md, scripts .as / .cpp pour E-deploy, BUG-ai_peasant-spin, Q-curses-0932f...). Sans archivage, rien a corriger.

## Reponses non traitees (citees mot pour mot)
Une seule `Reponse:` non vide dans tout le dossier, deja traitee (D939) :
- `Retours\E-deploy.md` l.23 : « Reponse: BUG: quand tu demontes alors que tu as une cible, il va se rendre a cette cible en deplacement au lieu de clear l ancien ordre (RETOURS-1128s, session principale, 2026-11-28 21:1x, main 7ab5ebc) ; GDD D939 ; ligne [ ] en tete de Auto_Journey_File.md ; fiche gardee jusqu au rejeu apres correctif ; aucune remarque sur le reste (montage, marche puis montage, clic sur la Maison, deploy_far_*) ». Le correctif 0809932 est dans main, rejeu ARWEN-0932c VU A L'ECRAN ; attend l'OK du rejeu. Ne touche pas le socle des factions.
Lignes `Reponse:` / `Réponse :` VIDES (rien a traiter) : Q-0a-file-1128.md l.16, Q-0a-jour-0932.md l.13, Q-0a-jour-1329.md l.12, Q-0a-JOUR-1435.md l.15, Q-0a-retoursdir-0932.md l.11, Q-0a-retoursdir-1435.md l.24, Q-file-reste-1127m.md l.14, Q-0a-retoursdir-0953.md (la mienne). Aucune autre fiche n'a de ligne Reponse.
Socle des factions : aucune reponse a traiter ne le touche. Les questions ouvertes qui le touchent (sans Reponse) : Q-aube-*, Q-curses-*, Q-preacher-voie-foi-1329b, Q-voies-effets-valeurs-1329c, Q-altar-cadavres-0932e, Q-crusade-bouton-grille.

## Doutes
1. Doublons probables gardes : Q-0a-file-0932 / 1329, Q-0a-jour-0932 / 1329, Q-0a-retoursdir-0932 / 1435 / 0953 (meme contenu, pas de Reponse : « douteux = reste »). Proposition : les archiver dans Docs\Archive\Retours_2026-11-30\ sur ton mot.
2. E-art_gallery / icon / lab : VU A L'ECRAN depuis 11-26, jamais joues par l'utilisateur ; E-wall_fine_ghost a refaire avant d'etre donne.
3. Q-gate-refund-arrondi : defaut A dans main, mais sans Reponse, donc non archivee.
4. LISEZ-MOI.md et ESSAIS-A-JOUER.md perimes (hors perimetre).
Detail : `Retours\Q-0a-retoursdir-0953.md`.

APPELS_DECLARES: 9 (arret a 30)
HEURE_DEBUT: 09:53 ; HEURE_FIN: ~10:00 (arret dur 10:13)
COMMITS: 1 (Q-0a-retoursdir-0953.md + ce rapport, par nom) ; merge_main_fait: sans objet (copie principale, branche main)
QUESTIONS: Retours\Q-0a-retoursdir-0953.md, defaut = tout garder
NON VERIFIE: le contenu des fiches E au-dela de leur statut (jeu non rejoue) ; EtapeDefini.md non modifie (aucune avancee : rien archive).
PROCESSUS_DETACHES: aucun ; ANOMALIES_PROCESSUS: aucune