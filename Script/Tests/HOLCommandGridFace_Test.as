// GLORFINDEL-1125mc (ENONCES-1125m G-6): the face of a grid cell (HOLCommandGridFace::GetCellFace), through the real chain: the command comes from
// HOLCommandGridRules::GetCommand (never written by hand), the face is asserted (label, state, tooltip, report name). NOT COMPILED when written.
// RED before GetCellFace answers (the stub gives an empty face). To SEE RED again: make GetCellFace return the empty face for LightSeal.

// HeroesOfLiberty.CommandGridFace.LightSeal
void Test_CGFLightSeal(FUnitTest& T)
{
	FHOLGridContextView Selection;
	Selection.bOwnUnits = true;
	Selection.bMonkUnit = true;
	FHOLGridCommandView Command = HOLCommandGridRules::GetCommand(Selection, HOLCommandGridRules::GetMonkSealCell());
	T.AssertTrue(Command.Command == EHOLGridCommandKind::LightSeal, "the chain gives the Seal of Light command for a selection with a Monk");

	FHOLGridFaceFacts Ready;
	Ready.Numbers.Add(4);
	Ready.Numbers.Add(10);
	Ready.Numbers.Add(30);
	FHOLGridCellLookView ReadyFace = HOLCommandGridFace::GetCellFace(Command, Ready);
	FString ReadyLabel = ReadyFace.Label.ToString();
	T.AssertEquals("Sceau", ReadyLabel, "no cool-down: the label is the short name alone");
	T.AssertTrue(ReadyFace.State == EHOLGridFaceState::Ready, "no cool-down: the Seal is ready");
	T.AssertEquals(FName("LightSeal"), ReadyFace.ReportName, "the report name of the cell");
	FString TipName = ReadyFace.TooltipName.ToString();
	T.AssertEquals("Sceau de lumière", TipName, "the tooltip name");
	FString TipEffect = ReadyFace.TooltipEffect.ToString();
	T.AssertTrue(TipEffect.Contains("zone de 4 m de rayon pendant 10 s") && TipEffect.Contains("ralentis de 30 %"), "the tooltip carries the numbers of the facts");

	FHOLGridFaceFacts Cooling = Ready;
	Cooling.CooldownSeconds = 12;
	FHOLGridCellLookView CoolingFace = HOLCommandGridFace::GetCellFace(Command, Cooling);
	FString CoolingLabel = CoolingFace.Label.ToString();
	T.AssertEquals("Sceau\n12 s", CoolingLabel, "12 s left: the seconds show under the label");
	T.AssertTrue(CoolingFace.State == EHOLGridFaceState::Greyed, "12 s left: the Seal is greyed");

	FHOLGridCommandView Grey = Command;
	Grey.bGreyed = true;
	FHOLGridCellLookView GreyFace = HOLCommandGridFace::GetCellFace(Grey, Ready);
	T.AssertTrue(GreyFace.State == EHOLGridFaceState::Greyed, "a command greyed by the rule stays greyed");
}

// HeroesOfLiberty.CommandGridFace.NecroticRage
void Test_CGFNecroticRage(FUnitTest& T)
{
	FHOLGridContextView Selection;
	Selection.bOwnUnits = true;
	Selection.bRageUnit = true;
	FHOLGridCommandView Command = HOLCommandGridRules::GetCommand(Selection, HOLCommandGridRules::GetRageCell());
	T.AssertTrue(Command.Command == EHOLGridCommandKind::NecroticRage, "the chain gives the rage command for a selection with a Damned Warrior");

	FHOLGridFaceFacts Facts;
	FHOLGridCellLookView Face = HOLCommandGridFace::GetCellFace(Command, Facts);
	FString Label = Face.Label.ToString();
	T.AssertEquals("Rage", Label, "ready: the short name alone");
	T.AssertTrue(Face.State == EHOLGridFaceState::Ready, "ready");
	T.AssertEquals(FName("NecroticRage"), Face.ReportName, "the report name of the cell");

	Facts.CooldownSeconds = 7;
	FHOLGridCellLookView Cooling = HOLCommandGridFace::GetCellFace(Command, Facts);
	FString CoolingLabel = Cooling.Label.ToString();
	T.AssertEquals("Rage\n7 s", CoolingLabel, "7 s left: the seconds show under the label");
	T.AssertTrue(Cooling.State == EHOLGridFaceState::Greyed, "7 s left: greyed");
}

// HeroesOfLiberty.CommandGridFace.HeroAbility
void Test_CGFHeroAbility(FUnitTest& T)
{
	FHOLGridContextView Hero;
	Hero.bOwnUnits = true;
	Hero.bHero = true;
	Hero.HeroLevel = 99;
	Hero.HeroCooldownSeconds.Add(0);
	Hero.HeroCooldownSeconds.Add(0);
	Hero.HeroCooldownSeconds.Add(0);

	FHOLGridFaceFacts None;
	FHOLGridCommandView Banner = HOLCommandGridRules::GetCommand(Hero, HOLCommandGridRules::GetHeroAbilityCell(2));
	FHOLGridCellLookView BannerFace = HOLCommandGridFace::GetCellFace(Banner, None);
	FString BannerLabel = BannerFace.Label.ToString();
	T.AssertEquals("Bannière", BannerLabel, "the Banner's short name");
	T.AssertEquals(FName("Banner"), BannerFace.ReportName, "the Banner's report name");
	T.AssertTrue(BannerFace.State == EHOLGridFaceState::Ready, "the Banner is ready at level 99");

	Hero.HeroCooldownSeconds[1] = 30;
	FHOLGridCommandView Cooling = HOLCommandGridRules::GetCommand(Hero, HOLCommandGridRules::GetHeroAbilityCell(1));
	FHOLGridCellLookView CoolingFace = HOLCommandGridFace::GetCellFace(Cooling, None);
	FString CoolingLabel = CoolingFace.Label.ToString();
	T.AssertEquals("Rangs\n30 s", CoolingLabel, "Close Ranks cooling down shows its seconds");
	T.AssertTrue(CoolingFace.State == EHOLGridFaceState::Greyed, "the chain greys it, the face follows");
	T.AssertEquals(FName("CloseRanks"), CoolingFace.ReportName, "the Close Ranks report name");

	Hero.HeroLevel = 0;
	FHOLGridCommandView Locked = HOLCommandGridRules::GetCommand(Hero, HOLCommandGridRules::GetHeroAbilityCell(2));
	FHOLGridFaceFacts NeedsLevel;
	NeedsLevel.UnlockLevel = 3;
	FHOLGridCellLookView LockedFace = HOLCommandGridFace::GetCellFace(Locked, NeedsLevel);
	FString LockedEffect = LockedFace.TooltipEffect.ToString();
	T.AssertEquals("Niveau 3 requis", LockedEffect, "below its level the tooltip says the level needed");
	FString LockedLabel = LockedFace.Label.ToString();
	T.AssertEquals("Bannière", LockedLabel, "a locked ability shows no seconds");
}

