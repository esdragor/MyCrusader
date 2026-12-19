# [À RÉPONDRE] Q-0a-jour-1925 : trois passages de Auto_Journey_Jour.md gardés par doute (D954)

Contexte : le nettoyage 0a-JOUR-1925 (2026-12-18 19:3x) a archivé ce qui se vérifie par git ou par une réponse enregistrée ; trois passages restent dans `Auto_Journey_Jour.md` parce que la vérification ne les ferme pas. Rien n'a été supprimé : l'archive est `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-18_1925_archive.md`.

## Q1 : ligne `integ-199` de « Syntheses d'integration » (sha ba0f486)
`git merge-base --is-ancestor ba0f486 main` dit NON (les 10 autres syntheses : OUI). Peut-être un sha réécrit, peut-être une intégration jamais fusionnée.
- A (défaut codé) : garder la ligne, une séance neuve vérifie `git log --all --grep integ-199`.
- B : archiver la ligne comme les 10 autres.
- C : Autre.
Recommandation : A.

## Q2 : puce « ROUGES » du bilan du 2026-12-10 (branches integfix-2050 8e2268f32 et wallslots-1520 437cab08e)
Ces deux branches ne sont pas dans main (`integfix-2050` a 8 commits hors main ; `wallslots-1520` est notée « écartée »). Les autres branches de la puce (legions-int-2206, walls-1520) sont dans main.
- A (défaut codé) : garder la puce.
- B : archiver la puce, `integfix-2050` (cartes ElDorado / Fords Small à relire) reprise par une ligne de la file.
- C : Autre.
Recommandation : A.

## Q3 : essai `cloche` (prio:2, « ni scénario ni fiche »)
Les 3 autres essais du bilan du 2026-12-13 sont répondus ou archivés ; `cloche` n'a toujours ni scénario ni fiche. Le texte est gardé dans les deux fichiers.
- A (défaut codé) : garder la mention.
- B : la retirer (la tâche prio:2 de la file suffit).
- C : Autre.
Recommandation : B.

Reponse (utilisateur, 2026-12-19 09:33, par l'interface de choix) : Q1 = « A : garder et verifier (Recommande) », Q2 = « A : garder la puce (Recommande) », Q3 = « B : retirer la mention (Recommande) ». Decision D1084 (Docs/Sujets/OutilsEtProcessus.md) ; tache prio:40 de verification d'integ-199 ecrite ; mention de cloche archivee (Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-19_0933_archive.md) ; aucun code (REPONSES-0933).
