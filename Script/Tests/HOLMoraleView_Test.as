// The morale pastille of the selected unit (S2-d, HOLMoraleView.as). Every state is built on the real chain (HOLMorale::Apply of the real table's rows,
// HOLMorale::GrantImmunity); the text asserted is CALCULATED by HOLMoraleView::Present from that state. NOT PLAYED when written (stale binary).

HOLMoraleView::FHOLMoraleView MoraleViewInject(const FHOLMoraleStateData& State, bool bOwn, bool bPeasant)
{
	HOLMoraleView::FHOLMoraleView View;
	View.bAvailable = true;
	View.bOwn = bOwn;
	View.bPeasant = bPeasant;
	View.bTimeKnown = true;
	View.State = State;
	return View;
}

FHOLMoraleStateData MoraleViewPose(const FHOLMoraleStateData& Before, int Id)
{
	FHOLMoraleStateData State = Before;
	HOLMorale::NativeApply(State, HOLMoraleTable::Effect(Id), 0);
	return State;
}

// Until the replicated mask exists, the one reading point gives an empty view and the pastille stays hidden: the seam is in place.
void Test_MoraleViewEmptyUntilMask(FUnitTest& T)
{
	const HOLMoraleView::FHOLMoraleView View = HOLMoraleView::Read(0, true, false);
	T.AssertFalse(View.bAvailable, "Read gives nothing before the replicated effects mask exists");
	T.AssertFalse(HOLMoraleView::Present(View).bShown, "no pastille without a view");
}

// A view injected on our unit under the cry: the pastille appears, with the table's name, the seconds left and the green colour.
void Test_MoraleViewPastilleAppearsWhenInjected(FUnitTest& T)
{
	const FHOLMoraleStateData State = MoraleViewPose(FHOLMoraleStateData(), HOLMoraleTable::CloseRanks);
	const HOLMoraleView::FHOLMoralePastille Pastille = HOLMoraleView::Present(MoraleViewInject(State, true, false));
	T.AssertTrue(Pastille.bShown, "an effect on our unit shows the pastille");
	T.AssertTrue(Pastille.Text.Contains(HOLMoraleTable::Name(HOLMoraleTable::CloseRanks).ToString()), "the line carries the effect's name");
	const int Seconds = HOLMoraleBlock::SecondsOf(HOLMoraleTable::Effect(HOLMoraleTable::CloseRanks).DurationMs);
	T.AssertTrue(Pastille.Text.Contains(f"{Seconds} s"), "our unit shows the time left of the real effect");
	const HOLMoraleBlock::FHOLMoraleBadge Badge = HOLMoraleBlock::Badge(State, false);
	T.AssertTrue(Badge.bBonus && !Badge.bMalus, "the state is a bonus alone");
	T.AssertTrue(Pastille.Color.G > Pastille.Color.R, "green for a bonus");
}

// The labels of D866 (Triomphe, Demoralise, Hesitation) come out of the pastille, a malus makes it red, an enemy shows no time.
void Test_MoraleViewLabelsAndMalusColour(FUnitTest& T)
{
	const HOLMoraleView::FHOLMoralePastille Triumph = HOLMoraleView::Present(MoraleViewInject(MoraleViewPose(FHOLMoraleStateData(), HOLMoraleTable::Triumph), true, false));
	T.AssertTrue(Triumph.Text.Contains("Triomphe"), "Triumph is labelled Triomphe");
	const HOLMoraleView::FHOLMoralePastille Hesitation = HOLMoraleView::Present(MoraleViewInject(MoraleViewPose(FHOLMoraleStateData(), HOLMoraleTable::Hesitation), false, false));
	T.AssertTrue(Hesitation.Text.Contains("Hésitation"), "Hesitation is labelled Hesitation");
	T.AssertFalse(Hesitation.Text.Contains(" s"), "an enemy unit shows its effect without a time");
	T.AssertTrue(Hesitation.Color.R > Hesitation.Color.G, "red for a malus");
	const FHOLMoraleStateData Both = MoraleViewPose(MoraleViewPose(FHOLMoraleStateData(), HOLMoraleTable::CloseRanks), HOLMoraleTable::Demoralised);
	const HOLMoraleView::FHOLMoralePastille Mixed = HOLMoraleView::Present(MoraleViewInject(Both, true, false));
	T.AssertTrue(Mixed.Text.Contains("Démoralisé"), "Demoralised is labelled Demoralise");
	T.AssertTrue(Mixed.Text.Find(HOLMoraleTable::Name(HOLMoraleTable::CloseRanks).ToString()) < Mixed.Text.Find("Démoralisé"), "the bonus comes before the malus");
	T.AssertTrue(Mixed.Color.R > Mixed.Color.G, "a malus wins the colour");
}

