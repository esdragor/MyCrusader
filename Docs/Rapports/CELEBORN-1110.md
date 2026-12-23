# CELEBORN-1110 : preuve par la pose reelle du prix paye et de la porte a 50 % (prio:10, C4 de CELEBORN-1818)

RESULTAT : AUCUN commit. La tache est C++ (C4, `IssuePlaceLine`), prouvee par la chaine d'appel ; plafond de 3 C++ atteint (Faramir, Galadriel, Glorfindel) : fiche ci-dessous, rien de code, aucun test ecrit (un test script qui appelle `IssuePlaceLine` ne compile pas et casserait la compilation de tout `Script\`).

## Preuve "pas sans C++" (brief_commun 3f, L29-2)

1. Le script ne peut poser une piece de mur qu'avec `HOLCommandScript::IssuePlace(Commands, Player, Type, Location, Units, bQueue)` (`Source\HeroesOfLiberty\Commands\HOLCommandScriptLibrary.h:115`, `.cpp:270-286`).
2. `IssuePlace` remplit `Command.CostPercent` / `CostCellIndex` depuis `FHOLPlaceCostScope::Percent` / `CellIndex` (`.cpp:281-282`), statiques C++ valant `100` / `0` hors portee (`HOLConstructionCommand.h:52-72`) ; seul `AHOLPlayerController::DoPlaceBuilding` (`HOLPlayerController.cpp:3768`, RAII) les change. Aucune fonction script ne les expose.
3. `UHOLConstructionSubsystem::Place` ne memorise le prix paye que si `Order.CostPercent != 100` (`HOLConstructionSubsystem.cpp:615-618`, `SetPaidCost(Cost)`). Donc, par `IssuePlace`, `SetPaidCost` n'est JAMAIS atteint : la piece rembourse le prix de la table (repli), ce qui ne prouve pas le prix paye par part de ligne.
4. Autres chemins script : `HOLRpcBridge::OrderPlaceBuilding` (`HOLScriptRpcPlayerActor.cpp:456`) prend `CostPercent` mais exige un `AHOLPlayerController` (`DoPlaceBuilding`), absent du monde de test ; `HOLTestWorld::IssueAIPlaceOrder` passe par `IssuePlace` (100 %). Aucun contournement script.

Premier .cpp ou vit le manque : `HOLCommandScriptLibrary.cpp:270` (+ `.h:115`).

## Fiche C++ pour le lot de la seance (C4, 3 lignes, pas de jumeau)

`HOLCommandScriptLibrary.h` (apres `IssuePlace`) :
```
UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Commands")
static void IssuePlaceLine(UHOLCommandSubsystem* Commands, int32 PlayerIndex, FName TypeName, const FVector& Location, const TArray<int32>& UnitIds, bool bQueue, int32 CostPercent, int32 CostCellIndex);
```
`HOLCommandScriptLibrary.cpp` : corps actuel d'`IssuePlace` avec `Command.CostPercent = CostPercent; Command.CostCellIndex = CostCellIndex;` ; `IssuePlace` devient `IssuePlaceLine(Commands, PlayerIndex, TypeName, Location, UnitIds, bQueue, FHOLPlaceCostScope::Percent, FHOLPlaceCostScope::CellIndex)` (une seule source). `Yaw` reste lu de `FHOLPlaceYawScope`.
Pas de `Binds.Cache` a la main : l'editeur le regenere au build.

## Test script pret a coller APRES le build du lot (HOLWallRefund_Test.as, ou HOLGateRefund_Test.as ; ne PAS le mettre dans Script avant que C4 compile)

