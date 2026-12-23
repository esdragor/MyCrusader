#include "Blueprint/WidgetTree.h"
#include "Components/Widget.h"
#include "Engine/Engine.h"
#include "Engine/LocalPlayer.h"
#include "Engine/Texture2D.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"
#include "HUD/HOLGameScreen.h"
#include "Match/HOLResources.h"
#include "Misc/AutomationTest.h"
#include "Misc/PackageName.h"
#include "Misc/ScopeExit.h"
#include "Player/HOLCommandGrid.h"
#include "Simulation/HOLHeroAbilityRules.h"
#include "UObject/Package.h"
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
	TestTrue(TEXT("CloseRanks and Banner have their own icon"),
		UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::HeroAbility, NAME_None, EHOLHeroAbility::CloseRanks, NAME_None)
		!= UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::HeroAbility, NAME_None, EHOLHeroAbility::Banner, NAME_None));

	// ARWEN-1640o: the orders get their T_Order_* (OrderAbilityIcons below); the Forum's specialization choice stays without an icon (out of D1104's first lot).
	TestTrue(TEXT("a specialization choice has no icon"), UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Specialize, NAME_None, EHOLHeroAbility::Aura, NAME_None).IsEmpty());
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
	TestTrue(TEXT("a locked cell is disabled"), Cell->GetState() == EHOLGridCellState::Disabled);
	return true;
}

// ARWEN-1440i (D1104; RECETTE-1300 bug prio:4, ecran_hud_grille hud_grille_paysan / hud_grille_forum, hero_cells_dawn): a name on 2 lines (Camp de bucherons, Champ de tir,
// Porte de palissade, Rangs du Paladin) overlapped the bottom of the icon. D1104: a cell WITH an icon draws the icon, its key letter and its status (Bientot, greyed); its name
// is in its tooltip only. A cell WITHOUT an icon keeps its name in the cell, as before. The scenarios' reader (DescribeContent) still gives the command's name.
// C++ test (not Angelscript): SetIcon, SetStatus, DescribeContent / DescribeTooltip and the cell's text blocks are not reachable from the script (no UFUNCTION).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellIconHidesNameTest, "HeroesOfLiberty.UI.GridCell.IconHidesName",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellIconHidesNameTest::RunTest(const FString& Parameters)
{
	const FString LumberCampPath = UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Build, TEXT("LumberCamp"), EHOLHeroAbility::Aura, NAME_None);
	if (!TestTrue(TEXT("the LumberCamp icon loads (the test's icon)"), LoadsTexture(LumberCampPath)))
	{
		return false;
	}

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
	if (!TestNotNull(TEXT("the cell is built"), Cell) || !TestNotNull(TEXT("the cell has its widget tree"), Cell->WidgetTree.Get()))
	{
		return false;
	}
	const UWidget* NameText = Cell->WidgetTree->FindWidget(TEXT("UnitName"));
	const UWidget* KeyText = Cell->WidgetTree->FindWidget(TEXT("Key"));
	const UWidget* StatusText = Cell->WidgetTree->FindWidget(TEXT("StatusText"));
	if (!TestNotNull(TEXT("the cell has its name text"), NameText) || !TestNotNull(TEXT("the cell has its key text"), KeyText)
		|| !TestNotNull(TEXT("the cell has its status text"), StatusText))
	{
		return false;
	}
	auto IsDrawn = [](const UWidget* Widget)
	{
		return Widget && Widget->GetVisibility() != ESlateVisibility::Collapsed && Widget->GetVisibility() != ESlateVisibility::Hidden;
	};

	const FText Name = FText::FromString(TEXT("Camp de bucherons"));
	Cell->SetKey(FText::FromString(TEXT("Z")));
	Cell->SetCommand(Name, EHOLGridCellState::Ready);
	TestTrue(TEXT("a cell without an icon draws its name"), IsDrawn(NameText));

	Cell->SetIcon(LumberCampPath);
	TestTrue(TEXT("the icon is on the cell"), Cell->HasIcon());
	TestFalse(TEXT("a cell with an icon does not draw its name (D1104: the name is in the tooltip)"), IsDrawn(NameText));
	TestTrue(TEXT("a cell with an icon keeps its key letter"), IsDrawn(KeyText));
	FHOLResources Cost;
	Cost[EHOLResource::Wood] = 100;
	Cell->SetTooltip(Name, Cost, FHOLResources(), FText::FromString(TEXT("Depot de bois")));
	TestTrue(*FString::Printf(TEXT("the tooltip of a cell with an icon names the command (%s)"), *Cell->DescribeTooltip()), Cell->DescribeTooltip().StartsWith(Name.ToString()));
	TestEqual(TEXT("the scenarios still read the command's name on a cell with an icon"), Cell->DescribeContent(), Name.ToString());

	// A greyed cell with an icon and a status: the status stays drawn, the name does not.
	Cell->SetCommand(Name, EHOLGridCellState::Greyed);
	Cell->SetIcon(LumberCampPath);
	Cell->SetStatus(FText::FromString(TEXT("Bientot")));
	TestFalse(TEXT("a greyed cell with an icon and a status does not draw its name"), IsDrawn(NameText));
	TestTrue(TEXT("a greyed cell with an icon keeps its status"), IsDrawn(StatusText));
	TestTrue(*FString::Printf(TEXT("the scenarios read the status of a cell with an icon (%s)"), *Cell->DescribeContent()), Cell->DescribeContent().Contains(TEXT("Bientot")));

	// A path that loads no texture: no icon, the name is drawn as before.
	Cell->SetCommand(Name, EHOLGridCellState::Ready);
	Cell->SetIcon(TEXT("/Game/UI/Icons/Buildings/T_Building_NoSuchBuilding.T_Building_NoSuchBuilding"));
	TestTrue(TEXT("a cell whose icon path loads nothing draws its name"), IsDrawn(NameText));

	// A cell reused for a command without an icon draws its name again.
	Cell->SetCommand(Name, EHOLGridCellState::Ready);
	Cell->SetIcon(LumberCampPath);
	Cell->SetCommand(FText::FromString(TEXT("Chapelle de campagne")), EHOLGridCellState::Greyed);
	TestTrue(TEXT("a cell reused for a command without an icon draws its name again"), IsDrawn(NameText));
	TestEqual(TEXT("and it is the new name"), Cell->DescribeContent(), FString(TEXT("Chapelle de campagne")));

	// A lock keeps the icon, the name stays out of the cell and in the tooltip.
	Cell->SetCommand(Name, EHOLGridCellState::Ready);
	Cell->SetIcon(LumberCampPath);
	Cell->LockWithReason(FText::FromString(TEXT("Verrouille")));
	TestTrue(TEXT("a locked cell keeps its icon"), Cell->HasIcon());
	TestFalse(TEXT("a locked cell with an icon does not draw its name"), IsDrawn(NameText));
	TestTrue(*FString::Printf(TEXT("the locked cell's tooltip names the command (%s)"), *Cell->DescribeTooltip()), Cell->DescribeTooltip().StartsWith(Name.ToString()));
	return true;
}

