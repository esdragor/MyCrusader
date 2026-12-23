# 13.7 Reliquaire *(D186)*

[GDD](../../../../GDD.md) > [Templiers](../Templiers.md) > Reliquaire

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI seulement ; les autres documents n'ont qu'un lien.

## Règle

  - ***Reliquaire*** *(décision D186)* : **unité fixe du palier 3, hors commanderies**, débloquée automatiquement (D180) pour tous les Templiers. Char processionnel **unique, lent et cher**, portant une relique (une relique de l'Ordre, **pas la Vraie Croix**, *précision de l'utilisateur*).
    - **Effet :** les alliés proches gagnent **de l'armure** et **~+25 % de dégâts aux bâtiments et aux murs**. Pas de moral : il reste au Porte-gonfanon (distinction).
    - **Procession :** s'il accompagne une croisade, celle-ci marche un peu plus lentement mais son **délai est allongé** (~+20 %) : cibles lointaines ou fortifiées.
    - **Non réparable** *(nuance de l'utilisateur)* : ses PV perdus ne reviennent pas (ni frères convers, ni Frère maçon, ni soins). Détruit, il peut être reconstruit après un long délai ; **sa perte n'applique pas *Désillusion*** *(nuance de l'utilisateur)*.
    - Contre-jeu : l'abattre (lent, visible, chaque dégât compte). Rôle : surtout **finir**, chaque commanderie l'utilise à sa manière.

## Avancement
- FARAMIR-0900 (2026-12-23 09:0x, faramir-v6-0800 67151ed28, sans C++) : section « Valeurs actuelles (lues dans le code) » ecrite dans la branche : le Reliquaire n'existe pas en partie (aucune unite, aucune regle) ; seul le delai de croisade existe (cvar hol.Crusade.DelaySeconds, 300 s), sans bonus ; reste : valeurs a fixer (prix, PV, rayon), lot C++ du branchement ; a integrer

## Tâches
- [ ] {prio:341 wt:libre} (C++, Templiers, D186, FARAMIR-0900 2026-12-23) Lot C++ du Reliquaire, APRES decision des valeurs (prix, PV, vitesse, rayon, armure) : unite + ligne de donnees, +20 % de delai de croisade dans BeginCrusade, +25 % de degats aux batiments, refus de reparation, perte sans Desillusion.

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-23 09:0x FARAMIR-0900 (faramir-v6-0800 67151ed28, docs, sans C++, rouge sans objet) : chapitre non commence choisi = Reliquaire.md (domaine pris dans Domaines_pris.md 08:58 ; GrandMaitre et FrereConvers ecartes : Retours E-lay_brother_name en attente / chapitre trop long pour 30 min). Constat : aucune unite ni regle du Reliquaire ; seul hol.Crusade.DelaySeconds (HOLCrusadeSubsystem.cpp:134-141, 564) existe, delai uniforme. Reste : A valider (4 points), lot C++ prio:341.