// HeroesOfLiberty.CommandGridFace.CulturePatterns (HALDIR-1127ar3): the seconds under a label and the rage's tooltip come from a LOCALIZED pattern
// (ja "{0}\n{1}秒", en "... cooldown {6} s"), never " s" glued in script. Through the chain: the pattern's translation read from
// Content/Localization/Game/<culture>/Game.locres by its namespace and key (HOLScreenTest::GetLocalizedTextIn), filled by HOLCommandGridFace.
// RED while the patterns are plain strings (no key, nothing in the locres). To SEE RED again: make CooldownPattern return FText::FromString.
void Test_CGFCulturePatterns(FUnitTest& T)
{
	const FString CooldownJa = HOLCommandGridFace::Fill(HOLScreenTest::GetLocalizedTextIn("ja", HOLCommandGridFace::CooldownPattern()), "封印", "12");
	T.AssertEquals("封印\n12秒", CooldownJa, "ja: the seconds with 秒, no space");
	const FString CooldownEn = HOLCommandGridFace::Fill(HOLScreenTest::GetLocalizedTextIn("en", HOLCommandGridFace::CooldownPattern()), "Seal", "12");
	T.AssertEquals("Seal\n12 s", CooldownEn, "en: the seconds with s");

	FHOLGridFaceFacts Facts;
	Facts.Numbers.Add(10);
	Facts.Numbers.Add(40);
	Facts.Numbers.Add(25);
	Facts.Numbers.Add(3);
	Facts.Numbers.Add(30);
	Facts.Numbers.Add(20);
	Facts.Numbers.Add(40);
	const FString RageEn = HOLCommandGridFace::FillNumbers(HOLScreenTest::GetLocalizedTextIn("en", HOLCommandGridFace::RageEffectPattern()), Facts);
	T.AssertEquals("10 s: +40 % damage, +25 % attack rate, 3 HP lost per blow dealt. Refused under 30 HP, it ends at 20 HP; cooldown 40 s", RageEn,
		"en: the rage's tooltip in English with its numbers");
	const FString RageJa = HOLCommandGridFace::FillNumbers(HOLScreenTest::GetLocalizedTextIn("ja", HOLCommandGridFace::RageEffectPattern()), Facts);
	T.AssertTrue(RageJa.StartsWith("10秒間"), "ja: the rage's tooltip starts with 10秒間 (" + RageJa + ")");
}

// HeroesOfLiberty.CommandGridFace.LastBulwarkTranslated (ARWEN-1600r, GrilleDeCommandes.md prio:6): the E cell of the Paladin (Dernier Rempart, level 10 ultimate) shows
// its label, tooltip name and tooltip effect in English and Japanese, not the French source. Through the chain: the command from HOLCommandGridRules::GetCommand
// (hero cell of ability 3), the face from GetCellFace, each FText read from Content/Localization/Game/<culture>/Game.locres by its own namespace and key
// (HOLScreenTest::GetLocalizedTextIn: empty when the key is not gathered / compiled). RED while the three LastBulwark keys are missing from the .locres.
// To SEE RED again: drop the HOLCommandGridFace,LastBulwark* lines of Tools/Localization/fill_po.py and gather again.
void Test_CGFLastBulwarkTranslated(FUnitTest& T)
{
	FHOLGridContextView Hero;
	Hero.bOwnUnits = true;
	Hero.bHero = true;
	Hero.HeroLevel = 99;
	for (int Ability = 0; Ability < 4; Ability++)
		Hero.HeroCooldownSeconds.Add(0);
	FHOLGridCommandView Command = HOLCommandGridRules::GetCommand(Hero, HOLCommandGridRules::GetHeroAbilityCell(HOLCommandGridRules::HeroAbilityLastBulwark));
	T.AssertTrue(Command.Command == EHOLGridCommandKind::HeroAbility && Command.Ability == HOLCommandGridRules::HeroAbilityLastBulwark, "the chain gives the Last Bulwark on its hero cell");
	FHOLGridCellLookView Face = HOLCommandGridFace::GetCellFace(Command, FHOLGridFaceFacts());
	T.AssertEquals("Rempart", Face.Label.ToString(), "fr: the short name (source)");
	T.AssertEquals(FName("LastBulwark"), Face.ReportName, "the report name of the cell");

	TArray<FString> Cultures;
	Cultures.Add("en");
	Cultures.Add("ja");
	for (const FString& Culture : Cultures)
	{
		const FString Label = HOLScreenTest::GetLocalizedTextIn(Culture, Face.Label);
		const FString Name = HOLScreenTest::GetLocalizedTextIn(Culture, Face.TooltipName);
		const FString Effect = HOLScreenTest::GetLocalizedTextIn(Culture, Face.TooltipEffect);
		T.AssertFalse(Label.IsEmpty() || Label.Contains("Rempart"), Culture + ": the E label is translated (" + Label + ")");
		T.AssertFalse(Name.IsEmpty() || Name.Contains("Rempart"), Culture + ": the tooltip name is translated (" + Name + ")");
		T.AssertFalse(Effect.IsEmpty() || Effect.Contains("recharge") || Effect.Contains("unités"), Culture + ": the tooltip effect is translated (" + Effect + ")");
	}
	T.AssertEquals("Bulwark", HOLScreenTest::GetLocalizedTextIn("en", Face.Label), "en: the short name");
	T.AssertEquals("Last Bulwark", HOLScreenTest::GetLocalizedTextIn("en", Face.TooltipName), "en: the tooltip name");
	T.AssertEquals("砦", HOLScreenTest::GetLocalizedTextIn("ja", Face.Label), "ja: the short name");
	T.AssertEquals("最後の砦", HOLScreenTest::GetLocalizedTextIn("ja", Face.TooltipName), "ja: the tooltip name");
}

FHOLSpecializationView LockFaceViewWithTier1(int Option)
{
	FHOLSpecializationView View;
	View.Chosen.Add(-1);
	View.Chosen.Add(Option);
	View.Chosen.Add(-1);
	View.Chosen.Add(-1);
	return View;
}

