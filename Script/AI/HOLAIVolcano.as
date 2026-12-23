// What the AI decides about the volcano besides the altar (V11, D427; Docs/GDD/Systemes/12_EvenementsMondiaux/Volcan.md). Pure: the brain reads the
// sites (HOLVolcano::GetSiteView) and calls these rules. The evacuation itself is the simulation's (HOLAIOrder::IssueAIVolcanoEvacuation, which orders
// every unit out of a corridor in its alert or eruption); the rules here only say WHEN a slot asks for it.

// The numbers of the rules, all PROVISIONAL (to tune in real games).
struct FHOLAIVolcanoData
{
	// Easy leaves late (D427): it asks for the evacuation only when this many seconds or fewer are left in the alert.
	float EasyLateSeconds = 20.f;

	// Settling on the slopes (D427): a deposit within this distance (cm) of a flow's line is "on the slope".
	float SlopeReach = 4000.f;

	// The weight a slope deposit gets in the AI's choice of a source while the next eruption window is far (PROVISIONAL, to tune).
	float SlopeBonus = 1.f;

	// The fresh deposit a cooled flow left (D379): once the lava has cooled the AI runs to it, so its weight is above a plain slope's (PROVISIONAL, to tune).
	float FreshBonus = 2.f;

	// A source within this distance (cm) of the fresh deposit's location is that deposit (the registry gives its location, not its index).
	float FreshReach = 300.f;

	// The bait (ELROND-2240, Q-volcan-ia-appat-2215, answers Q1 = A, Q2 = B; PROVISIONAL, a line to change): Hard only, this many fast soldiers (1).
	int BaitUnits = 1;

	// The bait leaves the track this many seconds before the lava (15): from then on the ordinary evacuation recalls it.
	float BaitLeaveSeconds = 15.f;

	// The bait is sent after the evacuation, this many seconds before BaitLeaveSeconds (5): its window is (BaitLeaveSeconds, BaitLeaveSeconds + BaitLeadSeconds] of the alert.
	float BaitLeadSeconds = 5.f;

	// Where it stands: this far (cm) along the first flow's line from its first point, the start of the track (PROVISIONAL).
	float BaitStartDistance = 5000.f;

	// HALDIR-2045 (prio:323; PROVISIONAL): the bait's walking speed in cm/s as the volcano_bait trace measured it (light cavalry, 8.8 m/s); the summary gives no speed.
	float BaitSpeed = 880.f;

	// ELROND-1245 (PROVISIONAL): the walking speed in cm/s of a bait that is not cavalry (Tools/Data/UnitTypes.csv: Man-at-arms 697, Spearman 777; the summary gives no speed).
	float BaitFootSpeed = 700.f;

	// HALDIR-2045 (prio:323; PROVISIONAL): the longest a bait is sent before it must leave, in seconds (a unit farther than this arrives late).
	float BaitMaxLeadSeconds = 30.f;

	// GLORFINDEL-1156 (prio:323; PROVISIONAL): a bait this close to its target (cm, on the ground) has arrived: it is not ordered again (reissued orders made it pace across the point).
	float BaitArriveDistance = 300.f;

	// The Peasants already at work sent to the fresh deposit (ELROND-2250, prio:62; PROVISIONAL): at most this many per thought, and never more than the deposit's free places.
	int FreshMaxWorkers = 4;
}

// What the brain sends to the fresh deposit now: bSend false = nothing; else UnitIds (Peasants already at work on another source of the same resource) gather the source SourceIndex.
struct FHOLAIFreshPlan
{
	bool bSend = false;
	TArray<int> UnitIds;
	int SourceIndex = -1;
}

// What the brain sends as a bait now: bSend false = nothing; else UnitIds (the unit identifiers, int as the summary gives them) walk to Target (cm).
struct FHOLAIBaitPlan
{
	bool bSend = false;
	TArray<int> UnitIds;
	FVector Target = FVector::ZeroVector;
	// ELROND-2015: a bait is in charge (walking or already standing on the target): the window's thoughts must not evacuate it (ShouldEvacuateNow).
	bool bHold = false;
}

