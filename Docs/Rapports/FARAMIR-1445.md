# FARAMIR-1445 : prio:21 fin de croisade (script), branche croisade-fin-1445 (depuis rampart-blessed-1330 d5e255f87)

APPELS_DECLARES: ~30 (arret a 45 vus ; seuil de 80 juge sur tool_uses)
HEURE_DEBUT/HEURE_FIN: 14:46:59 / 15:01 (une seule tache menee : la 2e n'est pas prise, la tache a laisse 2 portes C++ a signaler)
PREMIER_BUILD: sans C++   BUILD: sans build (scripts seuls, compiles par quick_check)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: d7020f60f + assertit l'effet : oui (regle ClassifyEnd / ResolveEnd, valeurs calculees par le code ; la recharge normale est lue de HOLRpc::CrusadeMainCooldownSeconds)   TEST_ROUGE_SEPARE: oui
COMMITS: 2 (d7020f60f rouge, 16f23a52c correctif), dernier a 14:59, merge_main_fait: non (branche neuve depuis rampart-blessed-1330, non fusionnee)
TESTS: quick_check -Parts tests : rouge VU a 14:52 = 2860/2863 (Test_ClassifyEndTellsSuccessFromFailure, Test_FailureGivesDisillusionAndLongCooldown, Test_SuccessGivesHeroXpAndNormalCooldown) ; vert a 14:59 = 2863/2863 ; TESTS_TAUTOLOGIQUES: 0 ; sorties : Docs\Rapports\FARAMIR-1445-qc-red.txt et -qc-green.txt
TESTS_SCRIPT_AJOUTES: 4 (Test_ClassifyEndTellsSuccessFromFailure, Test_ClassifyEndNoneWhileCrusadingOrIdle, Test_FailureGivesDisillusionAndLongCooldown, Test_SuccessGivesHeroXpAndNormalCooldown)
BUILDS_DEMANDES: 0 (1 pour le lot C++ qui expose les 2 portes ci-dessous)
TYPES_A_EXPOSER: UHOLHeroSubsystem::AddXP(Slot, XP, Source) (ou un AwardCrusadeXP(Slot, XP) UFUNCTION : seul AwardDuelXP, 150 fixes, est expose) ; UHOLCrusadeSubsystem::LaunchMain(Slot, Seconds) (ou un StartMainCooldownForSlot UFUNCTION qui pose la recharge C++ meme si elle court)
ESSAIS: aucun (pas de scenario ; logique seulement)
QUESTIONS: Retours\Q-croisade-fin-1445.md (2 questions : valeurs de l'echec, XP du succes ; defauts codes derriere hol.Crusade.FailCooldownSeconds 600, DisillusionSeconds 120, DisillusionRadiusCm 6000, SuccessHeroXP 150) ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Chaine d'appel (3f) : TickOutcomes (script, 1/s, HOLRpcPlayer.as:614) -> UHOLCrusadeSubsystem.IsCrusadingSlot / NoteMainCallSuccessForSlot ; l'echec par delai est AdvanceSeconds (HOLCrusadeSubsystem.cpp:462-487) : bCrusading = false, aucun appel script. Le script detecte donc l'echec par un masque de slots (CrusadingMask du holder) : etait en croisade, ne l'est plus, pas paye = echec.
- FAIT (script, HOLCrusadeOutcome.as) : ClassifyEnd, ResolveEnd (FHOLCrusadeEnd), ApplyEnd. Echec : Desillusion = effet de moral Demoralised (HOLMorale::ApplyEffectAround) 120 s sur les unites du joueur a moins de 6000 cm de son centre, et longue recharge 600 s ecrite dans PowerCooldownEndMs index 7 (ce que lit le bouton). Succes : 150 XP calcules, recharge normale (inchangee, posee a l'appel).
- RESTE (C++, lot groupe) : (1) l'XP du heros n'est que calculee et journalisee, faute d'UFUNCTION (AddXP) ; (2) la recharge C++ de CallMainForSlot reste a 300 s apres un echec (LaunchMain non expose) : le bouton grise 600 s mais un appel direct hol.Crusade.Call passerait apres 300 s. Aucun essai en jeu (le delai de 300 s demande un scenario avec hol.Crusade.DelaySeconds court).
- Disillusion : rayon et duree sont des defauts (Q1) ; les unites de croisade disparaissent a la fin, d'ou l'application a l'armee du joueur autour du centre principal (a confirmer).
NON VÉRIFIÉ: le Disillusion en jeu (aucun scenario : l'effet est pose par le processeur de moral, non vu a l'ecran) ; le masque de croisade apres un EndCrusadeForSlot externe (traite comme un echec) ; fusion de main non faite.
PROCESSUS_DETACHES: aucun (stray_processes.ps1 -Root HeroesOfLiberty-Faramir -Stop : « aucun processus detache »)
ANOMALIES_PROCESSUS: premiere commande quick_check avec un mauvais chemin (Tools\quick_check.ps1, le vrai est Tools\Tests\quick_check.ps1), sans effet ; l'ordre « premier Edit avant le 6e appel » n'a pas ete tenu (lecture du contexte : ~20 appels avant le premier Edit).
GIT_STATUS_PRINCIPALE: hors docs voulus, inchange par moi : oui (M AppelDeCroisade.md, EtapeDefini.md, Auto_Journey_File.md par edit_line ; ?? Retours/Q-croisade-fin-1445.md ; les autres lignes M / ?? viennent d'autres sessions)
