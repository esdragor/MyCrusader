# INTEG-1145 (2026-12-15)

Main avance (fast-forward, sans push) de dc26337b0 a **41ed582ed** (integ-196, worktree Haldir) : furtif-vue-1530 4b5cdc18c, croisade-xp-1530 04c7ca55a, recette-1630 8f1214a9d. Celeborn necro-drain-1445 NON fusionne : dernier AFTER-Celeborn = 2026-12-10 16:19 (FAIL, RetargetZoneNoBounce), pas recent ; la branche est deja dans main (integ-193).

APPELS_DECLARES: ~30 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 11:38 / 12:28
PREMIER_BUILD: sans C++   BUILD: SKIP (aucun .cpp/.h/.cs dans les verts ; DLL du worktree = empreinte C++ de main)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: sans objet (integration, aucun rouge)   TEST_ROUGE_SEPARE: sans objet
COMMITS: 3 merges no-ff dans integ-196 (eba225b82, c3a337362, 41ed582ed), merge_main_fait: oui (base = main dc26337b0)
TESTS: integrate.ps1 -DryRun PASS ; quick_check -Parts tests sur le tip exact 41ed582ed = 2921/2921 PASS (522 s) ; session_gate -Phase Merge -Branches integ-196 = aucun FAIL (Docs/Rapports/INTEG-1145-gate-merge.txt) ; parts net,build = FAIL deux fois (voir NON VERIFIE) ; TESTS_TAUTOLOGIQUES: 0 (aucun test ecrit)
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT : integ-196 = main + 3 verts sans conflit, ff-only dans main (copie principale, 6 docs non commites du principal intacts).
- RESTE : gate_test detache de integ-196 (Docs/GATETEST-integ-196.txt, dans Haldir) ; net,build a rejouer sur machine calme.
NON VERIFIE: net,build (quick_check -Parts net,build, lance par integrate.ps1 puis relance seul) : 43 puis 46 regressions, differentes d'une passe a l'autre (build camp passe a la 1re, echoue a la 2e ; sequence timeout "frames 3" / "waitlog Production: Peasant of slot 0 done"). Contexte : CPU 100 %, zombie UnrealEditor-Cmd 40852 (Sauron, depuis 2026-12-13 15:04, 65582 s CPU, non touche), un `cl` d'un autre worktree, jeu lance a 427 s / 596 s. Cause supposee = famine CPU, NON PROUVEE ; non compare a main. Le brief n'exige que build PASS (saute, sans C++), quick_check tests vert, session_gate Merge sans FAIL.
PROCESSUS_DETACHES: stray_processes -Stop : 3 powershell de Haldir arretes (45256, 46728, 34744), aucun reste
ANOMALIES_PROCESSUS: zombie 40852 toujours vivant (Sauron, interdit) ; integrate.ps1 lance gate_test detache comme prevu
GIT_STATUS_PRINCIPALE: M Auto_Journey_File.md, Auto_Journey_Jour.md, EtapeDefini.md, Docs/SessionEnd.txt, MenusReglagesEtSalon.md, Tutoriel.md (docs seulement) ; inchange hors docs voulus : oui