namespace HOLAIVolcano
{
	// The point of a polyline at Distance (cm) along it from its first point (the last point when the line is shorter; false for a line of no point).
	bool PointAlong(const TArray<FVector>& Points, float Distance, FVector& Out)
	{
		if (Points.Num() == 0)
		{
			return false;
		}
		Out = Points[0];
		float Left = Distance;
		for (int Index = 1; Index < Points.Num(); Index++)
		{
			const float Length = float((Points[Index] - Points[Index - 1]).Size());
			if (Length >= Left && Length > 0.f)
			{
				Out = Points[Index - 1] + (Points[Index] - Points[Index - 1]) * (Left / Length);
				return true;
			}
			Left -= Length;
			Out = Points[Index];
		}
		return true;
	}

	// The bait of the Hard AI (ELROND-2240, D427 "it draws the enemy army onto a track just before the eruption"; Q1 = A, Q2 = B): the ordinary evacuation stays as it is and the bait
	// goes AFTER it, in the last seconds of the alert, from BaitLeaveSeconds + BaitLeadSeconds to BaitLeaveSeconds before the lava (the window is (Leave, Leave + Lead]; the evacuation,
	// which the brain resumes at Leave, recalls it). BaitUnits soldiers of the army, the light cavalry first (type LightCavalry or garrison kind 2), then the others in the army's order,
	// walk to the start of the line of the flow the cycle drew (the view's FlowIndex) in its window (BaitStartDistance along it). Nothing for another level, outside the window, without a flow or an army.
	FHOLAIBaitPlan PlanBait(EHOLAIDifficulty Level, const TArray<FHOLVolcanoSiteView>& Sites, const TArray<FHOLVolcanoSiteLayout>& Layouts, const TArray<FHOLAIUnit>& Army, const FHOLAIVolcanoData& Data)
	{
		return PlanBait(Level, Sites, Layouts, Army, Data, TArray<int>());
	}

