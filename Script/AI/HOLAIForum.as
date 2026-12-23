// The forum in the AI's rules (IA3.2): when its own main forum has fallen, its Peasants rebuild it (D418: they join the rebuilding, which they
// speed up); on its last life all of them go and the army fights for the ruin at any ratio (D426, the simple reading of the prototype: the
// weighing of the lives comes with IA4). Pure functions on the summary, tested in HOLAIForum_Test.as; the brain sends the orders.
struct FHOLAIForumData
{
	// Peasants sent to rebuild while the slot has more than one life left (it can give a life up and keep its economy going).
	int RebuildersSpare = 5;

	// The Peasants for the rebuilding are chosen at most this often (s): the ruin's end is met within this, so it is short.
	float OrderEvery = 1.f;

	// Nothing is built in the ruin (D352): a Peasant leaves his work only when he would reach the forum as the ruin ends (his distance over
	// PeasantSpeed (cm/s), plus ArriveMargin seconds for the detours; trial: 5 s made them stand 6-7 s in front of the ruin), not to wait in front of it.
	float PeasantSpeed = 800.f;
	float ArriveMargin = 1.5f;
}

// What the slot remembers of its rebuilding between two thoughts (the brain keeps one per slot).
struct FHOLAIForumMemory
{
	// The Peasants sent to rebuild the forum, while it is down.
	TArray<int> Sent;

	// Game time of the last choice (s).
	float LastOrder = -1000.f;
}

// The King in Regicide (IA3.4): he stays behind the forum, away from the enemy, and falls back there when enemy soldiers come near him.
struct FHOLAIKingData
{
	// His post: this far behind the main forum, on the side away from the enemy centre (cm).
	float PostDistance = 2500.f;

	// He is back at his post within this (cm).
	float PostRadius = 500.f;

	// An enemy soldier this near makes him fall back to his post (cm), when the post is on the safe side of him; he never runs into the
	// open: at his post, or with the enemy between him and it, he stays and the army comes (Threat counts his place as guarded).
	float DangerRadius = 1800.f;

	// His orders are given at most this often (s).
	float OrderEvery = 3.f;

	// A garrison building hit within this many seconds is under attack: not a refuge (D365, Q-ia-repli-batiment-sur).
	float RefugeCalmSeconds = 20.f;
}

// Where the King falls back when the forum has fallen (D365; Retours/Q-ia-repli-batiment-sur.md [A REPONDRE], the default is the recommended A):
// 0 = nowhere (he keeps his post, the behaviour before), 1 = A the nearest safe garrison building, 2 = B a fortification only, 3 = C the safe
// building farthest from the enemy soldiers.
const FConsoleVariable CVar_AIKingRefuge("hol.AI.KingRefuge", 1);

// What the slot remembers of its King's orders between two thoughts.
struct FHOLAIKingMemory
{
	float LastOrder = -1000.f;
	// D365 (GALADRIEL-0935): the building the King was sent into (forum fallen), kept by its location so the garrison exit leaves him there
	// (a garrisoned King is not in the summary). Cleared when the forum is up again or that building is gone.
	bool bHasRefuge = false;
	FVector RefugeLocation;
}

// What the brain does with its King on this thought (HOLAIBrain step 3c, D365): 0 = nothing, 1 = go into the building Building (index into
// Summary.Buildings), 2 = walk to Where (his post).
struct FHOLAIKingChoice
{
	int Action = 0;
	int Building = -1;
	FVector Where;
}

// What the weighing of the lives decides when the forum is attacked (D579): Fight = the army goes whatever the ratio (Easy); Rules = the
// ratio rules decide (ShouldDefend); Feint = Normal knows it loses with a life to spare: the army falls back and goes round, the economy
// is kept (HOLAILives.as); Let = Hard lets the life go to keep its army, snipes the weak and punishes the attacker's home. The level is the
// C++ EHOLAIDifficulty (the slot's config), Evolving resolved to its current level by HOLAILives::Effective.
enum EHOLAILifeCall
{
	Rules,
	Fight,
	Feint,
	Let,
}

