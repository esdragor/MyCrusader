# SAURON-1818 : diagnostic BindDamageRule + verdict sur la fusion de b7a8993c (lecture seule)

scripts compiled : sans objet (aucun script ni fichier suivi touche ; lecture seule demandee)

## 1. Pourquoi Script\Binds.Cache n'a aucun UHOLSpecEffectsLibrary (chaine jusqu'au premier fichier qui decide)

CAUSE de l'absence dans Binds.Cache : VUE, et elle est SANS RAPPORT avec l'echec du script.
- `Script/Binds.Cache` est ignore par git (`.gitignore:27 Script/Binds.Cache*`), date du 2026-11-29 16:40 dans le worktree Sauron (2026-11-28 13:22 dans la principale), donc ecrit AVANT la classe (`HOLSpecEffectsLibrary.h` mtime 2026-12-01 11:28, DLL 17:43:19). `grep -c -a` : 0 occurrence de HOLSpecEffects / UHOLSpecEffectsLibrary, mais UHOLAITechnologyLibrary y est (le cache est donc valide, juste ancien).
- Qui l'ecrit : `AngelscriptManager.cpp:422-427` (C:\UE\UE_5.8_HOL\Engine\Plugins\Angelscript\Source\AngelscriptCode\Private) seulement si `!AS_USE_BIND_DB` ET (commandlet sans `-as-skip-write-bind-db`, ou `-as-write-bind-db`) : cook / paquet, jamais un `-game` ou un quick_check.
- Qui le lit : `AngelscriptManager.cpp:402-407` seulement si `AS_USE_BIND_DB`, defini `AngelscriptManager.h:18` = `(!WITH_EDITOR)` : un build NON editeur (paquet). Dans l'editeur (quick_check, play.ps1 -Hidden), les liaisons viennent de la reflexion vivante : Binds.Cache n'est PAS consulte. L'indice « 0 occurrence » (SAURON-1726) n'explique donc pas le « No matching signatures » vu en editeur. Il dit seulement : un paquet fait avant regeneration ne verrait pas la classe (`Tools\Package\precompile_scripts.ps1:32` exige un Binds.Cache stage).
- La classe est bien reflechie dans la DLL : `Intermediate\Build\Win64\UnrealEditor\Inc\HeroesOfLiberty\UHT\HOLSpecEffectsLibrary.gen.cpp` + `.generated.h` + `.cpp.obj` existent ; DLL 17:43:19 posterieure au `.h`. `HOLSpecEffectsLibrary.h:65-76` : `UCLASS()`, deux `UFUNCTION(BlueprintCallable)` statiques (BindDamageRule, UnbindDamageRule) ; `IsActive` n'a AUCUN UFUNCTION dans b7a8993c (L88 : fonction C++ pure).

