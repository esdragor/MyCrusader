# [RÉPONDU 2026-11-30] Remboursement de la porte (D921) : arrondi par pièce (C++) ou sur le total (script) ?

Contexte : quand une porte retire des palisades, le crédit réel est calculé par le C++ (`HOLConstruction::GetPercentRefund`, via `HOLRpcBridge::OrderRemoveOwnBuildingRefund`) qui arrondit HAUT par ressource et PAR PIÈCE (5 Bois à 25 % = 2). La règle script `HOLWallLine::GateRefundOf` (HOLWallLineRules.as) arrondit BAS sur le TOTAL (6 pièces = 7 Bois). Le joueur reçoit donc 2 x pièces (ici 12), pas ce que la règle script annonce.

Options :
- A. Aligner le script sur le C++ : `GateRefundOf` = somme par pièce de l'arrondi haut (5 Bois a 25 % -> 2 par pièce). Le crédit réel et l'annonce concordent ; le joueur gagne un peu plus que 25 % sur les petits prix (40 % effectifs pour 5 Bois).
- B. Aligner le C++ sur le script (arrondi bas sur le total) : exact 25 %, mais touche `GetPercentRefund`, partagé avec les autres remboursements (annulation de chantier), donc lot C++ et risque de changer ces remboursements.
- C. Ne rien aligner : l'annonce (ligne de tuile, tests) diverge du crédit réel.
- Autre : à préciser.

Recommandation : A (la liaison C++ existe et sert déjà ailleurs ; seule la règle script change, sans C++).

Valeur par défaut codée : A de fait pour le crédit réel (c'est le C++ qui crédite) ; `hol.Wall.GateRefundPercent` = 25, `0` = ancien comportement (aucun remboursement). Alignement du script `GateRefundOf` : à faire dans un chantier suivant (aucun C++).

Reponse: A (par pièce) (2026-11-30 ; D953).
