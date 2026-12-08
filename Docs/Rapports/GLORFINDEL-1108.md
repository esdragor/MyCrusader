# GLORFINDEL-1108 : D1039 = C, clic droit sur un allie hors selection avec un Moine

APPELS_DECLARES: 31 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 11:09 / 11:30
PREMIER_BUILD: 11:16   BUILD: PASS (84 s, file derriere Haldir)   LAUNCHCHECK_DEBUT: vide (binaire a jour au moment de la fusion)
TEST_ROUGE: 406f532d (scenario heal_selection_click etendu + cvar hol.Order.AllyClickMode declaree sans effet) ; assertit l'effet : oui pour les ordres emis (lignes "Order: 1 units heal #" et "Order: 2 units follow #" = chaine reelle clic droit -> OrderAt -> pont de Suivi), non pour les PV de la cible (non assertes)   TEST_ROUGE_SEPARE: oui
COMMITS: 2 (406f532d rouge, 0210bf08 correctif) a 11:20 sur wallslots-1520, merge_main_fait: oui (avance rapide, 6c0a24fd)
TESTS: quick_check -Parts tests 2733/2733 PASS (336 s) ; play.ps1 heal_selection_click -Hidden : rouge 11:15 "timeout at step 40: waitlog Order: 1 units heal #", vert 26.7 s ("Order: 1 units heal #4" puis "Order: 2 units follow #4", "FollowBridge: follow started, 2 units follow #4") ; TESTS_TAUTOLOGIQUES: 0 ; TESTS_SCRIPT_AJOUTES: 0 (scenario etendu) ; BUILDS_DEMANDES: 0 ; TYPES_A_EXPOSER: aucun
ESSAIS: heal_selection_click : LOGIQUE SEULEMENT (jeu cache sans rendu, aucun PNG produit : heal_selection_click_mixed et _mixed_after declares dans le .look mais jamais ouverts) ; play.ps1 heal_selection_click -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune (mode 0 garde l'ancien comportement, defaut 2 = D1039)
FAIT / RESTE:
- FAIT : HOLPlayerController.cpp OrderAt : separe Healers / NonHealers ; mode 2 (defaut) : soigneurs RequestHealUnit, autres NativeRightClickOnUnit (Suivi) ; cible a soi sans hol.Follow.OwnUnits 1 : les autres marchent (RequestHealUnit) ; mode 0 : soin pour tous ; mode 1 : Suivi d'abord (branche Follow existante), repli soin pour tous si aucun Suivi ne demarre.
- FAIT : scenario heal_selection_click etendu (Moine + 2 Lanciers, clic sur un 3e Lancier a soi hors selection, hol.Follow.OwnUnits 1) + 2 lignes .look.
- RESTE : integration de wallslots-1520 dans main ; ouvrir les captures _mixed (rendu) ; assertion des PV de la cible (soin effectif) non faite ; modes 0 et 1 sans scenario ; 2e tache non commencee (temps).
NON VERIFIE: modes 0 et 1 ; cible alliee d'un coequipier (autre joueur) ; rendu visuel ; soin effectif (PV) ; Editor/menus.
PROCESSUS_DETACHES: aucun
ANOMALIES_PROCESSUS: edit_line.ps1 -Match sur '{prio:212 wt:Glorfindel}' a refuse (2 lignes), puis mon -Match '- [ ] ...' avec un index de ligne obsolete a ecrase une ligne de la file (prio:212) par le texte de la prio:213 : repare (prio:212 recreee et cochee, prio:213 intacte, verifie).
GIT_STATUS_PRINCIPALE: hors docs voulus inchange : oui (Auto_Journey_File.md / EtapeDefini.md regeneres par make_tracking)
