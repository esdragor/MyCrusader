// FARAMIR-1435a (Dawn A7): the AI launches the Virtuous Knight's Defi. The rule is the real one (HOLAIKnightChallenge::Casters); the radius and the
// cool-down are READ from the real chain (HOLDawnValues over UnitAbilities.csv), never copied; only the situation is built by hand.

FHOLAISummary KnightWithEnemies(int EnemyCount, float EnemyDistance, FName KnightType, int KnightHealth)
{
	FHOLAISummary Summary;
	FHOLAIUnit Knight;
	Knight.Id = 9;
	Knight.Type = KnightType;
	Knight.Health = KnightHealth;
	Knight.Location = FVector(2000.f, 2000.f, 0.f);
	Summary.Army.Add(Knight);
	for (int Index = 0; Index < EnemyCount; Index++)
	{
		FHOLAIUnit Enemy;
		Enemy.Id = 60 + Index;
		Enemy.Type = n"Spearman";
		Enemy.Health = 80;
		Enemy.Location = FVector(2000.f + EnemyDistance, 2000.f + float(Index) * 20.f, 0.f);
		Summary.Enemies.Add(Enemy);
	}
	return Summary;
}

void Test_AIKnightChallengeCastsOnAGroupInsideTheRadius(FUnitTest& T)
{
	const FHOLAIKnightChallengeData Data = HOLAIKnightChallenge::DefaultData();
	const FHOLAIRageMemory Memory;
	const float Radius = float(HOLDawnValues::RadiusCm());
	const TArray<int> Inside = HOLAIKnightChallenge::Casters(KnightWithEnemies(3, Radius - 100.f, Data.KnightType, 100), Data, Memory, 100.f);
	T.AssertEquals(1, Inside.Num(), "three enemies inside the challenge radius: the Knight casts the Defi");
	if (Inside.Num() == 1)
	{
		T.AssertEquals(9, Inside[0], "the caster is the Knight's unit id");
	}
	const TArray<int> Outside = HOLAIKnightChallenge::Casters(KnightWithEnemies(3, Radius + 100.f, Data.KnightType, 100), Data, Memory, 100.f);
	T.AssertEquals(0, Outside.Num(), "enemies just past the radius: no Defi (it would challenge nobody)");
	const TArray<int> Alone = HOLAIKnightChallenge::Casters(KnightWithEnemies(1, Radius - 100.f, Data.KnightType, 100), Data, Memory, 100.f);
	T.AssertEquals(0, Alone.Num(), "a single enemy is under MinEnemies: the Defi is kept");
}

void Test_AIKnightChallengeOnlyTheKnightAndOnlyAlive(FUnitTest& T)
{
	const FHOLAIKnightChallengeData Data = HOLAIKnightChallenge::DefaultData();
	const FHOLAIRageMemory Memory;
	const float Radius = float(HOLDawnValues::RadiusCm());
	const TArray<int> Spearman = HOLAIKnightChallenge::Casters(KnightWithEnemies(3, Radius - 100.f, n"Spearman", 100), Data, Memory, 100.f);
	T.AssertEquals(0, Spearman.Num(), "another unit type never casts the Knight's Defi");
	const TArray<int> Dead = HOLAIKnightChallenge::Casters(KnightWithEnemies(3, Radius - 100.f, Data.KnightType, 0), Data, Memory, 100.f);
	T.AssertEquals(0, Dead.Num(), "a dead Knight casts nothing");
	FHOLAISummary DeadEnemies = KnightWithEnemies(3, Radius - 100.f, Data.KnightType, 100);
	for (int Index = 0; Index < DeadEnemies.Enemies.Num(); Index++)
	{
		DeadEnemies.Enemies[Index].Health = 0;
	}
	const TArray<int> Nobody = HOLAIKnightChallenge::Casters(DeadEnemies, Data, Memory, 100.f);
	T.AssertEquals(0, Nobody.Num(), "dead enemies are not a group to challenge");
}

void Test_AIKnightChallengeWaitsForTheCooldown(FUnitTest& T)
{
	const FHOLAIKnightChallengeData Data = HOLAIKnightChallenge::DefaultData();
	const float Radius = float(HOLDawnValues::RadiusCm());
	const float CooldownS = float(HOLDawnValues::CooldownMs()) / 1000.f;
	FHOLAIRageMemory Memory;
	HOLAIRage::Remember(Memory, 9, 100.f);
	const FHOLAISummary Fight = KnightWithEnemies(3, Radius - 100.f, Data.KnightType, 100);
	const TArray<int> Early = HOLAIKnightChallenge::Casters(Fight, Data, Memory, 100.f + CooldownS - 1.f);
	T.AssertEquals(0, Early.Num(), "one second before the cool-down ends: no Defi");
	const TArray<int> Ready = HOLAIKnightChallenge::Casters(Fight, Data, Memory, 100.f + CooldownS);
	T.AssertEquals(1, Ready.Num(), "the cool-down over: the Knight casts again");
}

// FARAMIR-1520: the rule judges EACH Knight alone (its own position, its own cast memory), and the radius is inclusive.
void Test_AIKnightChallengeJudgesEachKnightAlone(FUnitTest& T)
{
	const FHOLAIKnightChallengeData Data = HOLAIKnightChallenge::DefaultData();
	const float Radius = float(HOLDawnValues::RadiusCm());
	FHOLAISummary Fight = KnightWithEnemies(3, Radius - 100.f, Data.KnightType, 100);
	FHOLAIUnit Far;
	Far.Id = 10;
	Far.Type = Data.KnightType;
	Far.Health = 100;
	Far.Location = FVector(2000.f - 5.f * Radius, 2000.f, 0.f);
	Fight.Army.Add(Far);
	FHOLAIUnit Tired;
	Tired.Id = 11;
	Tired.Type = Data.KnightType;
	Tired.Health = 100;
	Tired.Location = FVector(2000.f + Radius - 100.f, 2000.f, 0.f);
	Fight.Army.Add(Tired);
	FHOLAIRageMemory Memory;
	HOLAIRage::Remember(Memory, 11, 100.f);
	const TArray<int> Who = HOLAIKnightChallenge::Casters(Fight, Data, Memory, 100.f + 1.f);
	T.AssertEquals(1, Who.Num(), "only the Knight near the group whose cool-down is over casts: the far one and the one that just cast do not");
	if (Who.Num() == 1)
		T.AssertEquals(9, Who[0], "the Knight that casts is the one next to the group");
}

void Test_AIKnightChallengeRadiusIsInclusive(FUnitTest& T)
{
	FHOLAIKnightChallengeData Data = HOLAIKnightChallenge::DefaultData();
	// The fixture spreads the enemies 20 cm apart on Y: only the first one stands exactly at the radius, so one enemy is enough here.
	Data.MinEnemies = 1;
	const float Radius = float(HOLDawnValues::RadiusCm());
	const FHOLAIRageMemory Memory;
	const TArray<int> OnTheEdge = HOLAIKnightChallenge::Casters(KnightWithEnemies(1, Radius, Data.KnightType, 100), Data, Memory, 100.f);
	T.AssertEquals(1, OnTheEdge.Num(), "enemies exactly at the challenge radius are inside it (<=)");
}
