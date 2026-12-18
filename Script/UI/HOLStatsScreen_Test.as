// The statistics screen in script (D851, ST-2): UHOLStatsScreen::FindScriptClass finds the class of Script/UI/HOLStatsScreen.as; the figures a table row shows
// and the curves a series gives the graph are the pure rules of Script/UI/HOLStatsRules.as, tested here without a screen from values written out in full.
// (Scores: 10 points an enemy unit killed; economy a point every 10 resources gathered and 5 points a unit trained: HOLMatchStats::GetMilitaryScore / GetEconomyScore.)

FHOLStatsRowState STS_MakeRow(int SlotIndex, FString Name, int Team, int Result)
{
	FHOLStatsRowState Row;
	Row.SlotIndex = SlotIndex;
	Row.Name = FText::FromString(Name);
	Row.Color = FLinearColor(1.0, 0.0, 0.0, 1.0);
	Row.Team = Team;
	Row.Result = Result;
	return Row;
}

// A player with one sample at 10 s: 7 workers, 3 military, 12 population, 5 buildings.
FHOLPlayerMatchStatsState STS_MakePlayer(int PlayerIndex)
{
	FHOLPlayerMatchStatsState Player;
	Player.PlayerIndex = PlayerIndex;
	FHOLMatchStatsSampleState Sample;
	Sample.TimeSeconds = 10;
	Sample.Workers = 7;
	Sample.Military = 3;
	Sample.Population = 12;
	Sample.Buildings = 5;
	Player.Samples.Add(Sample);
	return Player;
}

void Test_StatsScriptClass(FUnitTest& T)
{
	const TSubclassOf<UHOLStatsScreen> Found = UHOLStatsScreen::FindScriptClass();
	T.AssertTrue(Found.IsValid(), "the statistics screen has a script class");
	if (Found.IsValid())
		T.AssertEquals(Found.Get().GetName().ToString(), "HOLStatsScreenScript", "the statistics screen's script class is HOLStatsScreen.as's");
}

void Test_StatsSummaryRow(FUnitTest& T)
{
	// 4 enemy units killed, 200 resources gathered (100 food, 50 wood, 30 stone, 20 gold), 3 units trained, in team 2, winner.
	FHOLPlayerMatchStatsState Player;
	Player.UnitsKilled = 4;
	Player.UnitsTrained = 3;
	Player.Gathered.Food = 100;
	Player.Gathered.Wood = 50;
	Player.Gathered.Stone = 30;
	Player.Gathered.Gold = 20;
	TArray<FHOLStatsCell> Cells = HOLStatsRules::SummaryRow(2, 1, Player);
	T.AssertEquals(Cells.Num(), 5, "the summary shows 5 columns after the name: team, result, military score, economy score, total");
	if (Cells.Num() != 5)
		return;
	const int Team = Cells[0].Value;
	const bool bDash = Cells[0].bDash;
	const FName ResultKey = Cells[1].Key;
	const int MilitaryScore = Cells[2].Value;
	const int EconomyScore = Cells[3].Value;
	const int Total = Cells[4].Value;
	T.AssertEquals(Team, 2, "the team is shown");
	T.AssertTrue(!bDash, "a player in a team has no dash");
	T.AssertTrue(ResultKey == n"Winner", "result 1 shows the winner's text");
	T.AssertEquals(MilitaryScore, 40, "4 units killed make 40 military points");
	T.AssertEquals(EconomyScore, 35, "200 resources gathered and 3 units trained make 20 + 15 economy points");
	T.AssertEquals(Total, 75, "the total adds the two scores");

	// No team: a dash; a defeated player and a player still in the game name their result.
	TArray<FHOLStatsCell> NoTeam = HOLStatsRules::SummaryRow(0, 2, Player);
	const bool bNoTeamDash = NoTeam[0].bDash;
	const FName DefeatedKey = NoTeam[1].Key;
	T.AssertTrue(bNoTeamDash, "team 0 shows a dash");
	T.AssertTrue(DefeatedKey == n"Defeated", "result 2 shows the defeated text");
	T.AssertTrue(HOLStatsRules::ResultKey(0) == n"Playing", "result 0 shows the in-game text");

	// The two other tables: 4 military columns, 7 economy columns, the economy one in the order food, wood, stone, gold.
	Player.UnitsLost = 9;
	Player.BuildingsLost = 2;
	Player.MaxMilitary = 30;
	Player.MaxWorkers = 15;
	Player.MaxPopulation = 60;
	TArray<FHOLStatsCell> Military = HOLStatsRules::TableRow(1, 2, 1, Player);
	TArray<FHOLStatsCell> Economy = HOLStatsRules::TableRow(2, 2, 1, Player);
	T.AssertEquals(Military.Num(), 4, "the military table shows 4 columns after the name");
	T.AssertEquals(Economy.Num(), 7, "the economy table shows 7 columns after the name");
	if (Military.Num() == 4 && Economy.Num() == 7)
	{
		const int Killed = Military[0].Value;
		const int Lost = Military[1].Value;
		const int MaxMilitary = Military[3].Value;
		const int Wood = Economy[1].Value;
		const int Gold = Economy[3].Value;
		const int MaxPopulation = Economy[6].Value;
		T.AssertEquals(Killed, 4, "military column 1 is the units killed");
		T.AssertEquals(Lost, 9, "military column 2 is the units lost");
		T.AssertEquals(MaxMilitary, 30, "military column 4 is the army max");
		T.AssertEquals(Wood, 50, "economy column 2 is the wood gathered");
		T.AssertEquals(Gold, 20, "economy column 4 is the gold gathered");
		T.AssertEquals(MaxPopulation, 60, "economy column 7 is the population max");
	}
	TArray<FHOLStatsCell> Third = HOLStatsRules::TableRow(3, 2, 1, Player);
	T.AssertEquals(Third.Num(), 0, "the timeline page has no table row");
}