// A "forum attacked" situation: its lives, the power ratio of the army over the threatening enemies, and the decision.
struct FHOLAIForumSituation
{
	bool bAttacked = false;
	int Lives = 0;
	float Ratio = 0.f;
	int Count = 0;
	EHOLAILifeCall Call = EHOLAILifeCall::Rules;
	// The share of the army a straight fight would cost (HOLAILives::ExpectedLoss), and (Hard) the army's power over the attacker's home.
	float Loss = 0.f;
	float HomeRatio = 0.f;
}

// The last situation written in the journal (the brain keeps one per slot): a line is written when it changes only.
struct FHOLAIForumLogged
{
	bool bAttacked = false;
	int Lives = 0;
	EHOLAILifeCall Call = EHOLAILifeCall::Rules;
}
namespace HOLAIForum
{
	FHOLAIForumData DefaultData()
	{
		return FHOLAIForumData();
	}

	// The slot's own main forum is down (in ruin or rising again) and the slot has a centre to go to.
	bool OwnDown(const FHOLAISummary& Summary)
	{
		return Summary.bHasOwnForum && Summary.OwnForum.bDown && Summary.bHasCentre;
	}

	// The forum is down on its last life: the next fall is the defeat.
	bool Emergency(const FHOLAISummary& Summary)
	{
		return OwnDown(Summary) && Summary.OwnForum.Lives <= 1;
	}

	// The Peasants that start or join the rebuilding now (the ones nearest the forum first), remembered in Memory; empty while the forum
	// stands (the memory is cleared), within OrderEvery of the last choice, or when enough are sent already.
	TArray<int> RebuildOrders(FHOLAIForumMemory& Memory, const FHOLAISummary& Summary, const FHOLAIForumData& Data, float Now)
	{
		TArray<int> Ids;
		if (!OwnDown(Summary))
		{
			Memory.Sent.Empty();
			return Ids;
		}
		// The ones that died (or are not Peasants any more) are forgotten.
		for (int Index = Memory.Sent.Num() - 1; Index >= 0; Index--)
		{
			if (!Summary.PeasantIds.Contains(Memory.Sent[Index]))
			{
				Memory.Sent.RemoveAt(Index);
			}
		}
		if (Now - Memory.LastOrder < Data.OrderEvery)
		{
			return Ids;
		}
		const int Wanted = Emergency(Summary) ? Summary.Peasants.Num() : Math::Min(Data.RebuildersSpare, Summary.Peasants.Num());
		// The Peasants not sent yet, the nearest to the forum first (the lower identifier on a tie), up to Wanted in all.
		TArray<int> Left;
		for (int Index = 0; Index < Summary.Peasants.Num(); Index++)
		{
			const float Distance = HOLAIArmy::FlatDistance(Summary.Peasants[Index].Location, Summary.OwnForum.Location);
			if (!Memory.Sent.Contains(Summary.Peasants[Index].Id) && Distance / Data.PeasantSpeed + Data.ArriveMargin >= Summary.OwnForum.RuinSecondsLeft)
			{
				Left.Add(Index);
			}
		}
		while (Memory.Sent.Num() < Wanted && Left.Num() > 0)
		{
			int Best = 0;
			for (int Index = 1; Index < Left.Num(); Index++)
			{
				const float Near = HOLAIArmy::FlatDistance(Summary.Peasants[Left[Index]].Location, Summary.OwnForum.Location);
				const float Far = HOLAIArmy::FlatDistance(Summary.Peasants[Left[Best]].Location, Summary.OwnForum.Location);
				if (Near < Far || (Near == Far && Summary.Peasants[Left[Index]].Id < Summary.Peasants[Left[Best]].Id))
				{
					Best = Index;
				}
			}
			const int Id = Summary.Peasants[Left[Best]].Id;
			Left.RemoveAt(Best);
			Memory.Sent.Add(Id);
			Ids.Add(Id);
		}
		if (Ids.Num() > 0)
		{
			Memory.LastOrder = Now;
		}
		return Ids;
	}

