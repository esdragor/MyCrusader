# CELEBORN-1345 (walls-1520 ce1a87cdf : melee_stuck_8 = 8/12 ROUGE, cause cherchee)

APPELS_DECLARES: ~33 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 13:50:34 / ~14:10 (arret dur 14:16)
PREMIER_BUILD: 13:58 (lance a la main, -Wait, resultat voir NON VERIFIE)   BUILD: NON COMPILE au moment du rapport (cl.exe lance a 13:58:53, encore en cours a 14:06 : machine chargee, plusieurs agents)   LAUNCHCHECK_DEBUT: non lance
TEST_ROUGE: aucun (arret avant : pas de cause prouvee) ; assertit l'effet : non applicable   TEST_ROUGE_SEPARE: non (aucun test, aucun correctif)
COMMITS: 0, merge_main_fait: non
TESTS: aucun lance (relecture des 4 passes rouges de Saved_Tests\Logs\scenario_melee_stuck_8_run{5,8,9,11}.log) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- LU : 4 passes rouges (run5 unit #3, run8 unit #15, run9 unit #12, run11 unit #10), toutes `Sanity ... spins`. Signature commune dans TargetSwitch1115 (3 des 4, la 4e est mixte) : `site retarget unit #N -> #X (was #1) np 0.20` suivi 0.2-0.6 s plus tard de `site search unit #N -> #1` (le meme ennemi), puis re-retarget : va-et-vient retarget <-> RECHERCHE (et non plus zone/touch comme CELEBORN-1145). np 0.20 = le retarget vient de FarPlaceRetarget (HOLCombatProcessor.cpp ~3318, `TryRetarget(false, FarPlaceGap)`), pas de StuckRetargetSeconds (3 s) : chaque reprise de #1 par la recherche donne une « nouvelle place de l'autre cote » refusee, donc un retarget.
- CONCLUSION : le garde de CELEBORN-1317 dans AddCandidate (~2218, RetargetedFromSeconds > 0 && Enemy.Entity == RetargetedFrom) n'est PAS efficace dans le jeu reel, alors que le test RetargetZoneNoBounce (scene simple, sans passe parallele) est vert. Le temps ecoule entre retarget et reprise (0.2-0.6 s) est bien inferieur a RetargetKeepSeconds (3 s).
- PISTES ECARTEES : (a) chemin « Aid » (~2423, ShouldComeToAid) : exige ESeekMode::Auto, la scene est en attack-move donc impossible ; (b) tous les ajouts de candidats passent par AddCandidate (garde present) ; (c) aucun autre ecrit de RetargetedFrom(Seconds) que 2489 (decrement), 3253-3254.
- PISTE RESTANTE (non prouvee) : un chemin qui fixe Combat.Target = #1 SANS AddCandidate, ou le chemin parallele (bWeighed, AheadSearches ~2261-2310) dont `Chosen` est calcule avant le garde, ou StepMs decremente plus vite que prevu ; il faut LIRE les valeurs reelles.
- EN COURS (non commite, non verifie) : instrumentation du site `search` dans HOLCombatProcessor.cpp (~2423 `DbgBeforeAid`, ~2478 : le log ajoute `before aid #`, `mode`, `from #` (RetargetedFrom), `left` (RetargetedFromSeconds), `keep` (RetargetKeepSeconds)). Build lance 13:58, pas fini a 14:06.
- RESTE (agent suivant) : finir le build (`Tools\build.ps1 -LiveCoding=0 -Wait`), rejouer `ab_matrix.ps1 -Configs 'default=' -Scenarios melee_stuck_8 -N 12 -Exploratory` jusqu'a un FAIL, lire la ligne `site search ... -> #1` qui suit un `retarget`: si `left` > 0 et `from #` = #1 le garde est contourne (trouver le chemin : `before aid`, bWeighed), si `left` = 0 la duree est remise a 0 / decrementee trop vite. Puis test rouge (scene avec passe parallele / bDenseGrid), correctif, retirer les 6 lignes TargetSwitch1115 (2478, 2565, 2609, 3096, 3246 et DbgBeforeAid), after_commit.ps1.
NON VERIFIE: tout : l'instrumentation n'est pas compilee, la cause de l'echec du garde n'est pas vue ; TargetSwitch1115 NON retire ; after_commit non lance.
PROCESSUS_DETACHES: le build (cl.exe) est en cours dans le worktree, epargne par stray_processes.ps1 ; aucun autre.
ANOMALIES_PROCESSUS: build.ps1 -Wait depasse 7 min (file d'attente / machine chargee), 10 CrashReportClientEditor ouverts sur la machine (non lances par moi) ; 15 appels de lecture avant le premier Edit (regle « premier Edit avant le 6e appel » non tenue : brief + regles + logs longs) ; la 1re Edit a echoue (fins de ligne), reprise par un 2e Edit.
GIT_STATUS_PRINCIPALE: seul ce rapport ajoute dans Docs\Rapports : oui
AFTER_COMMIT: non lance (aucun commit)