	// ELROND-1100 (D1110, Q-volcan-appat-changement-unite = B): Kept = the ids the brain ordered as the bait in the previous thoughts of this alert.
	FHOLAIBaitPlan PlanBait(EHOLAIDifficulty Level, const TArray<FHOLVolcanoSiteView>& Sites, const TArray<FHOLVolcanoSiteLayout>& Layouts, const TArray<FHOLAIUnit>& Army, const FHOLAIVolcanoData& Data, const TArray<int>& Kept)
	{
		FHOLAIBaitPlan Plan;
		if (Level != EHOLAIDifficulty::Hard || Data.BaitUnits <= 0)
		{
			return Plan;
		}
		for (int Site = 0; Site < Sites.Num() && Site < Layouts.Num(); Site++)
		{
			const float Seconds = float(Sites[Site].SecondsToErupt);
			if (Sites[Site].Phase != PhaseWarning || Seconds <= Data.BaitLeaveSeconds || Seconds > Data.BaitLeaveSeconds + Data.BaitMaxLeadSeconds || Layouts[Site].Flows.Num() == 0)
			{
				continue;
			}
			FVector Target;
			// The flow the cycle drew (the site view's FlowIndex), not the first: no drawn flow, no bait (ELROND-1115, cause proved by ELROND-1025).
			const int Drawn = Sites[Site].FlowIndex;
			if (Drawn < 0 || Drawn >= Layouts[Site].Flows.Num() || !PointAlong(Layouts[Site].Flows[Drawn].Points, Data.BaitStartDistance, Target))
			{
				continue;
			}
			// ELROND-2015b (D1083, Q1 = A: "ONE FAST soldier, light cavalry if the army has some, else a foot soldier"): a foot soldier is the bait only when no fast soldier can reach
				// the target before the lava. Its long walk opens its window (up to BaitMaxLeadSeconds) long before a cavalryman's, so unit 11 (ManAtArms, 21500 cm) was sent from 45 s,
				// 84 orders, and replaced by the cavalryman at ~28 s (volcano_bait log, "sec 45, unit 11 kind ManAtArms (fast soldiers in the army: 1)").
				int FastCanServe = 0; // ELROND-2015c: fast soldiers that can serve; a foot soldier takes a slot only while they fill fewer than BaitUnits slots (BaitUnits 1: unchanged)
				for (int FastIndex = 0; FastIndex < Army.Num(); FastIndex++)
				{
					if (Army[FastIndex].Type == n"LightCavalry" || Army[FastIndex].GarrisonKind == 2)
					{
						FVector FastOffset = Army[FastIndex].Location - Target;
						FastOffset.Z = 0.f;
						if (FastOffset.Size() / Math::Max(Data.BaitSpeed, 1.f) <= Seconds)
						{
							FastCanServe++;
						}
					}
				}
				int Chosen = 0;
				// ELROND-1100 (D1110, Q-volcan-appat-changement-unite = B): one bait per alert. Pass 0 = the unit(s) the brain already ordered (Kept), still taken while their own window holds;
				// then the fast soldiers (pass 1), then the others (pass 2). A nearer soldier whose window opens later no longer takes the place of the one on its way.
				for (int Pass = 0; Pass < 3; Pass++)
			{
				for (int Index = 0; Index < Army.Num() && Chosen < Data.BaitUnits; Index++)
				{
					const bool bFast = Army[Index].Type == n"LightCavalry" || Army[Index].GarrisonKind == 2;
					// HALDIR-2045 (prio:323): a unit goes when it must, to be ON the track BaitLeadSeconds before it has to leave: its walk there (distance / BaitSpeed) comes first.
					// A fixed 5 s window left the cavalryman 29 m short at 15 s; the condition holds on while it walks (the time left and its walk shrink together).
					FVector Offset = Army[Index].Location - Target;
						Offset.Z = 0.f;
						const float Travel = Offset.Size() / Math::Max(bFast ? Data.BaitSpeed : Data.BaitFootSpeed, 1.f); // ELROND-1245: speed by kind, and below only a unit that reaches the target before the lava (Travel <= Seconds) is a bait (a foot soldier 215 m away was named 79 times at 20 s)
					const bool bKept = Kept.Contains(Army[Index].Id);
						const bool bThisPass = (Pass == 0) ? bKept : (!bKept && bFast == (Pass == 1));
						if (bThisPass && (bFast || bKept || FastCanServe < Data.BaitUnits) && Travel <= Seconds && Seconds - Data.BaitLeaveSeconds <= Data.BaitLeadSeconds + Travel + 1.f) // ELROND-2015d: +1 s = the view's seconds are CeilToInt (up to 1 s above the true time) while Travel shrinks continuously: the strict test lapsed for 2 thoughts of 4 in each second; the extra second only HOLDS a bait (no evacuation), it is ordered only by the strict test below
					{
						// GLORFINDEL-1156 (prio:323): a bait already standing on the target stays the bait but is not ordered again (the brain thinks every 5 steps: the reissued order
							// made it pace across the point, 8 reversals in 8 s) and no other soldier takes its place.
							Chosen++;
							if (Offset.Size() > Data.BaitArriveDistance && Seconds - Data.BaitLeaveSeconds <= Data.BaitLeadSeconds + Travel)
							{
								Plan.UnitIds.Add(Army[Index].Id);
							}
					}
				}
			}
			if (Plan.UnitIds.Num() > 0)
			{
				Plan.bSend = true;
				Plan.Target = Target;
			}
			// ELROND-2015: a bait in charge (walking, or standing on the target and not ordered again) holds the window: the brain does not evacuate it before it has to leave.
			Plan.bHold = Chosen > 0;
			if (Plan.bHold)
			{
				Plan.Target = Target;
			}
			return Plan;
		}
		return Plan;
	}