	// The summary without the Peasants busy with the rebuilding on the last life: they do not run from the enemy soldiers standing at the
	// ruin (the flight rule is given this summary).
	FHOLAISummary Calm(const FHOLAISummary& Summary, const FHOLAIForumMemory& Memory)
	{
		if (!Emergency(Summary))
		{
			return Summary;
		}
		FHOLAISummary Result = Summary;
		Result.Peasants.Empty();
		for (int Index = 0; Index < Summary.Peasants.Num(); Index++)
		{
			if (!Memory.Sent.Contains(Summary.Peasants[Index].Id))
			{
				Result.Peasants.Add(Summary.Peasants[Index]);
			}
		}
		return Result;
	}

	// Whether an enemy forum lies fallen (in ruin or rising again) with a known place: the wave can go and hold it.
	bool EnemyRuin(const FHOLAISummary& Summary)
	{
		for (int Index = 0; Index < Summary.EnemyForums.Num(); Index++)
		{
			if (Summary.EnemyForums[Index].bDown && Summary.EnemyForums[Index].bHasLocation)
			{
				return true;
			}
		}
		return false;
	}

	// The place of the fallen enemy forum nearest to From (bFound false without one; From then).
	FVector RuinTarget(const FHOLAISummary& Summary, FVector From, bool& bFound)
	{
		bFound = false;
		FVector Best = From;
		for (int Index = 0; Index < Summary.EnemyForums.Num(); Index++)
		{
			const FHOLAIForum Forum = Summary.EnemyForums[Index];
			if (Forum.bDown && Forum.bHasLocation && (!bFound || HOLAIArmy::FlatDistance(Forum.Location, From) < HOLAIArmy::FlatDistance(Best, From)))
			{
				bFound = true;
				Best = Forum.Location;
			}
		}
		return Best;
	}

	// The King's post: behind the main forum, away from the enemy centre (the births side is the enemy's: the King starts in front).
	FVector KingPost(const FHOLAISummary& Summary, const FHOLAIKingData& Data)
	{
		FVector Away = FVector(1, 0, 0);
		if (Summary.bHasEnemyCentre)
		{
			FVector Line = Summary.CentreLocation - Summary.EnemyCentreLocation;
			Line.Z = 0;
			if (Line.Size() > 1.f)
			{
				Away = Line / Line.Size();
			}
		}
		return Summary.CentreLocation + Away * Data.PostDistance;
	}

	// Where the King goes now (Regicide only): to his post when an enemy soldier within DangerRadius is farther from it than he is, else to
	// his post when he stands idle off it; he stays when cornered.
	// False when he stays; Memory throttles the orders.
	bool KingOrder(FHOLAIKingMemory& Memory, const FHOLAISummary& Summary, const FHOLAIKingData& Data, float Now, FVector& Where)
	{
		if (!Summary.bRegicide || !Summary.bHasKing || !Summary.bHasCentre || Now - Memory.LastOrder < Data.OrderEvery)
		{
			return false;
		}
		const FVector Post = KingPost(Summary, Data);
		// An enemy soldier within the danger radius: he falls back to his post if the soldier is farther from it than he is, else he stays.
		for (int Index = 0; Index < Summary.Enemies.Num(); Index++)
		{
			const FHOLAIUnit Enemy = Summary.Enemies[Index];
			if (HOLAIArmy::IsThreatening(Enemy) && HOLAIArmy::FlatDistance(Enemy.Location, Summary.King.Location) <= Data.DangerRadius)
			{
				if (HOLAIArmy::FlatDistance(Summary.King.Location, Post) > Data.PostRadius
					&& HOLAIArmy::FlatDistance(Enemy.Location, Post) > HOLAIArmy::FlatDistance(Summary.King.Location, Post))
				{
					Where = Post;
					Memory.LastOrder = Now;
					return true;
				}
				return false;
			}
		}
		if (Summary.King.bIdle && HOLAIArmy::FlatDistance(Summary.King.Location, Post) > Data.PostRadius)
		{
			Where = Post;
			Memory.LastOrder = Now;
			return true;
		}
		return false;
	}