void Test_StatsTimelineSeries(FUnitTest& T)
{
	// Two rows (slots 0 and 2, slot 1 closed) and a third whose slot has no statistics yet.
	TArray<FHOLStatsRowState> Rows;
	Rows.Add(STS_MakeRow(0, "Ada", 1, 0));
	Rows.Add(STS_MakeRow(2, "Bob", 2, 0));
	Rows.Add(STS_MakeRow(5, "Cyd", 0, 0));
	FHOLMatchStatsState Stats;
	Stats.Players.Add(STS_MakePlayer(0));
	Stats.Players.Add(STS_MakePlayer(1));
	Stats.Players.Add(STS_MakePlayer(2));

	// The series picked decides the points of every curve, a curve a row in the rows' order.
	TArray<FHOLStatsGraphCurve> Workers = HOLStatsRules::BuildCurves(0, Rows, Stats);
	TArray<FHOLStatsGraphCurve> Military = HOLStatsRules::BuildCurves(1, Rows, Stats);
	T.AssertEquals(Workers.Num(), 3, "the workers series gives a curve a row");
	T.AssertEquals(Military.Num(), 3, "the military series gives a curve a row");
	if (Workers.Num() != 3 || Military.Num() != 3 || Workers[0].Points.Num() == 0 || Military[0].Points.Num() == 0)
	{
		T.AssertTrue(false, "the first curve has points");
		return;
	}
	const double WorkersLast = Workers[0].Points[Workers[0].Points.Num() - 1].Y;
	const double MilitaryLast = Military[0].Points[Military[0].Points.Num() - 1].Y;
	T.AssertEquals(Math::RoundToInt(WorkersLast), 7, "the workers series draws the 7 workers of the sample");
	T.AssertEquals(Math::RoundToInt(MilitaryLast), 3, "the military series draws the 3 military of the sample");
	const FString SecondName = Workers[1].Name.ToString();
	T.AssertEquals(SecondName, "Bob", "the curves follow the rows' order and carry the players' names");
	// Slot 2's statistics are the third of the table: the row of slot 2 draws the player 2's curve.
	const int SecondPoints = Workers[1].Points.Num();
	T.AssertEquals(SecondPoints, Workers[0].Points.Num(), "slot 2 has its own statistics, as many points as slot 0's");
	// Slot 5 has no statistics yet: its curve is there, empty.
	const int ThirdPoints = Workers[2].Points.Num();
	T.AssertEquals(ThirdPoints, 0, "a slot with no statistics yet gets an empty curve");
	// Out of range: the series is kept in 0..5 (the stock series is the last).
	TArray<FHOLStatsGraphCurve> Past = HOLStatsRules::BuildCurves(99, Rows, Stats);
	TArray<FHOLStatsGraphCurve> Last = HOLStatsRules::BuildCurves(5, Rows, Stats);
	const int PastNum = Past.Num();
	T.AssertEquals(PastNum, Last.Num(), "a series past the last one is the last one");
	T.AssertEquals(HOLStatsRules::ClampSeries(-3), 0, "a negative series is the first one");

	// The dated marks: a defeat of slot 0, labelled and in the colour of its row.
	Stats.Events.Add(FHOLMatchStatsEventState());
	Stats.Events[0].TimeSeconds = 90;
	Stats.Events[0].PlayerIndex = 0;
	Stats.Events[0].Kind = 0;
	TArray<FHOLStatsGraphMark> Marks = HOLStatsRules::BuildMarks(Rows, Stats);
	T.AssertEquals(Marks.Num(), 1, "an event is a mark");
	if (Marks.Num() == 1)
	{
		const int MarkTime = Marks[0].TimeSeconds;
		const float32 MarkRed = Marks[0].Color.R;
		T.AssertEquals(MarkTime, 90, "the mark is at the event's time");
		T.AssertEquals(Math::RoundToInt(MarkRed), 1, "the mark takes the colour of the player's row");
	}
}