// ARWEN-1440i (RECETTE-1300 bug prio:4): the two cells seen without an icon get a PROVISIONAL one (Placeholders.txt): the Field Chapel (V cell of the Peasant, Dawn; no mesh, its art
// asset borrows the Chapel's icon) and the Paladin's Last Bulwark (E cell, level 10 ultimate; borrows the hero's Aura icon, the protection around the hero, which is on no grid cell).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellProvisionalIconsTest, "HeroesOfLiberty.UI.GridCell.ProvisionalIcons",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellProvisionalIconsTest::RunTest(const FString& Parameters)
{
	const FString FieldChapel = UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Build, TEXT("FieldChapel"), EHOLHeroAbility::Aura, NAME_None);
	TestTrue(*FString::Printf(TEXT("the Build cell of FieldChapel loads a texture (%s)"), *FieldChapel), LoadsTexture(FieldChapel));
	const FString LastBulwark = UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::HeroAbility, NAME_None, EHOLHeroAbility::LastBulwark, NAME_None);
	TestTrue(*FString::Printf(TEXT("the Last Bulwark cell loads a texture (%s)"), *LastBulwark), LoadsTexture(LastBulwark));
	TestTrue(TEXT("the Last Bulwark icon is not the A or Z cell's (CloseRanks, Banner)"),
		LastBulwark != UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::HeroAbility, NAME_None, EHOLHeroAbility::CloseRanks, NAME_None)
		&& LastBulwark != UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::HeroAbility, NAME_None, EHOLHeroAbility::Banner, NAME_None));
	return true;
}

