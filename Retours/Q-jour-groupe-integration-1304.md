# [À RÉPONDRE] Q-jour-groupe-integration-1304 : regrouper les lignes de l'Auto_Journey_Jour.md par intégration ?

Contexte : bilan du 2026-12-07 (axe 10, REPONSES-1640) : 7 h de séance = 229,8k tokens de la principale, dont une grosse part à relire des lignes du Jour (une par agent fini). `Tools\AutoJourney\watch_line.ps1` (SAURON-1304, prio:30) règle déjà le veilleur : UNE ligne `VEILLEUR RIEN` quand rien n'a changé. Reste le Jour, dont le format est un choix de l'utilisateur.

Options :
- A. Le tableau des agents garde une ligne par agent, mais une ligne de synthèse `INTEG-N : <agents> -> <sha main>, tests N/N` est ajoutée après chaque intégration ; la principale ne lit que les synthèses (les lignes par agent restent pour audit). Coût : une ligne de plus par intégration ; rien ne disparaît.
- B. Les lignes par agent d'une intégration passent dans `Docs\Archive\Jour_integ-N.md` dès l'intégration faite ; le Jour ne garde que la synthèse. Coût : moins de détail sous la main, `batch_report.ps1 -FromJour` ne retrouve plus les agents archivés (à adapter).
- C. Rien : on garde le Jour tel quel et on compte sur `watch_line.ps1` seul.
- Autre : à préciser.

Recommandation : A (rien ne se perd, la principale lit une ligne par intégration au lieu de N).

Valeur par défaut codée : C (aucune modification du Jour ; `watch_line.ps1` seul). Passer à A = écrire la ligne de synthèse dans `integrate.ps1` (une ligne à changer), sans toucher aux lignes existantes.
Etat 2026-12-09 (SAURON-1522) : l option A est deja ecrite en OPT-IN (Tools\AutoJourney\jour_synthese.ps1, teste, branche voies-cpp-1455) ; repondre A = l appeler apres chaque integration, rien d autre a coder.

Réponse : (à remplir : A, B, C ou Autre)
