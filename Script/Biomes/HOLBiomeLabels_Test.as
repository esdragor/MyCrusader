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

// The lobby's list (B4): "Défaut : <map's biome>" first, then the five names; the keys the manager speaks of ("default" first, then HOLBiome::At's) go
// both ways; an unknown key or a number past the list reads as the first choice.
void Test_BiomeLabelLobbyChoices(FUnitTest& T)
{
	TArray<FText> Choices = HOLBiomeLabel::Choices(HOLBiome::KeyOf(HOLBiome::Snow));
	T.AssertEquals(HOLBiome::Count + 1, Choices.Num(), "the default choice and the five biomes");
	if (Choices.Num() != HOLBiome::Count + 1)
		return;
	T.AssertEquals(HOLBiomeLabel::MapDefault(HOLBiome::KeyOf(HOLBiome::Snow)).ToString(), Choices[0].ToString(), "the first choice names the map's biome");
	for (int Index = 0; Index < HOLBiome::Count; Index++)
	{
		T.AssertEquals(HOLBiomeLabel::Name(Index).ToString(), Choices[Index + 1].ToString(), f"choice {Index + 1} is biome {Index}");
		T.AssertEquals(HOLBiome::KeyOf(Index), HOLBiomeLabel::ChoiceKey(Index + 1), f"choice {Index + 1} speaks of the key of biome {Index}");
		T.AssertEquals(Index + 1, HOLBiomeLabel::ChoiceIndex(HOLBiome::KeyOf(Index)), f"the key of biome {Index} is choice {Index + 1}");
	}
	T.AssertEquals("default", HOLBiomeLabel::ChoiceKey(0), "choice 0 is the settings' default");
	T.AssertEquals("default", HOLBiomeLabel::ChoiceKey(HOLBiome::Count + 1), "a number past the list is the default");
	T.AssertEquals(0, HOLBiomeLabel::ChoiceIndex("default"), "the key default is choice 0");
	T.AssertEquals(0, HOLBiomeLabel::ChoiceIndex("no_such_biome"), "an unknown key is choice 0");
	T.AssertTrue(HOLBiomeLabel::Title().ToString().Len() > 0, "the list has a label");
}

// SAURON-1045 (biome_lobby scenario): a live language switch re-reads the first choice of the list. "Default: Herbe fraîche" showed in English because the
// biome's name was frozen as a string (FText::FromString) when the choice was built in French: only "Défaut :" followed the language. The label built in
// French, read again after the switch to English, must hold the English name of the biome (and not the French one).
void Test_BiomeLabelMapDefaultFollowsALanguageSwitch(FUnitTest& T)
{
	const FString Previous = HOLForumMessagesRead::SetLanguageName("fr");
	const FString NameFr = HOLBiomeLabel::Name(HOLBiome::Snow).ToString();
	const FText Label = HOLBiomeLabel::MapDefault(HOLBiome::KeyOf(HOLBiome::Snow));
	HOLForumMessagesRead::SetLanguageName("en");
	const FString NameEn = HOLBiomeLabel::Name(HOLBiome::Snow).ToString();
	const FString LabelEn = Label.ToString();
	HOLForumMessagesRead::SetLanguageName(Previous);

	T.AssertTrue(NameFr != NameEn, f"the biome has a name in each language ({NameFr} / {NameEn})");
	T.AssertTrue(LabelEn.Contains(NameEn), f"the first choice built in French names the biome in English after the switch ({LabelEn} holds {NameEn})");
	T.AssertFalse(LabelEn.Contains(NameFr), f"the first choice does not keep the French name ({LabelEn})");
}