	const int KingActionNone = 0;
	const int KingActionRefuge = 1;
	const int KingActionMove = 2;

	// The order of the brain's step 3c (GALADRIEL-0830): the refuge comes BEFORE the post. Nothing within Data.OrderEvery of the last order; else the
	// building of KingRefuge (Memory untouched: the brain stamps it once the order is accepted); else the post (KingOrder stamps Memory).
	FHOLAIKingChoice KingChoice(int PlayerIndex, int Rule, FHOLAIKingMemory& Memory, const FHOLAISummary& Summary, const FHOLAIKingData& Data, float Now)
	{
		FHOLAIKingChoice Choice;
		if (!Summary.bHasKing || Now - Memory.LastOrder < Data.OrderEvery)
		{
			return Choice;
		}
		const int RefugeAt = KingRefuge(PlayerIndex, Rule, Summary, Data);
		if (RefugeAt >= 0)
		{
			Choice.Action = KingActionRefuge;
			Choice.Building = RefugeAt;
			return Choice;
		}
		FVector Where;
		if (KingOrder(Memory, Summary, Data, Now, Where))
		{
			Choice.Action = KingActionMove;
			Choice.Where = Where;
		}
		return Choice;
	}

	// D365 (GALADRIEL-0957): is the remembered refuge still the King's? Not once the own forum stands again (rebuilt: he comes out and goes back to
	// his post) nor when no own building stands at the remembered place any more. The brain (step 3c) clears the memory with it; the garrison exit
	// then empties the building (HOLAIGarrisonExit::TowersToEmpty). Only exists under hol.AI.KingRefuge (the memory is stamped when the order is accepted).
	bool RefugeStillHeld(int PlayerIndex, const FHOLAIKingMemory& Memory, const FHOLAISummary& Summary)
	{
		if (!Memory.bHasRefuge)
		{
			return false;
		}
		if (Summary.bHasOwnForum && !Summary.OwnForum.bDown)
		{
			return false;
		}
		for (int Each = 0; Each < Summary.Buildings.Num(); Each++)
		{
			if (Summary.Buildings[Each].OwnerPlayer == PlayerIndex && HOLAIArmy::FlatDistance(Summary.Buildings[Each].Location, Memory.RefugeLocation) <= HOLAIGarrisonExit::RefugeSameBuilding)
			{
				return true;
			}
		}
		return false;
	}

	// The King's refuge rules (Retours/Q-ia-repli-batiment-sur.md [A REPONDRE], D365): 0 = none (he keeps his post), 1 = A the nearest safe garrison building
	// (default), 2 = B a fortification only, 3 = C the safe building farthest from the enemy soldiers.
	const int RefugeOff = 0;
	const int RefugeNearest = 1;
	const int RefugeFortification = 2;
	const int RefugeFarthest = 3;

	int KingRefugeRuleFromCVar()
	{
		return CVar_AIKingRefuge.GetInt();
	}

	// The types that count as a fortification for rule B.
	bool IsFortification(FName Type)
	{
		return Type == n"TowerWood" || Type == n"StoneTower" || Type == n"ReinforcedTower" || Type == n"Citadel";
	}

