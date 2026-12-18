// SAURON-1940 (Dawn, D1079 "Les deux", precise D911 and FARAMIR-1435f): two more refusal messages. (1) a power cast while its cool-down runs says so (RefusalCooldown
// had no notice key); (2) a refused Knight's Defi (HOLRpcPlayer RpcUnitAbility) is raised to its player through the same notice list (RaiseRefusalNotice -> TakeNotice).
// Every refusal here is COMPUTED by the rule (ApproachDecisionOf -> HOLFactionPowerCast::Decide), never a number typed in the test.

// A power refused for its cool-down (Honor full, cool-down end in the future) has its own notice: key, text, raised for its slot, read back by its owner only.
void Test_RefusalCooldownRaisesANotice(FUnitTest& T)
{
	const FVector Point = FVector(2000.0, 0.0, 0.0);
	const int Now = 1000;
	const FHOLFactionPowerDecision Cooling = HOLFactionPowerServer::ApproachDecisionOf(int(EHOLFaction::DawnOrder), 0, HOLDawnValues::HonorCap(), Now + 30000, Now, Point);
	T.AssertFalse(Cooling.bAccepted, "a power still cooling down is refused");
	T.AssertEquals(HOLFactionPowerCast::RefusalCooldown(), Cooling.Refusal, "the rule's reason is the cool-down");
	const FString Key = HOLFactionPowerServer::RefusalNoticeKeyOf(Cooling.Refusal);
	T.AssertEquals("PowerRefusedCooldown", Key, "the cool-down refusal has its own notice key");
	const FString Text = HOLFactionPowerServer::RefusalNoticeTextOf(Cooling.Refusal).ToString();
	T.AssertTrue(Text.Len() > 0, "the cool-down notice has a text in the current language");
	TArray<FHOLPendingNotice> Notices;
	const bool bRaised = HOLFactionPowerServer::RaiseRefusalNotice(Notices, 2, Cooling.Refusal);
	T.AssertTrue(bRaised, "a cool-down refusal is queued as a notice");
	const int OtherSlot = HOLFactionPowerServer::TakeNoticeFrom(Notices, 1);
	T.AssertEquals(0, OtherSlot, "another slot sees nothing");
	const int Taken = HOLFactionPowerServer::TakeNoticeFrom(Notices, 2);
	T.AssertEquals(Cooling.Refusal, Taken, "the owner receives the refusal the rule computed");
}

// The three other notices keep their own keys (the cool-down one does not replace them) and a ready power still raises none.
void Test_RefusalCooldownKeepsTheOtherNotices(FUnitTest& T)
{
	const FVector Point = FVector(2000.0, 0.0, 0.0);
	const FHOLFactionPowerDecision Short = HOLFactionPowerServer::ApproachDecisionOf(int(EHOLFaction::DawnOrder), 0, 0, 0, 1000, Point);
	T.AssertEquals("PowerRefusedHonor", HOLFactionPowerServer::RefusalNoticeKeyOf(Short.Refusal), "the short Honor keeps its notice");
	const FHOLFactionPowerDecision Ready = HOLFactionPowerServer::ApproachDecisionOf(int(EHOLFaction::DawnOrder), 0, HOLDawnValues::HonorCap(), 0, 1000, Point);
	T.AssertEquals("", HOLFactionPowerServer::RefusalNoticeKeyOf(Ready.Refusal), "an accepted power raises no notice");
}

// A refused Knight's Defi raises a notice for its player (key and text), an accepted Defi raises none.
void Test_RefusedKnightChallengeRaisesANotice(FUnitTest& T)
{
	TArray<FHOLPendingNotice> Notices;
	const bool bRaisedOnCast = HOLFactionPowerServer::RaiseChallengeRefusal(Notices, 3, true);
	T.AssertFalse(bRaisedOnCast, "a Defi that was cast raises no refusal");
	T.AssertEquals(0, Notices.Num(), "nothing queued for an accepted Defi");
	const bool bRaised = HOLFactionPowerServer::RaiseChallengeRefusal(Notices, 3, false);
	T.AssertTrue(bRaised, "a refused Defi raises a notice");
	const int OtherSlot = HOLFactionPowerServer::TakeNoticeFrom(Notices, 1);
	T.AssertEquals(0, OtherSlot, "another slot sees nothing");
	const int Taken = HOLFactionPowerServer::TakeNoticeFrom(Notices, 3);
	T.AssertEquals(HOLFactionPowerCast::RefusalChallenge(), Taken, "the owner receives the Defi refusal");
	T.AssertEquals("PowerRefusedChallenge", HOLFactionPowerServer::RefusalNoticeKeyOf(Taken), "the Defi refusal has its own notice key");
	const FString Text = HOLFactionPowerServer::RefusalNoticeTextOf(Taken).ToString();
	T.AssertTrue(Text.Len() > 0, "the Defi notice has a text in the current language");
}
