# Auto_Journey : texte d'avant les mises à jour de ligne du 2026-12-01 (0a-PROC-1027)

Rien n'est supprimé : chaque ligne ci-dessous est la ligne ENTIÈRE telle qu'elle était avant l'édition (numéro de ligne d'avant). Les ID de leçons (L16-1, L30-1) restent dans Auto_Journey_Checklist.md.

## Auto_Journey.md ligne 9

AVANT :

- **Qualité des essais** : section « Qualité des essais » (15 règles ; pré-vol, 3 min, recette indépendante) ; modèle d'énoncé d'un agent plus bas (renvoie à `brief_commun.md` : 25 appels vus) ; modèles : sous-agents Sonnet 5.5, 30 min / 45 appels au plus (consigne du 2026-11-25, remplace celle du 2026-11-16).

## Auto_Journey.md ligne 14

AVANT :

- **Archives** : `Docs/Archive/Auto_Journey_Lecons_jusqu_au_2026-11-09.md`, `Auto_Journey_Sections_historiques_2026-11-10.md`, `Auto_Journey_Test1_2026-10-30.md`, `Auto_Journey_Lecons_2026-11-05_et_corrections_2026-11-11.md`, `Auto_Journey_Nettoyage_2026-11-12.md` (mesures et procédure du test 2, lignes de la check-list devenues des contrôles du gate) et `Auto_Journey_Checklist_nettoyage_2026-11-13.md`. Chaque nettoyage 0a garde une copie intégrale avant allègement : `Auto_Journey_Procedure_Checklist_nettoyage_<AAAA-MM-JJ>[_soir|_apres-midi].md` (du 2026-11-13 soir au 2026-11-29), puis `Auto_Journey_avant_<HHMM>.md` et `Auto_Journey_Checklist_avant_<HHMM>.md` (derniers : `_avant_1435`, 2026-11-29 : liste détaillée des archives de ce Sommaire, paragraphes datés « Nettoyage du ... » de la check-list condensés en inventaire d'ID, cadence du veilleur dite une seule fois ; `_avant_0953`, 2026-11-30 : copie avant le 0a de ce jour, rien d'autre à alléger). Liste complète : `Get-ChildItem Docs\Archive\Auto_Journey*`.

## Auto_Journey_Checklist.md ligne 227

AVANT :

| L30-1 | 2026-11-28 : l'utilisateur a lancé l'Auto Journey puis s'est absenté ; la principale a posé la question fin/mode AVANT tout lancement et n'a rien lancé : 45 min perdues | au lancement, NE RIEN ATTENDRE : défaut autonome, fin = lancement + 4 h (consigne de l'utilisateur), écrit dans `Docs\SessionEnd.txt` ; 0a + veilleur lancés AVANT l'`AskUserQuestion` fin/mode, qui n'est qu'une confirmation ; sans réponse la séance continue (sync, ETAPE0, agents) ; rappel au point 0 du hook `.claude\hooks\auto_journey_reminder.ps1` | SESSION |

## Auto_Journey_Checklist.md ligne 144

AVANT :

| L16-1 | Builds : Haldir 15:22-16:13 = 3088 s (mediane normale 45 s, x70) en parallele des builds ProjectShiva (vm 1,8-6,5 Go) ; un seul build fini entre 15:22 et 16:13 ; 5 agents C++ bloques, Faramir rendu NON COMPILE ; demande de l'utilisateur (16:25) : « il faudra revoir notre maniere de coder entre C++ et Angelscript » | A DISCUTER avec l'utilisateur au debut de la prochaine seance (proposition preparee : Docs\Rapports\ANALYSE-1116a.md) : quelle logique passe en Angelscript (rechargement sans build), quelle surface C++ minimale (UFUNCTION, donnees), et comment la seance se cale sur la charge de la machine | PRINCIPALE + UTILISATEUR |

## Auto_Journey_Checklist.md ligne 14

AVANT :

**Lignes retirées de la check-list par les nettoyages 0a (inventaire des ID, condensé le 2026-11-29 14:35).** Ces règles restent en vigueur et se cochent au bilan comme les autres, avec pour preuve la sortie du contrôle cité (GATE = `session_gate.ps1`, AGENT = `agent_rules.md`, BRIEF = `brief_commun.md`). Le texte détaillé de chaque ligne retirée (preuves, lignes de script) est dans la copie intégrale faite avant chaque nettoyage : `Docs\Archive\Auto_Journey_Procedure_Checklist_nettoyage_<date>.md`, `Docs\Archive\Auto_Journey_Nettoyage_2026-11-12.md`, `Docs\Archive\Auto_Journey_Checklist_nettoyage_2026-11-13.md` ; la version d'avant ce condensé est `Docs\Archive\Auto_Journey_Checklist_avant_1435.md` (puis `Auto_Journey_Checklist_avant_0953.md`, 2026-11-30 : copie avant le 0a de ce jour, aucune ligne retirée).

