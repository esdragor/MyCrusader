# [À RÉPONDRE] Moisson : les cumuls n'existent nulle part, que doivent-ils donner et quel plafond ?

Contexte : la Grande Moisson (D36, D55) doit « porter la *Moisson* au maximum », mais le passif *Moisson* (« se renforce à chaque mort autour de lui, alliée ou ennemie, cumuls temporaires », SeigneurDamne.md:18) n'est écrit ni en C++ ni en script (SAURON-0830 : aucune occurrence de Moisson / cumul dans `Source\` ni `Script\` hors `HOLGreatHarvest*.as`) ; la fiche ne donne ni effet par cumul, ni plafond, ni durée. Sans cela « au maximum » n'a pas de sens et la Grande Moisson reste sans ce volet (zone, exécutions et soin marchent déjà).

Question 1 : que donne un cumul de *Moisson* ?
- A : un petit bonus de dégâts et de vitesse d'attaque du Seigneur (+3 % chacun par cumul) [défaut proposé, derrière `hol.DamnedLord.HarvestStackDamagePercent`].
- B : drain de vie seulement (le Seigneur regagne 1 % des dégâts infligés par cumul).
- C : armure seulement (la ligne « Carapace de chair » du talent en ajoute déjà une part).
- Autre : à préciser.
Conséquence en jeu : un Seigneur au milieu d'une bataille frappe plus fort (A), se soigne en frappant (B) ou encaisse mieux (C) ; la Grande Moisson l'amène tout de suite à ce palier.
Recommandation : A.

Question 2 : plafond et durée des cumuls ?
- A : plafond 10 cumuls, chaque cumul dure 20 s et se renouvelle à chaque mort [défaut proposé, `hol.DamnedLord.HarvestStackCap` = 10, `hol.DamnedLord.HarvestStackSeconds` = 20 ; « Faim insatiable » ajoute ~+2 au plafond, déjà dit par la fiche].
- B : plafond 5, durée 30 s (moins de montée, plus de tenue).
- C : plafond 15, durée 10 s (grosse montée, retombe vite).
- Autre : à préciser.
Recommandation : A.

Note de chaîne (brief_commun.md 3f) : l'effet sur le Seigneur (dégâts, cadence, drain, armure) demande probablement une liaison script vers les statistiques d'une unité Mass : à vérifier au premier .cpp (`HOLUnitScriptLibrary.cpp`) avant d'annoncer « sans C++ » ; le compteur de cumuls, lui, est du script pur. Rien n'est codé tant que la réponse manque.
Reponse (utilisateur, 2026-12-23, REPONSES-1026, réponse globale « tout comme recommandé sauf 7, je recommande de commencer le travail de faire une icone pour chaque et d'avoir le nom et les explications dans le hover de la case et le 12 qui est B ») : Q1 = A (recommandé), Q2 = A (recommandé). +3 % de dégâts et +3 % de vitesse d'attaque du Seigneur par cumul (`hol.DamnedLord.HarvestStackDamagePercent`) ; plafond 10, 20 s, renouvelé à chaque mort (`hol.DamnedLord.HarvestStackCap` 10, `hol.DamnedLord.HarvestStackSeconds` 20 ; « Faim insatiable » ~+2 au plafond) ; la Grande Moisson porte la Moisson au plafond. Rien n'est codé. Décision D1108 (Docs/GDD/Factions/LegionsNoires/SeigneurDamne.md) ; tâche SeigneurDamne.md prio:56 (compteur en script, liaison vers les stats de l'unité Mass à vérifier) (REPONSES-1026).