	// The index (into Summary.Buildings) of the building the King enters now, -1 for none. Only when the own forum has fallen (Regicide, a King
	// alive). Safe = the slot's own, finished, a free place, not hit within Data.RefugeCalmSeconds, no enemy soldier within Data.DangerRadius
	// of it. Rule A the nearest to the King, B the same among fortifications, C the farthest from the enemy soldiers (nearest to the King on a tie).
	int KingRefuge(int PlayerIndex, int Rule, const FHOLAISummary& Summary, const FHOLAIKingData& Data)
	{
		if (Rule <= RefugeOff || !Summary.bRegicide || !Summary.bHasKing || !Summary.bHasOwnForum || !Summary.OwnForum.bDown)
		{
			return -1;
		}
		int Best = -1;
		float BestDistance = 0.f;
		float BestEnemy = 0.f;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			const FHOLAIBuilding Building = Summary.Buildings[Index];
			if (Building.OwnerPlayer != PlayerIndex || Building.State != EHOLConstructionState::Finished || HOLGarrison::FreeSlots(Building.GarrisonSlots, Building.Occupants) <= 0)
			{
				continue;
			}
			if (Rule == RefugeFortification && !IsFortification(Building.TypeName))
			{
				continue;
			}
			if (Building.SecondsSinceHit >= 0.f && Building.SecondsSinceHit <= Data.RefugeCalmSeconds)
			{
				continue;
			}
			float NearestEnemy = 1000000000.f;
			for (int Each = 0; Each < Summary.Enemies.Num(); Each++)
			{
				if (HOLAIArmy::IsThreatening(Summary.Enemies[Each]))
				{
					NearestEnemy = Math::Min(NearestEnemy, HOLAIArmy::FlatDistance(Summary.Enemies[Each].Location, Building.Location));
				}
			}
			if (NearestEnemy <= Data.DangerRadius)
			{
				continue;
			}
			const float Distance = HOLAIArmy::FlatDistance(Summary.King.Location, Building.Location);
			bool bBetter = Best < 0;
			if (!bBetter)
			{
				bBetter = (Rule == RefugeFarthest && NearestEnemy != BestEnemy) ? NearestEnemy > BestEnemy : Distance < BestDistance;
			}
			if (bBetter)
			{
				Best = Index;
				BestDistance = Distance;
				BestEnemy = NearestEnemy;
			}
		}
		return Best;
	}
	// The enemy King, alive and known: where to send the wave in Regicide (bFound false without; From then).
	FVector KingTarget(const FHOLAISummary& Summary, FVector From, bool& bFound)
	{
		bFound = false;
		FVector Best = From;
		for (int Index = 0; Index < Summary.Enemies.Num(); Index++)
		{
			const FHOLAIUnit Enemy = Summary.Enemies[Index];
			if (Enemy.Type == n"King" && Enemy.Health > 0 && (!bFound || HOLAIArmy::FlatDistance(Enemy.Location, From) < HOLAIArmy::FlatDistance(Best, From)))
			{
				bFound = true;
				Best = Enemy.Location;
			}
		}
		return Best;
	}

	// The forum is attacked (D579): an enemy soldier stands within AttackedRadius of the forum, or the forum is down with enemy soldiers
	// near the base. Judge reads the summary and the threat the brain already computed (no number of the combat is made here).
	FHOLAIForumSituation Judge(const FHOLAISummary& Summary, const FHOLAIArmyData& Data, const FHOLAIThreat& Threat, EHOLAIDifficulty Level)
	{
		FHOLAIForumSituation Situation;
		if (!Summary.bHasOwnForum || !Threat.bThreatened)
		{
			return Situation;
		}
		const FVector Place = Summary.OwnForum.bHasLocation ? Summary.OwnForum.Location : Summary.CentreLocation;
		bool bAtForum = Summary.OwnForum.bDown;
		for (int Index = 0; Index < Summary.Enemies.Num() && !bAtForum; Index++)
		{
			// From the forum's wall, not its point: the main centre is 1600 cm wide (Data.ForumHalfSize).
			bAtForum = HOLAIArmy::IsThreatening(Summary.Enemies[Index]) && HOLAIArmy::FlatDistance(Summary.Enemies[Index].Location, Place) <= Data.AttackedRadius + Data.ForumHalfSize;
		}
		if (!bAtForum)
		{
			return Situation;
		}
		Situation.bAttacked = true;
		Situation.Lives = Summary.OwnForum.Lives;
		Situation.Ratio = Threat.Ratio;
		Situation.Count = Threat.Count;
		// Easy lives in the moment (D579): the army always goes, lost beforehand or not. Normal feints and Hard weighs its loss (HOLAILives::Weigh);
		// an Evolving level is resolved by the caller (HOLAILives::Effective) and is the ratio rules here.
		if (Level == EHOLAIDifficulty::Easy)
		{
			Situation.Call = EHOLAILifeCall::Fight;
			Situation.Loss = HOLAILives::ExpectedLoss(Threat.Ratio);
		}
		else
		{
			HOLAILives::Weigh(Situation, Level, Summary, Data, Threat);
		}
		return Situation;
	}

	// Whether the weighing sends the army whatever the ratio rules say (the brain adds it to ShouldDefend).
	bool DefendAnyway(const FHOLAIForumSituation& Situation, const FHOLAIThreat& Threat)
	{
		return Situation.bAttacked && Situation.Call == EHOLAILifeCall::Fight && Threat.bThreatened;
	}

	// Whether the attack wave is called back to the base now (IA2.6, D585): a threat at home (Whole: the threat read on the whole summary) with
	// AttackRecallCount enemy soldiers or more, or the fallen forum's emergency (IA3), or, for the level that gives the army whatever the ratio
	// (Easy), the forum attacked at all (D585, answer B: "sacrifices the army to defend", the wave included).
	bool WaveRecalled(const FHOLAISummary& Summary, const FHOLAIArmyData& Data, const FHOLAIThreat& Whole, const FHOLAIForumSituation& Situation)
	{
		return Whole.bThreatened && (Whole.Count >= Data.AttackRecallCount || Emergency(Summary) || DefendAnyway(Situation, Whole));
	}

	FString LevelName(EHOLAIDifficulty Level)
	{
		if (Level == EHOLAIDifficulty::Easy)
		{
			return "Easy";
		}
		if (Level == EHOLAIDifficulty::Hard)
		{
			return "Hard";
		}
		if (Level == EHOLAIDifficulty::Evolving)
		{
			return "Evolving";
		}
		return "Normal";
	}

	// The journal line of a situation: lives left, enemies, the real power ratio, the level and the decision.
	FString Describe(const FHOLAIForumSituation& Situation, EHOLAIDifficulty Level)
	{
		if (!Situation.bAttacked)
		{
			return "forum no longer attacked";
		}
		FString Decision = "rules, the ratio decides";
		if (Situation.Call == EHOLAILifeCall::Fight)
		{
			Decision = "fight, the army goes whatever the ratio";
		}
		else if (Situation.Call == EHOLAILifeCall::Feint)
		{
			Decision = "feint, the army falls back and goes round, the economy is kept";
		}
		else if (Situation.Call == EHOLAILifeCall::Let)
		{
			Decision = f"let the life go, the army is kept (loss {Situation.Loss}, over the home {Situation.HomeRatio})";
		}
		return f"forum attacked: lives {Situation.Lives}, {Situation.Count} enemies, ratio {Situation.Ratio}, level {LevelName(Level)}, decision {Decision}";
	}

	// Whether the situation is written in the journal now: when it begins, when its lives or decision change, when it ends; Logged is updated.
	bool ShouldLog(FHOLAIForumLogged& Logged, const FHOLAIForumSituation& Situation)
	{
		const bool bChanged = Logged.bAttacked != Situation.bAttacked
			|| (Situation.bAttacked && (Logged.Lives != Situation.Lives || Logged.Call != Situation.Call));
		Logged.bAttacked = Situation.bAttacked;
		Logged.Lives = Situation.bAttacked ? Situation.Lives : 0;
		Logged.Call = Situation.bAttacked ? Situation.Call : EHOLAILifeCall::Rules;
		return bChanged;
	}
}