// ARWEN-1640o (D1104, the user's choice of 2026-12-23: generated 2D icons for 8 orders and 11 abilities, Saved\IconesOrdresCapacites_2026-12-24\prompts.txt): every order and ability cell
// names its texture, /Game/UI/Icons/Orders/T_Order_<Name> or /Game/UI/Icons/Abilities/T_Ability_<Name>, ONE name per command (Deploy: Deploy to set the engine up, Undeploy to pack it).
// The textures do not exist yet: without its texture the path is empty (no load tried, no "Failed to find object" warning at each refresh) and the cell keeps its name; the Last
// Bulwark keeps the Aura's borrowed icon until T_Ability_LastBulwark is there. "With its texture" is played with a transient texture put in memory under the real path.
// C++ test (not Angelscript): GetGridCommandIconPath, SetIcon and DescribeContent are not reachable from the script (no UFUNCTION), as the tests above.
namespace
{
	/** A texture put in memory under /Game/UI/Icons/<Folder>/<Name> for the test's life, unless the real one is already there (then nothing is made or removed). */
	struct FHOLScopedIcon
	{
		UTexture2D* Texture = nullptr;

		FHOLScopedIcon(const TCHAR* Folder, const TCHAR* Name)
		{
			const FString PackageName = FString::Printf(TEXT("/Game/UI/Icons/%s/%s"), Folder, Name);
			if (FindObject<UTexture2D>(nullptr, *FString::Printf(TEXT("%s.%s"), *PackageName, Name)) || FPackageName::DoesPackageExist(PackageName))
			{
				return;
			}
			UPackage* Package = CreatePackage(*PackageName);
			Package->SetFlags(RF_Transient);
			Texture = NewObject<UTexture2D>(Package, FName(Name), RF_Transient);
		}

		~FHOLScopedIcon()
		{
			if (!Texture)
			{
				return;
			}
			UPackage* Package = Texture->GetPackage();
			Texture->Rename(nullptr, GetTransientPackage(), REN_DontCreateRedirectors | REN_NonTransactional);
			Texture->MarkAsGarbage();
			Package->Rename(*MakeUniqueObjectName(nullptr, UPackage::StaticClass(), TEXT("HOLScopedIconGone")).ToString(), nullptr, REN_DontCreateRedirectors | REN_NonTransactional);
			Package->MarkAsGarbage();
		}
	};

	struct FHOLOrderAbilityIcon
	{
		EHOLGridCommand Command;
		bool bPack;
		EHOLHeroAbility Ability;
		const TCHAR* Folder;
		const TCHAR* Name;
	};

	/** The 8 order faces and the 11 abilities of D1104 (Dematerialize and PlaceTrap have no grid cell: none here). */
	const FHOLOrderAbilityIcon OrderAbilityIcons[] = {
		{ EHOLGridCommand::AttackMove, false, EHOLHeroAbility::Aura, TEXT("Orders"), TEXT("T_Order_AttackMove") },
		{ EHOLGridCommand::Patrol, false, EHOLHeroAbility::Aura, TEXT("Orders"), TEXT("T_Order_Patrol") },
		{ EHOLGridCommand::Stop, false, EHOLHeroAbility::Aura, TEXT("Orders"), TEXT("T_Order_Stop") },
		{ EHOLGridCommand::Hold, false, EHOLHeroAbility::Aura, TEXT("Orders"), TEXT("T_Order_Hold") },
		{ EHOLGridCommand::Deploy, false, EHOLHeroAbility::Aura, TEXT("Orders"), TEXT("T_Order_Deploy") },
		{ EHOLGridCommand::Deploy, true, EHOLHeroAbility::Aura, TEXT("Orders"), TEXT("T_Order_Undeploy") },
		{ EHOLGridCommand::CancelConstruction, false, EHOLHeroAbility::Aura, TEXT("Orders"), TEXT("T_Order_CancelConstruction") },
		{ EHOLGridCommand::UngarrisonAll, false, EHOLHeroAbility::Aura, TEXT("Orders"), TEXT("T_Order_UngarrisonAll") },
		{ EHOLGridCommand::LightSeal, false, EHOLHeroAbility::Aura, TEXT("Abilities"), TEXT("T_Ability_LightSeal") },
		{ EHOLGridCommand::KnightChallenge, false, EHOLHeroAbility::Aura, TEXT("Abilities"), TEXT("T_Ability_KnightChallenge") },
		{ EHOLGridCommand::NecroticCurse, false, EHOLHeroAbility::Aura, TEXT("Abilities"), TEXT("T_Ability_NecroticCurse") },
		{ EHOLGridCommand::NecroticRage, false, EHOLHeroAbility::Aura, TEXT("Abilities"), TEXT("T_Ability_NecroticRage") },
		{ EHOLGridCommand::CrusadeCall, false, EHOLHeroAbility::Aura, TEXT("Abilities"), TEXT("T_Ability_CrusadeCall") },
		{ EHOLGridCommand::RaiseCorpse, false, EHOLHeroAbility::Aura, TEXT("Abilities"), TEXT("T_Ability_RaiseCorpse") },
		{ EHOLGridCommand::AlarmBell, false, EHOLHeroAbility::Aura, TEXT("Abilities"), TEXT("T_Ability_AlarmBell") },
		{ EHOLGridCommand::GreatHarvest, false, EHOLHeroAbility::Aura, TEXT("Abilities"), TEXT("T_Ability_GreatHarvest") },
		{ EHOLGridCommand::HeroAbility, false, EHOLHeroAbility::LastBulwark, TEXT("Abilities"), TEXT("T_Ability_LastBulwark") } };

