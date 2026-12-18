// What the AI calls "a hero" (GALADRIEL-1550, L8a, D681 (1); Auto_Journey_File prio:60 "Seigneur Damne, fiche du heros sans kit"). The AI used to compare a
// unit's type with n"Hero" (HOLAIBrain.as: the tutorial duel's enemy hero, the duel answer, the duel proposal); the Legions' hero is to be the Damned Lord
// (`DamnedLord`, Factions.csv Legions_Hero), so the question is asked by ROLE: a type is a hero when it is the Hero-role type of some faction
// (HOLFactionRulesRead::FindBuiltInRoleType = the built-in roles table, the one the Factions.csv is checked against; HOLAIWorker.as asks the Worker role the same way).
// The part in C++ (the Factions.csv switch and its built-in copy HOLFactionRules.cpp, the shown name HOLGameNames.cpp, the hero spawn type
// HOLStartRules::HeroTypeName) is not here: see Docs\Rapports\GALADRIEL-1550.md.
namespace HOLAIHero
{
	// The Hero-role types of the three factions as a list (no duplicate): the types the AI treats as a hero. The three arguments are what the roles
	// table names for the Dawn, the Legions and the Templars (HeroTypes() reads them from the built-in table, a test passes the real Factions.csv text's).
	TArray<FName> HeroTypesFrom(const FString& DawnType, const FString& LegionsType, const FString& TemplarsType)
	{
		TArray<FName> Types;
		if (!DawnType.IsEmpty())
			Types.AddUnique(FName(DawnType));
		if (!LegionsType.IsEmpty())
			Types.AddUnique(FName(LegionsType));
		if (!TemplarsType.IsEmpty())
			Types.AddUnique(FName(TemplarsType));
		return Types;
	}

	// The same, read from the built-in roles table (the table a match reads).
	TArray<FName> HeroTypes()
	{
		return HeroTypesFrom(HOLFactionRulesRead::FindBuiltInRoleType("Dawn", "Hero"), HOLFactionRulesRead::FindBuiltInRoleType("Legions", "Hero"),
			HOLFactionRulesRead::FindBuiltInRoleType("Templars", "Hero"));
	}

	// Whether the type is a hero's.
	bool IsHeroType(FName Type, const TArray<FName>& Types)
	{
		return Types.Contains(Type);
	}

	// The index in Summary.Enemies of the LAST enemy hero of the given owner slot (any slot when OwnerSlot is negative); -1 when none is seen.
	int FindEnemyHeroIndex(const FHOLAISummary& Summary, int OwnerSlot, const TArray<FName>& Types)
	{
		int Found = -1;
		for (int Index = 0; Index < Summary.Enemies.Num(); Index++)
		{
			if (IsHeroType(Summary.Enemies[Index].Type, Types) && (OwnerSlot < 0 || Summary.Enemies[Index].OwnerSlot == OwnerSlot))
				Found = Index;
		}
		return Found;
	}
}
