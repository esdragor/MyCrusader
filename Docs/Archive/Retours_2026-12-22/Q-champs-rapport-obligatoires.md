# [À RÉPONDRE] Rapport d'agent : DIAGNOSTICS_AS et EDITS_REFUSES, champs obligatoires ou facultatifs pour batch_report.ps1 ? (FARAMIR-1145, prio:287)

Contexte : `agent_rules.md` (bloc « Rapport final ») porte maintenant 13 champs comptés par `batch_report.ps1` + deux champs d'usage hors compte, `DIAGNOSTICS_AS` (FARAMIR-1115) et `EDITS_REFUSES` (FARAMIR-1145). `batch_report.ps1` ne compte que les 13 premiers : un rapport sans ces deux champs reste « fini » (13/13).
Les agents déjà lancés avec l'ancien énoncé n'ont pas ces champs ; les rendre obligatoires les ferait afficher « 13/15 manque ... » à la relève tant qu'aucun énoncé neuf ne les demande.

## Question : `batch_report.ps1` doit-il exiger ces champs ?
- **A. Facultatifs (comportement actuel).** Un rapport aux 13 champs d'origine est « fini » ; les deux champs sont dans le bloc et dans l'énoncé, jamais bloquants. Conséquence : un agent qui les oublie n'est pas relevé comme incomplet ; la session principale ne voit l'oubli qu'en lisant le rapport.
- **B. Obligatoires (15/15).** `batch_report.ps1` compte 15 champs ; l'agent qui oublie `DIAGNOSTICS_AS` ou `EDITS_REFUSES` apparaît « 13/15 manque ... ». Conséquence : la relève de la vague en cours (agents lancés avant ce changement) affiche tous les rapports incomplets ; il faut le faire entre deux vagues.
- **C. DIAGNOSTICS_AS obligatoire seulement.** Consigne du 2026-11-20 (L19-2) donc plus ancienne, EDITS_REFUSES facultatif (14/14).
- **Autre.**

Recommandation : **A** pour la vague en cours, puis **B** à la vague suivante (changer le tableau `$fields` de `batch_report.ps1` et le nombre attendu de `batch_report_test.ps1` / `agent_rules_test.ps1`, une ligne chacun).
Valeur par défaut codée : **A** (facultatifs ; `batch_report.ps1` inchangé, gardé par `agent_rules_fields_test.ps1`).
Reponse (utilisateur, 2026-12-22, par l'interface de choix, REPONSES-2212) : « A maintenant, B à la vague suivante (Recommandé) ». Facultatifs pendant la vague en cours (`batch_report.ps1` inchangé) ; à la vague suivante, `DIAGNOSTICS_AS` et `EDITS_REFUSES` deviennent obligatoires (15/15 : tableau `$fields` de `batch_report.ps1`, nombre attendu de `batch_report_test.ps1` / `agent_rules_test.ps1`), à changer entre deux vagues. Aucun script changé par cette réponse. Décision D1096 (Docs/Sujets/OutilsEtProcessus.md) ; tâche OutilsEtProcessus.md prio:288 (REPONSES-2212).