CAUSE du « No matching signatures » (hypotheses, aucune CONFIRMEE : pas de rejeu, lecture seule) :
- H1 (la plus forte, preuve indirecte) : mauvais nom d'espace. Le plugin lie une classe bibliotheque dans l'espace `Helper_FunctionSignature.h:136-189` : suffixe `Library` retire puis `U` retire, soit `HOLSpecEffects::BindDamageRule(...)`. Les brouillons appellent `UHOLSpecEffectsLibrary::BindDamageRule` (`Docs\SAURON-1106_draft\HOLSpecEffectsInstaller_final.as:41`) et `UHOLSpecEffectsLibrary::IsActive()` (`HOLSpecEffects_Test_additions_full.as:109,111`). Preuve du bon usage : AUCUN script du depot n'appelle une bibliotheque par son nom de classe (`grep UHOL*Library::(` hors commentaires : 0) ; tous utilisent `HOLAITechnology::`, `HOLUnitOpacity::` (`HOLStealthOpacityApply.as:12`), `HOLAITechnology::` (`HOLAIBrain.as:641`). Preuve absente : le texte exact de l'erreur AS n'est dans aucun journal (`Saved\Logs` : 0 occurrence de BindDamageRule).
- H2 (collision d'espace avec `namespace HOLSpecEffects` de `HOLSpecEffects.as:22`) : ECARTEE par precedent, 3 autres bibliotheques partagent leur espace avec un `namespace` script et fonctionnent (HOLTerrain -> Terrain\HOLTerrainRules.as, HOLMorale -> Tests\HOLMoraleCodes.as, HOLTrap -> Factions\HOLTrapRules.as ; `HOLTerrainLibrary.h:21`).
- H3 (binaire plus vieux que la classe) : plausible pour l'essai de 11:27 (le `.h` date de 11:28), improbable pour celui de 17:34-17:52 (DLL 17:43 reconstruite avec la classe). Preuve de l'ordre : mtime du `.h` / de la DLL ci-dessus ; preuve que l'essai a tourne sur un binaire a jour : absente.
- H4 (le delegue `FHOLSpecDamageRule`, `HOLSpecEffectsLibrary.h:56`, ou le struct `FHOLSpecDamageInputs` non lie cote script) : non teste ; le brouillon lie correctement par `Rule.BindUFunction(Holder, n"ApplyRule")` sur un UObject (L38-39) donc un pointeur de fonction globale n'est pas en cause.
- H5 (« quick_check tombe a 0/0 ») : une erreur de compilation script annule tous les tests script, c'est le symptome attendu de H1, pas une cause distincte.
- Appelant de BindDamageRule dans `Source\` : AUCUN (`grep` : seulement la definition `HOLSpecEffectsLibrary.cpp:19` et les tests natifs via `SetNativeDamageRule`, `HOLSpecEffectsCombatTests.cpp:52`). Dans `Script\` de b7a8993c : AUCUN appel non plus. Donc meme corrige, H1 laisse `IsActive()` faux tant que le sous-systeme d'installation (brouillon SAURON-1106, perdu) n'est pas ecrit.

## 2. Plan d'instrumentation pour le lot C++ (rien n'a ete ecrit)
| Hypothese | Point | Ligne attendue qui nomme la cause |
|---|---|---|
| H1 / H4 (le script atteint-il le C++) | `HOLSpecEffectsLibrary.cpp:19` entree de BindDamageRule : `UE_LOG(LogTemp, Log, TEXT("SpecEffects: BindDamageRule called bound=%d"), Rule.IsBound())` | `SpecEffects: BindDamageRule called bound=1` = la liaison marche (H1/H4 hors de cause) ; ligne ABSENTE + erreur AS `No matching signatures to 'UHOLSpecEffectsLibrary::BindDamageRule'` dans le journal de compilation script = H1 ; correction : `HOLSpecEffects::BindDamageRule(Rule)` |
| H3 (reflexion) | meme fichier, `HOLSpecEffectsLibrary.cpp:~25` (apres UnbindDamageRule) ou un test : `FindObject<UClass>(nullptr, TEXT("/Script/HeroesOfLiberty.HOLSpecEffectsLibrary"))` et `FindFunctionByName("BindDamageRule")` | `SpecEffects: class=1 BindDamageRule=1 flags=BlueprintCallable|Static` ; `class=0` = binaire ancien |
| Cvar / liaison (IsActive faux) | `HOLSpecEffectsLibrary.cpp:44` dans IsActive : compteur `static int32 Asked` + `UE_LOG(... "SpecEffects: IsActive cvar=%d script=%d native=%d asked=%d", ...)` limite a la 1re et a chaque 1000e | `cvar=1 script=0 native=0` = aucune liaison (appelant absent, cf. section 1) ; `cvar=0` = reglage jamais mis |
| Le combat demande-t-il | `HOLCombatProcessor.cpp:3371` (bloc `if (UHOLSpecEffectsLibrary::IsActive())`) : compteur par pas, `UE_LOG(... "SpecEffects: combat asked N blows")` | `asked N>0` = le crochet est atteint |

Test C++ rouge prevu (`HOLSpecEffectsCombatTests.cpp`, a la suite de L173) : `HeroesOfLiberty.SpecEffects.LibraryIsReflected` : assert `UHOLSpecEffectsLibrary::StaticClass()->FindFunctionByName("BindDamageRule")` non nul avec `FUNC_BlueprintCallable | FUNC_Static`, idem UnbindDamageRule, et `FHOLSpecDamageInputs::StaticStruct()->FindPropertyByName("Base")` non nul ; rouge si la classe n'est pas reflechie. Le test rouge qui prouve H1 est un test SCRIPT (D838 : tout test non Mass est script) : `HOLSpecEffects_Test.as` appelle `HOLSpecEffects::BindDamageRule(Rule)` puis lit `HOLSpecEffects::...` ; l'effet asserte = un coup du combat change (ApplyDamageRule) apres liaison, cvar a 1. Besoin de C++ : seulement les 4 UE_LOG / compteurs ci-dessus (raison : mesure / diagnostic), 1 build dans le lot de la seance.

## 3. VERDICT : fusionner b7a8993c tel quel dans main
Changerait-il quoi que ce soit EN JEU (joueur ou IA) : NON. Preuves :
- `git log main..b7a8993c` : 5 commits (206d3695 test rouge, 19bc49da crochet, eb56b7d8, 211adb0f, b7a8993c test). `git diff --stat main...b7a8993c` : 5 fichiers, +365 -1.
- Le seul changement de comportement possible est `HOLCombatProcessor.cpp:3367-3381` : `if (UHOLSpecEffectsLibrary::IsActive())` ; `IsActive` (`HOLSpecEffectsLibrary.cpp:44`) = cvar `hol.Spec.Effects.Enabled` (defaut 0, `.cpp:11-14`) ET une regle liee. A 0 : `Damage` garde exactement la valeur calculee avant (le `const float` devient `float`, meme expression). A 1 : toujours inactif, car AUCUN appelant ne lie de regle (ni `Source\`, ni `Script\` de b7a8993c : section 1). Joueur et IA identiques.
- Thread : `HOLCombatProcessor.cpp:262` `bRequiresGameThreadExecution = true` et le crochet (L3367) est hors des `ParallelFor` (L1510, 1827, 1879) : `GetValueOnGameThread` sans risque.
- Fusion propre : `git merge-tree --write-tree main b7a8993c` rend un arbre (a0f31749), sans conflit ; main n'a pas touche `HOLCombatProcessor.cpp` ni `Tests\` depuis la base 806bff6b (stat vide).
Ajoute-t-il du C++ a compiler : OUI. Fichiers touches par type :
- C++ : `Source/HeroesOfLiberty/Simulation/HOLCombatProcessor.cpp` (+16 -1), `Simulation/HOLSpecEffectsLibrary.cpp` (+54, neuf), `Simulation/HOLSpecEffectsLibrary.h` (+87, neuf : 1 USTRUCT + 1 UCLASS, donc UHT et generated.h neufs).
- Test (C++) : `Source/HeroesOfLiberty/Tests/HOLSpecEffectsCombatTests.cpp` (+206, 2 tests FirstBlowRaisedByTheLaneRule, RuleGetsTheBlowInputs ; GDD : 2615/2615 vert, after_commit 17:51, build 56 s).
- Script : aucun. Donnees : aucune. Docs : `Docs/Archive/Journaux/SpecializationInProgress.md` (+2).
Cout cote main : un rebuild de la DLL (3 .cpp + HeroesOfLibertyTests) ; apres, `Script\Binds.Cache` reste ancien jusqu'au prochain paquet / cook (regeneration automatique, section 1), sans effet en editeur.

## Champs d'agent_rules.md
APPELS_DECLARES: 36 (arret a 45 vus ; 18:36 environ)
HEURE_DEBUT/HEURE_FIN: 18:28:45 / voir journal (avant 18:50)
PREMIER_BUILD: sans C++   BUILD: sans objet (aucun build, lecture seule)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: aucun (lecture seule) + assertit l'effet : sans objet   TEST_ROUGE_SEPARE: non (aucun test ecrit, lecture seule demandee)
COMMITS: 0 dans le worktree (lecture seule), merge_main_fait: non ; docs : 1 commit via commit_docs.ps1 -Only (journal de 11_Technologies.md)
TESTS: aucun lance ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE: FAIT : cause de l'absence dans Binds.Cache (cache ignore de git, ecrit seulement par cook, lu seulement hors editeur : sans rapport), hypotheses H1-H5 avec preuves, plan d'instrumentation, verdict de fusion. RESTE : lot C++ (4 UE_LOG / compteurs + test LibraryIsReflected), rejeu avec `HOLSpecEffects::BindDamageRule` (nom d'espace corrige) pour voir l'erreur AS reelle, sous-systeme d'installation script (UHOLSpecEffectsInstaller, brouillon SAURON-1106 a reecrire avec `HOLSpecEffects::`), puis test rouge et DamageRule.
NON VERIFIE: le texte exact de l'erreur AS (H1 n'est pas vue, seulement deduite de la convention de nommage du plugin et du fait qu'aucun script n'appelle par `UHOL*Library::`) ; l'absence d'effet en jeu est demontree par lecture, non rejouee ; le sens de `Namespace.RemoveFromEnd` avec la liste de suffixes de `UAngelscriptSettings` n'a pas ete lu (defauts du plugin supposes : `Library` retire, comme le montre `HOLAITechnology::` utilise dans `HOLAIBrain.as:641`).
PROCESSUS_DETACHES: voir journal (stray_processes lance en dernier geste)
ANOMALIES_PROCESSUS: deux appels Bash refuses une fois par le classifieur (hook rtk modifie l'entree), rejoues tels quels et acceptes ; aucun autre.
GIT_STATUS_PRINCIPALE: inchange hors docs voulus : oui (seuls ce rapport et le journal de 11_Technologies.md ajoutes)