	FString IconObjectPath(const TCHAR* Folder, const TCHAR* Name)
	{
		return FString::Printf(TEXT("/Game/UI/Icons/%s/%s.%s"), Folder, Name, Name);
	}

	FString OrderAbilityPath(const FHOLOrderAbilityIcon& Icon)
	{
		return UHOLGameScreen::GetGridCommandIconPath(Icon.Command, NAME_None, Icon.Ability, NAME_None, Icon.bPack);
	}
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellOrderAbilityIconsTest, "HeroesOfLiberty.UI.GridCell.OrderAbilityIcons",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellOrderAbilityIconsTest::RunTest(const FString& Parameters)
{
	const FString AuraPath = TEXT("/Game/UI/Icons/T_Icon_Aura.T_Icon_Aura");
	// Without its texture (the state of 2026-12-23): no path, the Last Bulwark the Aura's. A texture already imported is expected under its own path.
	for (const FHOLOrderAbilityIcon& Icon : OrderAbilityIcons)
	{
		const bool bThere = FPackageName::DoesPackageExist(FString::Printf(TEXT("/Game/UI/Icons/%s/%s"), Icon.Folder, Icon.Name));
		const bool bLastBulwark = Icon.Command == EHOLGridCommand::HeroAbility;
		const FString Expected = bThere ? IconObjectPath(Icon.Folder, Icon.Name) : bLastBulwark ? AuraPath : FString();
		TestEqual(*FString::Printf(TEXT("%s %s: the path its cell gets"), Icon.Name, bThere ? TEXT("(imported)") : TEXT("(no texture yet)")), OrderAbilityPath(Icon), Expected);
	}

	// With its texture: each command names its own, and the two faces of Deploy are two textures.
	for (const FHOLOrderAbilityIcon& Icon : OrderAbilityIcons)
	{
		const FHOLScopedIcon Scoped(Icon.Folder, Icon.Name);
		TestEqual(*FString::Printf(TEXT("%s (texture there): the path its cell gets"), Icon.Name), OrderAbilityPath(Icon), IconObjectPath(Icon.Folder, Icon.Name));
		TestTrue(*FString::Printf(TEXT("%s (texture there): the path loads it"), Icon.Name), LoadsTexture(OrderAbilityPath(Icon)));
	}
	{
		const FHOLScopedIcon Deploy(TEXT("Orders"), TEXT("T_Order_Deploy"));
		const FHOLScopedIcon Undeploy(TEXT("Orders"), TEXT("T_Order_Undeploy"));
		TestNotEqual(TEXT("Mount and Dismount show two textures"), UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Deploy, NAME_None, EHOLHeroAbility::Aura, NAME_None, false),
			UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Deploy, NAME_None, EHOLHeroAbility::Aura, NAME_None, true));
	}
	if (!FPackageName::DoesPackageExist(TEXT("/Game/UI/Icons/Abilities/T_Ability_LastBulwark")))
	{
		TestEqual(TEXT("the Last Bulwark borrows the Aura's again once its texture is gone"),
			UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::HeroAbility, NAME_None, EHOLHeroAbility::LastBulwark, NAME_None), AuraPath);
	}
	TestTrue(TEXT("CloseRanks keeps its T_Icon (out of this lot)"),
		UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::HeroAbility, NAME_None, EHOLHeroAbility::CloseRanks, NAME_None).EndsWith(TEXT("T_Icon_CloseRanks")));

	// The real cell: an order without its texture keeps its name in the cell; with it, it shows the icon and the scenarios still read the name.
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
	if (!TestNotNull(TEXT("the cell is built"), Cell) || !TestNotNull(TEXT("the cell has its widget tree"), Cell->WidgetTree.Get()))
	{
		return false;
	}
	const UWidget* NameText = Cell->WidgetTree->FindWidget(TEXT("UnitName"));
	const FText Name = FText::FromString(TEXT("Attaque"));
	if (!FPackageName::DoesPackageExist(TEXT("/Game/UI/Icons/Orders/T_Order_AttackMove")))
	{
		Cell->SetCommand(Name, EHOLGridCellState::Ready);
		Cell->SetIcon(UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::AttackMove, NAME_None, EHOLHeroAbility::Aura, NAME_None));
		TestFalse(TEXT("AttackMove without its texture: no icon"), Cell->HasIcon());
		TestTrue(TEXT("AttackMove without its texture: its name is drawn"), NameText && NameText->GetVisibility() != ESlateVisibility::Collapsed && NameText->GetVisibility() != ESlateVisibility::Hidden);
		TestEqual(TEXT("AttackMove without its texture: the scenarios read its name"), Cell->DescribeContent(), Name.ToString());
	}
	{
		const FHOLScopedIcon Scoped(TEXT("Orders"), TEXT("T_Order_AttackMove"));
		Cell->SetCommand(Name, EHOLGridCellState::Ready);
		Cell->SetIcon(UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::AttackMove, NAME_None, EHOLHeroAbility::Aura, NAME_None));
		TestTrue(TEXT("AttackMove with its texture: the icon is on the cell"), Cell->HasIcon());
		TestEqual(TEXT("AttackMove with its texture: the scenarios still read its name"), Cell->DescribeContent(), Name.ToString());
	}
	return true;
}