	// EHOLVolcanoPhase as the site view gives it: 2 Warning (the alert), 3 Erupting.
	const int PhaseWarning = 2;
	const int PhaseErupting = 3;

	// Does a slot of this level ask for the evacuation now? Sites: the views of the match's sites.
	// Normal and Hard ask as soon as a site is in its alert or its eruption; Easy asks in the eruption, or in the alert once EasyLateSeconds or fewer are left.
	bool ShouldEvacuate(EHOLAIDifficulty Level, const TArray<FHOLVolcanoSiteView>& Sites, const FHOLAIVolcanoData& Data)
	{
		for (int Index = 0; Index < Sites.Num(); Index++)
		{
			if (Sites[Index].Phase == PhaseErupting)
			{
				return true;
			}
			if (Sites[Index].Phase == PhaseWarning)
			{
				if (Level != EHOLAIDifficulty::Easy || float(Sites[Index].SecondsToErupt) <= Data.EasyLateSeconds)
				{
					return true;
				}
			}
		}
		return false;
	}

	// ELROND-2015 (prio:64): what the brain asks of the C++ evacuation in this thought, given the bait plan of the same thought. The bait's window says "the window's own thoughts do not
	// evacuate again (they would recall it at once)"; the brain only skipped the evacuation while an order went out, so a bait that had ARRIVED (no order, GLORFINDEL-1156) was
	// recalled at once, at 20 s, and paced between the bait and the evacuation (volcano_bait 2026-12-22 20:07: sec 20, unit 17 284 cm from the target, then bait / evacuate every thought).
	bool ShouldEvacuateNow(EHOLAIDifficulty Level, const TArray<FHOLVolcanoSiteView>& Sites, const FHOLAIVolcanoData& Data, const FHOLAIBaitPlan& Bait)
	{
		return !Bait.bSend && !Bait.bHold && ShouldEvacuate(Level, Sites, Data);
	}

	// The next eruption window is far when every site is cooling (4) or at rest (5): Armed (1) can wake into the alert at any time (the altar), the alert
	// (2) and the eruption (3) are the moment to leave. No site: no window to speak of.
	bool IsWindowFar(const TArray<FHOLVolcanoSiteView>& Sites)
	{
		if (Sites.Num() == 0)
		{
			return false;
		}
		for (int Index = 0; Index < Sites.Num(); Index++)
		{
			if (Sites[Index].Phase != 4 && Sites[Index].Phase != 5)
			{
				return false;
			}
		}
		return true;
	}

	// The weight of a deposit at Point in the AI's choice of a source (D427: it settles on the slopes while the window is far and leaves at the alert):
	// Data.SlopeBonus when the window is far and Point lies within Data.SlopeReach of a flow's line, else 0. Sites and Layouts go by index
	// (FHOLVolcanoSiteLayout: the flows of a site as the map gives them; the distance is the simulation's own rule, HOLVolcanoRules::DistanceToFlow).
	float SlopeBonus(const TArray<FHOLVolcanoSiteView>& Sites, const TArray<FHOLVolcanoSiteLayout>& Layouts, const FVector& Point, const FHOLAIVolcanoData& Data)
	{
		if (!IsWindowFar(Sites))
		{
			return 0.f;
		}
		for (int Site = 0; Site < Layouts.Num(); Site++)
		{
			for (int Flow = 0; Flow < Layouts[Site].Flows.Num(); Flow++)
			{
				if (HOLVolcanoRules::DistanceToFlow(Layouts[Site].Flows[Flow].Points, Point) <= Data.SlopeReach)
				{
					return Data.SlopeBonus;
				}
			}
		}
		return 0.f;
	}

