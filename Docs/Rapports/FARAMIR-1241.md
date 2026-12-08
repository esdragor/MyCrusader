# FARAMIR-1241 : Defi du Chevalier actif (100 % redirige), aube-1520

- COMMITS : c055ff17 (test seul) puis 63499df3 (correctif), worktree HeroesOfLiberty-Faramir, sans push ni fusion (git merge main NON fait : manque de temps).
- EXISTAIT : provocation (HOLCombat::IsChallengedBy, ChallengeEndStep / ChallengeRadiusCm, HOLKnightChallengeTests), redirection passive 30 % (HOLDamageRedirectRules, D864 / D865, GetDamageRedirect du processeur).
- FAIT : FKnight::bChallenging + ChallengeRadiusCm, constante ActiveChallengePercent = 100 ; un Chevalier en defi prend 100 % du coup d un allie non heros a 8 m ou moins et passe avant un Chevalier passif plus proche ; HOLCombatProcessor::RedirectStepIndex (etape en cours). Heros exclus (regle inchangee).
- TESTS : DamageRedirect.ChallengeChain (vraie chaine : Spearman camp 1 frappe un allie camp 0 a 7 m d un Chevalier ayant lance CastKnightChallenge ; assertions : le Chevalier perd des PV, l allie perd 0) et DamageRedirect.ChallengeRules (regle pure : 100 %, hors 8 m, heros, Chevalier actif prioritaire). TESTS_TAUTOLOGIQUES: 0. TESTS_SCRIPT_AJOUTES: 0 (tests Mass, C++ : D838).
- TEST_ROUGE: NON VU a l execution (file de build occupee par deux autres worktrees ; build rouge tue pour ne faire qu un build). Le test seul c055ff17 compile contre le code d avant et est rouge par lecture (le passif laisse 70 % a l allie). TEST_ROUGE_SEPARE: oui (deux commits).
- BUILD / TESTS : after_commit.ps1 PASS build 127 s, tests 2746/2746 (les deux nouveaux tests ont tourne : Success dans Saved_Tests\Logs\quick_tests.log). Rapport : Docs\Rapports\AFTER-Faramir-1245.txt. BUILDS_DEMANDES: 1. TYPES_A_EXPOSER: aucun.
- C++ : raison = degats par entite et par pas (processeur Mass). Un seul lot.
- RESTE : essai en partie (le Chevalier peut mourir vite, a confirmer) ; pas de `.look` ni d essai liste ; Placeholders : aucun ajout / retrait.
- DOCS : ligne prio:60 et journal dans Docs\GDD\Factions\OrdreDeLAube.md (edit_line.ps1).
- ARRET : environ 12:52 (limite 13:11), moins de 30 appels.