// A Peasant never shows a pastille (D705); a view with no effect shows nothing; the immunity alone shows the gold pastille.
void Test_MoraleViewPeasantNoneAndImmunity(FUnitTest& T)
{
	const FHOLMoraleStateData State = MoraleViewPose(FHOLMoraleStateData(), HOLMoraleTable::Demoralised);
	T.AssertFalse(HOLMoraleView::Present(MoraleViewInject(State, true, true)).bShown, "a Peasant shows nothing, ever");
	T.AssertFalse(HOLMoraleView::Present(MoraleViewInject(FHOLMoraleStateData(), true, false)).bShown, "no effect, no pastille");
	FHOLMoraleStateData Immune;
	HOLMorale::NativeGrantImmunity(Immune, 5000);
	const HOLMoraleView::FHOLMoralePastille Gold = HOLMoraleView::Present(MoraleViewInject(Immune, true, false));
	T.AssertTrue(Gold.bShown, "the immunity alone shows a pastille");
	T.AssertTrue(Gold.Color.R > Gold.Color.B && Gold.Color.G > Gold.Color.B, "gold: red and green above blue");
}

// A non-zero replicated mask gives a view with one effect per bit, at the right table ids (the real HOLMorale::NativeMakeEffectFromRow chain, no copied value).
void Test_MoraleViewReadWithMaskGivesOneEffectPerBit(FUnitTest& T)
{
	const int Mask = (1 << HOLMoraleTable::CloseRanks) | (1 << HOLMoraleTable::Demoralised);
	const HOLMoraleView::FHOLMoraleView View = HOLMoraleView::Read(0, true, false, Mask);
	T.AssertTrue(View.bAvailable, "a non-zero mask makes the view available");
	T.AssertEquals(2, View.State.Effects.Num(), "two bits, two effects");
	if (View.State.Effects.Num() == 2)
	{
		T.AssertEquals(HOLMoraleTable::CloseRanks, View.State.Effects[0].Id, "the lowest bit is the Close Ranks row");
		T.AssertEquals(HOLMoraleTable::Demoralised, View.State.Effects[1].Id, "the next bit is the Demoralised row");
		const FHOLMoraleEffectData Native = HOLMorale::NativeMakeEffectFromRow(HOLMoraleTable::Demoralised);
		T.AssertEquals(Native.Taken, View.State.Effects[1].Taken, "the effect is the one the rule builds from its row");
	}
	const HOLMoraleView::FHOLMoralePastille Pastille = HOLMoraleView::Present(View);
	T.AssertTrue(Pastille.bShown, "the pastille shows for the masked unit");
	T.AssertTrue(Pastille.Text.Contains(HOLMoraleTable::Name(HOLMoraleTable::CloseRanks).ToString()), "the pastille names the bonus bit");
	T.AssertTrue(Pastille.Text.Contains(HOLMoraleTable::Name(HOLMoraleTable::Demoralised).ToString()), "the pastille names the malus bit");
	T.AssertTrue(Pastille.Color.R > Pastille.Color.G, "a malus in the mask makes the pastille red");
	const HOLMoraleView::FHOLMoraleView Single = HOLMoraleView::Read(0, true, false, 1 << HOLMoraleTable::Triumph);
	T.AssertEquals(1, Single.State.Effects.Num(), "one bit, one effect");
	const HOLMoraleView::FHOLMoraleView Peasant = HOLMoraleView::Read(0, true, true, Mask);
	T.AssertFalse(HOLMoraleView::Present(Peasant).bShown, "a Peasant still shows nothing with a mask (D705)");
}