	// The weight of the fresh deposit a cooled flow left (D379, D427: the AI runs to it once the lava has cooled): Data.FreshBonus when the window is far (the flow
	// cooling, the site at rest), a fresh deposit is present and Point lies within Data.FreshReach of its location (flat distance), else 0. Fresh goes by site, as the registry gives it
	// (HOLVolcano::GetFreshDeposit).
	float FreshBonus(const TArray<FHOLVolcanoSiteView>& Sites, const TArray<FHOLVolcanoFreshView>& Fresh, const FVector& Point, const FHOLAIVolcanoData& Data)
	{
		if (!IsWindowFar(Sites))
		{
			return 0.f;
		}
		for (int Index = 0; Index < Fresh.Num(); Index++)
		{
			if (Fresh[Index].bPresent && Math::Sqrt(Math::Square(Fresh[Index].Location.X - Point.X) + Math::Square(Fresh[Index].Location.Y - Point.Y)) <= Data.FreshReach)
			{
				return Data.FreshBonus;
			}
		}
		return 0.f;
	}

	// The order in which to visit the sources: their indexes by weight (SlopeBonus of each), the heaviest first, equal weights keeping their order.
	TArray<int> SlopeFirstOrder(const TArray<float>& Weights)
	{
		TArray<int> Order;
		for (int Index = 0; Index < Weights.Num(); Index++)
		{
			// Insertion after the last index whose weight is at least this one: a heavier source goes ahead, an equal one stays behind.
			int At = Order.Num();
			while (At > 0 && Weights[Order[At - 1]] < Weights[Index])
			{
				At--;
			}
			Order.Insert(Index, At);
		}
		return Order;
	}

	// The sources of one resource in the order the brain visits them: while the window is far the ones on a slope come first (SlopeFirstOrder of their
	// SlopeBonus plus FreshBonus), the others keeping their order. Sites and Layouts as SlopeBonus reads them (no site, or no window far: every weight is 0 and the order is left alone).
	TArray<FHOLAISourceNear> OrderSources(const TArray<FHOLVolcanoSiteView>& Sites, const TArray<FHOLVolcanoSiteLayout>& Layouts, const TArray<FHOLVolcanoFreshView>& Fresh, const TArray<FHOLAISourceNear>& Sources, const FHOLAIVolcanoData& Data)
	{
		TArray<float> Weights;
		for (int Index = 0; Index < Sources.Num(); Index++)
		{
			Weights.Add(SlopeBonus(Sites, Layouts, Sources[Index].Location, Data) + FreshBonus(Sites, Fresh, Sources[Index].Location, Data));
		}
		const TArray<int> Order = SlopeFirstOrder(Weights);
		TArray<FHOLAISourceNear> Ordered;
		for (int Place = 0; Place < Order.Num(); Place++)
		{
			Ordered.Add(Sources[Order[Place]]);
		}
		return Ordered;
	}

	// The Peasants already at work go to the fresh deposit (ELROND-2250, D427 "the AI runs to it once the lava has cooled"): OrderSources only steers the idle ones and the new choices.
	// While the window is far and a fresh deposit is present, the standing source of the summary within FreshReach of it (not full) is its source; the Peasants working another source
	// of the SAME resource (its list of the summary holds their source) go to it, the nearest to it first, at most FreshMaxWorkers and its free places (Places 0: places all around).
	// The idle ones and the new choices already settle there through OrderSources; a Peasant on another resource, or on a source the summary does not list, is left alone.
	TArray<FHOLAISourceNear> ListOfResource(const FHOLAISummary& Summary, int Resource)
	{
		if (Resource == 0)
		{
			return Summary.Food.Sources;
		}
		if (Resource == 1)
		{
			return Summary.Wood.Sources;
		}
		if (Resource == 2)
		{
			return Summary.Stone.Sources;
		}
		return Summary.Gold.Sources;
	}