Hypotheses a verifier au premier run (non vues) : le monde de test a un `UHOLCommandSubsystem` (`HOLCommandScript::GetCommands()` sans contexte a l'usage dans `HOLPlayerOrdersBoard.as:107`; sinon `HOLTestWorld::GetWorldSubsystem(TestWorld, UHOLCommandSubsystem::StaticClass())`), le `UHOLConstructionBoard` script, `InitConstructionSubsystem` appele ; un point de pose valide (pas sur un batiment), 100 Bois au seat 0, un seat 0 non refuse.
```
// Real chain: IssuePlaceLine (pct 25, rank 0..3) -> AdvanceSteps (Place pays its share, SetPaidCost) -> IssueConstructionCancel -> AdvanceSteps (Cancel refunds the PAID).
void Test_PlacedWallLineThenCancelledGivesBackThePaid(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	AHOLGameState State = WRState(TestWorld);
	HOLTestWorld::InitConstructionSubsystem(TestWorld);
	FHOLResources Start;
	Start.Wood = 100;
	HOLTestWorld::SetSlotResources(TestWorld, 0, Start);
	UHOLCommandSubsystem Commands = HOLCommandScript::GetCommands(); // or GetWorldSubsystem, see the hypotheses
	TArray<int> NoBuilders;
	for (int Rank = 0; Rank < 4; Rank++)
		HOLCommandScript::IssuePlaceLine(Commands, 0, n"Palisade", FVector(2000.0 + Rank * 100.0, 2000.0, 0.0), NoBuilders, false, 25, Rank);
	HOLTestWorld::AdvanceSteps(TestWorld, 1);
	T.AssertEquals(4, HOLTestWorld::CountBuildings(TestWorld, n"Palisade", 0), "the 4 pieces are placed");
	const int Paid = 100 - HOLTestWorld::GetSlotResources(TestWorld, 0).Wood;
	T.AssertEquals(WRShare(5, 25, 0) + WRShare(5, 25, 1) + WRShare(5, 25, 2) + WRShare(5, 25, 3), Paid, "the line paid ceil(5 x 25 x 4 / 100) = 5 Wood in all (2 + 1 + 1 + 1), not 4 x 5");
	// cancel each foundation (find them by the test world's own list of buildings), AdvanceSteps, then:
	// T.AssertEquals(100, HOLTestWorld::GetSlotResources(TestWorld, 0).Wood, "the cancel gives back what was paid (5), not 4 x 5 = 20");
	// Gate: set each placed piece Finished (SetBuildingConstructionState), spawn the PalisadeGate site at (2000, 2000), UHOLWallLineBridge::RetireWallsUnderGate(GateSite) -> stock +2 (floor(5 x 50 / 100)).
	HOLTestWorld::DestroyTestWorld(TestWorld);
}
```
Rouge a faire VOIR par la session principale (le correctif existe deja dans main : 19f6ed84, 46c7a1e8 ; il n'y a donc pas de rouge naturel) : falsifier le test en remplacant l'attendu de la porte par 8 (regle D921) ou en retirant `SetPaidCost` (`HOLConstructionSubsystem.cpp:617`) : le Cancel rend alors 20 au lieu de 5, N-1/N.

## Champs agent_rules (13)

```
APPELS_DECLARES: 17 (lecture seule + 0 Edit de code)
HEURE_DEBUT/HEURE_FIN: 11:07:57 / 11:1x (Get-Date PowerShell)
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (rien a compiler : aucun fichier de code touche)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: aucun commit (pas de sha) + assertit l'effet : non applicable   TEST_ROUGE_SEPARE: non (la tache est C++ : C4, fiche ci-dessus ; plafond de 3 C++ atteint)
COMMITS: 0, dernier a - , merge_main_fait: non (rien a fusionner : worktree sur 5d30a4f6, walls-1520, 46c7a1e8 ancetre)
TESTS: aucun lance ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE: FAIT : chaine d'appel suivie jusqu'au premier .cpp (HOLCommandScriptLibrary.cpp:270), fiche C4 et test pret. RESTE : lot C++ (IssuePlaceLine), build, coller le test, rouge par falsification, puis a voir en jeu.
NON VERIFIE: rien execute ; les hypotheses du monde de test (UHOLCommandSubsystem, UHOLConstructionBoard, point de pose valide) et la forme exacte de GetCommands() sans contexte ne sont pas vues ; le test colle n'a jamais ete compile (IssuePlaceLine n'existe pas) ; chiffres 5 / 2 / 100 calcules a la main depuis WRShare et GetPercentRefundDown.
PROCESSUS_DETACHES: aucun (aucun processus lance)
ANOMALIES_PROCESSUS: aucune (la 2e tache de la file n'est pas prise : la file de Celeborn est C++ ou bloquee, plafond de 3 C++ atteint)
GIT_STATUS_PRINCIPALE: copie principale inchangee hors docs voulus (rapport + journal de Fortifications.md) : oui
```
