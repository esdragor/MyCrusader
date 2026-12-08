# FARAMIR-1345 : rouge VU des correctifs 63499df3 et c4c0744f (aube-1520), par retrait temporaire

Resultat : ROUGE VU 2743/2745 (N-2/N), puis VERT retrouve 2746/2746 apres after_commit. Aucun commit, aucun fichier commite modifie.

APPELS_DECLARES: ~22
HEURE_DEBUT/HEURE_FIN: 13:35 / 13:55
PREMIER_BUILD: 13:36 (premier build en echec, voir ci-dessous)   BUILD: PASS (apres retrait ; HEAD reconstruit par after_commit : PASS)   LAUNCHCHECK_DEBUT: binaire plus ancien que la source du test (attendu, resolu par le build)
TEST_ROUGE: vu a 13:44 : 2743/2745 ; rouges : HeroesOfLiberty.DamageRedirect.ChallengeChain (test c055ff17, Defi du Chevalier) et HeroesOfLiberty.Monk.CommonMonkNoSeal (test b53f8f21, cvar hol.Monk.CommonCastsSeal) + assertit l'effet : oui   TEST_ROUGE_SEPARE: oui (tests c055ff17 et b53f8f21 anterieurs aux correctifs 63499df3 et c4c0744f)
COMMITS: 0, merge_main_fait: non (aucun code livre)
TESTS: quick_check -Parts tests (retrait) 2743/2745 FAIL (REGRESSION, pas dans known_reds.txt) ; after_commit sur HEAD 63499df3 : PASS build 343 s, tests 2746/2746 ; TESTS_TAUTOLOGIQUES: 0
AFTER_COMMIT: PASS build 343 s, tests 2746/2746

Sortie du rouge : Docs\Rapports\FARAMIR-1345-rouge.txt

## Methode et details
- `git revert --no-commit c4c0744f 63499df3` : propre, sans conflit (c4c0744f ne touche que HOLCommandGrid.cpp cote source ; 63499df3 : HOLCombatProcessor.cpp/.h, HOLDamageRedirectRules.cpp/.h, HOLCommandGrid.cpp).
- Piege : 63499df3 contient aussi un test propre (FHOLKnightChallengeRedirectRulesTest, ChallengeRules) qui utilise les champs retires du header (FKnight bChallenging/ChallengeRadiusCm) : le premier build a echoue (C2078 too many initializers, HOLDamageRedirectTests.cpp:436-437). J'ai retire ce seul test (git apply -R de son hunk de tests), en gardant c055ff17 (ChallengeChain) intact ; build PASS ensuite. Ce test ChallengeRules est donc absent du compte N=2745 (2746 sur HEAD).
- Defaire : `git revert --quit` puis `git reset --hard HEAD` apres verification : seuls les 6 fichiers du retrait etaient modifies (le reste = fichiers non suivis Docs/ preexistants, intacts). HEAD = 63499df3, arbre propre.
- Vert revu : after_commit.ps1 (reconstruction + tests) 2746/2746.
- Journal/Avancement du document de sujet : non ecrits (ma ligne n'est pas dans Auto_Journey_File.md ; a la charge du chef de vague a partir de ce rapport).
