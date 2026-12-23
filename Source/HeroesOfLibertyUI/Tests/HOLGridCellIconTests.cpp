#include "Engine/Engine.h"
#include "Engine/LocalPlayer.h"
#include "Engine/Texture2D.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"
#include "HUD/HOLGameScreen.h"
#include "Misc/AutomationTest.h"
#include "Misc/ScopeExit.h"
#include "Player/HOLCommandGrid.h"
#include "Simulation/HOLHeroAbilityRules.h"
#include "UObject/UObjectGlobals.h"
#include "Widgets/HOLGridCell.h"

#if WITH_DEV_AUTOMATION_TESTS

// ARWEN-1156x (D1103, D1104, Docs/Rapports/INVENTAIRE-ICONES-1125.md): the command grid's cells had no place for an image; the icons that exist (21 units, 19 buildings, the hero's
// CloseRanks and Banner) are now put on the cells that name them. These tests read the real chain: the path the screen gives a command (the art asset's icon, else the conventional
// path) and the real cell that shows it.
namespace
{
	/** The 21 unit types with a texture of their own in Content/UI/Icons/Units (INVENTAIRE-ICONES-1125 A1). */
	const TCHAR* const OwnIconUnits[] = {
		TEXT("LightInfantry"), TEXT("LightInfantryNanite"), TEXT("Archer"), TEXT("Crossbowman"), TEXT("Arquebusier"), TEXT("PaviseCrossbowman"), TEXT("Spearman"),
		TEXT("Halberdier"), TEXT("ManAtArms"), TEXT("DamnedWarrior"), TEXT("Zombie"), TEXT("Monk"), TEXT("InfirmaryBrother"), TEXT("TempleSergeant"), TEXT("VirtuousKnight"),
		TEXT("LightCavalry"), TEXT("Ram"), TEXT("Mangonel"), TEXT("Peasant"), TEXT("King"), TEXT("Hero") };
	/** The 8 unit types whose art asset BORROWS another type's icon (A1): a path is given, the texture is the lender's. */
	const TCHAR* const BorrowedIconUnits[] = {
		TEXT("ArmedPilgrim"), TEXT("LayBrother"), TEXT("Cannon"), TEXT("Trebuchet"), TEXT("CrusadePreacher"), TEXT("LuminousMonk"), TEXT("Necromancer"), TEXT("Trapper") };
	/** The 19 building types with a texture in Content/UI/Icons/Buildings (A2). */
	const TCHAR* const IconBuildings[] = {
		TEXT("MainCentre"), TEXT("House"), TEXT("LumberCamp"), TEXT("MiningCamp"), TEXT("Mill"), TEXT("Barracks"), TEXT("Farm"), TEXT("Sanctuary"), TEXT("ArcheryRange"), TEXT("Market"),
		TEXT("SiegeWorkshop"), TEXT("Chapel"), TEXT("Stable"), TEXT("Forge"), TEXT("SecondaryCentre"), TEXT("TowerWood"), TEXT("Palisade"), TEXT("PalisadeGate"), TEXT("StoneWall") };

	bool LoadsTexture(const FString& Path)
	{
		return !Path.IsEmpty() && LoadObject<UTexture2D>(nullptr, *Path) != nullptr;
	}
}

// The path of a Produce / Build cell: every unit and building whose icon exists gets a path that loads a texture, the borrowing units a path too, the hero's two powers their T_Icon_*,
// and any other command none (its cell keeps the name alone).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellIconPathTest, "HeroesOfLiberty.UI.GridCell.IconPath",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellIconPathTest::RunTest(const FString& Parameters)
{
	int32 UnitsWithTexture = 0;
	for (const TCHAR* Type : OwnIconUnits)
	{
		const FString Path = UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Produce, FName(Type), EHOLHeroAbility::Aura, NAME_None);
		if (TestTrue(*FString::Printf(TEXT("the Produce cell of %s carries an icon path"), Type), !Path.IsEmpty()) && TestTrue(*FString::Printf(TEXT("%s loads a texture (%s)"), Type, *Path), LoadsTexture(Path)))
		{
			++UnitsWithTexture;
		}
	}
	TestEqual(TEXT("21 unit cells show an icon"), UnitsWithTexture, 21);

	for (const TCHAR* Type : BorrowedIconUnits)
	{
		// The art asset's Icon names the lender's texture (the registry reads the common DA_Art_<Type> itself without a game world).
		TestTrue(*FString::Printf(TEXT("the Produce cell of %s (borrowed icon) loads a texture"), Type),
			LoadsTexture(UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Produce, FName(Type), EHOLHeroAbility::Aura, NAME_None)));
	}

	int32 BuildingsWithTexture = 0;
	for (const TCHAR* Type : IconBuildings)
	{
		const FString Path = UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Build, FName(Type), EHOLHeroAbility::Aura, NAME_None);
		if (TestTrue(*FString::Printf(TEXT("the Build cell of %s carries an icon path"), Type), !Path.IsEmpty()) && TestTrue(*FString::Printf(TEXT("%s loads a texture (%s)"), Type, *Path), LoadsTexture(Path)))
		{
			++BuildingsWithTexture;
		}
	}
	TestEqual(TEXT("19 building cells show an icon"), BuildingsWithTexture, 19);

	TestTrue(TEXT("CloseRanks: its icon loads"), LoadsTexture(UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::HeroAbility, NAME_None, EHOLHeroAbility::CloseRanks, NAME_None)));
	TestTrue(TEXT("Banner: its icon loads"), LoadsTexture(UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::HeroAbility, NAME_None, EHOLHeroAbility::Banner, NAME_None)));
	TestNotEqual(TEXT("CloseRanks and Banner have their own icon"),
		UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::HeroAbility, NAME_None, EHOLHeroAbility::CloseRanks, NAME_None),
		UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::HeroAbility, NAME_None, EHOLHeroAbility::Banner, NAME_None));

	TestTrue(TEXT("an order (Stop) has no icon"), UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Stop, NAME_None, EHOLHeroAbility::Aura, NAME_None).IsEmpty());
	TestTrue(TEXT("a Produce cell without a type has no icon"), UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Produce, NAME_None, EHOLHeroAbility::Aura, NAME_None).IsEmpty());
	return true;
}

