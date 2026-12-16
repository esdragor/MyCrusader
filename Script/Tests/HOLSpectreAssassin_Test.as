// GLORFINDEL-1530 (prio:61, D394 D395 D396 D680, GDD LegionsNoires.md): the Spectre Assassin on the script/data side. The unit's row (Legions, tier 1, trained at the
// Barracks, fast and fragile), its Dematerialization row in UnitAbilities.csv (about 3 s intangible, a long cool-down) and the pure rules HOLSpectreRules over that row:
// the cast decision, the intangible window (the shots do no damage, the units do not block), the mark (the marked target takes more damage from the Spectre's allies
// for a few seconds). The simulation (Mass: the shots really pass, the avoidance really lets it through) is C++ and NOT tested here (TYPES_A_EXPOSER of the report).
// Every expected number is read from the tables or from the rules' own accessors, never typed from the rule under test. PROVISIONAL figures (D680: "value to propose").
// RED on the first commit (no UnitTypes.csv row, no UnitAbilities.csv row, HOLSpectreRules is a stub that refuses everything).

// The row of a name in a CSV text: the line that starts with "<Name>,". Empty when absent.
FString SpectreRowText(const FString& Text, const FString& Name)
{
	TArray<FString> Lines;
	Text.ParseIntoArray(Lines, "\n");
	for (int Line = 0; Line < Lines.Num(); Line++)
	{
		if (Lines[Line].StartsWith(Name + ","))
		{
			return Lines[Line];
		}
	}
	return "";
}

// The fields of a CSV line, quote-aware (a quoted field may hold commas).
TArray<FString> SpectreFields(const FString& Line)
{
	TArray<FString> Fields;
	FString Current = "";
	bool bQuoted = false;
	for (int At = 0; At < Line.Len(); At++)
	{
		const FString Char = Line.Mid(At, 1);
		if (Char == "\"")
		{
			bQuoted = !bQuoted;
			continue;
		}
		if (Char == "," && !bQuoted)
		{
			Fields.Add(Current);
			Current = "";
			continue;
		}
		if (Char == "\r")
		{
			continue;
		}
		Current += Char;
	}
	Fields.Add(Current);
	return Fields;
}

// The value of a column of a unit's row in UnitTypes.csv ("" when the unit or the column is absent).
FString SpectreUnitCell(const FString& Unit, const FString& Column)
{
	FString UnitText;
	if (!HOLMatchConfigRead::LoadProjectFileText("Tools/Data/UnitTypes.csv", UnitText))
	{
		return "";
	}
	TArray<FString> Lines;
	UnitText.ParseIntoArray(Lines, "\n");
	if (Lines.Num() == 0)
	{
		return "";
	}
	const TArray<FString> Header = SpectreFields(Lines[0]);
	const TArray<FString> Row = SpectreFields(SpectreRowText(UnitText, Unit));
	for (int Index = 0; Index < Header.Num(); Index++)
	{
		if (Header[Index] == Column && Index < Row.Num())
		{
			return Row[Index];
		}
	}
	return "";
}

// The non-negative integer written in a text (0 when empty or not digits), no engine parser needed.
int SpectreInt(const FString& Text)
{
	int Value = 0;
	for (int At = 0; At < Text.Len(); At++)
	{
		const int Digit = FString("0123456789").Find(Text.Mid(At, 1));
		if (Digit < 0)
		{
			return 0;
		}
		Value = Value * 10 + Digit;
	}
	return Value;
}

// The Spectre is a Legions unit of the first tier, with the GDD name, and the Barracks trains it.
void Test_SpectreAssassinRowIsLegionsTier1AtTheBarracks(FUnitTest& T)
{
	T.AssertEquals(FString("Spectre Assassin"), SpectreUnitCell("SpectreAssassin", "DisplayName"), "SpectreAssassin: the line is in UnitTypes.csv with the GDD display name");
	T.AssertEquals(FString("Legions"), SpectreUnitCell("SpectreAssassin", "Faction"), "SpectreAssassin: the faction column is the Legions alone");
	T.AssertEquals(FString("1"), SpectreUnitCell("SpectreAssassin", "MinTier"), "SpectreAssassin: tier 1 (GDD 13.3, D396)");
	FHOLAITypeFigures Unit;
	const bool bKnown = HOLAIOrder::ReadAIUnitFigures(n"SpectreAssassin", Unit);
	T.AssertTrue(bKnown, "SpectreAssassin: a row of the generated unit type table (.uasset)");
	if (bKnown)
	{
		T.AssertTrue(Unit.Health > 0, "SpectreAssassin: health above zero");
		T.AssertTrue(Unit.CostFood + Unit.CostWood + Unit.CostStone + Unit.CostGold > 0, "SpectreAssassin: a cost above zero");
		T.AssertTrue(Unit.Population > 0, "SpectreAssassin: takes a population place");
	}
	FString BuildingText;
	const bool bRead = HOLMatchConfigRead::LoadProjectFileText("Tools/Data/BuildingTypes.csv", BuildingText);
	T.AssertTrue(bRead, "Tools/Data/BuildingTypes.csv is there");
	if (bRead)
	{
		T.AssertTrue(SpectreRowText(BuildingText, "Barracks").Contains("\"SpectreAssassin\""), "the Barracks produces the SpectreAssassin");
	}
}

