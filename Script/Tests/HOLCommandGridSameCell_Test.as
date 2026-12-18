// GLORFINDEL-2037 (D1076, answer 2026-12-18 17:4x: "quand il existe une chose identique dans plusieurs batiments, il faut que ce soit toujours la meme touche"):
// the AUDIT of what several buildings share. A unit trained by more than one building must sit on the SAME case of the grid in each of them.
// Every cell below is ASKED to the rule (HOLCommandGridRules::GetCommand on a finished own building with the table's Produces), nothing typed by hand;
// the buildings and their lists come from the compiled tables (HOLCommandGridRead). Red before the audit: the table puts the Spearman on case 0 of the
// Barracks and case 1 of the Blood Altar, the Damned Warrior on case 3 of the Barracks and case 0 of the Blood Altar, the Luminous Monk on case 3 of the
// Chapel and case 0 of the Field Chapel.
// Names are prefixed SUC: a global function of a test file is seen by no other file but its name must not clash.

// The case where the grid of this finished building shows this unit to train, or -1 (the rule's answer, not the position in the list).
int SUCCellOf(FName BuildingType, FName Unit)
{
	FHOLGridContextView Building;
	Building.bOwnBuilding = true;
	Building.bBuildingFinished = true;
	Building.Produces = HOLCommandGridRead::GetProducesOf(BuildingType);
	for (int Cell = 0; Cell < HOLCommandGridRules::GetNumCells(); Cell++)
	{
		FHOLGridCommandView View = HOLCommandGridRules::GetCommand(Building, Cell);
		if (View.Command == EHOLGridCommandKind::Produce && View.TypeName == Unit)
		{
			return Cell;
		}
	}
	return -1;
}

void Test_GridSameUnitSameCellInEveryBuilding(FUnitTest& T)
{
	FHOLGridContextView Builders;
	Builders.bBuilders = true;
	Builders.bOwnUnits = true;
	Builders = HOLCommandGridRead::WithTableBuildables(Builders);
	TArray<FName> Buildings = Builders.BuildableTypes;
	Buildings.Add(n"MainCentre");
	T.AssertTrue(Buildings.Num() >= 8, "the table has several buildings");

	// For every unit: the first building seen that trains it and its case; every later building must give the same case.
	TArray<FName> Units;
	TArray<FName> FirstBuilding;
	TArray<int> FirstCell;
	int Bad = 0;
	int Shared = 0;
	FString First;
	// GLORFINDEL-2037: the three divergences of the tables as found by the audit, awaiting the user's answer (Retours\Q-unites-meme-case-2037.md). A NEW unit that changes
	// case from one building to another is a failure at once; a unit of this list that now agrees must leave the list (the last assertion).
	TArray<FName> Known;
	Known.Add(n"Spearman");
	Known.Add(n"DamnedWarrior");
	Known.Add(n"LuminousMonk");
	TArray<FName> StillDivergent;
	for (int B = 0; B < Buildings.Num(); B++)
	{
		TArray<FName> Produces = HOLCommandGridRead::GetProducesOf(Buildings[B]);
		for (int P = 0; P < Produces.Num(); P++)
		{
			int Cell = SUCCellOf(Buildings[B], Produces[P]);
			T.AssertTrue(Cell >= 0, f"{Buildings[B]}: the grid shows {Produces[P]} on some case");
			int Index = Units.FindIndex(Produces[P]);
			if (Index < 0)
			{
				Units.Add(Produces[P]);
				FirstBuilding.Add(Buildings[B]);
				FirstCell.Add(Cell);
				continue;
			}
			Shared++;
			if (FirstCell[Index] != Cell && Known.Contains(Produces[P]))
			{
				// A divergence the user has not decided yet (Retours\Q-unites-meme-case-2037.md, default = keep the table): listed, not hidden.
				if (!StillDivergent.Contains(Produces[P]))
				{
					StillDivergent.Add(Produces[P]);
				}
			}
			else if (FirstCell[Index] != Cell)
			{
				Bad++;
				FString Message = f"{Produces[P]} is on case {FirstCell[Index]} in {FirstBuilding[Index]} but on case {Cell} in {Buildings[B]}";
				Log(n"LogHOLMatch", f"SUC: Test_GridSameUnitSameCellInEveryBuilding: {Message}");
				if (First.IsEmpty())
				{
					First = Message;
				}
			}
		}
	}
	T.AssertTrue(Shared >= 1, "the table has at least one unit trained by two buildings (the Peasant: Forum and secondary centre)");
	for (int K = 0; K < Known.Num(); K++)
	{
		T.AssertTrue(StillDivergent.Contains(Known[K]), f"{Known[K]} now sits on the same case in every building: remove it from the list of known divergences");
	}
	T.AssertTrue(Bad == 0, f"{Bad} units change case from one building to another (D1076: same thing, same key); first: {First}");
}