	FHOLAIFreshPlan PlanFreshWorkers(const TArray<FHOLVolcanoSiteView>& Sites, const TArray<FHOLVolcanoFreshView>& Fresh, const FHOLAISummary& Summary, const FHOLAIVolcanoData& Data)
	{
		FHOLAIFreshPlan Plan;
		if (!IsWindowFar(Sites))
		{
			return Plan;
		}
		for (int Resource = 0; Resource < 4; Resource++)
		{
			const TArray<FHOLAISourceNear> List = ListOfResource(Summary, Resource);
			for (int Each = 0; Each < List.Num(); Each++)
			{
				if (List[Each].bFull || FreshBonus(Sites, Fresh, List[Each].Location, Data) <= 0.f)
				{
					continue;
				}
				const FHOLAISourceNear Target = List[Each];
				int Room = Data.FreshMaxWorkers;
				if (Target.Places > 0)
				{
					Room = Math::Min(Room, Target.Places - Target.Occupants);
				}
				// The workers: on another source of this list, with their distance to the deposit.
				TArray<int> Ids;
				TArray<float> Distances;
				for (int Peasant = 0; Peasant < Summary.Peasants.Num(); Peasant++)
				{
					const FHOLAIUnit Unit = Summary.Peasants[Peasant];
					bool bOnList = false;
					for (int Other = 0; Other < List.Num(); Other++)
					{
						if (List[Other].SourceIndex == Unit.GatherSourceIndex && Unit.GatherSourceIndex != Target.SourceIndex)
						{
							bOnList = true;
						}
					}
					if (!bOnList)
					{
						continue;
					}
					const float Distance = float(Math::Sqrt(Math::Square(Unit.Location.X - Target.Location.X) + Math::Square(Unit.Location.Y - Target.Location.Y)));
					// By distance, then by identifier (the Peasants come by identifier): the same plan on every run.
					int At = Ids.Num();
					while (At > 0 && Distances[At - 1] > Distance)
					{
						At--;
					}
					Ids.Insert(Unit.Id, At);
					Distances.Insert(Distance, At);
				}
				for (int Index = 0; Index < Ids.Num() && Index < Room; Index++)
				{
					Plan.UnitIds.Add(Ids[Index]);
				}
				if (Plan.UnitIds.Num() > 0)
				{
					Plan.bSend = true;
					Plan.SourceIndex = Target.SourceIndex;
					return Plan;
				}
			}
		}
		return Plan;
	}

	// The brain's use of it (ELROND-1940, prio:62): the standing sources of each of the summary's four resources are put slope first while the window is far, so that
	// the choices that take Sources[0] settle on the slopes (D427). The layouts are read from the world (HOLVolcano::GetSiteLayout, server and solo); no site: nothing changes.
	void OrderSummarySources(FHOLAISummary& Summary, const FHOLAIVolcanoData& Data)
	{
		const TArray<FHOLVolcanoSiteView> Sites = ReadSites();
		if (!IsWindowFar(Sites))
		{
			return;
		}
		TArray<FHOLVolcanoSiteLayout> Layouts;
		for (int Index = 0; Index < Sites.Num(); Index++)
		{
			Layouts.Add(HOLVolcano::GetSiteLayout(Index));
		}
		TArray<FHOLVolcanoFreshView> Fresh;
		for (int Index = 0; Index < Sites.Num(); Index++)
		{
			Fresh.Add(HOLVolcano::GetFreshDeposit(Index));
		}
		Summary.Food.Sources = OrderSources(Sites, Layouts, Fresh, Summary.Food.Sources, Data);
		Summary.Wood.Sources = OrderSources(Sites, Layouts, Fresh, Summary.Wood.Sources, Data);
		Summary.Stone.Sources = OrderSources(Sites, Layouts, Fresh, Summary.Stone.Sources, Data);
		Summary.Gold.Sources = OrderSources(Sites, Layouts, Fresh, Summary.Gold.Sources, Data);
	}

	// The slot's sites as the world gives them now (empty without the Catastrophe option, on a client or in a map without site).
	TArray<FHOLVolcanoSiteView> ReadSites()
	{
		TArray<FHOLVolcanoSiteView> Sites;
		const int Count = HOLVolcano::GetSiteCount();
		for (int Index = 0; Index < Count; Index++)
		{
			Sites.Add(HOLVolcano::GetSiteView(Index));
		}
		return Sites;
	}
}
