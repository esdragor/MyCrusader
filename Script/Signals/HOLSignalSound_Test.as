// SAURON-1315 (GDD 15 Signaux, D386 SG4): a received signal plays a short sound of its own kind (Script/Signals/HOLSignalSound.as).
// RED FIRST: PlanFor is a stub that plays nothing (bPlay false), so every test below fails until the plan is real.

// Every kind the board accepts (HOLSignal::IsValidKind) has a sound to play: a path under /Engine, a positive volume, a positive pitch.
void Test_SignalSoundEveryValidKindPlays(FUnitTest& T)
{
	int Valid = 0;
	for (int Kind = 0; Kind < HOLSignal::KindCount; Kind++)
	{
		if (!HOLSignal::IsValidKind(Kind))
			continue;
		Valid++;
		FHOLSignalSoundPlan Plan = HOLSignalSound::PlanFor(Kind);
		T.AssertTrue(Plan.bPlay, f"kind {Kind}: its received signal plays a sound");
		T.AssertEquals(Kind, Plan.Kind, f"kind {Kind}: the plan names its kind");
		T.AssertTrue(Plan.Path.StartsWith("/Engine/"), f"kind {Kind}: an engine sound (provisional), path {Plan.Path}");
		T.AssertTrue(Plan.VolumePercent > 0 && Plan.VolumePercent <= 100, f"kind {Kind}: volume {Plan.VolumePercent} % is audible and not above 100");
		T.AssertTrue(Plan.PitchPercent > 0, f"kind {Kind}: pitch {Plan.PitchPercent} % is positive");
		T.AssertTrue(Plan.Name.Len() > 0, f"kind {Kind}: the plan has a name for the journal");
	}
	T.AssertEquals(HOLSignal::KindCount, Valid, "the six kinds are all valid for the board, so all six are covered");
}

// "Its own sound per type": no two kinds sound the same (same pitch and volume on the one engine wave), and the names differ.
void Test_SignalSoundKindsDiffer(FUnitTest& T)
{
	for (int A = 0; A < HOLSignal::KindCount; A++)
	{
		FHOLSignalSoundPlan PlanA = HOLSignalSound::PlanFor(A);
		for (int B = A + 1; B < HOLSignal::KindCount; B++)
		{
			FHOLSignalSoundPlan PlanB = HOLSignalSound::PlanFor(B);
			T.AssertTrue(PlanA.PitchPercent != PlanB.PitchPercent, f"kinds {A} and {B} do not share a pitch ({PlanA.PitchPercent} %)");
			T.AssertTrue(PlanA.Name != PlanB.Name, f"kinds {A} and {B} do not share a name ({PlanA.Name})");
		}
	}
}

// A kind the board refuses plays nothing (negative, or past the six).
void Test_SignalSoundUnknownKindIsSilent(FUnitTest& T)
{
	T.AssertFalse(HOLSignalSound::PlanFor(-1).bPlay, "a negative kind plays nothing");
	T.AssertFalse(HOLSignalSound::PlanFor(HOLSignal::KindCount).bPlay, "a kind past the last plays nothing");
	T.AssertFalse(HOLSignalSound::PlanFor(99).bPlay, "kind 99 plays nothing");
}

// The journal line of a played plan names the kind, the pitch and the sound, so a trial can read which sound each signal made.
void Test_SignalSoundPlayedLine(FUnitTest& T)
{
	FHOLSignalSoundPlan Plan = HOLSignalSound::PlanFor(HOLSignal::Attack);
	const FString Line = HOLSignalSound::PlayedLine(Plan);
	T.AssertTrue(Line.StartsWith("Signal sound: "), f"the line starts with the tag: {Line}");
	T.AssertTrue(Line.Contains(Plan.Name), f"the line names the kind {Plan.Name}: {Line}");
	T.AssertTrue(Line.Contains(f"pitch {Plan.PitchPercent} %"), f"the line gives the pitch: {Line}");
	T.AssertTrue(Line.Contains(Plan.Path), f"the line gives the sound path: {Line}");
}
