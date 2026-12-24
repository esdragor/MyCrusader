// SAURON-1125md (ENONCES-1125m G-5b, D839): the script side of UHOLGridFaceBridge (Source/HeroesOfLiberty/Player/HOLGridFaceBridge.h).
// UHOLGameScreen::RefreshGrid asks GetCellFace with the cell's command as ints and the facts it read from the game state; this class builds the
// view the rule wants (HOLCommandGridFace::GetCellFace, GLORFINDEL-1125mc) and copies its FHOLGridCellLookView into FHOLGridFaceAnswer.
// Envelope only: the rule has ONE source, GetCellFace. NOT COMPILED when written.
// Lives in Script/Player (never Dev / Developers / Examples / Editor: those folders are skipped on the server and the client).

namespace HOLGridFaceBridgeScript
{
	// HALDIR-0115a (L64 prio:69): bPack and the three greying facts of a Produce / Build cell come from the C++ hook (defaults keep the older callers, HOLNecroCurse_Test).
	FHOLGridFaceAnswer FaceFromBridge(int Command, int Ability, bool bGreyed, int CommandCooldownSeconds, int FactCooldownSeconds, int UnlockLevel, const TArray<int>& Numbers,
		bool bPack = false, bool bQueueFull = false, bool bTierBlocked = false, bool bMissingResources = false)
	{
		// The C++ EHOLGridCommand and the script EHOLGridCommandKind list the same commands in the same order (see HOLGridActionBridge.as).
		FHOLGridCommandView CellView;
		CellView.Command = EHOLGridCommandKind(Command);
		CellView.Ability = Ability;
		CellView.bGreyed = bGreyed;
		CellView.CooldownSeconds = CommandCooldownSeconds;
		CellView.bPack = bPack;

		FHOLGridFaceFacts Facts;
		Facts.CooldownSeconds = FactCooldownSeconds;
		Facts.UnlockLevel = UnlockLevel;
		Facts.Numbers = Numbers;
		Facts.bQueueFull = bQueueFull;
		Facts.bTierBlocked = bTierBlocked;
		Facts.bMissingResources = bMissingResources;

		FHOLGridCellLookView Look = HOLCommandGridFace::GetCellFace(CellView, Facts);
		FHOLGridFaceAnswer Answer;
		Answer.Label = Look.Label;
		Answer.State = int(Look.State);
		Answer.TooltipName = Look.TooltipName;
		Answer.TooltipEffect = Look.TooltipEffect;
		Answer.ReportName = Look.ReportName;
		return Answer;
	}

	// GALADRIEL-1650s (D1104): a specialization cell of the main Forum: the face the single table gives (HOLSpecializationNames::Face), copied.
	FHOLGridFaceAnswer SpecializationFaceFromBridge(int Faction, int Tier, int Option, bool bRunning, int RemainingMs)
	{
		const FHOLSpecializationFace Face = HOLSpecializationNames::Face(Faction, Tier, Option, bRunning, RemainingMs);
		FHOLGridFaceAnswer Answer;
		Answer.Label = Face.Label;
		Answer.State = Face.bGreyed ? 1 : 0;
		Answer.TooltipName = Face.TooltipName;
		Answer.TooltipEffect = Face.TooltipEffect;
		Answer.IconKey = Face.IconKey;
		Answer.IconCommand = Face.IconCommand;
		Answer.Status = Face.Status;
		return Answer;
	}
}

class UHOLGridFaceScript : UHOLGridFaceBridge
{
	UFUNCTION(BlueprintOverride)
	FHOLGridFaceAnswer GetCellFace(int Command, int Ability, bool bGreyed, int CommandCooldownSeconds, int FactCooldownSeconds, int UnlockLevel, const TArray<int>& Numbers,
		bool bPack, bool bQueueFull, bool bTierBlocked, bool bMissingResources)
	{
		return HOLGridFaceBridgeScript::FaceFromBridge(Command, Ability, bGreyed, CommandCooldownSeconds, FactCooldownSeconds, UnlockLevel, Numbers, bPack, bQueueFull, bTierBlocked, bMissingResources);
	}

	UFUNCTION(BlueprintOverride)
	FHOLGridFaceAnswer GetSpecializationFace(int Faction, int Tier, int Option, bool bRunning, int RemainingMs)
	{
		return HOLGridFaceBridgeScript::SpecializationFaceFromBridge(Faction, Tier, Option, bRunning, RemainingMs);
	}
}
