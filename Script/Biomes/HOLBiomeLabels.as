// The lobby's biome texts (Biomes B4, GDD D651 / D660, SAURON-2250): the name of each biome and the first choice of the list, "Defaut : <biome of
// the map>". LOCALIZED (namespace HOLBiomes, Game.po fr / en / ja), unlike FHOLBiome.Name (the French name hol.Art.Light accepts). The map's own
// biome is the Biome column of Tools/Data/Maps.csv (a key of HOLBiome::At); the C++ reader and the lobby screen call these functions.
namespace HOLBiomeLabel
{
	FText Name(int Index)
	{
		if (Index == HOLBiome::DrySteppe) return NSLOCTEXT("HOLBiomes", "Biome_dry_steppe", "Steppe sèche");
		if (Index == HOLBiome::Autumn) return NSLOCTEXT("HOLBiomes", "Biome_autumn", "Automne");
		if (Index == HOLBiome::DarkForest) return NSLOCTEXT("HOLBiomes", "Biome_dark_forest", "Forêt sombre");
		if (Index == HOLBiome::Snow) return NSLOCTEXT("HOLBiomes", "Biome_snow", "Neige");
		return NSLOCTEXT("HOLBiomes", "Biome_fresh_grass", "Herbe fraîche");
	}

	// The lobby's first choice (HOLBiome::MapDefault): the map's own biome, by its Maps.csv key; a key no biome has reads as FreshGrass (HOLBiome::Resolve).
	FText MapDefault(const FString& MapBiomeKey)
	{
		int Resolved = HOLBiome::Resolve(HOLBiome::MapDefault, HOLBiome::IndexOfKey(MapBiomeKey));
		return FText::Format(NSLOCTEXT("HOLBiomes", "Biome_MapDefault", "Défaut : {0}"), FText::FromString(Name(Resolved).ToString()));
	}

	// The label of the lobby's list ("Biome", beside "Carte", "Brouillard"...).
	FText Title()
	{
		return NSLOCTEXT("HOLBiomes", "Biome_Title", "Biome");
	}

	// The lobby's list (B2, B4): the first choice "Défaut : <the map's biome>", then the five biomes in the order of HOLBiome::At. Choice 0 is the settings'
	// key "default" (Manager LobbyRules.Biomes), choice n the key of biome n - 1.
	TArray<FText> Choices(const FString& MapBiomeKey)
	{
		TArray<FText> Result;
		Result.Add(MapDefault(MapBiomeKey));
		for (int Index = 0; Index < HOLBiome::Count; Index++)
			Result.Add(Name(Index));
		return Result;
	}

	// The settings' key of a choice of the list ("default" for the first one, and for a number past the list).
	FString ChoiceKey(int Choice)
	{
		if (Choice < 1 || Choice > HOLBiome::Count)
			return "default";
		return HOLBiome::KeyOf(Choice - 1);
	}

	// The choice of a settings' key (0 for "default" and for a key no biome has).
	int ChoiceIndex(const FString& Key)
	{
		int Index = HOLBiome::IndexOfKey(Key);
		return Index < 0 ? 0 : Index + 1;
	}
}
