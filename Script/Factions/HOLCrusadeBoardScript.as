// The server's Templar crusade board (SAURON-1128c, GDD 13.7), the script side of UHOLCrusadeBoard: UHOLCrusadeSubsystem (C++, the state per
// slot) counts, measures and keeps; the rules are HOLCrusadeBonuses.as, HOLCrusadeRules.as and HOLCrusadeCooldowns.as (one source). The
// bridge's structures are converted here to the rules' own; every number passed to a rule is the rule's own constant. Server and solo only.
// Tested by HeroesOfLiberty.Crusade.ComposeChain / Glory / Cooldowns.
class UHOLCrusadeBoardScript : UHOLCrusadeBoard
{
	FHOLCrusadeFronts ToFronts(const FHOLCrusadeBoardFronts& In)
	{
		FHOLCrusadeFronts Fronts;
		Fronts.MainCooldown = In.MainCooldown;
		Fronts.MiniCooldown = In.MiniCooldown;
		return Fronts;
	}

	FHOLCrusadeBoardFronts FromFronts(const FHOLCrusadeFronts& In)
	{
		FHOLCrusadeBoardFronts Fronts;
		Fronts.MainCooldown = In.MainCooldown;
		Fronts.MiniCooldown = In.MiniCooldown;
		return Fronts;
	}

	FHOLCrusadeBoardGain FromGain(const FHOLGloryGain& In)
	{
		FHOLCrusadeBoardGain Gain;
		Gain.Ranks = In.Ranks;
		Gain.Gold = In.Gold;
		Gain.bCapped = In.Capped;
		return Gain;
	}

	UFUNCTION(BlueprintOverride)
	FHOLCrusadeBoardCounts CrusadeReadCounts(int Slot)
	{
		return HOLCrusadeCounts::ReadCounts(Slot);
	}

	UFUNCTION(BlueprintOverride)
	FHOLCrusadeBoardSize CrusadeCompose(const FHOLCrusadeBoardInputs& Inputs)
	{
		FHOLCrusadeBonusInputs In;
		In.Commanderies = Inputs.Commanderies;
		In.Tier = Inputs.Tier;
		In.Citadels = Inputs.Citadels;
		In.PreacherMarchSeconds = Inputs.PreacherMarchSeconds;
		In.GloryRanks = Inputs.GloryRanks;
		const FHOLCrusadeSize Size = HOLCrusadeBonuses::ComposeCall(In);
		FHOLCrusadeBoardSize Answer;
		Answer.Commanderies = Size.Commanderies;
		Answer.Envelope = Size.Envelope;
		Answer.Troops = Size.Troops;
		Answer.Veterans = Size.Veterans;
		Answer.MalteseCannons = Size.MalteseCannons;
		Answer.MalteseArquebusiers = Size.MalteseArquebusiers;
		Answer.Total = Size.Total;
		return Answer;
	}

	UFUNCTION(BlueprintOverride)
	FHOLCrusadeBoardGain CrusadeMainSuccess(int Ranks, int Contingents, int MainCallGold)
	{
		return FromGain(HOLCrusadeBonuses::MainCallSuccess(Ranks, Contingents, HOLCrusadeBonuses::MaxGloryRanksPerContingent, MainCallGold));
	}

	UFUNCTION(BlueprintOverride)
	FHOLCrusadeBoardGain CrusadeDuelVictory(int Ranks, int Contingents)
	{
		return FromGain(HOLCrusadeBonuses::DuelVictory(Ranks, Contingents, HOLCrusadeBonuses::MaxGloryRanksPerContingent));
	}

	UFUNCTION(BlueprintOverride)
	FHOLCrusadeBoardMini CrusadeResolveMini(bool bSucceeded, int MainCallGold)
	{
		const HOLCrusadeRules::FHOLMiniCrusadeOutcome Outcome = HOLCrusadeRules::ResolveMiniCrusade(bSucceeded, MainCallGold,
			HOLCrusadeRules::MiniCrusadeGoldPercent, HOLCrusadeRules::MiniCrusadeDisillusionSeconds,
			HOLCrusadeRules::MiniCrusadeNormalCooldownSeconds, HOLCrusadeRules::MiniCrusadeLongCooldownSeconds);
		FHOLCrusadeBoardMini Answer;
		Answer.Gold = Outcome.Gold;
		Answer.GloryRanks = Outcome.GloryRanks;
		Answer.bTroopsControllable = Outcome.TroopsControllable;
		Answer.bDisillusion = Outcome.Disillusion;
		Answer.DisillusionSeconds = Outcome.DisillusionSeconds;
		Answer.CooldownSeconds = Outcome.CooldownSeconds;
		return Answer;
	}

	UFUNCTION(BlueprintOverride)
	FHOLCrusadeBoardFronts CrusadeFrontsStart(const FHOLCrusadeBoardFronts& Fronts, bool bMain, int Seconds)
	{
		if (bMain)
			return FromFronts(HOLCrusadeCooldowns::StartMain(ToFronts(Fronts), Seconds));
		return FromFronts(HOLCrusadeCooldowns::StartMini(ToFronts(Fronts), Seconds));
	}

	UFUNCTION(BlueprintOverride)
	FHOLCrusadeBoardFronts CrusadeFrontsTick(const FHOLCrusadeBoardFronts& Fronts, int DeltaSeconds)
	{
		return FromFronts(HOLCrusadeCooldowns::Tick(ToFronts(Fronts), DeltaSeconds));
	}

	UFUNCTION(BlueprintOverride)
	FHOLCrusadeBoardFronts CrusadeFrontsResetMini(const FHOLCrusadeBoardFronts& Fronts)
	{
		return FromFronts(HOLCrusadeCooldowns::ResetMini(ToFronts(Fronts)));
	}

	UFUNCTION(BlueprintOverride)
	bool CrusadeFrontsCanLaunch(const FHOLCrusadeBoardFronts& Fronts, bool bMain)
	{
		if (bMain)
			return HOLCrusadeCooldowns::CanLaunchMain(ToFronts(Fronts));
		return HOLCrusadeCooldowns::CanLaunchMini(ToFronts(Fronts));
	}
}
