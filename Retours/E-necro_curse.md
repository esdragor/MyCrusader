# [LOGIQUE SEULEMENT] E-necro_curse : la malediction du Necromancien (malus de degats sur les ennemis proches), rien a jouer a la main tant que le bouton n'existe pas

STATUT : LOGIQUE SEULEMENT   (jamais liste prete : aucun scenario ni geste possible, voir ci-dessous)
GESTE: interne      (aucune case de grille ni touche pour la malediction : le seul chemin est le RPC `ServerCastUnitAbility` avec AbilityId 3 = NecroticCurse, Script\Net\HOLRpcPlayer.as:1174-1194 sur la branche ; aucune commande `hol.*` ne l'appelle)
SON: sans objet   (aucun son de malediction)
branches: legions-necro-1435

Pourquoi aucun scenario (ARWEN-1435c, 2026-11-29 15:2x, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel, branche legions-necro-1435 7f6d673) :
- le correctif existe en regle et en simulation : ligne `NecroticCurse` de `Tools\Data\Effects.csv` (malus Dealt -20 %, 8 s, 8 m, attenuable) et de `Tools\Data\UnitAbilities.csv` (recharge 40 s), `UHOLUnitSubsystem::CastNecroCurse` (+25 % avec la Tour), regle `Script\Units\HOLNecroCurse.as` (`Decide` : vivant + recharge), RPC `ServerCastUnitAbility` ;
- mais il n'y a PAS de bouton : aucune cellule de `Script\Player\HOLCommandGridRules.as` ne porte la malediction (Grep : aucune occurrence de Curse / NecroticCurse dans les regles de grille), pas de touche, pas de commande `hol.*` ; le journal de Galadriel le dit : RESTE = Tour technologie + etat par siege, Autel, bouton, icone, effet visuel (File:129). Un scenario qui appellerait le RPC a la main serait un geste interne : exactement ce que la regle L7-6 interdit de compter pret ;
- un Necromancien jouable n'est pas non plus pose par un scenario existant (les scenarios `legions_warrior*` posent le Guerrier damne, pas le Necromancien).

Ce qui prouve la regle, sans geste : tests de la branche (rouge `1c65ded` FHOLNecromancerCurseTest, `d88a104` HOLNecroCurse_Test.as ; la principale les voit au `quick_check -Parts tests`).

A rouvrir quand le bouton existe : scenario `legions_necro_curse` sur le modele de `legions_warrior.txt` (touche reelle `hol.UI.Key`, 2 Lanciers de l'Aube a 5 m, capture avant / pendant, waitlog « Necro curse »), puis fiche `[À ESSAYER]` avec GESTE: réel.

NON VÉRIFIÉ : rien n'a ete lance a l'ecran pour la malediction (pas de scenario) ; le build de Galadriel date de 14:53, avant les commits de regle 7f6d673 (15:10) : sans effet sur ce qui precede (la regle est du script), mais la liaison C++ n'a ete vue que par le build d'after_commit de Galadriel.

Commande : aucune. Reponse attendue de l'utilisateur : aucune pour l'instant.
Recette RECETTE-1435 (2026-11-29 17:2x, agent RECETTE-1435, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel, branche recette-1435 = main a173da7, binaire reconstruit 17:17 (build PASS 158 s, Get-StaleBinaryProblem vide)) : AUCUN scénario sur main (Tools\Scenarios\ : rien dont le nom contient necro). Fait nouveau : le bouton existe maintenant dans main (Script\Player\HOLCommandGridRules.as:57 GetNecroCurseCell, case F, et :237 `Context.bNecromancerUnit && Cell == GetNecroCurseCell()`, GALADRIEL-1435c, legions-necro-1435 DANS main) : la condition « a rouvrir quand le bouton existe » est remplie, il reste à écrire le scénario `legions_necro_curse` (touche réelle hol.UI.Key sur le modèle de legions_warrior.txt). Pas de preflight possible, pas de PNG, RESTE LOGIQUE SEULEMENT, aucune commande donnée.