// HeroesOfLiberty.CommandGridFace.ProduceLaneLock (ARWEN-1128d, D934): a Templars seat that did not choose the Foi lane sees the Frere infirmier cell of the
// Chapel DISABLED (dark, not clickable) with the lane it needs in its tooltip; with the Foi lane it is ready; the Monk (no lane) is never locked.
// Through the real chain: the cells come from HOLCommandGridRules::GetCommand over the real Chapel row, the lock from HOLSpecUnlock::CanProduce.
// RED while GetProduceLockFace answers the empty Ready face. To SEE RED again: make it return the empty face.
void Test_CGFProduceLaneLock(FUnitTest& T)
{
	FHOLGridContextView Chapel;
	Chapel.bOwnBuilding = true;
	Chapel.bBuildingFinished = true;
	Chapel.Produces = HOLCommandGridRead::GetProducesOf(n"Chapel");
	FHOLGridCommandView Monk = HOLCommandGridRules::GetCommand(Chapel, 0);
	FHOLGridCommandView Brother = HOLCommandGridRules::GetCommand(Chapel, 1);
	T.AssertTrue(Brother.Command == EHOLGridCommandKind::Produce && Brother.TypeName == n"InfirmaryBrother", "the chain gives the Infirmary Brother in cell 1 of the Chapel");

	FHOLSpecializationView NoLane;
	FHOLGridCellLookView NoLaneFace = HOLCommandGridFace::GetProduceLockFace(Brother, NoLane, EHOLFaction::Templars);
	T.AssertTrue(NoLaneFace.State == EHOLGridFaceState::Disabled, "no lane chosen: the Infirmary Brother cell is disabled (not clickable)");
	FString NoLaneTip = NoLaneFace.TooltipEffect.ToString();
	T.AssertTrue(NoLaneTip.Contains("Foi"), "no lane chosen: the tooltip says the Foi lane is needed (" + NoLaneTip + ")");
	T.AssertEquals(FName("InfirmaryBrother"), NoLaneFace.ReportName, "the report name is the unit");

	FHOLGridCellLookView IronFace = HOLCommandGridFace::GetProduceLockFace(Brother, LockFaceViewWithTier1(0), EHOLFaction::Templars);
	T.AssertTrue(IronFace.State == EHOLGridFaceState::Disabled, "Iron chosen: still disabled");
	FString IronTip = IronFace.TooltipEffect.ToString();
	T.AssertTrue(IronTip.Contains("Foi"), "Iron chosen: the tooltip still names the lane that unlocks it, Foi (" + IronTip + ")");

	FHOLGridCellLookView FaithFace = HOLCommandGridFace::GetProduceLockFace(Brother, LockFaceViewWithTier1(1), EHOLFaction::Templars);
	T.AssertTrue(FaithFace.State == EHOLGridFaceState::Ready, "Foi chosen: the Infirmary Brother cell is ready");
	FString FaithTip = FaithFace.TooltipEffect.ToString();
	T.AssertTrue(FaithTip.IsEmpty(), "Foi chosen: nothing is added to the tooltip");

	FHOLGridCellLookView MonkFace = HOLCommandGridFace::GetProduceLockFace(Monk, NoLane, EHOLFaction::Templars);
	T.AssertTrue(Monk.TypeName == n"Monk" && MonkFace.State == EHOLGridFaceState::Ready, "the Monk has no lane: never locked");
}

// D960: the Field Chapel (key V) greyed without the Dawn's lane B says which lane it needs, not "Palier non atteint" (its age is reached).
// RED while GetBuildLockReason answers an empty text (the state quick_check's build hud showed on 2026-11-30).
void Test_CGFBuildLaneLockReason(FUnitTest& T)
{
	FString NoLane = HOLCommandGridFace::GetBuildLockReason(n"FieldChapel", true, -1).ToString();
	T.AssertTrue(NoLane.Contains("Voie B") && NoLane.Contains("palier 1"), "no lane chosen: the Field Chapel names lane B of tier 1 (" + NoLane + ")");
	FString LaneA = HOLCommandGridFace::GetBuildLockReason(n"FieldChapel", true, 0).ToString();
	T.AssertTrue(LaneA.Contains("Voie B"), "lane A chosen: still lane B (" + LaneA + ")");
	FString LaneB = HOLCommandGridFace::GetBuildLockReason(n"FieldChapel", true, 1).ToString();
	T.AssertTrue(LaneB.IsEmpty(), "lane B chosen: no lane reason (" + LaneB + ")");
	FString AgeLocked = HOLCommandGridFace::GetBuildLockReason(n"FieldChapel", false, -1).ToString();
	T.AssertTrue(AgeLocked.IsEmpty(), "age not reached: the age's own reason stays (" + AgeLocked + ")");
	FString House = HOLCommandGridFace::GetBuildLockReason(n"House", true, -1).ToString();
	T.AssertTrue(House.IsEmpty(), "the House has no lane (" + House + ")");
}

// HeroesOfLiberty.CommandGridFace.ProduceLaneLockOtherLanes (ARWEN-1128f, D934, the other two lane cells that ARWEN-1128e left unreplayed): the Barracks'
// Temple Sergeant (cell 5, Iron lane) and the Archery range's Pavise Crossbowman (cell 3, Stone lane) are DISABLED for a Templars seat that did not choose
// their lane, each naming ITS lane (Fer, Pierre) in the tooltip, and ready only with their own lane. The cells come from HOLCommandGridRules::GetCommand over
// the real Barracks / Archery range rows, the lock from HOLSpecUnlock::CanProduce, the lane name from HOLSpecializationSlot::VoieNameOf.
void Test_CGFProduceLaneLockOtherLanes(FUnitTest& T)
{
	FHOLGridContextView Barracks;
	Barracks.bOwnBuilding = true;
	Barracks.bBuildingFinished = true;
	Barracks.Produces = HOLCommandGridRead::GetProducesOf(n"Barracks");
	FHOLGridContextView Range;
	Range.bOwnBuilding = true;
	Range.bBuildingFinished = true;
	Range.Produces = HOLCommandGridRead::GetProducesOf(n"ArcheryRange");
	FHOLGridCommandView Sergeant = HOLCommandGridRules::GetCommand(Barracks, 5);
	FHOLGridCommandView Pavise = HOLCommandGridRules::GetCommand(Range, 3);
	T.AssertTrue(Sergeant.TypeName == n"TempleSergeant" && Pavise.TypeName == n"PaviseCrossbowman", "the chain gives the Temple Sergeant (Barracks 5) and the Pavise Crossbowman (Archery range 3)");

	FHOLSpecializationView NoLane;
	FHOLGridCellLookView SergeantNoLane = HOLCommandGridFace::GetProduceLockFace(Sergeant, NoLane, EHOLFaction::Templars);
	T.AssertTrue(SergeantNoLane.State == EHOLGridFaceState::Disabled, "no lane chosen: the Temple Sergeant cell is disabled");
	T.AssertTrue(SergeantNoLane.TooltipEffect.ToString().Contains("Fer"), "no lane chosen: the Temple Sergeant tooltip names the Fer lane (" + SergeantNoLane.TooltipEffect.ToString() + ")");
	FHOLGridCellLookView PaviseNoLane = HOLCommandGridFace::GetProduceLockFace(Pavise, NoLane, EHOLFaction::Templars);
	T.AssertTrue(PaviseNoLane.State == EHOLGridFaceState::Disabled, "no lane chosen: the Pavise Crossbowman cell is disabled");
	T.AssertTrue(PaviseNoLane.TooltipEffect.ToString().Contains("Pierre"), "no lane chosen: the Pavise Crossbowman tooltip names the Pierre lane (" + PaviseNoLane.TooltipEffect.ToString() + ")");

	FHOLGridCellLookView SergeantFaith = HOLCommandGridFace::GetProduceLockFace(Sergeant, LockFaceViewWithTier1(1), EHOLFaction::Templars);
	T.AssertTrue(SergeantFaith.State == EHOLGridFaceState::Disabled && SergeantFaith.TooltipEffect.ToString().Contains("Fer"), "Foi chosen: the Temple Sergeant stays disabled and still names Fer");
	FHOLGridCellLookView SergeantIron = HOLCommandGridFace::GetProduceLockFace(Sergeant, LockFaceViewWithTier1(0), EHOLFaction::Templars);
	T.AssertTrue(SergeantIron.State == EHOLGridFaceState::Ready && SergeantIron.TooltipEffect.IsEmpty(), "Fer chosen: the Temple Sergeant is ready, nothing added to the tooltip");
	FHOLGridCellLookView PaviseIron = HOLCommandGridFace::GetProduceLockFace(Pavise, LockFaceViewWithTier1(0), EHOLFaction::Templars);
	T.AssertTrue(PaviseIron.State == EHOLGridFaceState::Disabled, "Fer chosen: the Pavise Crossbowman stays disabled");
	FHOLGridCellLookView PaviseStone = HOLCommandGridFace::GetProduceLockFace(Pavise, LockFaceViewWithTier1(2), EHOLFaction::Templars);
	T.AssertTrue(PaviseStone.State == EHOLGridFaceState::Ready && PaviseStone.TooltipEffect.IsEmpty(), "Pierre chosen: the Pavise Crossbowman is ready, nothing added to the tooltip");

	FHOLGridCommandView Spearman = HOLCommandGridRules::GetCommand(Barracks, 0);
	FHOLGridCellLookView SpearmanFace = HOLCommandGridFace::GetProduceLockFace(Spearman, NoLane, EHOLFaction::Templars);
	T.AssertTrue(Spearman.TypeName == n"Spearman" && SpearmanFace.State == EHOLGridFaceState::Ready, "the Spearman has no lane: never locked");
}

