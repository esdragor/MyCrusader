# 0a-RETOURSDIR-1051 (Auto_Journey, 2026-12-02 10:51, bloc : dossier Retours\)

Resultat : FAIT, rien a archiver. Aucun fichier deplace, supprime ni modifie. Aucun commit de fichier de contenu (seul ce rapport est commite).

## Constat
- 25 fichiers dans Retours\ : 0 Q-*, 20 E-*, 3 BUG-*, LISEZ-MOI.md, ESSAIS-A-JOUER.md. Identique a 0a-RETOURSDIR-0956.
- Aucune modification de Retours\ depuis a9dfb1fa (09:57) ; git status propre sur Retours\.
- Q-* : aucune ouverte. Q-queued-straggler-place (D1030) est deja dans Docs\Archive\Retours_2026-12-02\, Q-necro-levee-appelant-2323 (D1029) dans Docs\Archive\Retours_2026-12-01\ ; LISEZ-MOI.md les cite deja.
- E-* / BUG-* : aucune reponse OK. E-deploy `Reponse: BUG` (D939, rejeu attendu apres correctif) : gardee. E-wall_diag_smooth_cross `(sans objet)` : jamais jouee, gardee. E-necro_curse : aucune reponse attendue pour l'instant, gardee.
- Doutes D954 non reposes. Aucune fiche Q-0a-RETOURSDIR-1051 posee : aucun doute NOUVEAU.

## Doutes deja connus (non nouveaux, rien change)
1. BUG-ai_peasant-spin : probablement close (GALADRIEL-1126m4 : Sanity OK) ; defaut : garder jusqu'a un rejeu d'integration.
2. E-necropolis_build : necropole-1400 est dans main ; reste le build du lot et le pre-vol.
3. E-renforts_column : renforts-1035 toujours PAS dans main (git merge-base --is-ancestor verifie 10:51) ; D1027, jouer depuis Faramir apres integration.

## Fiches ouvertes : 23 (20 E + 3 BUG), toutes gardees.

APPELS_DECLARES: 5 (plafond 45)
HEURE_DEBUT: 10:51 ; HEURE_FIN: ~10:54