// FARAMIR-1630t (D1104; user's choice 2026-12-23: one generated 2D icon per technology family, its level I / II / III written into the texture at import, so one texture per
// row of Tools/Data/Technologies.csv): a Research cell is given /Game/UI/Icons/Technologies/T_Tech_<Name>. Until those textures are imported (from 2026-12-24) the cell keeps its
// name and shows no icon, without a "Failed to find object" warning in the journal (the grid is drawn again at every change of the stock); once imported, the icon shows.
// C++ test (not Angelscript): GetGridCommandIconPath, SetIcon, HasIcon and DescribeContent are not reachable from the script (no UFUNCTION).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellResearchIconTest, "HeroesOfLiberty.UI.GridCell.ResearchIcon",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellResearchIconTest::RunTest(const FString& Parameters)
{
	const TCHAR* const Technologies[] = { TEXT("MeleeAttackI"), TEXT("MeleeAttackII"), TEXT("Liturgy") };
	for (const TCHAR* Technology : Technologies)
	{
		TestEqual(*FString::Printf(TEXT("the Research cell of %s is given T_Tech_%s"), Technology, Technology),
			UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Research, FName(Technology), EHOLHeroAbility::Aura, NAME_None),
			FString::Printf(TEXT("/Game/UI/Icons/Technologies/T_Tech_%s.T_Tech_%s"), Technology, Technology));
	}
	TestTrue(TEXT("a Research cell without a technology has no icon"),
		UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Research, NAME_None, EHOLHeroAbility::Aura, NAME_None).IsEmpty());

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
	// The path the cell is given (checked above), written out: the cell part stands on its own.
	const FString Path = TEXT("/Game/UI/Icons/Technologies/T_Tech_MeleeAttackII.T_Tech_MeleeAttackII");
	const bool bImported = FPackageName::DoesPackageExist(FPackageName::ObjectPathToPackageName(Path));
	const FText Name = FText::FromString(TEXT("Lames affutees II"));
	Cell->SetCommand(Name, EHOLGridCellState::Ready);
	const int32 WarningsBefore = ExecutionInfo.GetWarningTotal();
	Cell->SetIcon(Path);
	TestEqual(TEXT("a Research icon not imported yet writes no warning in the journal"), ExecutionInfo.GetWarningTotal(), WarningsBefore);
	TestEqual(TEXT("the scenarios read the technology's name"), Cell->DescribeContent(), Name.ToString());
	TestEqual(*FString::Printf(TEXT("the cell shows the icon if and only if T_Tech_MeleeAttackII is imported (%s)"), bImported ? TEXT("imported") : TEXT("not imported")),
		Cell->HasIcon(), bImported);
	return true;
}

#endif