// HeroesOfLiberty.CommandGridFace.ProduceLaneLockPreacherTier (FARAMIR-1329c): the locked Crusade Preacher cell (Chapel cell 2) tells the player the lane is
// chosen at tier 2 of the Specialization (the tier its own unit is read at, HOLSpecUnlock::TierOfLaneUnit), while the Infirmary Brother stays tier 1.
// Through the real chain: the cell from HOLCommandGridRules::GetCommand over the real Chapel row, the lock from HOLSpecUnlock::CanProduce.
// RED while the tooltip text says "palier 1" for every lane unit.
void Test_CGFProduceLaneLockPreacherTier(FUnitTest& T)
{
	FHOLGridContextView Chapel;
	Chapel.bOwnBuilding = true;
	Chapel.bBuildingFinished = true;
	Chapel.Produces = HOLCommandGridRead::GetProducesOf(n"Chapel");
	FHOLGridCommandView Brother = HOLCommandGridRules::GetCommand(Chapel, 1);
	FHOLGridCommandView Preacher = HOLCommandGridRules::GetCommand(Chapel, 2);
	T.AssertTrue(Preacher.Command == EHOLGridCommandKind::Produce && Preacher.TypeName == n"CrusadePreacher", "the chain gives the Crusade Preacher in cell 2 of the Chapel");

	FHOLSpecializationView NoLane;
	FHOLGridCellLookView PreacherLocked = HOLCommandGridFace::GetProduceLockFace(Preacher, NoLane, EHOLFaction::Templars);
	T.AssertTrue(PreacherLocked.State == EHOLGridFaceState::Disabled, "no lane chosen: the Crusade Preacher cell is disabled");
	FString PreacherTip = PreacherLocked.TooltipEffect.ToString();
	T.AssertTrue(PreacherTip.Contains("palier 2"), "the Crusade Preacher tooltip says tier 2 (" + PreacherTip + ")");
	T.AssertTrue(!PreacherTip.Contains("palier 1"), "the Crusade Preacher tooltip does not say tier 1 (" + PreacherTip + ")");

	FHOLGridCellLookView BrotherLocked = HOLCommandGridFace::GetProduceLockFace(Brother, NoLane, EHOLFaction::Templars);
	FString BrotherTip = BrotherLocked.TooltipEffect.ToString();
	T.AssertTrue(BrotherTip.Contains("palier 1"), "the Infirmary Brother tooltip still says tier 1 (" + BrotherTip + ")");

	FHOLSpecializationView FaithAtTwo;
	FaithAtTwo.Chosen.Add(-1);
	FaithAtTwo.Chosen.Add(-1);
	FaithAtTwo.Chosen.Add(1);
	FaithAtTwo.Chosen.Add(-1);
	FHOLGridCellLookView PreacherReady = HOLCommandGridFace::GetProduceLockFace(Preacher, FaithAtTwo, EHOLFaction::Templars);
	T.AssertTrue(PreacherReady.State == EHOLGridFaceState::Ready && PreacherReady.TooltipEffect.IsEmpty(), "Foi chosen at tier 2: the Crusade Preacher cell is ready");
}

// ELROND-1415 (D948, D956): the Crusade call button on the grid of a finished Templar main Forum (MainCentre), through the real chain: the command comes from
// HOLCommandGridRules::GetCommandForFaction (never written by hand), the face from HOLCommandGridFace::GetCellFace. NOT COMPILED when written (needs the C++ lot:
// EHOLGridCommandKind::CrusadeCall, FHOLGridContextView::bCrusadeSeat). RED before the rule: the stub gives no command on the cell.
// To SEE RED again: make HOLCommandGridRules::GetCrusadeCallCell never match.

FHOLGridContextView MakeTemplarForum(bool bFinished, bool bTemplarSeat)
{
	FHOLGridContextView Forum;
	Forum.bOwnBuilding = true;
	Forum.bBuildingFinished = bFinished;
	Forum.bPrimaryForum = true;
	Forum.bCrusadeSeat = bTemplarSeat;
	Forum.SpecializationTier = 1;
	Forum.Produces.Add(n"Peasant");
	Forum.Produces.Add(n"Zombie");
	return Forum;
}

// HeroesOfLiberty.CommandGridFace.CrusadeCallButton
void Test_CGFCrusadeCallButton(FUnitTest& T)
{
	const int TemplarFaction = int(EHOLFaction::Templars);
	int CallCell = HOLCommandGridRules::GetCrusadeCallCell();
	FHOLGridCommandView Command = HOLCommandGridRules::GetCommandForFaction(MakeTemplarForum(true, true), CallCell, TemplarFaction);
	T.AssertTrue(Command.Command == EHOLGridCommandKind::CrusadeCall, "a finished Templar main Forum shows the Crusade call on its cell");

	FHOLGridCellLookView Face = HOLCommandGridFace::GetCellFace(Command, FHOLGridFaceFacts());
	FString Label = Face.Label.ToString();
	T.AssertEquals("Croisade", Label, "the label of the Crusade call cell");
	T.AssertEquals(FName("CrusadeCall"), Face.ReportName, "the report name of the cell");
	T.AssertTrue(Face.State == EHOLGridFaceState::Ready, "the Crusade call is ready (the server owns the cooldown and the gold)");

	// Only that cell: no other cell of the Templar Forum carries it, and the Forum's own cells (units, lanes 5 6 7, research row) are untouched.
	int Count = 0;
	for (int Cell = 0; Cell < HOLCommandGridRules::GetNumCells(); Cell++)
	{
		FHOLGridCommandView Other = HOLCommandGridRules::GetCommandForFaction(MakeTemplarForum(true, true), Cell, TemplarFaction);
		if (Other.Command == EHOLGridCommandKind::CrusadeCall)
		{
			Count++;
		}
	}
	T.AssertEquals(1, Count, "exactly one cell of the Templar Forum is the Crusade call");
	FHOLGridCommandView FirstLane = HOLCommandGridRules::GetCommandForFaction(MakeTemplarForum(true, true), 5, TemplarFaction);
	T.AssertTrue(FirstLane.Command == EHOLGridCommandKind::Specialize, "the first of the 3 Templar lanes (cell 5) is still the specialization");
	FHOLGridCommandView Peasant = HOLCommandGridRules::GetCommandForFaction(MakeTemplarForum(true, true), 0, TemplarFaction);
	T.AssertTrue(Peasant.Command == EHOLGridCommandKind::Produce, "the Peasant cell (0) is still the production");

	FHOLGridCommandView Building = HOLCommandGridRules::GetCommandForFaction(MakeTemplarForum(false, true), CallCell, TemplarFaction);
	T.AssertTrue(Building.Command != EHOLGridCommandKind::CrusadeCall, "a Forum still under construction has no Crusade call");
	FHOLGridCommandView OtherSeat = HOLCommandGridRules::GetCommandForFaction(MakeTemplarForum(true, false), CallCell, int(EHOLFaction::DawnOrder));
	T.AssertTrue(OtherSeat.Command != EHOLGridCommandKind::CrusadeCall, "a Forum of another faction has no Crusade call");
}