// The cache the script's panel applies (FHOLGridCellFill) and the real cell: the icon is set after the command, the name written by the cell does not change, a new command or
// ClearUnit drops the icon, a path that names no texture shows no icon.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellIconCellTest, "HeroesOfLiberty.UI.GridCell.IconCell",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellIconCellTest::RunTest(const FString& Parameters)
{
	const FString SpearmanPath = UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Produce, TEXT("Spearman"), EHOLHeroAbility::Aura, NAME_None);

	FHOLGridCellFill Fill;
	Fill.SetCommand(FText::FromString(TEXT("Lancier")), EHOLGridCellState::Ready);
	TestTrue(TEXT("a command alone has no icon"), Fill.IconPath.IsEmpty());
	Fill.SetIcon(SpearmanPath);
	TestEqual(TEXT("the fill keeps the icon for the cell"), Fill.IconPath, SpearmanPath);
	Fill.SetCommand(FText::FromString(TEXT("Maison")), EHOLGridCellState::Ready);
	TestTrue(TEXT("a new command drops the icon"), Fill.IconPath.IsEmpty());
	Fill.SetIcon(SpearmanPath);
	Fill.ClearUnit();
	TestTrue(TEXT("a cleared fill has no icon"), Fill.IconPath.IsEmpty());

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	ULocalPlayer* Player = NewObject<ULocalPlayer>(GEngine);
	APlayerController* Controller = World->SpawnActor<APlayerController>();
	Controller->Player = Player;
	Player->PlayerController = Controller;
	if (!World->GetPlayerControllerIterator())
	{
		World->AddController(Controller);
	}
	ON_SCOPE_EXIT
	{
		GEngine->DestroyWorldContext(World);
		World->DestroyWorld(false);
	};

	UHOLGridCell* Cell = CreateWidget<UHOLGridCell>(Controller);
	if (!TestNotNull(TEXT("the cell is built"), Cell))
	{
		return false;
	}
	const FText Name = FText::FromString(TEXT("Lancier"));
	Cell->SetCommand(Name, EHOLGridCellState::Ready);
	TestFalse(TEXT("a command alone shows no icon"), Cell->HasIcon());

	Cell->SetIcon(SpearmanPath);
	TestTrue(TEXT("the icon is on the cell"), Cell->HasIcon());
	TestEqual(TEXT("the cell reports the path it shows"), Cell->GetIconPath(), SpearmanPath);
	TestEqual(TEXT("the name the cell writes is unchanged"), Cell->DescribeContent(), Name.ToString());

	Cell->SetTooltip(Name, FHOLResources(), FHOLResources(), FText::FromString(TEXT("Infanterie")));
	Cell->SetCommand(Name, EHOLGridCellState::Greyed);
	TestFalse(TEXT("a new command drops the icon"), Cell->HasIcon());

	Cell->SetIcon(SpearmanPath);
	Cell->ClearUnit();
	TestFalse(TEXT("a cleared cell shows no icon"), Cell->HasIcon());

	Cell->SetCommand(Name, EHOLGridCellState::Ready);
	Cell->SetIcon(TEXT("/Game/UI/Icons/Units/T_Unit_NoSuchUnit.T_Unit_NoSuchUnit"));
	TestFalse(TEXT("a path that names no texture shows no icon"), Cell->HasIcon());
	TestEqual(TEXT("the name stays alone then"), Cell->DescribeContent(), Name.ToString());

	// A lock keeps what the cell shows now, its icon too.
	Cell->SetCommand(Name, EHOLGridCellState::Ready);
	Cell->SetIcon(SpearmanPath);
	Cell->LockWithReason(FText::FromString(TEXT("Verrouille")));
	TestTrue(TEXT("a locked cell keeps its icon"), Cell->HasIcon());
	TestEqual(TEXT("a locked cell is disabled"), Cell->GetState(), EHOLGridCellState::Disabled);
	return true;
}

#endif
