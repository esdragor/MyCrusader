# [RÉPONDU 2026-12-01, D964] Malédiction du Nécromancien : le ralentissement (GALADRIEL-1106, D951)

Contexte : D951 demande « les deux malédictions (affaiblissement d'attaque, ralentissement) » ; l'affaiblissement est dans main (`Effects.csv` `NecroticCurse`, -20 %, 8 s, 8 m, recharge 40 s) mais aucun texte ne dit la valeur du ralentissement, ni s'il ralentit la MARCHE ou la CADENCE d'attaque, ni s'il part du même lancer.
Constat du code : la marche ralentie est du C++ (le Sceau de lumière lit `HOLZoneEffect::LightSealSlowPercent` = 40, et `HOLUnitOrderProcessor.cpp` calcule la vitesse) ; la cadence d'attaque est déjà un levier de données (`Rate` de la ligne d'effet, comme la rage du Guerrier damné +25 %), donc sans C++.

## Q1 : que ralentit la malédiction, et de combien ?
- A (recommandée) : la MARCHE, -30 % pendant 8 s, dans la même zone de 8 m que l'affaiblissement. Les ennemis maudits se font rattraper ou fuient moins bien : c'est le rôle d'un soutien. Demande un correctif C++ (un levier de vitesse lu par `HOLUnitOrderProcessor.cpp`, lot C++ de la séance).
- B : la CADENCE d'attaque, -25 % pendant 8 s (`Rate` -25 sur la ligne `NecroticCurse`, données seules, sans build). Les ennemis frappent moins vite mais courent aussi vite : ce n'est pas un « ralentissement » au sens du Sceau de lumière.
- C : les deux (marche -30 % et cadence -25 %) : le plus fort, à régler en test de partie.
- Autre : à préciser.

## Q2 : un seul lancer ou deux boutons ?
- A (recommandée) : UN lancer (case F) pose l'affaiblissement ET le ralentissement ; une seule recharge de 40 s.
- B : deux malédictions distinctes (deux cases, deux recharges de 40 s), lues dans `UnitAbilities.csv` (une ligne chacune) ; le joueur choisit lequel des deux effets il pose.
- Autre : à préciser.

Recommandation : Q1 = A, Q2 = A.
Valeur par défaut codée : AUCUNE à ce jour (rien n'est écrit : le ralentissement reste absent, l'affaiblissement seul est lancé) ; dès la réponse, la valeur s'écrit en UNE ligne de `Effects.csv` (`Dealt` / `Rate` de `NecroticCurse`, ou une ligne `NecroticSlow`) avec son test rouge d'abord.

Défaut retenu à la clôture (BILAN-1220, 2026-12-01, NON codé, rien n'est écrit dans le jeu) : Q1 = A, Q2 = A tant que tu ne réponds pas ; le code les appliquera en UNE ligne de `Effects.csv` plus le levier de vitesse du lot C++, avec test rouge d'abord.

Réponse (2026-12-01, REPONSES-1240) : « Q-necro-ralentissement-1106 : comme recommandé » = **Q1 A** (MARCHE -30 % pendant 8 s, même zone de 8 m ; levier de vitesse C++ lu par `HOLUnitOrderProcessor.cpp`, lot C++) et **Q2 A** (UN lancer, case F, pose les deux effets, une seule recharge de 40 s). Enregistré : GDD D964 ; lignes `[ ]` en tête de `Auto_Journey_File.md` ; rien n'est codé.