// GLORFINDEL-1216 (D948, D956): the Crusade button of the Forum is greyed with the seconds left during the cool-down, like the Curse; and after a real call the end of
// the cool-down is written into the slot's replicated PowerCooldownEndMs (HOLRpc::NoteCrusadeCall, index HOLRpc::CrusadeCooldownIndex), where the client reads it.
// RED while the CrusadeCall branch of GetCellFace stays ready with a plain label and NoteCrusadeCall writes nothing. To SEE RED again: drop the Greyed state of the branch.
// HeroesOfLiberty.CommandGridFace.CrusadeCallCooldown
void Test_CGFCrusadeCallCooldown(FUnitTest& T)
{
	FHOLGridCommandView Command = HOLCommandGridRules::GetCommandForFaction(MakeTemplarForum(true, true), HOLCommandGridRules::GetCrusadeCallCell(), int(EHOLFaction::Templars));
	T.AssertTrue(Command.Command == EHOLGridCommandKind::CrusadeCall, "the chain gives the Crusade call on a finished Templar Forum");

	FHOLGridFaceFacts Cooling;
	Cooling.CooldownSeconds = 42;
	FHOLGridCellLookView Face = HOLCommandGridFace::GetCellFace(Command, Cooling);
	FString Label = Face.Label.ToString();
	T.AssertEquals("Croisade\n42 s", Label, "42 s left: the seconds show under the label");
	T.AssertTrue(Face.State == EHOLGridFaceState::Greyed, "42 s left: the Crusade call is greyed");
	T.AssertEquals(FName("CrusadeCall"), Face.ReportName, "the report name stays the cell's");

	FHOLGridCellLookView Ready = HOLCommandGridFace::GetCellFace(Command, FHOLGridFaceFacts());
	FString ReadyLabel = Ready.Label.ToString();
	T.AssertEquals("Croisade", ReadyLabel, "no cool-down: the short name alone");
	T.AssertTrue(Ready.State == EHOLGridFaceState::Ready, "no cool-down: ready");

	// The server side: the index is free for a Templar seat (the Seal 0, the Curse and the Knight's challenge 7 belong to other factions; the Reinforcements column 8-10).
	const int Index = HOLRpc::CrusadeCooldownIndex();
	T.AssertTrue(Index >= 5 && Index < 8, "the Crusade index is in the mirror block, below the Reinforcements column");
	const int Slot = 1;
	const int Now = 200000;
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "a test world is created");
	if (TestWorld == nullptr)
		return;
	AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 0, 0);
	T.AssertTrue(State != nullptr, "game state");
	if (State != nullptr)
	{
		T.AssertEquals(0, State.GetPowerCooldownEndMs(Slot, Index), "no call yet: ready");
		HOLRpc::NoteCrusadeCall(State, Slot, Now, 300);
		T.AssertEquals(Now + 300000, State.GetPowerCooldownEndMs(Slot, Index), "after a call the end is now plus the cool-down in ms");
		T.AssertEquals(0, State.GetPowerCooldownEndMs(0, Index), "another slot is untouched");
		T.AssertEquals(0, State.GetPowerCooldownEndMs(Slot, 0), "the first power's index is untouched");
	}
}

// ELROND-1139 (D956, Auto_Journey_File L22): the Q cell of the Crusade button is FREE for EVERY faction. Real chain: the Forum's Produces and Researches come from the
// building table (MainCentre, a superset of what FilterProduces keeps), the seat flag is the game's (HOLPlayerController.cpp:2319: SpecializationFaction == Templars),
// the command from HOLCommandGridRules::GetCommandForFaction. Worst case: the garrison cell is on, the technology row is full.
// HeroesOfLiberty.CommandGridFace.CrusadeCellFreeForEveryFaction
void Test_CGFCrusadeCellFreeForEveryFaction(FUnitTest& T)
{
	const int CallCell = HOLCommandGridRules::GetCrusadeCallCell();
	TArray<FName> ForumProduces = HOLCommandGridRead::GetProducesOf(n"MainCentre");
	TArray<FName> ForumResearches = HOLCommandGridRead::GetBuildingResearches(n"MainCentre");
	T.AssertTrue(ForumProduces.Num() > 0, "the Forum of the table trains units");
	T.AssertTrue(ForumProduces.Num() <= CallCell, "the Forum's units stay before the Crusade cell (a unit past it would win the cell)");

	for (int Faction = 0; Faction <= int(EHOLFaction::Templars); Faction++)
	{
		FHOLGridContextView Forum;
		Forum.bOwnBuilding = true;
		Forum.bBuildingFinished = true;
		Forum.bPrimaryForum = true;
		Forum.bGarrisonOccupied = true;
		Forum.SpecializationTier = 1;
		Forum.SpecializationPendingOption = -1;
		Forum.Produces = ForumProduces;
		Forum.Researches = ForumResearches;

		// 1. Free: with no seat flag, nothing else claims the Q cell of this faction's Forum.
		Forum.bCrusadeSeat = false;
		FHOLGridCommandView Without = HOLCommandGridRules::GetCommandForFaction(Forum, CallCell, Faction);
		T.AssertTrue(Without.Command == EHOLGridCommandKind::None, f"faction {Faction}: the Crusade cell of its Forum is free (no other command on it)");

		// 2. Effect: with the game's seat flag, the cell is the call for the Templar seat and for no other faction.
		Forum.bCrusadeSeat = Faction == int(EHOLFaction::Templars);
		FHOLGridCommandView Seat = HOLCommandGridRules::GetCommandForFaction(Forum, CallCell, Faction);
		bool bCall = Seat.Command == EHOLGridCommandKind::CrusadeCall;
		T.AssertTrue(bCall == Forum.bCrusadeSeat, f"faction {Faction}: the Crusade call shows on the Forum if and only if the seat is Templar");

		// 3. Never a cell already taken: every other cell is the same command with and without the seat flag, and the call is on exactly one cell.
		FHOLGridContextView NoSeat = Forum;
		NoSeat.bCrusadeSeat = false;
		int CallCells = 0;
		for (int Cell = 0; Cell < HOLCommandGridRules::GetNumCells(); Cell++)
		{
			FHOLGridCommandView Seated = HOLCommandGridRules::GetCommandForFaction(Forum, Cell, Faction);
			FHOLGridCommandView Plain = HOLCommandGridRules::GetCommandForFaction(NoSeat, Cell, Faction);
			if (Seated.Command == EHOLGridCommandKind::CrusadeCall)
			{
				CallCells++;
			}
			else
			{
				T.AssertTrue(Seated.Command == Plain.Command, f"faction {Faction}: cell {Cell} keeps its command when the Crusade cell exists");
			}
		}
		T.AssertEquals(Forum.bCrusadeSeat ? 1 : 0, CallCells, f"faction {Faction}: number of Crusade call cells on its Forum");
	}
}