// prio:125 (as the Factions page's prio:123, Script/UI/HOLFactionsScreen_Test.as FS_Click): a player's click on a button of the screen through
// the path the mouse takes, the button's inner UButton (CommonUI's InternalRootButtonBase) firing OnClicked, which runs
// UCommonButtonBase::HandleButtonClicked (OnClicked, then its own selection toggle), never SelectTab / SelectSeries called directly.
// False if the button or its inner button is missing.
bool STS_Click(UUserWidget Screen, FName Name)
{
	UCommonButtonBase Button = Cast<UCommonButtonBase>(HOLScreenTest::FindWidgetByName(Screen, Name));
	UButton Root = Button != nullptr ? Cast<UButton>(HOLScreenTest::FindWidgetByName(Button, n"InternalRootButtonBase")) : nullptr;
	if (Root == nullptr)
		return false;
	Root.OnClicked.Broadcast();
	return true;
}

// Exactly one of Names shows selected (the gold of a selected button), the one at Wanted.
void STS_AssertOnlySelected(FUnitTest& T, UUserWidget Screen, const TArray<FName>& Names, int Wanted, FString When)
{
	for (int Index = 0; Index < Names.Num(); Index++)
	{
		UCommonButtonBase Button = Cast<UCommonButtonBase>(HOLScreenTest::FindWidgetByName(Screen, Names[Index]));
		T.AssertNotNull(Button, f"{Names[Index]} exists ({When})");
		if (Button == nullptr)
			continue;
		if (Index == Wanted)
			T.AssertTrue(Button.GetSelected(), f"{Names[Index]} is highlighted {When}");
		else
			T.AssertFalse(Button.GetSelected(), f"{Names[Index]} is not highlighted {When}");
	}
}

// prio:125: a click on a tab or on a series of the timeline left nothing highlighted in its row (the click's own selection toggle
// undid SelectTab's / SelectSeries's, as on the Factions page). Each tab and each series clicked is shown and stays highlighted,
// alone in its row; a second click on it too; a click in one row leaves the other row's highlight.
void Test_StatsClickKeepsHighlight(FUnitTest& T)
{
	const TSubclassOf<UHOLStatsScreen> Found = UHOLStatsScreen::FindScriptClass();
	if (!Found.IsValid())
	{
		T.AssertTrue(false, "the statistics screen has a script class to create");
		return;
	}
	TSubclassOf<UUserWidget> Wanted = Found;
	UHOLStatsScreen Screen = Cast<UHOLStatsScreen>(HOLScreenTest::CreateScreenForTest(Wanted));
	if (Screen == nullptr)
	{
		T.AssertTrue(false, "the statistics screen is created");
		return;
	}
	TArray<FName> TabNames;
	TabNames.Add(n"SummaryTab");
	TabNames.Add(n"MilitaryTab");
	TabNames.Add(n"EconomyTab");
	TabNames.Add(n"TimelineTab");
	TArray<FName> SeriesNames;
	for (int Series = 0; Series < HOLStatsRules::SeriesCount(); Series++)
		SeriesNames.Add(FName("Series" + HOLStatsRules::SeriesName(Series)));
	STS_AssertOnlySelected(T, Screen, TabNames, 0, "on opening");
	STS_AssertOnlySelected(T, Screen, SeriesNames, 0, "on opening");

	// Military, Economy, Timeline, then Summary again.
	TArray<int> Order;
	Order.Add(1);
	Order.Add(2);
	Order.Add(3);
	Order.Add(0);
	for (int Step = 0; Step < Order.Num(); Step++)
	{
		const int Tab = Order[Step];
		T.AssertTrue(STS_Click(Screen, TabNames[Tab]), f"{TabNames[Tab]} is clicked");
		T.AssertEquals(Screen.GetActiveTab(), Tab, f"the click on {TabNames[Tab]} shows its page");
		STS_AssertOnlySelected(T, Screen, TabNames, Tab, f"after a click on {TabNames[Tab]}");
	}
	T.AssertTrue(STS_Click(Screen, n"SummaryTab"), "SummaryTab is clicked again");
	STS_AssertOnlySelected(T, Screen, TabNames, 0, "after a second click on SummaryTab");

	// The timeline's series, from the second to the last, then the first again.
	T.AssertTrue(STS_Click(Screen, n"TimelineTab"), "TimelineTab is clicked before the series");
	for (int Step = 1; Step <= SeriesNames.Num(); Step++)
	{
		const int Series = Step % SeriesNames.Num();
		T.AssertTrue(STS_Click(Screen, SeriesNames[Series]), f"{SeriesNames[Series]} is clicked");
		T.AssertEquals(Screen.GetActiveSeries(), Series, f"the click on {SeriesNames[Series]} draws its series");
		STS_AssertOnlySelected(T, Screen, SeriesNames, Series, f"after a click on {SeriesNames[Series]}");
		STS_AssertOnlySelected(T, Screen, TabNames, 3, f"after a click on {SeriesNames[Series]}");
	}
	T.AssertTrue(STS_Click(Screen, SeriesNames[0]), f"{SeriesNames[0]} is clicked again");
	STS_AssertOnlySelected(T, Screen, SeriesNames, 0, f"after a second click on {SeriesNames[0]}");
	HOLScreenTest::EndScreenTest();
}
