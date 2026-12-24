# [RÉPONDU 2026-12-24] Veterance des croises : combien rapporte chaque croise en surplus ?

Auteur : GALADRIEL-0235a (prio:26, D140). Branche galadriel-v13-0225.

## Contexte
D140 : au-dela de l'enveloppe (10 par commanderie), le surplus des bonus (citadelles, Precheur, gloire) devient de la VETERANCE.
`HOLCrusadeRules::Compose` le calculait (`Veterans`) mais rien ne le lisait : les croises naissaient tous identiques. Le surplus est maintenant
lu a la naissance : chaque veteran ajoute N % d'attaque ET de PV a tous les croises de l'appel, par le NIVEAU de combat existant (+8 % par niveau,
`HOLHeroXP::GetStatPercent`, plafond niveau 6 = +40 %).

## Valeur codee (defaut) : 0 = aucun effet, rien n'est retire au joueur
Cvar `hol.Crusade.VeteranHealthPercent` (script, `HOLRpcPlayer.as`) = pourcentage par veteran, defaut **0** (ancien comportement).
Regle : `HOLCrusadeRules::VeteranLevel(Veterans, PercentPerVeteran)` = 1 + (Veterans x Pourcent) / 8, plafonne a 6.
(La cvar `hol.Crusade.VeteranAttackPercent` demandee a part n'existe pas : attaque et PV suivent le meme niveau, voir option C.)

## Options
- **A (recommandee) : 4 % par veteran.** Exemple : 3 veterans = +12 % = niveau 2 ; 8 veterans = +32 % = niveau 5. Le surplus pese sans doubler la colonne.
- **B : 8 % par veteran.** 3 veterans = niveau 4 (+24 %) ; plafond (niveau 6) des 5 veterans. Veterance forte, citadelles tres rentables en fin de partie.
- **C : PV et attaque reglables separement** (deux cvars `VeteranHealthPercent` et `VeteranAttackPercent`). Demande un champ de bonus par unite dans le
  fragment d'etat (C++ de simulation, empreinte du pas, replication) : plus lourd, a faire seulement si PV et attaque doivent diverger.
- **Autre** : une valeur a toi.

## Recommandation
A. Reste a 0 tant que tu n'as pas repondu (la veterance est inerte).
Réponse (utilisateur, 2026-12-24, REPONSES-1020) : A (Recommandé) : 4 % par vétéran ; le défaut de `hol.Crusade.VeteranHealthPercent` passe de 0 à 4 (branche galadriel-v13-0225, non intégrée). Décision D1122 (`Docs\GDD\Factions\Templiers\AppelDeCroisade.md`), tâche prio:19 (travail). Fiche archivée dans `Docs\Archive\Retours_2026-12-24\`.