// GLORFINDEL-1320 (D883, answer 2026-12-11): the alarm bell on the W cell of a FINISHED secondary centre (instant order, the Peasants near enter its garrison), through the real chain:
// the command from HOLCommandGridRules::GetCommand (never written by hand), the face from GetCellFace, the action from HOLCommandGridAction::Decide.
// RED before the rule: the stub GetAlarmBellCell exists, the cell gives no command. To SEE RED again: make the bSecondaryCentre test in the rule never match.
FHOLGridContextView MakeSecondaryCentre(bool bFinished)
{
	FHOLGridContextView Centre;
	Centre.bOwnBuilding = true;
	Centre.bBuildingFinished = bFinished;
	Centre.bSecondaryCentre = true;
	Centre.Produces.Add(n"Peasant");
	return Centre;
}

// HeroesOfLiberty.CommandGridFace.AlarmBellButton
void Test_CGFAlarmBellButton(FUnitTest& T)
{
	int BellCell = HOLCommandGridRules::GetAlarmBellCell();
	FHOLGridCommandView Command = HOLCommandGridRules::GetCommand(MakeSecondaryCentre(true), BellCell);
	T.AssertTrue(Command.Command == EHOLGridCommandKind::AlarmBell, "a finished secondary centre shows the alarm bell on its W cell");

	FHOLGridCommandView Peasant = HOLCommandGridRules::GetCommand(MakeSecondaryCentre(true), 0);
	T.AssertTrue(Peasant.Command == EHOLGridCommandKind::Produce, "the Peasant keeps cell 0 (D883: the bell comes in addition)");

	FHOLGridCommandView Site = HOLCommandGridRules::GetCommand(MakeSecondaryCentre(false), BellCell);
	T.AssertTrue(Site.Command != EHOLGridCommandKind::AlarmBell, "no alarm bell on a site");

	FHOLGridContextView Main = MakeSecondaryCentre(true);
	Main.bSecondaryCentre = false;
	Main.bPrimaryForum = true;
	FHOLGridCommandView OnMain = HOLCommandGridRules::GetCommand(Main, BellCell);
	T.AssertTrue(OnMain.Command != EHOLGridCommandKind::AlarmBell, "no alarm bell on the main centre (it keeps its research line)");

	FHOLGridCellLookView Face = HOLCommandGridFace::GetCellFace(Command, FHOLGridFaceFacts());
	T.AssertEquals("Cloche", Face.Label.ToString(), "the label of the alarm bell cell");
	T.AssertEquals(FName("AlarmBell"), Face.ReportName, "the report name of the cell");
	T.AssertTrue(Face.State == EHOLGridFaceState::Ready, "the alarm bell is ready");

	FHOLGridActionView Answer = HOLCommandGridAction::Decide(FHOLGridActionContext(), Command);
	T.AssertTrue(Answer.Kind == EHOLGridActionKind::Send, "the alarm bell is sent at once, no aim");
	T.AssertEquals(FName("AlarmBell"), Answer.Report, "the report word of the bell");
}

// GLORFINDEL-2140 (D883, D1076): the finished secondary centre HOLDING units of every faction shows the alarm bell (W, cell 8), Sortir tous (F, cell 7) and the Peasant
// (cell 0) at once, each on its own single cell, through the real chain GetCommandForFaction -> GetCellFace -> Decide.
// HeroesOfLiberty.CommandGridFace.AlarmBellBesideUngarrison
void Test_CGFAlarmBellBesideUngarrison(FUnitTest& T)
{
	for (int Faction = 0; Faction <= int(EHOLFaction::Templars); Faction++)
	{
		FHOLGridContextView Centre = MakeSecondaryCentre(true);
		Centre.bGarrisonOccupied = true;
		int BellCells = 0;
		int UngarrisonCells = 0;
		int ProduceCells = 0;
		for (int Cell = 0; Cell < HOLCommandGridRules::GetNumCells(); Cell++)
		{
			FHOLGridCommandView Command = HOLCommandGridRules::GetCommandForFaction(Centre, Cell, Faction);
			if (Command.Command == EHOLGridCommandKind::AlarmBell)
			{
				BellCells++;
				T.AssertEquals(HOLCommandGridRules::GetAlarmBellCell(), Cell, f"faction {Faction}: the bell sits on its own cell");
				FHOLGridCellLookView Face = HOLCommandGridFace::GetCellFace(Command, FHOLGridFaceFacts());
				T.AssertEquals("Cloche", Face.Label.ToString(), f"faction {Faction}: the bell label while the garrison holds units");
				FHOLGridActionView Answer = HOLCommandGridAction::Decide(FHOLGridActionContext(), Command);
				T.AssertTrue(Answer.Kind == EHOLGridActionKind::Send, f"faction {Faction}: the bell is sent at once");
			}
			else if (Command.Command == EHOLGridCommandKind::UngarrisonAll)
			{
				UngarrisonCells++;
				T.AssertEquals(HOLCommandGridRules::GetUngarrisonAllCellFor(false), Cell, f"faction {Faction}: Sortir tous sits on its own cell");
			}
			else if (Command.Command == EHOLGridCommandKind::Produce)
			{
				ProduceCells++;
			}
		}
		T.AssertEquals(1, BellCells, f"faction {Faction}: one alarm bell cell on an occupied secondary centre");
		T.AssertEquals(1, UngarrisonCells, f"faction {Faction}: one Sortir tous cell on an occupied secondary centre");
		T.AssertEquals(1, ProduceCells, f"faction {Faction}: the Peasant is still produced from the secondary centre");
		T.AssertTrue(HOLCommandGridRules::GetAlarmBellCell() != HOLCommandGridRules::GetUngarrisonAllCellFor(false), f"faction {Faction}: the bell and Sortir tous are two cells");
	}
}

