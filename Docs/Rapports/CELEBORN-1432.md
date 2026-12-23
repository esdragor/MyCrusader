# CELEBORN-1432 (prio:142 melee_stuck residu #2, melee_stuck_8 unit #15)

APPELS_DECLARES: ~32 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 14:29 / 14:34
PREMIER_BUILD: sans build (C++ ; build demande a la session principale)   BUILD: NON COMPILE   LAUNCHCHECK_DEBUT: sans build
TEST_ROUGE: 0ac5ac35 (stub SlideWantedWay qui rend le wanted tel quel + test dans Sanity.Stall, 5 assertions) + assertit l'effet : oui (la valeur est CALCULEE par SlideWantedWay : produit scalaire avec le but >= 0 et vitesse conservee)   TEST_ROUGE_SEPARE: oui (0ac5ac35 seul, puis 99e49296 la regle, puis da53d504 le branchement) ; rouge NON VU a l'execution (pas de build dans l'agent)
COMMITS: 3 (walls-1520), dernier a 14:32, merge_main_fait: non (aucune fusion, aucun push)
TESTS: aucun lance ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun (rien compile)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
BUILDS_DEMANDES: 1 (lot C++ de la seance) ; TESTS_SCRIPT_AJOUTES: 0 (test C++ de la simulation Mass, D838) ; TYPES_A_EXPOSER: aucun

## FAIT
- Cause lue dans les journaux de CELEBORN-1342 (SlideTurn, ent 15) : le Wanted de SlideAlongFriends est la Direction apres AvoidBodies (HOLSimulationProcessors.cpp ~1427). Aux pas ou le tour de detour est proche d'un demi-cercle (wanted 460,523 contre -685,-129 les pas voisins, blocker -1 : l'ami barrant sort du cone de 60 degres de Ahead), la glissade oublie son cote (SlideForget why 4 puis nouveau cote : way 0.14,-0.99 -> -0.01,-1.00 -> 0.79,-0.62 -> -0.68,0.73) : un tour sur place.
- Regle : HOLCombat::SlideWantedWay(Wanted, Goal) (HOLCombatRules.h) : un wanted de produit scalaire < 0 avec le but est remplace par le but a meme vitesse ; sans but, inchange. Branchee a l'appel du pas plein vitesse (HOLSimulationProcessors.cpp ~1456-1458), avant SlideAlongFriends.
- Doc de sujet : Avancement + Journal de MeleeEtMarcheEnBloc.md (edit_line.ps1).

## RESTE (commande pour la session principale)
- `Tools\AutoJourney\after_commit.ps1` dans C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn (compile + tests) : verifier le rouge sur 0ac5ac35 (HeroesOfLiberty.Sanity.Stall) puis vert sur da53d504 ; puis rejouer melee_stuck_8 et les passes 9-16 (`play.ps1 -Hidden -Root Celeborn`).
- Si melee_stuck_8 reste FAIL : le site 3 / le cas unit #5 (boucle de 8 pas apres SlideForget why 3, Slot du dump qui saute) n'est PAS couvert par cette regle.

NON VERIFIE: compilation (FVector2D * double, IsZero, Dot), rouge a l'execution, effet sur melee_stuck_8 ; hypothese : le Goal de SlideAlongFriends (MoveTarget.Center) est bien l'oppose de la detour les pas concernes (non confirme : le journal ne loge pas le Goal) ; effet de bord possible : une detour de plus de 90 degres voulue par AvoidBodies est desormais ramenee au but pour un melee en approche hors du front.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn
ANOMALIES_PROCESSUS: premieres insertions Python manquees (fins de ligne mixtes : HOLCombatRules.h CRLF, HOLSimulationProcessors.cpp LF + CRLF, accents) ; un commit intermediaire 99e49296 a ete fait sans le branchement (commande enchainee apres un echec Python), complete par da53d504 (regle puis branchement en deux commits, sans consequence). EDITS_REFUSES: 0. DIAGNOSTICS_AS: sans objet (aucun .as)
GIT_STATUS_PRINCIPALE: inchangee hors docs voulus (MeleeEtMarcheEnBloc.md et ce rapport ; le status contenait deja ~1700 lignes hors docs au depart) : oui
