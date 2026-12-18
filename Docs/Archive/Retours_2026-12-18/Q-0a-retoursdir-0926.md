# [A TRANCHER] Doute du nettoyage du dossier Retours\ (0a-RETOURSDIR-0926, 2026-12-15 09:2x)

Contexte : seance AUTONOME, aucune question posee. Releve du dossier : 29 fichiers (4 BUG, 13 E, 9 Q dont cette fiche non comptee, LISEZ-MOI, ESSAIS-A-JOUER). Aucune ligne `Reponse:` nouvelle depuis le 2026-12-13 12:04 (Q-forum-final provisoire) ; les 7 Q du 2026-12-13 (CLOTURE-1705) n'ont pas de `Reponse:` ; aucune fiche close ou repondue : rien archive, D954 respecte, aucun doute deja tranche repose.

Doute NOUVEAU (1 ligne) : `Retours\BUG-forum_garrison-fleches.md` (et la tache `[ ] {prio:1}` de `Docs\GDD\Systemes\06_ConstructionEtBase\GarnisonEtTirDesTours.md` L51, et `Auto_Journey_File.md` L11) reste ouverte, alors que le correctif `8caeef041` (SAURON-1355, 2026-12-12 14:01, « the arrows of a building volley fly on their own lanes (4 arrows were drawn as one) », HOLArrowSubsystem.cpp) est dans main : le Forum tirait bien 1 + 3 fleches, mais les 4 etaient dessinees sur la meme ligne. Aucun rejeu de `forum_garrison` par toi depuis (E-forum_garrison est `OK SAUF BUG`).

Option A (defaut) : la fiche BUG, E-forum_garrison et la tache prio:1 restent en place jusqu'a ton rejeu de `forum_garrison`.
Option B : tu reponds ici « corrige » (ou « encore 1 fleche ») ; le prochain 0a archive BUG-forum_garrison-fleches.md et E-forum_garrison.md dans Docs\Archive\Retours_<date>\ si corrige, et la tache prio:1 est cochee par la session qui l'a reprise.

Reponse (utilisateur, 2026-12-18 11:5x) : A = BUG-forum_garrison-fleches reste ouvert jusqu au rejeu de forum_garrison par l utilisateur ; E-forum_garrison et la tache prio:1 restent en place. Decision D1075 (Docs/GDD/Systemes/06_ConstructionEtBase/GarnisonEtTirDesTours.md).