// HALDIR-0025a (L64 prio:69, D839): the face of the ORDER cells and of the garrison / site cells, decided by HOLCommandGridFace::GetCellFace (label, tooltip name, tooltip
// effect, report name), not by the C++ switch of HOLGameScreen.cpp 1285-1326. The command of each cell comes from the real chain (HOLCommandGridRules::GetOrder / GetCommand over
// the grid's own cell numbers), never written by hand. RED while GetCellFace answers the empty face for these commands. To SEE RED again: drop the Stop branch of GetCellFace.
// HeroesOfLiberty.CommandGridFace.OrderFaces
void Test_CGFOrderFaces(FUnitTest& T)
{
	FHOLGridContextView Soldiers;
	Soldiers.bOwnUnits = true;
	Soldiers.bSoldiers = true;
	Soldiers.bDeployables = true;
	FHOLGridFaceFacts None;

	FHOLGridCommandView Attack = HOLCommandGridRules::GetOrder(Soldiers, HOLCommandGridRules::GetAttackMoveCell());
	T.AssertTrue(Attack.Command == EHOLGridCommandKind::AttackMove, "the chain gives attack-move on its cell for soldiers");
	FHOLGridCellLookView AttackFace = HOLCommandGridFace::GetCellFace(Attack, None);
	T.AssertEquals("Attaque", AttackFace.Label.ToString(), "attack-move label");
	T.AssertEquals("Attaque-déplacement", AttackFace.TooltipName.ToString(), "attack-move tooltip name");
	T.AssertEquals("Puis clic au sol : attaque les ennemis en chemin", AttackFace.TooltipEffect.ToString(), "attack-move tooltip effect");
	T.AssertEquals(FName("AttackMove"), AttackFace.ReportName, "attack-move report name");
	T.AssertTrue(AttackFace.State == EHOLGridFaceState::Ready, "attack-move is ready");

	FHOLGridCommandView Patrol = HOLCommandGridRules::GetOrder(Soldiers, HOLCommandGridRules::GetPatrolCell());
	T.AssertTrue(Patrol.Command == EHOLGridCommandKind::Patrol, "the chain gives patrol on its cell");
	FHOLGridCellLookView PatrolFace = HOLCommandGridFace::GetCellFace(Patrol, None);
	T.AssertEquals("Patrouille", PatrolFace.Label.ToString(), "patrol label");
	T.AssertEquals("Patrouille", PatrolFace.TooltipName.ToString(), "patrol tooltip name");
	T.AssertEquals("Puis clic au sol : va-et-vient jusqu'à ce point, attaque les ennemis en chemin", PatrolFace.TooltipEffect.ToString(), "patrol tooltip effect");
	T.AssertEquals(FName("Patrol"), PatrolFace.ReportName, "patrol report name");

	FHOLGridCommandView Stop = HOLCommandGridRules::GetOrder(Soldiers, HOLCommandGridRules::GetStopCell());
	T.AssertTrue(Stop.Command == EHOLGridCommandKind::Stop, "the chain gives stop on its cell");
	FHOLGridCellLookView StopFace = HOLCommandGridFace::GetCellFace(Stop, None);
	T.AssertEquals("Arrêt", StopFace.Label.ToString(), "stop label");
	T.AssertEquals("Arrêt", StopFace.TooltipName.ToString(), "stop tooltip name");
	T.AssertEquals("Annule les ordres et le combat", StopFace.TooltipEffect.ToString(), "stop tooltip effect");
	T.AssertEquals(FName("Stop"), StopFace.ReportName, "stop report name");

	FHOLGridCommandView Hold = HOLCommandGridRules::GetOrder(Soldiers, HOLCommandGridRules::GetHoldCell());
	T.AssertTrue(Hold.Command == EHOLGridCommandKind::Hold, "the chain gives hold on its cell");
	FHOLGridCellLookView HoldFace = HOLCommandGridFace::GetCellFace(Hold, None);
	T.AssertEquals("Tenir", HoldFace.Label.ToString(), "hold label");
	T.AssertEquals("Tenir la position", HoldFace.TooltipName.ToString(), "hold tooltip name");
	T.AssertEquals("N'attaque qu'à portée, ne poursuit pas", HoldFace.TooltipEffect.ToString(), "hold tooltip effect");
	T.AssertEquals(FName("Hold"), HoldFace.ReportName, "hold report name");

	FHOLGridCommandView Mount = HOLCommandGridRules::GetOrder(Soldiers, HOLCommandGridRules::GetDeployCell());
	T.AssertTrue(Mount.Command == EHOLGridCommandKind::Deploy && !Mount.bPack, "the chain gives deploy (not pack) for engines not deployed");
	FHOLGridCellLookView MountFace = HOLCommandGridFace::GetCellFace(Mount, None);
	T.AssertEquals("Monter", MountFace.Label.ToString(), "deploy label");
	T.AssertEquals("Monter l'engin", MountFace.TooltipName.ToString(), "deploy tooltip name");
	T.AssertEquals("Installe l'engin : il tire, il ne marche plus", MountFace.TooltipEffect.ToString(), "deploy tooltip effect");
	T.AssertEquals(FName("Deploy"), MountFace.ReportName, "deploy report name");
	Soldiers.bDeployedAny = true;
	FHOLGridCommandView Unmount = HOLCommandGridRules::GetOrder(Soldiers, HOLCommandGridRules::GetDeployCell());
	T.AssertTrue(Unmount.Command == EHOLGridCommandKind::Deploy && Unmount.bPack, "the chain gives pack for a deployed engine");
	FHOLGridCellLookView UnmountFace = HOLCommandGridFace::GetCellFace(Unmount, None);
	T.AssertEquals("Démonter", UnmountFace.Label.ToString(), "pack label");
	T.AssertEquals("Démonter l'engin", UnmountFace.TooltipName.ToString(), "pack tooltip name");
	T.AssertEquals("Replie l'engin : il ne tire plus, il peut marcher", UnmountFace.TooltipEffect.ToString(), "pack tooltip effect");
	T.AssertEquals(FName("Pack"), UnmountFace.ReportName, "pack report name");

	FHOLGridContextView Centre = MakeSecondaryCentre(true);
	Centre.bGarrisonOccupied = true;
	FHOLGridCommandView Ungarrison = HOLCommandGridRules::GetCommand(Centre, HOLCommandGridRules::GetUngarrisonAllCellFor(false));
	T.AssertTrue(Ungarrison.Command == EHOLGridCommandKind::UngarrisonAll, "the chain gives Sortir tous on an occupied garrison");
	FHOLGridCellLookView UngarrisonFace = HOLCommandGridFace::GetCellFace(Ungarrison, None);
	T.AssertEquals("Sortir", UngarrisonFace.Label.ToString(), "Sortir tous label");
	T.AssertEquals("Sortir tous", UngarrisonFace.TooltipName.ToString(), "Sortir tous tooltip name");
	T.AssertEquals("Toute la garnison sort du bâtiment", UngarrisonFace.TooltipEffect.ToString(), "Sortir tous tooltip effect");

	FHOLGridCommandView Cancel = HOLCommandGridRules::GetCommand(MakeSecondaryCentre(false), HOLCommandGridRules::GetCancelCell());
	T.AssertTrue(Cancel.Command == EHOLGridCommandKind::CancelConstruction, "the chain gives the cancel cell on a site");
	FHOLGridCellLookView CancelFace = HOLCommandGridFace::GetCellFace(Cancel, None);
	T.AssertEquals("Annuler", CancelFace.Label.ToString(), "cancel label");
	T.AssertEquals("Annuler la construction", CancelFace.TooltipName.ToString(), "cancel tooltip name (its name alone)");
	T.AssertTrue(CancelFace.TooltipEffect.IsEmpty(), "cancel has no effect line");
	T.AssertEquals(FName("Cancel"), CancelFace.ReportName, "cancel report name");
}

