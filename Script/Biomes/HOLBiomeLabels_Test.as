// The lobby's biome texts, alone (Biomes B4, GDD D660, SAURON-2250). Every expectation comes from the rules' own functions (the key of an index,
// its index back, the name of an index), never from a retyped French word, so that the test holds in any language of the game.

// Each of the five biomes has a name, and no two share one.
void Test_BiomeLabelNamesDistinct(FUnitTest& T)
{
	for (int Index = 0; Index < HOLBiome::Count; Index++)
	{
		FString Name = HOLBiomeLabel::Name(Index).ToString();
		T.AssertTrue(Name.Len() > 0, f"biome {Index} has a name");
		for (int Other = Index + 1; Other < HOLBiome::Count; Other++)
		{
			FString OtherName = HOLBiomeLabel::Name(Other).ToString();
			T.AssertTrue(Name != OtherName, f"biomes {Index} and {Other} do not share the name {Name}");
		}
	}
}

// D660: the first choice of the lobby says the map's own biome: its text holds the name of the biome the map's key resolves to.
void Test_BiomeLabelMapDefaultNamesTheMapsBiome(FUnitTest& T)
{
	for (int Index = 0; Index < HOLBiome::Count; Index++)
	{
		FString Label = HOLBiomeLabel::MapDefault(HOLBiome::KeyOf(Index)).ToString();
		FString Name = HOLBiomeLabel::Name(Index).ToString();
		T.AssertTrue(Label.Contains(Name), f"the default choice of the map of biome {Index} ({Label}) names {Name}");
		T.AssertTrue(Label.Len() > Name.Len(), f"the default choice ({Label}) says more than the biome's name ({Name})");
	}
}

// A key no biome has (a Maps.csv line gone wrong) reads as the first biome (HOLBiome::Resolve), as the match does.
void Test_BiomeLabelMapDefaultUnknownKey(FUnitTest& T)
{
	FString Unknown = HOLBiomeLabel::MapDefault("no_such_biome").ToString();
	FString Fresh = HOLBiomeLabel::MapDefault(HOLBiome::KeyOf(HOLBiome::FreshGrass)).ToString();
	T.AssertEquals(Fresh, Unknown, "an unknown biome key reads as fresh grass");
}