// Fast and fragile (GDD: harassment of the shooters, "dagues spectrales, rapide"): faster and with fewer hit points than the Damned Warrior, who is the tier 1 melee line.
void Test_SpectreAssassinIsFastAndFragile(FUnitTest& T)
{
	const int SpectreSpeed = SpectreInt(SpectreUnitCell("SpectreAssassin", "Speed"));
	const int SpectreHealth = SpectreInt(SpectreUnitCell("SpectreAssassin", "MaxHealth"));
	const int WarriorSpeed = SpectreInt(SpectreUnitCell("DamnedWarrior", "Speed"));
	const int WarriorHealth = SpectreInt(SpectreUnitCell("DamnedWarrior", "MaxHealth"));
	T.AssertTrue(WarriorSpeed > 0 && WarriorHealth > 0, "the Damned Warrior row to compare with is there");
	T.AssertTrue(SpectreSpeed > WarriorSpeed, "SpectreAssassin: faster than the Damned Warrior");
	T.AssertTrue(SpectreHealth > 0 && SpectreHealth < WarriorHealth, "SpectreAssassin: more fragile than the Damned Warrior");
}

// The ability row of the Dematerialization: the Spectre's, a self cast, about 3 s (D396), a cool-down longer than every other unit ability of the table ("longue recharge").
void Test_SpectreDematerializeRow(FUnitTest& T)
{
	const int Id = HOLSpectreRules::DematerializeRowId();
	T.AssertTrue(Id >= 0, "UnitAbilities.csv has a Dematerialize row");
	if (Id < 0)
	{
		return;
	}
	const HOLUnitAbilityTable::FHOLUnitAbilityRow Row = HOLUnitAbilityTable::Row(Id);
	T.AssertTrue(Row.UnitType == "SpectreAssassin", "the Dematerialization is the Spectre's");
	T.AssertTrue(Row.Faction == "Legions", "the Dematerialization is a Legions ability");
	T.AssertEquals(HOLUnitAbilityTable::TargetSelf, Row.Target, "no aim: the Spectre dematerializes itself");
	T.AssertTrue(Row.DurationMs >= 2500 && Row.DurationMs <= 3500, "about 3 s intangible (D396)");
	int LongestOther = 0;
	for (int Other = 0; Other < HOLUnitAbilityTable::Count; Other++)
	{
		if (Other != Id && HOLUnitAbilityTable::Row(Other).CooldownMs > LongestOther)
		{
			LongestOther = HOLUnitAbilityTable::Row(Other).CooldownMs;
		}
	}
	T.AssertTrue(Row.CooldownMs > LongestOther, "a long cool-down: longer than every other unit ability");
}

// The text the player reads (GLORFINDEL-1605): the Dematerialize row's name and description are the table's own French text, not UTF-8 read twice ("DÃ©matÃ©rialisation"),
// and the name is the GDD word (17 letters). Every row of the generated table is checked for the doubled-encoding mark, so a later row cannot repeat it.
void Test_SpectreDematerializeTextIsReadableFrench(FUnitTest& T)
{
	const int Id = HOLSpectreRules::DematerializeRowId();
	T.AssertTrue(Id >= 0, "the Dematerialize row is there");
	if (Id < 0)
	{
		return;
	}
	T.AssertEquals(17, HOLUnitAbilityTable::Name(Id).ToString().Len(), "the name is the 17 letters of the GDD word, not 19 with a doubled encoding");
	for (int Other = 0; Other < HOLUnitAbilityTable::Count; Other++)
	{
		const FString EachKey = HOLUnitAbilityTable::Row(Other).Key;
		T.AssertFalse(HOLUnitAbilityTable::Name(Other).ToString().Contains("Ã"), "no doubled encoding in the name of " + EachKey);
		T.AssertFalse(HOLUnitAbilityTable::Description(Other).ToString().Contains("Ã"), "no doubled encoding in the description of " + EachKey);
	}
}