// HALDIR-0025a (L64 prio:69, D282, D313): the greying of a PRODUCE cell (queue full, tier not opened, stock below the cost) and of a BUILD cell (stock below the cost) is the rule's,
// fed with the facts the C++ hook reads; the cell is still clickable (Greyed, not Disabled: the click says why). The Produce command comes from the real chain (the Peasant of a
// finished secondary centre); the Build command is the one the builders' grid gives.
// RED while GetCellFace answers the empty Ready face for Produce and Build. To SEE RED again: make the Produce branch ignore bQueueFull.
// HeroesOfLiberty.CommandGridFace.ProduceBuildGreying
void Test_CGFProduceBuildGreying(FUnitTest& T)
{
	FHOLGridCommandView Peasant = HOLCommandGridRules::GetCommand(MakeSecondaryCentre(true), 0);
	T.AssertTrue(Peasant.Command == EHOLGridCommandKind::Produce && Peasant.TypeName == n"Peasant", "the chain gives the Peasant on cell 0 of a finished secondary centre");

	FHOLGridFaceFacts Plenty;
	FHOLGridCellLookView Ready = HOLCommandGridFace::GetCellFace(Peasant, Plenty);
	T.AssertTrue(Ready.State == EHOLGridFaceState::Ready, "stock covers the cost, queue free, tier open: the Peasant cell is ready");
	T.AssertEquals(FName("Peasant"), Ready.ReportName, "the report name is the unit");

	FHOLGridFaceFacts Poor;
	Poor.bMissingResources = true;
	FHOLGridCellLookView PoorFace = HOLCommandGridFace::GetCellFace(Peasant, Poor);
	T.AssertTrue(PoorFace.State == EHOLGridFaceState::Greyed, "missing resources: greyed (still clickable, the click says why)");

	FHOLGridFaceFacts Full;
	Full.bQueueFull = true;
	T.AssertTrue(HOLCommandGridFace::GetCellFace(Peasant, Full).State == EHOLGridFaceState::Greyed, "queue full: greyed");

	FHOLGridFaceFacts Tier;
	Tier.bTierBlocked = true;
	T.AssertTrue(HOLCommandGridFace::GetCellFace(Peasant, Tier).State == EHOLGridFaceState::Greyed, "tier not opened: greyed");

	FHOLGridCommandView House;
	House.Command = EHOLGridCommandKind::Build;
	House.TypeName = n"House";
	FHOLGridCellLookView HouseReady = HOLCommandGridFace::GetCellFace(House, Plenty);
	T.AssertTrue(HouseReady.State == EHOLGridFaceState::Ready, "stock covers the cost: the House cell is ready");
	T.AssertEquals(FName("House"), HouseReady.ReportName, "the report name of a build cell is the building");
	T.AssertTrue(HOLCommandGridFace::GetCellFace(House, Poor).State == EHOLGridFaceState::Greyed, "missing resources: the House cell is greyed");
	T.AssertTrue(HOLCommandGridFace::GetCellFace(House, Full).State == EHOLGridFaceState::Ready, "a full queue does not grey a build cell (builders have no queue)");
	T.AssertTrue(HOLCommandGridFace::GetCellFace(House, Tier).State == EHOLGridFaceState::Ready, "a tier block does not grey a build cell (its own age rule does)");
}

// HALDIR-0115a (L64 prio:69, D839): the C++ hook (UHOLGameScreen::RefreshGrid) reaches the rule through the bridge's FaceFromBridge, with the Produce / Build greying facts and the
// deploy cell's bPack as plain arguments. The command comes from the real chain (the Peasant of a finished secondary centre, the grid's deploy cell), the face from FaceFromBridge.
// RED while FaceFromBridge does not pass its facts on to the rule (the stub ignores them). To SEE RED again: stop copying bQueueFull into the facts.
// HeroesOfLiberty.CommandGridFace.BridgeFacts
void Test_CGFBridgeFacts(FUnitTest& T)
{
	FHOLGridCommandView Peasant = HOLCommandGridRules::GetCommand(MakeSecondaryCentre(true), 0);
	T.AssertTrue(Peasant.Command == EHOLGridCommandKind::Produce, "the chain gives a Produce cell on cell 0 of a finished secondary centre");
	TArray<int> NoNumbers;
	const int ProduceCommand = int(Peasant.Command);
	const int GreyedState = int(EHOLGridFaceState::Greyed);

	FHOLGridFaceAnswer Open = HOLGridFaceBridgeScript::FaceFromBridge(ProduceCommand, 0, false, 0, 0, 0, NoNumbers, false, false, false, false);
	T.AssertEquals(int(EHOLGridFaceState::Ready), Open.State, "no fact: the Produce cell is ready");
	FHOLGridFaceAnswer Full = HOLGridFaceBridgeScript::FaceFromBridge(ProduceCommand, 0, false, 0, 0, 0, NoNumbers, false, true, false, false);
	T.AssertEquals(GreyedState, Full.State, "queue full passed by the hook: the Produce cell is greyed");
	FHOLGridFaceAnswer Tier = HOLGridFaceBridgeScript::FaceFromBridge(ProduceCommand, 0, false, 0, 0, 0, NoNumbers, false, false, true, false);
	T.AssertEquals(GreyedState, Tier.State, "tier blocked passed by the hook: the Produce cell is greyed");
	FHOLGridFaceAnswer Poor = HOLGridFaceBridgeScript::FaceFromBridge(ProduceCommand, 0, false, 0, 0, 0, NoNumbers, false, false, false, true);
	T.AssertEquals(GreyedState, Poor.State, "missing resources passed by the hook: the Produce cell is greyed");

	const int BuildCommand = int(EHOLGridCommandKind::Build);
	T.AssertEquals(int(EHOLGridFaceState::Ready), HOLGridFaceBridgeScript::FaceFromBridge(BuildCommand, 0, false, 0, 0, 0, NoNumbers, false, true, true, false).State, "queue full and tier do not grey a Build cell");
	T.AssertEquals(GreyedState, HOLGridFaceBridgeScript::FaceFromBridge(BuildCommand, 0, false, 0, 0, 0, NoNumbers, false, false, false, true).State, "missing resources grey a Build cell");

	FHOLGridContextView Soldiers;
	Soldiers.bOwnUnits = true;
	Soldiers.bSoldiers = true;
	Soldiers.bDeployables = true;
	FHOLGridCommandView Mount = HOLCommandGridRules::GetOrder(Soldiers, HOLCommandGridRules::GetDeployCell());
	const int DeployCommand = int(Mount.Command);
	FHOLGridFaceAnswer MountFace = HOLGridFaceBridgeScript::FaceFromBridge(DeployCommand, 0, false, 0, 0, 0, NoNumbers, false, false, false, false);
	T.AssertEquals("Monter", MountFace.Label.ToString(), "bPack false: the deploy cell says Monter");
	FHOLGridFaceAnswer PackFace = HOLGridFaceBridgeScript::FaceFromBridge(DeployCommand, 0, false, 0, 0, 0, NoNumbers, true, false, false, false);
	T.AssertEquals("Démonter", PackFace.Label.ToString(), "bPack true passed by the hook: the deploy cell says Démonter");
	T.AssertEquals(FName("Pack"), PackFace.ReportName, "bPack true: the report name is Pack");
}