// A unit read through the replicated mask: only the ids travel, so the client does NOT know the time left (HOLMoraleView.as header). The pastille must
// not invent one: the full DurationMs of the table row shown on our unit would be a false countdown (default A of Q-moral-duree-client: no seconds).
void Test_MoraleViewReadOwnUnitShowsNoInventedSeconds(FUnitTest& T)
{
	const HOLMoraleView::FHOLMoraleView View = HOLMoraleView::Read(0, true, false, 1 << HOLMoraleTable::CloseRanks);
	const HOLMoraleView::FHOLMoralePastille Pastille = HOLMoraleView::Present(View);
	T.AssertTrue(Pastille.bShown, "the masked own unit shows the pastille");
	const int FullSeconds = HOLMoraleBlock::SecondsOf(HOLMoraleTable::Effect(HOLMoraleTable::CloseRanks).DurationMs);
	T.AssertFalse(Pastille.Text.Contains(f"{FullSeconds} s"), "the replicated mask carries no time left: no invented countdown");
	const HOLMoraleView::FHOLMoralePastille Enemy = HOLMoraleView::Present(HOLMoraleView::Read(0, false, false, 1 << HOLMoraleTable::Demoralised));
	T.AssertTrue(Enemy.bShown, "the masked enemy unit shows the pastille");
	T.AssertFalse(Enemy.Text.Contains(" s"), "an enemy unit never shows a time");
}

// R1 (D916, Q-moral-duree-client = B): the server sends the seconds left of the LONGEST temporary effect (1 byte behind the mask). Our unit's pastille
// counts that effect down, and only that one; 0 = unknown = no seconds; an enemy unit never shows a time. Every text is CALCULATED by Read + Present.
void Test_MoraleViewReadOwnUnitShowsTheSecondsTheServerSent(FUnitTest& T)
{
	const int One = 1 << HOLMoraleTable::CloseRanks;
	const HOLMoraleView::FHOLMoralePastille Counted = HOLMoraleView::Present(HOLMoraleView::Read(0, true, false, One, 7));
	T.AssertTrue(Counted.Text.Contains(" 7 s"), "our unit under one effect shows the seconds the server sent");
	const HOLMoraleView::FHOLMoralePastille Unknown = HOLMoraleView::Present(HOLMoraleView::Read(0, true, false, One, 0));
	T.AssertEquals(HOLMoraleView::Present(HOLMoraleView::Read(0, true, false, One)).Text.Len(), Unknown.Text.Len(), "0 seconds sent = unknown: no countdown");
	const HOLMoraleView::FHOLMoralePastille Enemy = HOLMoraleView::Present(HOLMoraleView::Read(0, false, false, One, 7));
	T.AssertTrue(Enemy.bShown, "the enemy unit still shows its effect");
	T.AssertFalse(Enemy.Text.Contains("7 s"), "an enemy unit never shows a time, whatever the byte says");
	const int Two = One | (1 << HOLMoraleTable::Demoralised);
	const FString WithoutTime = HOLMoraleView::Present(HOLMoraleView::Read(0, true, false, Two, 0)).Text;
	const FString WithTime = HOLMoraleView::Present(HOLMoraleView::Read(0, true, false, Two, 7)).Text;
	T.AssertEquals(WithoutTime.Len() + 4, WithTime.Len(), "two effects: ONE countdown (' 7 s'), the longest, not one per effect");
}