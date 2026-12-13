# [À RÉPONDRE : sous-question A+ seulement] Exempter aussi l'erreur LogMassRepresentation des types provisoires sans mesh ? (question principale répondue A le 2026-12-13, D1052)

Contexte : depuis b30227353 (2026-12-10, DA_Art vides pour les types provisoires), chaque scénario écrit `LogHOLSimulation: Warning: Unit type 'Abomination' has no mesh () : it stays invisible` (HOLUnitSubsystem.cpp:562) et la règle du pré-vol « aucune ligne LogHOL Warning » refusait tous les essais (fiches E-forum_garrison / E-secondary_garrison bloquées, FARAMIR-1320). Correctif livré par CELEBORN-1410 (branche preflight-mesh-1410, `Tools\Scenarios\PreflightWarnings.ps1`, test `preflight_warnings_test.ps1`).

Question : quelle politique pour ce cas ?
- A : exemption CIBLÉE dans l'outil (livrée) : seul « Unit type 'X' has no mesh » est toléré, et seulement pour un type X cité `(type X` dans `Placeholders.txt` ; une ligne WARN du pré-vol nomme l'exemption ; un type réel sans mesh reste un FAIL. Conséquence visible : les essais repassent le pré-vol, le joueur voit toujours l'unité provisoire invisible.
- B : un mesh provisoire dans chaque DA_Art vide (forme du moteur) : plus d'avertissement du tout, aucune exemption ; l'unité provisoire devient visible (mannequin). Travail de données, un lot de contenu. Cette option règle aussi l'erreur voisine (voir ci-dessous).
- C : autre (par exemple liste explicite de types dans un fichier de données plutôt que `Placeholders.txt`).
- Autre : à préciser.

Recommandation : A tout de suite (débloque les fiches), puis B quand les mannequins existent (A disparaît alors d'elle-même, aucune ligne à retirer).

Valeur par défaut codée : A. Une seule fonction à changer : `Get-PreflightBadLines` dans `Tools\Scenarios\PreflightWarnings.ps1` (la liste des types vient de `Placeholders.txt`).

RESTE À RÉPONDRE (sous-question A+, seule question encore ouverte de cette fiche) : même avec A, les logs réels de forum_garrison / secondary_garrison (Faramir 13:23) portent 6 lignes `LogMassRepresentation: Error: Trait ...MassMovableVisualizationTrait_N is using StaticMeshInstance representation type ... while the trait's StaticMeshInstanceDesc is not valid (has no Meshes)` (même instant, même cause : le type provisoire sans mesh). La règle des erreurs les refuse encore (`\]\w+: Error:`). Sous-question : exempter AUSSI cette erreur, seulement quand le même log contient déjà l'avertissement exempté (A+), ou attendre B ? Défaut codé : on n'exempte pas (le pré-vol de ces deux essais reste FAIL tant que B ou A+ n'est pas choisi).

Reponse: A (exemption ciblée dans l'outil, livrée par CELEBORN-1410 sur la branche preflight-mesh-1410, pas encore dans main : OutilsEtProcessus.md prio:3 ; D1052) (2026-12-13, utilisateur, session principale). Sous-question A+ : NON répondue, reste ouverte (défaut : erreur LogMassRepresentation non exemptée).
Reponse 2 : sous-question A+ = Attendre B (l'erreur LogMassRepresentation n'est pas exemptée, défaut codé ; pré-vols de forum_garrison / secondary_garrison FAIL jusqu'au mesh provisoire de chaque DA_Art vide : VisuelEtAnimations.md prio:5) (2026-12-13, utilisateur, session principale).
