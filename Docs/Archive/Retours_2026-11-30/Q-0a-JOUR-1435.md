# [À RÉPONDRE] Auto_Journey_Jour.md + Auto_Journey_Retours.md, nettoyage 0a du 2026-11-29 14:3x (0a-JOUR-1435) : doutes

Mode autonome : aucune question posée ; défaut appliqué = ce qui est douteux reste en place. Archive : copies complètes `Docs\Archive\Auto_Journey_Jour_avant_1435.md` et `Docs\Archive\Auto_Journey_Retours_avant_1435.md`. Rapport : `Docs\Rapports\0a-JOUR-1435.md`.

1. Tableau « ## Agents du 2026-11-29 » : réduit de 41 à 8 lignes (la dernière de chaque worktree) pour que `session_gate` (L15-1) et `ForeignSession.ps1` lisent encore chaque worktree ; la nouvelle séance 14:35 écrit ses lignes dans la même section (même date).
   - Option A (défaut) : réduit, le texte des 33 lignes retirées est dans l'archive (lignes 23 à 63). Option B : remettre le tableau entier.
2. Ordre des bilans du jour : le bilan « ## Bilan du 2026-11-29 (séance 09:32) » est gardé tel quel (dernière séance, utile à la reprise). `session_gate` lit la PREMIÈRE section `## Bilan du 2026-11-29` : quand la séance 14:35 écrira son bilan avec le même préfixe de titre, le renommer (« séance 09:32, archivé... ») ou le déplacer en fin de fichier, sinon le gate relira le bilan 09:32.
   - Option A (défaut) : laissé tel quel, noté ici. Option B : renommer le titre du bilan 09:32 dès maintenant (la principale décide).
3. Journée du 2026-11-28 : entièrement sortie (tableaux, bilans 10:06 et 13:29, leçons 2026-11-28 : lignes 65 à 174 de `Auto_Journey_Jour_avant_1435.md`) et remplacée par une section de renvoi de 3 puces. Les titres `## Agents du 2026-11-28`, `## Bilan du 2026-11-28 (séance 13:29)` et `### Lecons appliquees 2026-11-28` n'existent donc plus ; `session_gate` ne lit que ceux du jour.
   - Option A (défaut) : sorti. Option B : remettre la section 11-28 (ForeignSession lit « aujourd'hui et hier » : tous les worktrees du 11-28 figurent déjà dans le tableau du 11-29).
4. Ligne 4 de `Auto_Journey_Jour.md` et ligne 5 de `Auto_Journey_Retours.md` (listes de 40 et 12 chemins d'archives) remplacées par une formule générale + renvoi à la copie `_avant_1435` (liste complète conservée là). Si un outil cherche ces chemins dans ces deux fichiers, il ne les y trouvera plus (aucun usage constaté dans `Tools\AutoJourney\*.ps1`, recherche faite sur « Auto_Journey_Jour_ » seulement).
5. Gardés en place faute de pouvoir vérifier sans jouer : `faction_click_cast` (« sera redonné après correction D897 », pas de fiche) et l'item `deploy` avec sa `Reponse: BUG` (antérieure au correctif D939, non traitée : gardée intacte). Section 3 « État de main » : main 0b36b90 / docs 6af1b6c, vérifié par `git log` au lancement.
6. `Retours\ESSAIS-A-JOUER.md` et `Retours\LISEZ-MOI.md` toujours périmés (doute déjà posé par `Q-0a-jour-0932`), hors de mon bloc.

Reponse:

Reponse: Tout garder et archiver (2026-11-30 ; D954). Les lignes douteuses restent en place ; fiche archivée dans Docs\Archive\Retours_2026-11-30\.
