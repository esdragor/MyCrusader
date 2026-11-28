# [À RÉPONDRE] Légions : temps de levée du Nécromancien, 3 s dans le code, 4 s dans D933

Contexte : D933 (Tour des nécromanciens : levée -25 %, « 4 s -> 3 s ») suppose une levée de base de 4 s. Le code a une canalisation de base de 3 s
(`Script\Factions\HOLRaiseRules.as:16`, `DefaultChannelSeconds()`, LQ-10, « Levée prompte » = 0 s) ; avec la Tour à -25 % (`HOLLegionsValues::TowerRaisePercentFaster`,
valeur 25 écrite par GALADRIEL-1128b) la levée dure donc 2,25 s, pas 3 s. Les tests `Test_LegionsTowerValues` assertent les deux cas (sans Tour, avec Tour).

Question : quelle est la durée de base de la levée ?

- **A. Base 3 s (LQ-10 gardé), Tour -25 % = 2,25 s.** Aucun changement de code. Le joueur voit une levée de 3 s, 2,25 s avec la Tour ; D933 « 4 s -> 3 s » est lu comme un exemple, pas comme une valeur.
- **B. Base 4 s, Tour -25 % = 3 s (chiffres de D933 pris au mot).** `DefaultChannelSeconds()` passe à 4,0 et les deux chiffres des tests suivent (une ligne + deux assertions). Le joueur lève plus lentement partout ; la Tour redonne les 3 s d'aujourd'hui, donc la Tour devient presque obligatoire pour garder le rythme actuel.
- **C. Base 3 s, la Tour retire 1 s (2 s).** Le pourcentage de la Tour passe de 25 à 33 (`TowerRaisePercentFaster`). Le gain de la Tour est plus grand que D933 ne le dit, la Levée prompte (0 s) reste inchangée.
- **Autre :** à préciser.

Recommandation : **B**, D933 est la décision la plus récente et donne les deux nombres (4 s puis 3 s) ; LQ-10 (3 s) date d'avant la Tour. Si le rythme actuel du Nécromancien te plaît, **A** ne coûte rien.

Valeur par défaut codée : **A** (3 s de base, 2,25 s avec la Tour). Un seul réglage à changer : `HOLRaiseRules::DefaultChannelSeconds()` (`Script\Factions\HOLRaiseRules.as:16`) pour B, `legions.tower.raise_percent_faster` (`Script\Factions\HOLLegionsValues.as`, ligne du registre `Tools\Data\ValueSheet.csv`) pour C.

Auteur : GALADRIEL-1128c (2026-11-28).
Reponse: A (2026-11-28 12:4x : base 3 s, 2,25 s avec la Tour ; rien a changer ; reporte en D937 du GDD)
