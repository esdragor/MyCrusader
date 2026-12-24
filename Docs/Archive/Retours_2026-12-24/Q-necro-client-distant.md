# [RÉPONDU 2026-12-24] Levée des cadavres : comment le client distant retire-t-il le modèle du corps ? (HALDIR-0235a, D1029, prio:6)

Contexte : en solo / hôte le corps du Lancier disparaît à la levée (PNG `legions_necro_raise_done` vus, 2026-12-24 02:35 : plus de silhouette rouge, population 7 -> 8). Pour un client distant, `UHOLUnitSubsystem::TakeDeath` (serveur, `HOLUnitSubsystem.cpp:~948-967`) remplit `BodiesTaken` sur le SERVEUR ; la réception cliente (`HOLUnitReceptionSubsystem.cpp:349-354`, `ReadSlots`) vide SA propre liste, qui reste vide : le client distant garde donc le corps couché ses 30 s (déduit du code, NON rejoué en réseau).

Options :
- **A (défaut codé : rien de neuf)** : on laisse le corps 30 s chez le client distant ; aucun C++ ; le joueur distant voit un Squelette apparaître à côté d'un cadavre encore couché, qui s'efface au bout de 30 s.
- **B** : un petit évènement répliqué (emplacement + propriétaire du corps pris) envoyé aux clients à la levée, qui appellent `HOLCorpse::TakeNearest` ; C++ + test réseau, dans le lot réseau de la séance ; le joueur distant voit la même chose que l'hôte.
- **C** : retirer le corps par la réplication des cadavres elle-même (le serveur supprime l'entrée du corps du relevé répliqué, le client suit) ; plus propre, plus gros chantier réseau.
- **Autre** : à dire.

Recommandation : B (petit, couvre le seul trou restant ; C si le lot réseau reprend déjà la réplication des corps).
Valeur par défaut codée : A (rien ne change).
Réponse (utilisateur, 2026-12-24, REPONSES-1020) : B (Recommandé) : petit évènement répliqué (emplacement + propriétaire) à la levée, les clients appellent `HOLCorpse::TakeNearest` ; C++ + test réseau. Décision D1123 (`Docs\GDD\Factions\LegionsNoires\Necromancien.md`), tâche prio:7 (travail). Fiche archivée dans `Docs\Archive\Retours_2026-12-24\`.
