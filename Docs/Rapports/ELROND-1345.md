# ELROND-1345 (templiers-1520, tests sans C++ ; liaison BindDamageRule = C++)
APPELS_DECLARES: ~30
HEURE_DEBUT/HEURE_FIN: 13:50 / 14:10
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun build)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: 3175c276a (rouge VU 13:58 : quick_check -Parts tests 2793/2794, KO Test_LaneDamageSergeantHitsCavalryHarder, en rendant temporairement HOLSpecEffects.as de 3175c276a) + assertit l'effet : oui   TEST_ROUGE_SEPARE: oui (commits de ELROND-1246)
COMMITS: 0 (aucun code livre), merge_main_fait: non
TESTS: quick_check -Parts tests, DLL existante : rouge 2793/2794 (13:58), vert HEAD 0add0eb71 2794/2794 PASS (14:05) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE: FAIT rouge 3175c276a et vert 0add0eb71 VUS. Liaison essayee en script : Script\Specialization\HOLSpecEffectsInstaller.as (UScriptWorldSubsystem, FHOLSpecDamageRule.BindUFunction(this, n"LaneDamageRule"), UHOLSpecEffectsLibrary::BindDamageRule(Rule), Deinitialize -> UnbindDamageRule) -> la compilation des scripts echoue : 'No matching signatures to UHOLSpecEffectsLibrary::BindDamageRule(FHOLSpecDamageRule)' (tests 0/0) ; meme erreur que SAURON-1106. Fichier retire (rien de commite). RESTE (lot C++) : HOLSpecEffectsLibrary.h:70 BindDamageRule(const FHOLSpecDamageRule&) -> FHOLSpecDamageRule par valeur, ou ajouter BindDamageRuleByName(UObject*, FName) ; TYPES_A_EXPOSER: delegue FHOLSpecDamageRule ; puis recreer le sous-systeme (30 lignes, contenu dans le journal de Templiers.md) + un test d'effet (IsActive / ApplyDamageRule a exposer aussi) ; Inputs Pierre en C++.
NON VERIFIE: la cause exacte du refus de signature (const& de delegue dynamique non expose par le plugin Angelscript) ; aucun essai de la variante par valeur (C++).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Elrond
ANOMALIES_PROCESSUS: Haldir lancait ses propres tests en parallele (autre worktree), pas de collision vue.
GIT_STATUS_PRINCIPALE: non : M Source/HeroesOfLiberty/Simulation/HOLCombatProcessor.cpp dans la copie principale (pas de moi, jamais touche ; session_gate le signale)