// The cast decision over the table's row: accepted when alive and ready (cool-down written, intangible window opened for the table's duration), refused while it runs or when dead.
void Test_SpectreDecideCooldownAndWindow(FUnitTest& T)
{
	const int Id = HOLSpectreRules::DematerializeRowId();
	T.AssertTrue(Id >= 0, "the Dematerialize row is there");
	if (Id < 0)
	{
		return;
	}
	const HOLUnitAbilityTable::FHOLUnitAbilityRow Row = HOLUnitAbilityTable::Row(Id);
	const int Now = 9000;
	FHOLSpectreDecision First = HOLSpectreRules::Decide(true, 0, Now);
	T.AssertTrue(First.bAccepted, "a living, ready Spectre dematerializes");
	T.AssertEquals(Now + Row.CooldownMs, First.NewCooldownEndMs, "the cool-down of the table row is written from the cast");
	T.AssertEquals(Now + Row.DurationMs, First.IntangibleEndMs, "the window lasts the table row's duration");
	FHOLSpectreDecision Again = HOLSpectreRules::Decide(true, First.NewCooldownEndMs, Now + Row.DurationMs);
	T.AssertFalse(Again.bAccepted, "refused while the cool-down runs");
	T.AssertEquals(First.NewCooldownEndMs, Again.NewCooldownEndMs, "a refusal leaves the cool-down as it was");
	FHOLSpectreDecision Later = HOLSpectreRules::Decide(true, First.NewCooldownEndMs, First.NewCooldownEndMs);
	T.AssertTrue(Later.bAccepted, "ready again when the cool-down is over");
	FHOLSpectreDecision Dead = HOLSpectreRules::Decide(false, 0, Now);
	T.AssertFalse(Dead.bAccepted, "a dead Spectre casts nothing");
}

// The effect of the window: the shots do no damage while it lasts, then hit in full; a melee blow is not a shot; the units do not block the way, the buildings do.
void Test_SpectreIntangibleWindowStopsShotsAndPassesUnits(FUnitTest& T)
{
	const int Id = HOLSpectreRules::DematerializeRowId();
	T.AssertTrue(Id >= 0, "the Dematerialize row is there");
	if (Id < 0)
	{
		return;
	}
	const int Now = 20000;
	const FHOLSpectreDecision Opened = HOLSpectreRules::Decide(true, 0, Now);
	const int Raw = 12;
	T.AssertEquals(0, HOLSpectreRules::DamageTaken(Raw, true, Opened.IntangibleEndMs, Now + 1000), "an arrow during the window does no damage");
	T.AssertEquals(Raw, HOLSpectreRules::DamageTaken(Raw, false, Opened.IntangibleEndMs, Now + 1000), "a blow in melee is not a shot: full damage");
	T.AssertEquals(Raw, HOLSpectreRules::DamageTaken(Raw, true, Opened.IntangibleEndMs, Opened.IntangibleEndMs), "the window is over at its end: the arrow hurts again");
	T.AssertEquals(Raw, HOLSpectreRules::DamageTaken(Raw, true, 0, Now), "never cast: the arrow hurts");
	T.AssertFalse(HOLSpectreRules::IsBlockedBy(false, Opened.IntangibleEndMs, Now + 1000), "a unit does not block a dematerialized Spectre");
	T.AssertTrue(HOLSpectreRules::IsBlockedBy(true, Opened.IntangibleEndMs, Now + 1000), "a building still does");
	T.AssertTrue(HOLSpectreRules::IsBlockedBy(false, Opened.IntangibleEndMs, Opened.IntangibleEndMs), "after the window a unit blocks it again");
}

// The mark (D680): the marked target takes more damage from the Spectre's allies for a few seconds; nobody else's blows change, and it wears off.
void Test_SpectreMarkRaisesTheAlliesDamageForAFewSeconds(FUnitTest& T)
{
	const int Bonus = HOLSpectreRules::MarkBonusPercent();
	const int Duration = HOLSpectreRules::MarkDurationMs();
	T.AssertTrue(Bonus > 0, "the mark is a bonus on the damage taken");
	T.AssertTrue(Duration >= 2000 && Duration <= 10000, "a few seconds");
	const int Now = 5000;
	const int Target = 77;
	const FHOLSpectreMark Mark = HOLSpectreRules::ApplyMark(Target, Now);
	const int Raw = 20;
	const int Marked = HOLSpectreRules::MarkedDamage(Raw, true, Mark, Target, Now + 1000);
	T.AssertTrue(Marked > Raw, "an ally of the Spectre hurts the marked target more");
	T.AssertEquals(Raw + (Raw * Bonus) / 100, Marked, "by the mark's percent");
	T.AssertEquals(Raw, HOLSpectreRules::MarkedDamage(Raw, false, Mark, Target, Now + 1000), "a blow of someone who is not an ally of the Spectre is unchanged");
	T.AssertEquals(Raw, HOLSpectreRules::MarkedDamage(Raw, true, Mark, Target + 1, Now + 1000), "another target is not marked");
	T.AssertEquals(Raw, HOLSpectreRules::MarkedDamage(Raw, true, Mark, Target, Now + Duration), "the mark wears off after its duration");
}
