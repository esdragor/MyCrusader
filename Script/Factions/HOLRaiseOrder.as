// GALADRIEL-2230 (D1029 = A): the Necromancer's raise as a playable order. The rules stay in HOLCorpseRules.as and HOLRaiseRules.as (one source); this is the
// glue over the C++ log of deaths (UHOLUnitSubsystem::RecordUnitDeath, read by HOLUnitScript::GetRecentDeaths): which logged body a raise takes, where it
// stands. The RPC (HOLRpcPlayer.as StartRaise / TickPendingRaises) runs the channel and spawns the Skeleton. Tested in Script/Tests/HOLRaiseOrder_Test.as.
namespace HOLRaiseOrder
{
	// Not a row of UnitAbilities.csv (the raise has no cool-down, only a channel): an id past the table's.
	const int AbilityId = 100;

	// What a raised body becomes: the Legions' Spearman, shown as "Lancier squelette" (FactionOverrides.csv); the ONE line to change if the Skeleton gets its own row (Placeholders.txt).
	FName SkeletonType()
	{
		return n"Spearman";
	}

	// The channel is cancelled when the Necromancer walks more than 1 m from where it began (a new order moves it).
	bool MovedAway(const FVector& Start, const FVector& Now)
	{
		const float Dx = Now.X - Start.X;
		const float Dy = Now.Y - Start.Y;
		return Dx * Dx + Dy * Dy > 100.0f * 100.0f;
	}

	// The corpses of HOLCorpseRules over the logged deaths (lifetime 75 s, 60 per owner).
	FHOLCorpseStore StoreOf(const TArray<FHOLUnitDeathRecord>& Deaths)
	{
		FHOLCorpseStore Store = HOLCorpseRules::MakeStore(HOLCorpseRules::DefaultLifetime(), HOLCorpseRules::DefaultCapPerOwner());
		for (int Each = 0; Each < Deaths.Num(); Each++)
		{
			HOLCorpseRules::Add(Store, Deaths[Each].OwnerSlot, Deaths[Each].TypeName, Deaths[Each].Location, Deaths[Each].TimeSeconds);
		}
		return Store;
	}

	// The Sequence of the logged death a raise from From takes at time Now (nearest fresh body within 12 m, HOLCorpseRules::FindNearest), -1 when none.
	int PickSequence(const TArray<FHOLUnitDeathRecord>& Deaths, const FVector& From, float Now)
	{
		FHOLCorpseStore Store = StoreOf(Deaths);
		const int Index = HOLCorpseRules::FindNearest(Store, From, HOLCorpseRules::DefaultRaiseRange(), Now);
		if (Index < 0)
			return -1;
		for (int Each = 0; Each < Deaths.Num(); Each++)
		{
			if (Deaths[Each].OwnerSlot == Store.Corpses[Index].Owner && Deaths[Each].TimeSeconds == Store.Corpses[Index].Born && Deaths[Each].Location.X == Store.Corpses[Index].Where.X && Deaths[Each].Location.Y == Store.Corpses[Index].Where.Y)
				return Deaths[Each].Sequence;
		}
		return -1;
	}

	// D1007 (GALADRIEL-1304): PickSequence with the Legions' Blood Altars: a body lying within the Altar radius of an Altar of its OWN seat stays usable 50 % longer
	// (75 s -> 112.5 s, once, never stacked: HOLBloodAltar::CorpseLifetimeMs). AltarSlots[i] / AltarPositions[i] = the owner seat and the XY (cm) of each standing Altar.
	// STUB (red first): ignores the Altars.
	int PickSequenceNearAltars(const TArray<FHOLUnitDeathRecord>& Deaths, const FVector& From, float Now, const TArray<int>& AltarSlots, const TArray<FVector2D>& AltarPositions)
	{
		return PickSequence(Deaths, From, Now);
	}

	// Where the logged death of Sequence lies (zero when it is not in the list).
	FVector WhereOf(const TArray<FHOLUnitDeathRecord>& Deaths, int Sequence)
	{
		for (int Each = 0; Each < Deaths.Num(); Each++)
		{
			if (Deaths[Each].Sequence == Sequence)
				return Deaths[Each].Location;
		}
		return FVector(0, 0, 0);
	}
}