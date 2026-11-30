# [À RÉPONDRE] Auto_Journey_Jour.md + Auto_Journey_Retours.md, nettoyage 0a du 2026-11-30 09:5x (0a-JOUR-0953) : doutes

Mode autonome : aucune question posée ; défaut appliqué = ce qui est douteux reste en place. Archive : copies complètes `Docs\Archive\Auto_Journey_Jour_avant_0953.md` et `Docs\Archive\Auto_Journey_Retours_avant_0953.md`, plus `Docs\Archive\Auto_Journey_Jour_2026-11-29_0932_et_tableau_archive_2026-11-30.md` (parties sorties du Jour, texte tel quel). Rapport : `Docs\Rapports\0a-JOUR-0953.md`.

1. Tableau « ## Agents du 2026-11-29 » : réduit de 47 à 8 lignes (la dernière de chaque worktree : ARWEN-1435d, GALADRIEL-1435d, ELROND-1435e, SAURON-1435e, CELEBORN-1435e, FARAMIR-1435f, RECETTE-1435, CLOTURE-1435), car `session_gate` (L15-1) et `ForeignSession.ps1` lisent aussi la section d'hier.
   - Option A (défaut) : réduit, les 39 lignes retirées sont dans l'archive (A2) et dans la copie `_avant_0953` (lignes 27 à 73). Option B : remettre le tableau entier.
2. L'ancien bilan « séance 09:32 » (renommé par CLOTURE-1435) et ses 9 lignes de « Lecons appliquees » sont sortis du Jour (archive A3, A4) ; le bilan 14:35 reste le seul bilan du 2026-11-29 et son tableau de leçons garde les 8 lignes 14:35. Le titre `### Lecons appliquees 2026-11-29` est conservé (le gate lit le titre du jour ; celui du 2026-11-30 sera écrit à la clôture).
   - Option A (défaut) : sorti. Option B : remettre le bilan 09:32 (il est identique dans l'archive).
3. Section « Journée du 2026-11-28 » (renvoi de 3 puces) : sortie en A5 et fondue avec le renvoi de la séance 09:32 dans une section de 2 puces à la fin du Jour.
4. Ligne « check-list lue par ETAPE0 » volontairement ABSENTE de la section `## Agents du 2026-11-30` (consigne : elle sera ajoutée quand ce sera vrai ; `session_gate -Phase Launch` FAIL L19-1 tant qu'elle manque, c'est voulu pour les agents autres que ETAPE0 / NETTOYAGE). Le tableau du jour ne contient que son en-tête, sans ligne de séparation (même format que la séance précédente ; `launch_agent.ps1` et `agents_table.ps1` ajoutent leurs lignes après la dernière ligne `|`).
5. `Auto_Journey_Retours.md` : peu à archiver (aucun essai joué ni retour traité depuis la veille ; les 5 essais restent, la `Reponse: BUG` de `deploy` reste intacte, non traitée : écrite avant le correctif D939, le rejeu RECETTE-1435 a vu l'engin rester en place, mais seul l'utilisateur la clôt). Seuls l'en-tête (ligne 3) et l'état de main (ligne 31) ont été récrits, les références d'archives mises à jour. Le fichier grossit de 0,4 Ko (références aux nouvelles archives).
6. Non fait : `EtapeDefini.md` n'a pas été touché par ce bloc (aucune ligne des blocs 0a précédents non plus ; trois autres agents 0a écrivent en parallèle) : la principale ou la clôture ajoute la ligne du nettoyage 0953.
7. `Retours\ESSAIS-A-JOUER.md` et `Retours\LISEZ-MOI.md` toujours périmés (doute déjà posé par `Q-0a-jour-0932`), hors de mon bloc.

Reponse:

Reponse: Tout garder et archiver (2026-11-30 ; D954). Les lignes douteuses restent en place ; fiche archivée dans Docs\Archive\Retours_2026-11-30\.
