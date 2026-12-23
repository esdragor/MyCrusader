// The Dawn AI's tier 1 lane (HOLAISpecialization.as, D961, PROVISIONAL until the simulations): Easy and Normal choose option B (Chapelle de campagne), Hard
// option A (Bastion de l'Aube) only once the Bastion's effects exist, else no lane. The call goes through the SAME rule as the player's click
// (HOLSpecialization::Start: tier reached, Forum complete, nothing chosen yet), so each test asserts the EFFECT on the seat's state, not a predicate.

const int LaneOptionA = 0;
const int LaneOptionB = 1;

FHOLSpecializationState DawnSeat()
{
	return HOLSpecialization::NewStateFor(EHOLFaction::DawnOrder);
}

// EFFECT: Easy and Normal at tier 1 with the Forum complete: the unlock of option B (Chapelle de campagne) runs on the seat.
void Test_AIDawnEasyAndNormalStartTheChapelLane(FUnitTest& T)
{
	FHOLAISpecializationSettings Rule;
	FHOLSpecializationState Easy = DawnSeat();
	const int EasyAnswer = HOLAISpecialization::Think(Easy, Rule, EHOLFaction::DawnOrder, EHOLAIDifficulty::Easy, 1, true);
	T.AssertEquals(HOLSpecialization::Ok, EasyAnswer, "Easy: the server's rule accepts the start");
	T.AssertTrue(HOLSpecialization::IsRunning(Easy, 1), "Easy: an unlock runs at tier 1");
	T.AssertEquals(LaneOptionB, Easy.RunningOption[1], "Easy: the running unlock is option B (Chapelle de campagne)");

	FHOLSpecializationState Normal = DawnSeat();
	const int NormalAnswer = HOLAISpecialization::Think(Normal, Rule, EHOLFaction::DawnOrder, EHOLAIDifficulty::Normal, 1, true);
	T.AssertEquals(HOLSpecialization::Ok, NormalAnswer, "Normal: the server's rule accepts the start");
	T.AssertEquals(LaneOptionB, Normal.RunningOption[1], "Normal: the running unlock is option B");
}

// EFFECT: Hard picks NO lane while the Bastion has no effects (as today), option A once they exist.
void Test_AIDawnHardWaitsForTheBastionEffects(FUnitTest& T)
{
	FHOLAISpecializationSettings Without;
	Without.bBastionEffectsExist = false;
	FHOLSpecializationState Seat = DawnSeat();
	const int Answer = HOLAISpecialization::Think(Seat, Without, EHOLFaction::DawnOrder, EHOLAIDifficulty::Hard, 1, true);
	T.AssertEquals(HOLAISpecialization::NoCall, Answer, "Hard without Bastion effects: no call to the server");
	T.AssertFalse(HOLSpecialization::IsRunning(Seat, 1), "Hard without Bastion effects: nothing runs");

	FHOLAISpecializationSettings With;
	With.bBastionEffectsExist = true;
	FHOLSpecializationState Later = DawnSeat();
	const int LaterAnswer = HOLAISpecialization::Think(Later, With, EHOLFaction::DawnOrder, EHOLAIDifficulty::Hard, 1, true);
	T.AssertEquals(HOLSpecialization::Ok, LaterAnswer, "Hard with Bastion effects: the server's rule accepts the start");
	T.AssertEquals(LaneOptionA, Later.RunningOption[1], "Hard with Bastion effects: option A (Bastion de l'Aube)");
}

// EFFECT (GLORFINDEL-0025a): the Bastion's effects exist now (+25 % wall / tower health, blessed tower heal), so the game's DEFAULT settings (the ones HOLAIBrain passes) make
// the Hard Dawn AI pick option A: the server's rule accepts the start and the running unlock is the Bastion; Easy keeps option B.
void Test_AIDawnHardPicksTheBastionWithTheDefaultSettings(FUnitTest& T)
{
	FHOLAISpecializationSettings Game;
	FHOLSpecializationState Seat = DawnSeat();
	const int Answer = HOLAISpecialization::Think(Seat, Game, EHOLFaction::DawnOrder, EHOLAIDifficulty::Hard, 1, true);
	T.AssertEquals(HOLSpecialization::Ok, Answer, "Hard with the game's default settings: the server's rule accepts the start");
	T.AssertEquals(LaneOptionA, Seat.RunningOption[1], "Hard with the game's default settings: option A (Bastion de l'Aube)");
	FHOLSpecializationState EasySeat = DawnSeat();
	HOLAISpecialization::Think(EasySeat, Game, EHOLFaction::DawnOrder, EHOLAIDifficulty::Easy, 1, true);
	T.AssertEquals(LaneOptionB, EasySeat.RunningOption[1], "Easy keeps option B");
}

// EFFECT: nothing is asked before tier 1 is reached or the Forum is complete (the call comes after the tier and the finished Forum).
void Test_AIDawnWaitsForTheTierAndTheForum(FUnitTest& T)
{
	FHOLAISpecializationSettings Rule;
	FHOLSpecializationState NoTier = DawnSeat();
	T.AssertEquals(HOLAISpecialization::NoCall, HOLAISpecialization::Think(NoTier, Rule, EHOLFaction::DawnOrder, EHOLAIDifficulty::Normal, 0, true), "tier 0: no call");
	T.AssertFalse(HOLSpecialization::IsRunning(NoTier, 1), "tier 0: nothing runs");

	FHOLSpecializationState NoForum = DawnSeat();
	T.AssertEquals(HOLAISpecialization::NoCall, HOLAISpecialization::Think(NoForum, Rule, EHOLFaction::DawnOrder, EHOLAIDifficulty::Normal, 1, false), "Forum not complete: no call");
	T.AssertFalse(HOLSpecialization::IsRunning(NoForum, 1), "Forum not complete: nothing runs");
}

// EFFECT: only the Dawn's AI (D961), and once: a running or applied tier 1 is not started again, a Templars seat is left alone.
void Test_AIDawnOnlyOnceAndOnlyTheDawn(FUnitTest& T)
{
	FHOLAISpecializationSettings Rule;
	FHOLSpecializationState Seat = DawnSeat();
	HOLAISpecialization::Think(Seat, Rule, EHOLFaction::DawnOrder, EHOLAIDifficulty::Normal, 1, true);
	T.AssertEquals(HOLAISpecialization::NoCall, HOLAISpecialization::Think(Seat, Rule, EHOLFaction::DawnOrder, EHOLAIDifficulty::Normal, 1, true), "the unlock already runs: no second call");

	FHOLSpecializationState Templars = HOLSpecialization::NewStateFor(EHOLFaction::Templars);
	T.AssertEquals(HOLAISpecialization::NoCall, HOLAISpecialization::Think(Templars, Rule, EHOLFaction::Templars, EHOLAIDifficulty::Normal, 1, true), "a Templars seat: no call");
	T.AssertFalse(HOLSpecialization::IsRunning(Templars, 1), "a Templars seat: nothing runs");
}
