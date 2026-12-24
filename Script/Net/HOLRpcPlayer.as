// MIG2-S3 pilot (D842 Q1 = A, ELROND-1117o): the per-player RPC actor written in script, model of the proven probe (HOLScriptRpcProbe.as). The server spawns one per controller,
// owned by it (C++ HOLScriptRpcPlayerBridge::SpawnAllFor, called from the game mode's PostLogin); each RPC of the player is declared here. ServerDiplomacyStance is the only entry of the stance order
// (D845, lot D: no C++ RPC and no cvar left; slot read from the owner: D288; HOLDiplomacy::SetStance checks the rest at the next step); the C++ RequestStance (console command hol.Diplomacy.Stance) reaches it through the C++ -> script route.
// This file lives in Script/Net: the plugin skips Script/Dev, Developers, Examples and Editor outside the interactive editor. NEEDS THE C++ LOT (HOLScriptRpcPlayerActor, HOLRpcBridge::).
// Proof: hol.Rpc.DiplomacyTarget (default -1; >= 0 on a client: it calls ServerDiplomacyStance(Target, hol.Rpc.DiplomacyStance) once) used by Tools\Scenarios\rpc_diplomacy_run.ps1.
const FConsoleVariable CVar_RpcDiplomacyTarget("hol.Rpc.DiplomacyTarget", -1);
const FConsoleVariable CVar_RpcDiplomacyStance("hol.Rpc.DiplomacyStance", 1);
const FConsoleVariable CVar_RpcProofRoute("hol.Rpc.ProofRoute", 0);
const FConsoleVariable CVar_CrusadeVeteranHealthPercent("hol.Crusade.VeteranHealthPercent", 0); // GALADRIEL-0235a (D140, Q-croises-veterance): percent of attack and health per veteran (surplus above the envelope), 0 = no veterancy (old behaviour)
const FConsoleVariable CVar_RpcProofCheats("hol.Rpc.ProofCheats", 0); // ELROND-1118b: bits 1 FastBuild, 2 Population, 4 Technology, 8 Tier, 16 UnitSpeed, 32 GatherSpeed, 64 Wound, 128 DamageBuilding, 256 SpawnBuilding, 512 Defeat, 1024 FallForum, 2048 SkipForum, 4096 HoldPresence (Tools\Scenarios\rpc_cheats_run.ps1)

// D845, lot E: no cvar guards a script RPC any more (hol.Rpc.ScriptMatch, ScriptHero, ScriptSignal, ScriptChat are retired) and no C++ RPC is left for the player: every Server RPC (Match, Hero, Signals, Chat, Specialization, Duel,
// Diplomacy, Economy, the 14 cheats) and the Client RPCs ClientReceiveSignal / ClientReceiveChat are declared here, the C++ routes reach them through the script actor (RpcRoute: ... not sent when there is none).

const int HOLRpcSlots = 8; // FHOLMatchConfig::MaxSlots
const int HOLRpcStanceAlly = 2; // HOLDiplomacy::Enemy 0 / Neutral 1 / Ally 2

namespace HOLRpc
{
// Why a stance order is not queued: 0 none (queue it), 1 the sender has no slot (spectator, out of range), 2 the target is out of range, 3 the stance is not Enemy / Neutral / Ally.
int StanceRefusal(int SenderSlot, int TargetSlot, int Stance)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	if (TargetSlot < 0 || TargetSlot >= HOLRpcSlots)
		return 2;
	if (Stance < 0 || Stance > HOLRpcStanceAlly)
		return 3;
	return 0;
}

// Why a vision order is not queued (ServerDiplomacyVision, D847 Q2 = B): 0 none (queue it), 1 the sender has no slot (spectator, out of range), 2 the target is out of range. bShare needs no check (any value is a boolean).
int VisionRefusal(int SenderSlot, int TargetSlot)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	if (TargetSlot < 0 || TargetSlot >= HOLRpcSlots)
		return 2;
	return 0;
}

// Duel (ServerDuelChallenge / ServerDuelAnswer): why an order is not queued: 0 none, 1 the sender has no slot (spectator, out of range), 2 the challenged slot is out of range.
// The rest (hero alive, in range, a challenge already waiting) stays the duel rules' at the step's end (HOLDuel::CanChallenge), as for the C++ RPC.
int DuelChallengeRefusal(int SenderSlot, int TargetSlot)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	if (TargetSlot < 0 || TargetSlot >= HOLRpcSlots)
		return 2;
	return 0;
}

int DuelAnswerRefusal(int SenderSlot)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	return 0;
}

// Crusade (ServerCrusadeCall, SAURON-0932a): why a call is not made: 0 none, 1 the sender has no slot (spectator, out of range). The cooldown, the glory and the gold
// are the C++ binding's and the board's (UHOLCrusadeSubsystem::CallMainForSlot).
int CrusadeCallRefusal(int SenderSlot)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	return 0;
}

// Crusade (SAURON-0932b): the call is the Templars' (GDD 13.7): 0 none, 2 the sender's faction (AHOLGameState::GetSlotFaction, an EHOLFaction index) is not the Templars.
int CrusadeCallFactionRefusal(int SenderFaction)
{
	if (SenderFaction != int(EHOLFaction::Templars))
		return 2;
	return 0;
}

// ARWEN-2230 (D1033): the crusade targets an ENEMY BUILDING, never the ground, a teammate or its own building; the server owns the rule (the client's refusal is only a courtesy).
// 0 = the target is inside the footprint of a building whose owner the sender's stance sees as an enemy (Stances[owner] == 0); 3 = it is not. No target (bHasTarget false) = 0 (the call without a target is unchanged).
// The ONE rule (the server's refusal and the client's courtesy, HOLGridGroundClick::OnCrusadeClick, both use it): the index in Buildings of the enemy building whose footprint (the BuildingTypes row) holds Click, the
// nearest centre when several do, else -1. Stances[slot] is the sender's stance toward that slot (0 enemy, 1 neutral, 2 ally); a slot outside Stances, the sender's own and a negative owner never count.
int CrusadeTargetBuilding(const FVector& Click, int SenderSlot, const TArray<FHOLAIBuilding>& Buildings, const TArray<int>& Stances)
{
	int Best = -1;
	double BestDistance = 0.0;
	for (int Index = 0; Index < Buildings.Num(); Index++)
	{
		const FHOLAIBuilding& Building = Buildings[Index];
		if (Building.OwnerPlayer < 0 || Building.OwnerPlayer == SenderSlot || Building.OwnerPlayer >= Stances.Num())
			continue;
		if (Stances[Building.OwnerPlayer] != HOLDiplomacyRead::GetStanceEnemy())
			continue;
		FVector2D Footprint = FVector2D(1200.0, 1200.0);
		FHOLBuildingTypeRow Row;
		if (HOLBuildingType::FindRow(Building.TypeName, Row))
			Footprint = Row.Footprint;
		const double DeltaX = Click.X - Building.Location.X;
		const double DeltaY = Click.Y - Building.Location.Y;
		if (Math::Abs(DeltaX) > Footprint.X * 0.5 || Math::Abs(DeltaY) > Footprint.Y * 0.5)
			continue;
		const double Distance = DeltaX * DeltaX + DeltaY * DeltaY;
		if (Best < 0 || Distance < BestDistance)
		{
			Best = Index;
			BestDistance = Distance;
		}
	}
	return Best;
}

int CrusadeTargetRefusal(bool bHasTarget, const FVector& Target, int SenderSlot, const TArray<FHOLAIBuilding>& Buildings, const TArray<int>& Stances)
{
	if (!bHasTarget)
		return 0;
	return CrusadeTargetBuilding(Target, SenderSlot, Buildings, Stances) >= 0 ? 0 : 3;
}

// The gold of a SUCCESSFUL main crusade (D91; D963: never at the call, read by no game code until a success is detected) and the call's cooldown in seconds: TEST values (GDD D88-D96 "a regler en test", Placeholders.txt), the RPC's one source.
int CrusadeMainCallGold()
{
	return 500;
}

int CrusadeMainCooldownSeconds()
{
	return 300;
}

// GLORFINDEL-1216 (D948, D956): the replicated end of the Crusade call's cool-down. Index 7 of the slot's PowerCooldownEndMs (MaxFactionPowers = 11): a Templar seat holds
// no Knight's challenge mirror (5-7, Dawn) nor Curse (7, Legions) and no Reinforcements column (8-10, Dawn); the Seal is 0. The C++ HUD read (HOLGameScreen.cpp, like the Curse) takes this index.
int CrusadeCooldownIndex()
{
	return 7;
}

// The server writes the end of the cool-down of an accepted call (authority only; the clients read it through the replicated array).
void NoteCrusadeCall(AHOLGameState State, int Slot, int NowMs, int CooldownSeconds)
{
	if (State == nullptr)
		return;
	State.SetPowerCooldownEndMs(Slot, CrusadeCooldownIndex(), NowMs + CooldownSeconds * 1000);
}

// EHOLDuelOrderKind as the int the bridge takes (enum class without UENUM): 0 Challenge, 1 Accept, 2 Refuse (HOLRpcBridge::QueueDuelOrder).
int DuelKindChallenge()
{
	return 0;
}

int DuelAnswerKind(bool bAccept)
{
	return bAccept ? 1 : 2;
}

// Match (ServerRequestPause / ServerRequestResume / ServerSurrender): 0 none, 1 the sender has no slot (a spectator cannot pause, resume or surrender). Who may pause, the cooldowns and
// the match-over case stay AHOLGameState::RequestPause / RequestResume / DefeatSlot's (they log their own refusal).
int MatchRefusal(int SenderSlot)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	return 0;
}

// Specialization / Hero (T4 L1): 0 none, 1 the sender has no slot (spectator, out of range). The board (HOLSpecialization::Start: tier, Forum, option) and the hero rules decide the rest,
// as for the C++ RPC (its _Implementation is what the bridge calls). The ability adds: 2 not a cast ability (only CloseRanks and Banner are cast, never the Aura).
int SeatRefusal(int SenderSlot)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	return 0;
}

int HeroAbilityRefusal(int SenderSlot, EHOLHeroAbility Ability)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	if (Ability != EHOLHeroAbility::CloseRanks && Ability != EHOLHeroAbility::Banner && Ability != EHOLHeroAbility::LastBulwark)
		return 2;
	return 0;
}

// Rage: 2 no unit named (the C++ RPC's caller sends nothing for an empty list; the server also drops it).
int RageRefusal(int SenderSlot, int UnitCount)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	if (UnitCount <= 0)
		return 2;
	return 0;
}

// Signals and chat (T5 L1). The board (HOLSignal::Post, HOLChat gate: length, rate, who reaches whom) stays the script board's, called by the C++ _Implementation; these only check what the RPC itself can know.
// SignalRefusal (Server): 0 none, 1 the sender has no slot (spectator, out of range: a spectator places no signal).
int SignalRefusal(int SenderSlot)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	return 0;
}

// ClientReceiveSignal: 0 none, 1 the sender slot is out of range, 2 the kind is negative (the server only sends a posted signal).
int ClientSignalRefusal(int SenderSlot, int Kind)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	if (Kind < 0)
		return 2;
	return 0;
}

// ServerPostChat: 0 none, 1 negative channel, 2 empty text. A spectator talks too (D376): the sender's slot is NOT checked here (-1 is valid); the length, the rate and who reads it stay the board's.
int ChatRefusal(int Channel, const FString& Text)
{
	if (Channel < 0)
		return 1;
	if (Text.Len() == 0)
		return 2;
	return 0;
}

// ClientReceiveChat: 0 none, 1 the sender slot is neither -1 (spectator) nor in range, 2 the channel is negative.
int ClientChatRefusal(int SenderSlot, int Channel)
{
	if (SenderSlot < -1 || SenderSlot >= HOLRpcSlots)
		return 1;
	if (Channel < 0)
		return 2;
	return 0;
}

// CHEATS A (ELROND-1117q, C++ NOT COMPILED): refusals of the L4 group A cheat RPCs. R3.5: a cheat is refused unless the cheats are active on the server (bAllowed = FHOLCheatRules::AreCheatsAllowed, read by
// the bridge); the sender is the owner's slot (D288: a seat is needed). 0 none, 1 cheats off, 2 no seat (spectator, out of range). The effect (stock, cvars, tier override, cap) stays the C++ _Implementation's.
int CheatRefusal(bool bAllowed, int SenderSlot)
{
	if (!bAllowed)
		return 1;
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 2;
	return 0;
}

// CHEATS B (CELEBORN-1117q): the cheat RPCs' pure refusals. bCheatsAllowed comes from HOLRpcBridge::CheatsAllowed (the C++ IsCheatRefused: R3.5, cheats off = refused, logs "Cheat refused: ...").
// 0 = pass to the C++ _Implementation (the board's own rules decide the rest and log their warning), else the reason. Cheats are checked first.
// Wound hits the sender's own units: 2 no slot (spectator). DamageBuilding: 2 negative amount (would heal).
int CheatWoundRefusal(bool bCheatsAllowed, int SenderSlot)
{
	if (!bCheatsAllowed)
		return 1;
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 2;
	return 0;
}

// Economy (T8 L3). The production decides the rest (owner, type, queue, stock, Market, lots: UHOLCommandSubsystem::IssueProductionOrder), as for the C++ RPC. These only check what the RPC itself can know.
// bHasBuilding = the Building pointer is not null (the caller computes it: the rules stay pure). 0 none, 1 the sender has no slot (spectator, out of range), 2 no building.
int EconomySeatRefusal(int SenderSlot, bool bHasBuilding)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	if (!bHasBuilding)
		return 2;
	return 0;
}

// Tier: 3 the target is not -2 (everyone), -1 (own slot) or a slot 0..7 (the C++ body ignores a slot outside, silently).
int CheatTierRefusal(bool bAllowed, int SenderSlot, int TargetSlot)
{
	const int Base = CheatRefusal(bAllowed, SenderSlot);
	if (Base != 0)
		return Base;
	if (TargetSlot < -2 || TargetSlot >= HOLRpcSlots)
		return 3;
	return 0;
}

// Honor (CELEBORN-1120b): 3 the sender's faction has no gauge (bHasGauge: HOLFactionResource::HasResource, computed by the caller: the rule stays pure).
int CheatHonorRefusal(bool bAllowed, int SenderSlot, bool bHasGauge)
{
	const int Base = CheatRefusal(bAllowed, SenderSlot);
	if (Base != 0)
		return Base;
	if (!bHasGauge)
		return 3;
	return 0;
}

// Technology: 3 no technology named (None). Whether it exists or is already researched stays the C++ body's (it logs a warning).
int CheatTechnologyRefusal(bool bAllowed, int SenderSlot, FName Technology)
{
	const int Base = CheatRefusal(bAllowed, SenderSlot);
	if (Base != 0)
		return Base;
	if (Technology == n"None")
		return 3;
	return 0;
}

int CheatDamageBuildingRefusal(bool bCheatsAllowed, int Amount)
{
	if (!bCheatsAllowed)
		return 1;
	if (Amount < 0)
		return 2;
	return 0;
}

// SpawnBuilding: 2 slot outside 0..255 (the C++ limit, any slot unchecked otherwise), 3 no type name.
int CheatSpawnBuildingRefusal(bool bCheatsAllowed, const FString& TypeName, int Slot)
{
	if (!bCheatsAllowed)
		return 1;
	if (Slot < 0 || Slot > 255)
		return 2;
	if (TypeName.Len() == 0)
		return 3;
	return 0;
}

// ServerQueueProduction: seat and building only (the type is checked by the production at its step).
int QueueProductionRefusal(int SenderSlot, bool bHasBuilding)
{
	return EconomySeatRefusal(SenderSlot, bHasBuilding);
}

// ServerQueueProduction, lane gate (ARWEN-1126m3): the real click does not pass HOLPlayerOrders::QueueProductionFor, so the RPC asks the seat's own
// read (the specialization board) here; 4 = a lane unit the seat has not unlocked. No board (a test world) = the order goes on, as QueueProductionAnswer.
int QueueProductionLaneRefusal(UHOLSpecializationBoardScript Seats, int SenderSlot, FName TypeName)
{
	if (Seats == nullptr)
		return 0;
	return Seats.SeatMayProduce(SenderSlot, TypeName) ? 0 : 4;
}

// ServerCancelProduction: seat, building, then 3 a negative queue index.
int CancelProductionRefusal(int SenderSlot, bool bHasBuilding, int Index)
{
	const int Seat = EconomySeatRefusal(SenderSlot, bHasBuilding);
	if (Seat != 0)
		return Seat;
	if (Index < 0)
		return 3;
	return 0;
}

// UnitSpeed / GatherSpeed: 3 the scale is not finite (NaN, infinity: x - x is 0 only for a finite x); the C++ body clamps a finite scale to 0.1..10.
int CheatScaleRefusal(bool bAllowed, int SenderSlot, float Scale)
{
	const int Base = CheatRefusal(bAllowed, SenderSlot);
	if (Base != 0)
		return Base;
	if (!(Scale - Scale == 0.0))
		return 3;
	return 0;
}

// Defeat / FallForum / SkipForum: the slot named is one of the 8 seats (2 otherwise).
int CheatSlotRefusal(bool bCheatsAllowed, int Slot)
{
	if (!bCheatsAllowed)
		return 1;
	if (Slot < 0 || Slot >= HOLRpcSlots)
		return 2;
	return 0;
}

// HoldPresence: the Forum slot is a seat (2); unless bOff, held attackers name a seat as the attacker (3).
int CheatHoldPresenceRefusal(bool bCheatsAllowed, int Slot, bool bOff, bool bAttackers, bool bDefenders, int AttackerSlot)
{
	if (!bCheatsAllowed)
		return 1;
	if (Slot < 0 || Slot >= HOLRpcSlots)
		return 2;
	if (!bOff && bAttackers && (AttackerSlot < 0 || AttackerSlot >= HOLRpcSlots))
		return 3;
	return 0;
}

// ServerTribute: seat, building, then 3 the receiver out of range, 4 a negative resource, 5 an amount that is not positive.
int TributeRefusal(int SenderSlot, bool bHasBuilding, int Receiver, int Resource, int Amount)
{
	const int Seat = EconomySeatRefusal(SenderSlot, bHasBuilding);
	if (Seat != 0)
		return Seat;
	if (Receiver < 0 || Receiver >= HOLRpcSlots)
		return 3;
	if (Resource < 0)
		return 4;
	if (Amount <= 0)
		return 5;
	return 0;
}

// ServerMarketTrade: seat, building, then 3 a negative resource, 4 a lot count that is not positive.
int MarketTradeRefusal(int SenderSlot, bool bHasBuilding, int Resource, int Lots)
{
	const int Seat = EconomySeatRefusal(SenderSlot, bHasBuilding);
	if (Seat != 0)
		return Seat;
	if (Resource < 0)
		return 3;
	if (Lots <= 0)
		return 4;
	return 0;
}

// The interface's call (HOLGameScreenScript.PanelClick): through the script actor of this controller, the only route of the stance order (D845, lot D). No C++ fallback: the C++ RequestStance (console command
// hol.Diplomacy.Stance) itself goes through the script actor, so a fallback to it would loop.
void RequestStance(AHOLPlayerController Controller, int TargetSlot, int Stance)
{
	if (Controller == nullptr)
		return;
	AHOLRpcPlayer Rpc = Cast<AHOLRpcPlayer>(HOLRpcBridge::FindPlayerActor(Controller));
	if (Rpc == nullptr)
	{
		Log(n"LogHOLMatch", f"RpcRoute: DiplomacyStance not sent: no script RPC actor");
		return;
	}
	Rpc.ServerDiplomacyStance(TargetSlot, Stance);
}

// The interface's call for the vision share (HOLGameScreenScript.PanelClick, D847 Q2 = B): same route as RequestStance, no C++ detour. No C++ fallback: the C++ RequestShareVision (console command
// hol.Diplomacy.Vision) itself goes through the script actor, so a fallback to it would loop.
void RequestVision(AHOLPlayerController Controller, int TargetSlot, bool bShare)
{
	if (Controller == nullptr)
		return;
	AHOLRpcPlayer Rpc = Cast<AHOLRpcPlayer>(HOLRpcBridge::FindPlayerActor(Controller));
	if (Rpc == nullptr)
	{
		Log(n"LogHOLMatch", f"RpcRoute: DiplomacyVision not sent: no script RPC actor");
		return;
	}
	Rpc.ServerDiplomacyVision(TargetSlot, bShare);
}

// ---- L2 orders, first 8 (A1, D846: the order RPCs of the unit selection, on this actor, their only entry since D848: the C++ controller keeps only the Do<X> bodies, called by the bridge).
// Pure refusals: the sender holds a seat (1: spectator or out of range) and names at least one unit (2). The 200 unit cap and the spectator rule stay HOLPlayerOrders::IsAccepted's (C++ Do<X> bodies, called by the bridge).
int UnitOrderRefusal(int SenderSlot, int UnitCount)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	if (UnitCount <= 0)
		return 2;
	return 0;
}

// A finite number: x - x is 0 only for a finite x (NaN and infinities give NaN).
bool IsFiniteNumber(float Value)
{
	return Value - Value == 0.0;
}

// Move / AttackMove: as UnitOrderRefusal, and 3 when one coordinate of the point is not finite.
int PointOrderRefusal(int SenderSlot, int UnitCount, float X, float Y, float Z)
{
	const int Base = UnitOrderRefusal(SenderSlot, UnitCount);
	if (Base != 0)
		return Base;
	if (!IsFiniteNumber(X) || !IsFiniteNumber(Y) || !IsFiniteNumber(Z))
		return 3;
	return 0;
}

// AttackBuilding: as UnitOrderRefusal, and 3 when no building is named (null object).
int BuildingOrderRefusal(int SenderSlot, int UnitCount, bool bHasBuilding)
{
	const int Base = UnitOrderRefusal(SenderSlot, UnitCount);
	if (Base != 0)
		return Base;
	if (!bHasBuilding)
		return 3;
	return 0;
}

// MoveInLine: as UnitOrderRefusal, and 3 when one coordinate of the two points (Start, End) is not finite.
int LineOrderRefusal(int SenderSlot, int UnitCount, float StartX, float StartY, float StartZ, float EndX, float EndY, float EndZ)
{
	const int Base = PointOrderRefusal(SenderSlot, UnitCount, StartX, StartY, StartZ);
	if (Base != 0)
		return Base;
	if (!IsFiniteNumber(EndX) || !IsFiniteNumber(EndY) || !IsFiniteNumber(EndZ))
		return 3;
	return 0;
}

// The unit ids as the bridge takes them (int32: uint32 is not BlueprintCallable); the C++ side casts them back to uint32.
TArray<int> OrderIds(const TArray<uint32>& UnitIds)
{
	TArray<int> Ids;
	for (int i = 0; i < UnitIds.Num(); i++)
		Ids.Add(int(UnitIds[i]));
	return Ids;
}

// ---- L2 orders, last 8 (A2, D846). Same codes as the first 8: 1 no seat, 2 no unit named, 3 a point not finite or no building, 4 (PlaceBuilding only) no type name.
// Orders on a building alone (UngarrisonAll, CancelBuilding): the seat (1) and the building (3); no unit list.
int BuildingOnlyRefusal(int SenderSlot, bool bHasBuilding)
{
	if (SenderSlot < 0 || SenderSlot >= HOLRpcSlots)
		return 1;
	if (!bHasBuilding)
		return 3;
	return 0;
}

// DropOff: units (2), a building (3) and a finite point (3), the seat first (1).
int DropOffRefusal(int SenderSlot, int UnitCount, bool bHasBuilding, float X, float Y, float Z)
{
	const int Base = BuildingOrderRefusal(SenderSlot, UnitCount, bHasBuilding);
	if (Base != 0)
		return Base;
	if (!IsFiniteNumber(X) || !IsFiniteNumber(Y) || !IsFiniteNumber(Z))
		return 3;
	return 0;
}

// PlaceBuilding: seat (1), finite point (3), and 4 when the type name is empty. NO builder is required: RequestPlaceBuilding sends the order even with an empty selection and HOLPlayerOrders::Place lays the foundation without them (the C++ route did, so must this one: UnitCount is kept in the signature and ignored).
int PlaceBuildingRefusal(int SenderSlot, int UnitCount, float X, float Y, float Z, bool bHasTypeName)
{
	const int Base = PointOrderRefusal(SenderSlot, 1, X, Y, Z);
	if (Base != 0)
		return Base;
	if (!bHasTypeName)
		return 4;
	return 0;
}

// SetRallyPoint: the seat (1), a building (3) and a finite point (3); no unit list, the second building (Site) may be null.
int RallyPointRefusal(int SenderSlot, bool bHasBuilding, float X, float Y, float Z)
{
	const int Base = BuildingOnlyRefusal(SenderSlot, bHasBuilding);
	if (Base != 0)
		return Base;
	if (!IsFiniteNumber(X) || !IsFiniteNumber(Y) || !IsFiniteNumber(Z))
		return 3;
	return 0;
}
// D848: the delay of a proof step written "@<seconds> <command>" (ProofRoute): the token "@12" is read from this table (no string parsing needed); -1 = not a delay token (an ordinary command).
float ProofStepDelay(const FString& Token)
{
	if (Token == "@2") return 2.0;
	if (Token == "@3") return 3.0;
	if (Token == "@4") return 4.0;
	if (Token == "@6") return 6.0;
	if (Token == "@8") return 8.0;
	if (Token == "@12") return 12.0;
	if (Token == "@15") return 15.0;
	if (Token == "@20") return 20.0;
	if (Token == "@25") return 25.0;
	if (Token == "@30") return 30.0;
	if (Token == "@40") return 40.0;
	if (Token == "@60") return 60.0;
	return -1.0;
}

// The command of a step "@12 hol.Units.Where 0" without its delay token ("hol.Units.Where 0"); the text itself when it is not a delayed step.
FString ProofStepCommand(const FString& Step)
{
	TArray<FString> Parts;
	Step.ParseIntoArray(Parts, " ");
	if (Parts.Num() < 2 || ProofStepDelay(Parts[0]) < 0.0)
		return Step;
	FString Result = Parts[1];
	for (int Index = 2; Index < Parts.Num(); Index++)
		Result = Result + " " + Parts[Index];
	return Result;
}

// The delay of a step (0 for an immediate one).
float ProofStepSeconds(const FString& Step)
{
	TArray<FString> Parts;
	Step.ParseIntoArray(Parts, " ");
	if (Parts.Num() < 2)
		return 0.0;
	const float Seconds = ProofStepDelay(Parts[0]);
	if (Seconds < 0.0)
		return 0.0;
	return Seconds;
}
} // namespace HOLRpc

class AHOLRpcPlayer : AHOLScriptRpcPlayerActor
{
	default bReplicates = true;
	default bAlwaysRelevant = true;

	bool bProbed = false;

	// GALADRIEL-1435b, server only: the end (ms of the game clock) of each Necromancer's curse cool-down, by unit id (HOLNecroCurse::Decide).
	TMap<int, int> CurseCooldownEndMs;
	// GALADRIEL-1108 (D1036): the casts whose marks still follow the cursed enemies (HOLNecroCurse::TickVisual), ticked by the server below.
	TArray<FHOLCurseVisual> CurseVisuals;
	// CELEBORN-1530: the casts whose life drain still runs (HOLNecroDrain::Tick), ticked by the server below.
	TArray<FHOLNecroDrain> NecroDrains;
	// CELEBORN-2150 (D1089), server only: the announced Great Harvest casts waiting for their impact (HOLGreatHarvest::TickStrikes), ticked below.
	TArray<FHOLGreatHarvestStrike> GreatHarvestStrikes;
	// CELEBORN-2047: the Moisson stacks of each Damned Lord (HOLHarvestCast), server only.
	TArray<FHOLHarvestLord> HarvestLords;
	// CELEBORN-2150b, server only: the end (ms of the game clock) of each Damned Lord's Great Harvest cool-down, by unit id (HOLGreatHarvest::Decide).
	TMap<int, int> GreatHarvestCooldownEndMs;

	// Client, owner only: the proof's trigger (hol.Rpc.DiplomacyTarget >= 0), once.
	float ProofClock = 0.0;
	bool bRouteProved = false;
	// PT5 (D1118), client, owner only: hol.Survey.TestValue's answer sent once, 3 s after this actor arrived.
	bool bSurveyTestSent = false;
	float SurveyTestClock = 0.0;

	// D848: the delayed steps of the proof ("@<seconds> <command>", seconds after the shot): the commands, their due time on DeferredClock, and whether each one was run.
	TArray<FString> DeferredCommands;
	TArray<float> DeferredTimes;
	TArray<bool> DeferredDone;
	float DeferredClock = 0.0;

	UFUNCTION(BlueprintOverride)
	void Tick(float DeltaSeconds)
	{
		// GLORFINDEL-1124e (D900): a Sacred Light cast waits for its hero (HOLFactionPowerServer::PendingCasts); the server ticks it.
		if (HasAuthority())
		{
			HOLFactionPowerServer::TickPendingCasts();
			TickPendingCurses();
			TickGreatHarvest();
			HOLHarvestCast::Tick(HarvestLords, Gameplay::GetTimeSeconds());
				TickCurseVisuals();
				TickNecroDrains();
			TickPendingRaises();
			// D963: the server detects a crusade whose announced target was taken or destroyed and pays the slot (HOLCrusadeOutcome::TickOutcomes).
			HOLCrusadeOutcome::TickOutcomes();
			// D911: a refusal found on arrival is told to the player of this actor (the Honor was short).
			const int NoticeRefusal = HOLFactionPowerServer::TakeNotice(HOLRpcBridge::GetSenderSlot(this));
			if (NoticeRefusal != 0)
			{
				ClientPowerRefused(NoticeRefusal);
			}
		}
		if (bRouteProved && DeferredCommands.Num() > 0 && !HasAuthority())
		{
			APlayerController DeferredController = Cast<APlayerController>(GetOwner());
			if (DeferredController != nullptr && DeferredController.IsLocalController())
			{
				DeferredClock += DeltaSeconds;
				for (int Slot = 0; Slot < DeferredCommands.Num(); Slot++)
				{
					if (!DeferredDone[Slot] && DeferredClock >= DeferredTimes[Slot])
					{
						DeferredDone[Slot] = true;
						const FString DueCommand = DeferredCommands[Slot];
						Log(n"LogHOLMatch", f"RpcRoute: the client runs '{DueCommand}' (delayed {DeferredTimes[Slot]} s)");
						System::ExecuteConsoleCommand(DueCommand, DeferredController);
					}
				}
			}
		}
		// Proof of the C++ -> script routes (Tools\Scenarios\rpc_routes_run.ps1): hol.Rpc.ProofRoute bits: 1 duel challenge, 2 pause, 4 spec cancel, 8 hero return, 16 cheat resources, 32 to 512 below, 1024 vision, 2048 hero ability, 4096 rage, 8192 watch unit (both select an idle worker by hol.Select.NextIdle: no screen projection needed), 16384 surrender (last), fired ONCE 4 s after the owner's first tick.
		if (!HasAuthority() && !bRouteProved && (CVar_RpcProofRoute.GetInt() > 0 || CVar_RpcProofCheats.GetInt() > 0))
		{
			APlayerController RouteController = Cast<APlayerController>(GetOwner());
			if (RouteController != nullptr && RouteController.IsLocalController())
			{
				ProofClock += DeltaSeconds;
				if (ProofClock >= 4.0)
				{
					bRouteProved = true;
					const int Routes = CVar_RpcProofRoute.GetInt();
					TArray<FString> Commands;
					if ((Routes & 1) != 0)
						Commands.Add("hol.Duel.Challenge 1");
					if ((Routes & 2) != 0)
						Commands.Add("hol.Match.Pause");
					if ((Routes & 4) != 0)
						Commands.Add("hol.Spec.Cancel");
					if ((Routes & 8) != 0)
						Commands.Add("hol.Hero.Return");
					if ((Routes & 16) != 0)
						Commands.Add("hol.Cheat.Resources 100");
					// ELROND-1118b: P1 bits 32 hero talent (the C++ interface call RequestHeroTalent), 64 duel answer, 128 stance toward slot 1 (the interface call HOLRpc::RequestStance), 256 queue then cancel production (selects the main centre), 512 stance toward slot 1 by the console command hol.Diplomacy.Stance; P2: hol.Rpc.ProofCheats.
AHOLPlayerController RouteTalent = Cast<AHOLPlayerController>(RouteController);
if ((Routes & 32) != 0 && RouteTalent != nullptr)
{
	Log(n"LogHOLMatch", f"RpcRoute: the client runs 'RequestHeroTalent 0'");
	RouteTalent.RequestHeroTalent(0);
}
if ((Routes & 64) != 0)
	Commands.Add("hol.Duel.Accept");
if ((Routes & 128) != 0 && RouteTalent != nullptr)
{
	// The interface's script call HOLRpc::RequestStance takes the script route directly; bit 512 below proves the console command's route (C++ RequestStance -> script actor, lot D).
	Log(n"LogHOLMatch", f"RpcRoute: the client runs 'HOLRpc::RequestStance 1 ally'");
	HOLRpc::RequestStance(RouteTalent, 1, 2);
}
if ((Routes & 512) != 0)
{
	// The loop below logs "RpcRoute: the client runs 'hol.Diplomacy.Stance 1 ally'" then runs the command: the C++ RequestStance now goes through the script actor's ServerDiplomacyStance (proof of the trap, D845 lot D).
	Commands.Add("hol.Diplomacy.Stance 1 ally");
}
if ((Routes & 256) != 0)
{
	Commands.Add("hol.Prod.Queue Peasant");
	Commands.Add("hol.Prod.Cancel 0");
}
// Lot E (D847): 1024 the vision share by the console command (C++ RequestShareVision -> script actor ServerDiplomacyVision), 2048 the hero ability CloseRanks (ServerHeroAbility), 4096 select an own unit then the rage (hol.Hero.Rage, C++ console command: ServerCastRage), 8192 select an own unit alone (BroadcastSelection -> ServerWatchUnit).
if ((Routes & 1024) != 0)
	Commands.Add("hol.Diplomacy.Vision 1 1");
if ((Routes & 2048) != 0)
	Commands.Add("hol.Hero.Cast CloseRanks");
if ((Routes & 4096) != 0)
{
	Commands.Add("hol.Select.NextIdle");
	Commands.Add("hol.Hero.Rage");
}
if ((Routes & 8192) != 0)
	Commands.Add("hol.Select.NextIdle");
const int Cheats = CVar_RpcProofCheats.GetInt();
if ((Cheats & 1) != 0)
	Commands.Add("hol.Cheat.FastBuild 1");
if ((Cheats & 2) != 0)
	Commands.Add("hol.Cheat.Population 5");
if ((Cheats & 4) != 0)
	Commands.Add("hol.Cheat.Technology MeleeAttackI");
if ((Cheats & 8) != 0)
	Commands.Add("hol.Cheat.Tier 1");
if ((Cheats & 16) != 0)
	Commands.Add("hol.Cheat.UnitSpeed 1");
if ((Cheats & 32) != 0)
	Commands.Add("hol.Cheat.GatherSpeed 1");
if ((Cheats & 64) != 0)
	Commands.Add("hol.Cheat.Wound 50");
if ((Cheats & 128) != 0)
	Commands.Add("hol.Cheat.DamageNear 1 0 0");
if ((Cheats & 256) != 0)
	Commands.Add("hol.Cheat.SpawnBuilding Barracks 0 3000 0");
if ((Cheats & 512) != 0)
	Commands.Add("hol.Victory.Defeat 7");
if ((Cheats & 1024) != 0)
	Commands.Add("hol.Victory.FallForum 7");
if ((Cheats & 2048) != 0)
	Commands.Add("hol.Victory.SkipRuin 7");
if ((Cheats & 4096) != 0)
	Commands.Add("hol.Victory.HoldPresence 7 off");
// D848, the 16 L2 orders (CARTE-L2-PREUVES-1118.md), one bit each (bit 1073741824 is the last that fits the cvar's 31 bits). A step "@<seconds> <command>" runs that many seconds after the shot (the Tick above); the end reports are "@12 hol.Units.Where 0" and "@12 hol.Build.Report".
// P1 moves: 32768 Move, 65536 AttackMove, 131072 MoveInLine, 262144 Stop. The hol.Units.* commands need no selection (all the local player's units known here).
if ((Routes & 32768) != 0)
	Commands.Add("hol.Units.OrderNear 1500 0");
if ((Routes & 65536) != 0)
	Commands.Add("hol.Units.AttackMove -13300 0"); // absolute point 1500 cm in front of the main centre (-14800, 0): the old (1500, 0) was 16000 cm away, units still walking at +12 s
if ((Routes & 131072) != 0)
	Commands.Add("hol.Units.OrderLine -13300 -300 -13300 300"); // a 600 cm line close to the base (the old far line was still in transit at +12 s)
if ((Routes & 262144) != 0)
{
	Commands.Add("hol.Select.Own");
	Commands.Add("hol.Units.OrderNear 3000 0");
	Commands.Add("hol.Select.Stop");
}
// P2 combat: 524288 AttackUnit (the first unit of slot 1: ProofSpawn bit 4), 1048576 AttackBuilding, 2097152 HealUnit (ProofSpawn bit 1: the Monk), 4194304 ToggleDeploy (ProofSpawn bit 2 with hol.Siege.Deployable 1; cell 6 = HOLCommandGrid DeployCell).
if ((Routes & 524288) != 0)
{
	Commands.Add("hol.Select.Own");
	Commands.Add("hol.Select.Attack slot=1");
}
if ((Routes & 1048576) != 0)
{
	// The enemy main centre is ~30000 cm away (x 15200): speed x5 so the units arrive and strike within the report at +20 s.
	Commands.Add("hol.Cheat.UnitSpeed 5");
	Commands.Add("hol.Units.AttackBuilding");
	Commands.Add("@20 hol.Units.Where 0");
}
if ((Routes & 2097152) != 0)
{
	Commands.Add("hol.Cheat.Wound 50");
	Commands.Add("hol.Select.Own");
	Commands.Add("hol.Select.Heal slot=0");
}
if ((Routes & 4194304) != 0)
{
	Commands.Add("hol.Select.Type Mangonel");
	Commands.Add("hol.Select.OrderCell 6");
}
// P3 resources: 8388608 Gather, 16777216 DropOff (gather, then the drop-off at +25 s), 33554432 BuildUnits (a site first, then the units sent on it), 67108864 PlaceBuilding.
if ((Routes & 8388608) != 0)
{
	Commands.Add("hol.Cheat.GatherSpeed 5");
	Commands.Add("hol.Units.GatherOrder");
	Commands.Add("@30 hol.Units.Where 0");
	Commands.Add("@30 hol.Build.Report");
	Commands.Add("@60 hol.Build.Report");
}
if ((Routes & 16777216) != 0)
{
	Commands.Add("hol.Cheat.GatherSpeed 5");
	Commands.Add("hol.Units.GatherOrder");
	Commands.Add("@25 hol.Units.DropOff");
	Commands.Add("@40 hol.Units.Where 0");
	Commands.Add("@40 hol.Build.Report");
}
if ((Routes & 33554432) != 0)
{
	// The site first (no builder), replicated, THEN the units sent on it (@4). (-14800, 1500): ground between the LumberCamp (-14800, -1200) and the Mill (-14000, 2000); (-14000, 0) was "on a building".
	Commands.Add("hol.Cheat.Resources 100");
	Commands.Add("hol.Build.PlaceNear House 0 1500");
	Commands.Add("@4 hol.Select.Own");
	Commands.Add("@4 hol.Units.Build");
	Commands.Add("@12 hol.Build.Report");
	Commands.Add("@30 hol.Build.Report");
}
if ((Routes & 67108864) != 0)
{
	Commands.Add("hol.Cheat.Resources 100");
	Commands.Add("hol.Select.Own");
	Commands.Add("hol.Build.PlaceNear House -1500 0"); // a spot of its own (BuildUnits uses 0 1500)
}
// P4 buildings: 134217728 CancelBuilding (a site, selected by hol.Prod.Queue Peasant House: to be confirmed), 268435456 SetRallyPoint (the point, then the site), 536870912 Garrison (a Barracks from the client, then the garrison), 1073741824 UngarrisonAll (Garrison, then out at +25 s).
if ((Routes & 134217728) != 0)
{
	Commands.Add("hol.Cheat.Resources 100");
	Commands.Add("hol.Select.Own");
	Commands.Add("hol.Build.PlaceNear House 1500 -1800");
	// Real run 2026-11-18: no "Cancel request" line. hol.Prod.Queue Peasant House DID select a foundation ("Selection: House of slot 0 (own), foundation") but the "@4 hol.Select.Own" of the BuildUnits / Garrison bits ran before the cancel and replaced it by 6 units. The select and the cancel now run in the SAME step (@5), after the other bits' "@3" (rally site) and "@4" (Select.Own, Units.Build) steps.
	Commands.Add("@6 hol.Prod.Queue Peasant House"); // @6: the delay table of ProofStepSeconds has no 5 (an unknown delay ran the step raw, "Command not recognized")
	Commands.Add("@6 hol.Build.CancelSelected");
}
if ((Routes & 268435456) != 0)
{
	Commands.Add("hol.Prod.Rally 800 0");
	Commands.Add("hol.Cheat.Resources 100");
	Commands.Add("hol.Select.Own");
	Commands.Add("hol.Build.PlaceNear House 3000 0");
	Commands.Add("@3 hol.Prod.RallySite");
}
if ((Routes & (536870912 + 1073741824)) != 0)
{
	Commands.Add("hol.Cheat.SpawnBuilding Barracks 0 600 0");
	Commands.Add("@4 hol.Select.Own");
	Commands.Add("@4 hol.Units.Garrison");
	Commands.Add("@15 hol.Units.Where 0");
	Commands.Add("@15 hol.Build.Report");
}
if ((Routes & 1073741824) != 0)
{
	Commands.Add("@25 hol.Units.UngarrisonAll");
	Commands.Add("@30 hol.Units.Where 0");
}
// The end reports of the single-step bits (the effect is read on this client: the units are replicated here): the positions, the stock, the buildings and their progress.
if ((Routes & (32768 + 65536 + 131072 + 262144 + 524288 + 1048576 + 2097152 + 4194304)) != 0)
	Commands.Add("@12 hol.Units.Where 0");
if ((Routes & (33554432 + 67108864 + 134217728 + 268435456)) != 0)
	Commands.Add("@12 hol.Build.Report");
// Lot E P3: 16384 the surrender of the owner (hol.Victory.Surrender -> C++ RequestSurrender -> script ServerSurrender); LAST, the player is defeated after it: with delayed steps it is itself delayed past the last one (@60).
float LastDelay = 0.0;
for (FString Step : Commands)
{
	const float StepDelay = HOLRpc::ProofStepSeconds(Step);
	if (StepDelay > LastDelay)
		LastDelay = StepDelay;
}
if ((Routes & 16384) != 0)
{
	if (LastDelay > 0.0)
		Commands.Add("@60 hol.Victory.Surrender");
	else
		Commands.Add("hol.Victory.Surrender");
}
for (FString Command : Commands)
{
	const float Delay = HOLRpc::ProofStepSeconds(Command);
	if (Delay > 0.0)
	{
		DeferredCommands.Add(HOLRpc::ProofStepCommand(Command));
		DeferredTimes.Add(Delay);
		DeferredDone.Add(false);
		Log(n"LogHOLMatch", f"RpcRoute: the client will run '{Command}' after {Delay} s");
	}
	else
	{
		Log(n"LogHOLMatch", f"RpcRoute: the client runs '{Command}'");
		System::ExecuteConsoleCommand(Command, RouteController);
	}
}
				}
			}
		}
		if (!bSurveyTestSent && !HasAuthority() && HOLSurveyServer::TestValue() != 0)
		{
			APlayerController SurveyController = Cast<APlayerController>(GetOwner());
			if (SurveyController != nullptr && SurveyController.IsLocalController())
			{
				SurveyTestClock += DeltaSeconds;
				if (SurveyTestClock >= 3.0)
				{
					bSurveyTestSent = true;
					HOLSurveySend::SendTestAnswer(this, HOLSurveyServer::TestValue());
				}
			}
		}
		if (HasAuthority() || bProbed || CVar_RpcDiplomacyTarget.GetInt() < 0)
			return;
		APlayerController Controller = Cast<APlayerController>(GetOwner());
		if (Controller == nullptr || !Controller.IsLocalController())
			return;
		bProbed = true;
		Log(n"LogHOLMatch", f"RpcDiplomacy: the client calls ServerDiplomacyStance(target {CVar_RpcDiplomacyTarget.GetInt()}, stance {CVar_RpcDiplomacyStance.GetInt()})");
		ServerDiplomacyStance(CVar_RpcDiplomacyTarget.GetInt(), CVar_RpcDiplomacyStance.GetInt());
	}

	UFUNCTION(Server)
	void ServerDiplomacyStance(int TargetSlot, int Stance)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcDiplomacy: received by the server: sender slot {Slot} stance {Stance} toward slot {TargetSlot}");
		const int Refusal = HOLRpc::StanceRefusal(Slot, TargetSlot, Stance);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcDiplomacy: refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		if (HOLRpcBridge::QueueDiplomacyOrder(this, 0, TargetSlot, Stance))
			Log(n"LogHOLMatch", f"Diplomacy order: slot {Slot} stance {Stance} toward slot {TargetSlot} queued");
	}

	// Vision share (D847 Q2 = B; lot E: the only entry, no C++ RPC left). The bridge queues the order as Kind 1 (Vision); HOLDiplomacy checks the pair and the mode at the next step.
	UFUNCTION(Server)
	void ServerDiplomacyVision(int TargetSlot, bool bShare)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Shared = bShare ? 1 : 0;
		Log(n"LogHOLMatch", f"RpcDiplomacy: vision received by the server: sender slot {Slot} vision {Shared} toward slot {TargetSlot}");
		const int Refusal = HOLRpc::VisionRefusal(Slot, TargetSlot);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcDiplomacy: vision refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		if (HOLRpcBridge::QueueDiplomacyOrder(this, 1, TargetSlot, Shared))
			Log(n"LogHOLMatch", f"Diplomacy order: slot {Slot} vision {Shared} toward slot {TargetSlot} queued");
	}

	// PT5 (D725, D1118): one player's end-of-match survey (13 answers -1 / 0 / 1..5, a note of 280 characters at most). The slot comes from the owner (D288: a
	// spectator has none and is refused), the name from its player state; HOLSurveyServer::Submit checks, writes Saved/Surveys/<MatchId>.json and tells the manager.
	UFUNCTION(Server)
	void ServerSubmitSurvey(TArray<int> Answers, FString Note)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		APlayerController SurveyOwner = Cast<APlayerController>(GetOwner());
		const FString SurveyName = (SurveyOwner != nullptr && SurveyOwner.PlayerState != nullptr) ? SurveyOwner.PlayerState.GetPlayerName() : "";
		Log(n"LogHOLMatch", f"Survey: received by the server from slot {Slot} '{SurveyName}'");
		HOLSurveyServer::Submit(this, Slot, SurveyName, Answers, Note);
	}

	// ---- T3 (SAURON-1117m) Duel lot (D845: the only entry of ServerDuelChallenge / ServerDuelAnswer, no C++ RPC left, no cvar). The slot comes from the owner (D288).
	// The last call, UHOLCommandSubsystem::IssueDuelOrder(Slot, EHOLDuelOrderKind::Challenge, TargetSlot), goes through HOLRpcBridge::QueueDuelOrder(this, Kind, OtherSlot) (HALDIR-1117n, C++ NOT COMPILED).
	UFUNCTION(Server)
	void ServerDuelChallenge(int TargetSlot)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::DuelChallengeRefusal(Slot, TargetSlot);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcDuel: challenge refused ({Refusal}) for sender slot {Slot} toward slot {TargetSlot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcDuel: received by the server: slot {Slot} challenge at slot {TargetSlot}");
		// The bridge queues the order and logs the C++ line "Duel order: slot N challenge at slot M queued".
		HOLRpcBridge::QueueDuelOrder(this, HOLRpc::DuelKindChallenge(), TargetSlot);
	}

	// Duel answer (kind Accept / Refuse, no other slot): same bridge call as the challenge.
	UFUNCTION(Server)
	void ServerDuelAnswer(bool bAccept)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		if (HOLRpc::DuelAnswerRefusal(Slot) != 0)
		{
			Log(n"LogHOLMatch", f"RpcDuel: answer refused for sender slot {Slot}");
			return;
		}
		const FString Answer = bAccept ? "accept" : "refuse";
		Log(n"LogHOLMatch", f"RpcDuel: received by the server: slot {Slot} {Answer}");
		HOLRpcBridge::QueueDuelOrder(this, HOLRpc::DuelAnswerKind(bAccept), -1);
	}

	// ---- SAURON-0953a Trapper (D159): the player's pose of a trap at (X, Y) in cm. The slot comes from the owner (D288), never from the client. The cap per Trapper and
	// the "off" (0) are HOLTrap::TryPlace's, asked by UHOLTrapProcessor at the next step (HOLTrap::PlaceTrap, UHOLTrapLibrary in C++, queues). The trap is a server entity, never sent to the
	// adversary (hidden); detection by scouts (D159) is another lot.
	UFUNCTION(Server)
	void ServerPlaceTrap(float X, float Y)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		if (Slot < 0 || Slot >= HOLRpcSlots)
		{
			Log(n"LogHOLMatch", f"RpcTrap: pose refused for sender slot {Slot}");
			return;
		}
		const bool bQueued = HOLTrap::PlaceTrap(Slot, float32(X), float32(Y));
		Log(n"LogHOLMatch", f"RpcTrap: slot {Slot} pose at {X} {Y} queued {bQueued}");
	}

	// ---- SAURON-0932a Crusade: the call of the Templar crusade (rassemblement, D96), the player's command (grid button / key to come, see the journal). The slot comes from the owner (D288).
	// One door, UHOLCrusadeSubsystem::CallMainForSlot (C++ binding, NOT COMPILED: needs the C++ lot): the cooldown gate and the size are its and the board's; the call gives no gold and no glory (D963).
	// The faction check (Templars only, SAURON-0932b) is HOLRpc::CrusadeCallFactionRefusal; the target (D88: the nearest citadel's rally, D96) is still to write (journal).
	// SAURON-1435a (D88): bHasTarget + Target = the announced target (hol.Crusade.Request <X> <Y>); once the call is made it is kept (SetCallTarget) and the rally
	// (D96: the standing citadel nearest to it, else the main centre) is chosen by the one native ChooseRallyForSlot from HOLCrusadeCounts::LiveCitadelPoints.
	UFUNCTION(Server)
	void ServerCrusadeCall(bool bHasTarget, FVector_NetQuantize Target)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::CrusadeCallRefusal(Slot);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCrusade: call refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		if (State == nullptr)
		{
			Log(n"LogHOLMatch", f"RpcCrusade: slot {Slot} call not made (no game state)");
			return;
		}
		const int FactionRefusal = HOLRpc::CrusadeCallFactionRefusal(State.GetSlotFaction(Slot));
		if (FactionRefusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCrusade: call refused ({FactionRefusal}) for slot {Slot}: not a Templar seat");
			return;
		}
		if (bHasTarget)
		{
			// ARWEN-2230 (D1033): the server owns "an enemy building, never the ground": the buildings of the other slots and the sender's stance toward each.
			TArray<FHOLAIBuilding> Others;
			TArray<int> Stances;
			for (int Other = 0; Other < HOLRpcSlots; Other++)
			{
				Stances.Add(Other == Slot ? HOLDiplomacyRead::GetStanceAlly() : HOLDiplomacyRead::GetStance(Slot, Other));
				if (Other == Slot)
					continue;
				const FHOLAISummary OtherSummary = HOLAISummary::ReadAISummary(Other);
				for (int Index = 0; Index < OtherSummary.Buildings.Num(); Index++)
					Others.Add(OtherSummary.Buildings[Index]);
			}
			const int TargetRefusal = HOLRpc::CrusadeTargetRefusal(bHasTarget, FVector(Target.X, Target.Y, Target.Z), Slot, Others, Stances);
			if (TargetRefusal != 0)
			{
				Log(n"LogHOLMatch", f"RpcCrusade: call refused ({TargetRefusal}) for slot {Slot}: target {Target.X} {Target.Y} is not inside an enemy building");
				return;
			}
		}
		UHOLCrusadeSubsystem Crusade = UHOLCrusadeSubsystem::Get();
		if (Crusade == nullptr)
		{
			Log(n"LogHOLMatch", f"RpcCrusade: slot {Slot} call not made (no crusade subsystem)");
			return;
		}
		int Troops = 0;
		const bool bMade = Crusade.CallMainForSlot(Slot, HOLRpc::CrusadeMainCooldownSeconds(), Troops);
		Log(n"LogHOLMatch", f"RpcCrusade: slot {Slot} call made {bMade} troops {Troops}");
		if (bMade)
		{
			HOLRpc::NoteCrusadeCall(State, Slot, int(Gameplay::GetTimeSeconds() * 1000.0), HOLRpc::CrusadeMainCooldownSeconds());
			if (bHasTarget)
			{
				// FVector_NetQuantize does not convert to FVector in script (after_commit 15:08: no matching signature for SetCallTarget).
				Crusade.SetCallTarget(Slot, FVector(Target.X, Target.Y, Target.Z));
			}
			const FHOLAISummary Summary = HOLAISummary::ReadAISummary(Slot);
			const TArray<FVector> Citadels = HOLCrusadeCounts::LiveCitadelPoints(Summary, Slot);
			if (bHasTarget)
			{
				FVector Rally;
				bool bCitadel = false;
				if (Crusade.ChooseRallyForSlot(Slot, Citadels, Summary.CentreLocation, Rally, bCitadel))
					Log(n"LogHOLMatch", f"RpcCrusade: slot {Slot} target {Target.X} {Target.Y} rally {Rally.X} {Rally.Y} citadel {bCitadel}");
			}
			// ELROND-1106 (D96): the crusaders are BORN at the rally (outside the population) and march to the target.
			// ELROND-1351: by contingent, the list the rule composes from the lanes chosen (armed pilgrims + the tier 1 lane unit).
				const TArray<FHOLCrusadeContingent> Contingents = HOLCrusadeContingents::Compose(HOLSpecializationRead::GetChosenOptionForSlot(Slot, 1),
									HOLSpecializationRead::GetChosenOptionForSlot(Slot, 2), HOLSpecializationRead::GetChosenOptionForSlot(Slot, 3), Troops);
				TArray<FName> ContingentTypes;
				TArray<int> ContingentCounts;
				for (int Index = 0; Index < Contingents.Num(); Index++)
				{
					ContingentTypes.Add(Contingents[Index].TypeName);
					ContingentCounts.Add(Contingents[Index].Count);
				}
				const int VeteranLevel = HOLCrusadeRules::VeteranLevel(Crusade.GetVeteransForSlot(Slot), CVar_CrusadeVeteranHealthPercent.GetInt());
				const int Born = Crusade.BirthContingentsAtLevel(Slot, ContingentTypes, ContingentCounts, Citadels, Summary.CentreLocation, VeteranLevel);
			Log(n"LogHOLMatch", f"RpcCrusade: slot {Slot} {Born} crusaders asked at the rally");
		}
	}

	// ---- T3 Match lot. ServerRequestPause / ServerRequestResume / ServerSurrender have no guard and no C++ RPC left (D845, lots B and E).
	// The end calls go through HOLRpcBridge::RequestPause(this) / RequestResume(this) / Surrender(this) (owner's state, GetServerWorldTimeSeconds, EHOLDefeatReason::Surrender; HALDIR-1117n, C++ NOT COMPILED);
	// AHOLGameState logs its own "Pause: ..." refusals and the bridge keeps the line "Victory: surrender of slot N refused".
	UFUNCTION(Server)
	void ServerRequestPause()
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		if (HOLRpc::MatchRefusal(Slot) != 0)
		{
			Log(n"LogHOLMatch", f"RpcMatch: pause refused for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcMatch: received by the server: slot {Slot} asks the pause");
		HOLRpcBridge::RequestPause(this);
	}

	UFUNCTION(Server)
	void ServerRequestResume()
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		if (HOLRpc::MatchRefusal(Slot) != 0)
		{
			Log(n"LogHOLMatch", f"RpcMatch: resume refused for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcMatch: received by the server: slot {Slot} asks the resume");
		HOLRpcBridge::RequestResume(this);
	}

	UFUNCTION(Server)
	void ServerSurrender()
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		if (HOLRpc::MatchRefusal(Slot) != 0)
		{
			Log(n"LogHOLMatch", f"Victory: surrender of slot {Slot} refused");
			return;
		}
		Log(n"LogHOLMatch", f"RpcMatch: received by the server: slot {Slot} surrenders");
		HOLRpcBridge::Surrender(this); // logs "Victory: surrender of slot N refused" itself when the game state refuses
	}

	// ---- T4 lot L1 (HALDIR-1117o). Specialization lot (D845: the only entry, no C++ RPC left, no cvar). The bridge calls AHOLPlayerController::DoStartSpecialization
	// / DoCancelSpecialization (the board's answer and the "Specialization: slot N ..." journal are the C++ ones).
	UFUNCTION(Server)
	void ServerStartSpecialization(int Tier, int Option)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		if (HOLRpc::SeatRefusal(Slot) != 0)
		{
			Log(n"LogHOLMatch", f"RpcSpec: start refused for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcSpec: received by the server: slot {Slot} starts tier {Tier} option {Option}");
		HOLRpcBridge::StartSpecialization(this, Tier, Option);
	}

	UFUNCTION(Server)
	void ServerCancelSpecialization()
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		if (HOLRpc::SeatRefusal(Slot) != 0)
		{
			Log(n"LogHOLMatch", f"RpcSpec: cancel refused for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcSpec: received by the server: slot {Slot} cancels");
		HOLRpcBridge::CancelSpecialization(this);
	}

	// ---- T4 lot L1 Hero lot. ServerReturnHero, ServerHeroTalent, ServerHeroAbility, ServerCastRage and ServerWatchUnit have no guard and no C++ RPC left (D845, lots B, D and E: the bridge calls the C++ DoReturnHero / DoHeroTalent / DoHeroAbility / DoCastRage / DoWatchUnit). Journals: "Hero return order ...", "Hero talent order ...", "Hero ability order ...",
	// "Rage order ..."; the acceptance lines "RpcHero: ability / rage / watch received by the server" prove the route. The C++ interface routes reach all five through the script actor.
	UFUNCTION(Server)
	void ServerReturnHero()
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		if (HOLRpc::SeatRefusal(Slot) != 0)
		{
			Log(n"LogHOLMatch", f"RpcHero: return refused for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcHero: return received by the server: slot {Slot}");
		HOLRpcBridge::ReturnHero(this);
	}

	UFUNCTION(Server)
	void ServerHeroTalent(int Family)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		if (HOLRpc::SeatRefusal(Slot) != 0)
		{
			Log(n"LogHOLMatch", f"RpcHero: talent refused for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcHero: talent received by the server: slot {Slot} family {Family}");
		HOLRpcBridge::HeroTalent(this, Family);
	}

	UFUNCTION(Server)
	void ServerHeroAbility(EHOLHeroAbility Ability, FVector_NetQuantize Location)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::HeroAbilityRefusal(Slot, Ability);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcHero: ability refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcHero: ability received by the server: slot {Slot}");
		HOLRpcBridge::HeroAbility(this, Ability, Location.X, Location.Y, Location.Z);
	}

	UFUNCTION(Server)
	void ServerCastRage(TArray<uint32> UnitIds)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::RageRefusal(Slot, UnitIds.Num());
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcHero: rage refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcHero: rage received by the server: slot {Slot} units {UnitIds.Num()}");
		TArray<int> Ids;
		for (int i = 0; i < UnitIds.Num(); i++)
			Ids.Add(int(UnitIds[i]));
		HOLRpcBridge::CastRage(this, Ids);
	}

	UFUNCTION(Server)
	void ServerWatchUnit(uint32 UnitId)
	{
		// The C++ DoWatchUnit only stores the id and sends the load of the player's OWN unit (D288 checked in SendWatchedLoad): no slot refusal here, as before; the slot is only read for the journal.
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcHero: watch received by the server: slot {Slot} unit {int(UnitId)}");
		HOLRpcBridge::WatchUnit(this, int(UnitId));
	}

	// ---- CHEATS A (ELROND-1117q): L4 group A, no guard and no C++ RPC left (D845, lots C and D). Each Server RPC refuses unless the cheats are active (R3.5: HOLRpcBridge::CheatRefused, which logs the
	// C++ line "Cheat refused: ...") and the sender has a seat (D288), then the bridge calls the C++ Do<X> (stock, cvars, tier, cap, journal: one source). FHOLResources travels as 4 ints.
	UFUNCTION(Server)
	void ServerCheatResources(int Food, int Wood, int Stone, int Gold)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::CheatRefusal(!HOLRpcBridge::CheatRefused(this, "resources"), Slot);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: resources refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: resources received by the server: slot {Slot} food {Food}");
		HOLRpcBridge::CheatResources(this, Food, Wood, Stone, Gold);
	}

	UFUNCTION(Server)
	void ServerCheatFastBuild(bool bOn)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::CheatRefusal(!HOLRpcBridge::CheatRefused(this, "fast build"), Slot);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: fast build refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: fast build received by the server: slot {Slot}");
		HOLRpcBridge::CheatFastBuild(this, bOn);
	}

	UFUNCTION(Server)
	void ServerCheatPopulation(int Places)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::CheatRefusal(!HOLRpcBridge::CheatRefused(this, "population"), Slot);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: population refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: population received by the server: slot {Slot}");
		HOLRpcBridge::CheatPopulation(this, Places);
	}

	UFUNCTION(Server)
	void ServerCheatTechnology(FName Technology)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::CheatTechnologyRefusal(!HOLRpcBridge::CheatRefused(this, "technology"), Slot, Technology);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: technology refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: technology received by the server: slot {Slot}");
		HOLRpcBridge::CheatTechnology(this, Technology);
	}

	UFUNCTION(Server)
	void ServerCheatTier(int Tier, int Slot)
	{
		const int Sender = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::CheatTierRefusal(!HOLRpcBridge::CheatRefused(this, "tier"), Sender, Slot);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: tier refused ({Refusal}) for sender slot {Sender}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: tier received by the server: sender slot {Sender}");
		HOLRpcBridge::CheatTier(this, Tier, Slot);
	}

	// hol.Cheat.Honor <Value> (CELEBORN-1120d): the Dawn's Honor gauge of the SENDER's slot, set to Value held between the floor and the cap (HOLHonorCheat::ServerApply: the faction is read from the
	// game state by the sender slot, the refusals are HOLRpc::CheatHonorRefusal). Cheats off = refused and logged by HOLRpcBridge::CheatRefused.
	UFUNCTION(Server)
	void ServerCheatHonor(int Value)
	{
		const int Sender = HOLRpcBridge::GetSenderSlot(this);
		TArray<AHOLGameState> States;
		GetAllActorsOfClass(States);
		AHOLGameState State = nullptr;
		if (States.Num() > 0)
			State = States[0];
		const int Result = HOLHonorCheat::ServerApply(State, !HOLRpcBridge::CheatRefused(this, "honor"), Sender, Value);
		if (Result < 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: honor refused ({-Result}) for sender slot {Sender}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: honor set to {Result} for sender slot {Sender}");
	}

	// FARAMIR-1120c (NOT COMPILED): the Dawn's Seal of Light put down from the server. The rule is HOLFactionPowerCast::Decide (faction,
	// book row, cool-down, range of the Monk's LightSeal row from the origin); on an accepted decision the Seal is started FIRST (a failed
	// start costs nothing), then the cool-down is written (D862: no Honor is paid, the gauge is not touched). The slot is the sender's (another slot is refused). Stand-ins to
	// replace (TYPES_A_EXPOSER): the cast origin is the hero banner location (no caster-position accessor), and NowMs is the world
	// clock (the zones keep their own ZoneClockMs, not exposed to script).
	UFUNCTION(Server)
	void ServerCastFactionPower(int Slot, int PowerIndex, FVector Point)
	{
		const int Sender = HOLRpcBridge::GetSenderSlot(this);
		if (Sender != Slot)
		{
			Log(n"LogHOLMatch", f"RpcPower: cast refused, sender slot {Sender} is not slot {Slot}");
			return;
		}
		// S4-a: the server part is shared with the AI brain (Script/Factions/HOLFactionPowerServer.as).
		HOLFactionPowerServer::TryCastPower(Slot, PowerIndex, Point);
	}

	// GALADRIEL-2230 (D1029 = A): the raises channeling (Necromancer id -> end of the channel in ms, place it began), ticked on the server.
	TMap<int, int> PendingRaiseEndMs;
	TMap<int, FVector> PendingRaiseSpot;

	// D1007: HOLRaiseOrder's pick over the Blood Altars that stand now (finished; read like the wall code reads the buildings): a body under an Altar of its seat stays raisable 112.5 s, not 75 s.
	int PickRaiseSequence(const TArray<FHOLUnitDeathRecord>& Deaths, const FVector& Place)
	{
		TArray<FIntPoint> Cells;
		TArray<FName> Types;
		TArray<int> Owners;
		TArray<AHOLBuilding> Buildings;
		TArray<bool> Finished;
		HOLConstructionRead::GetStandingBuildingCells(1, Cells, Types, Owners, Buildings, Finished);
		TArray<int> AltarSlots;
		TArray<FVector2D> AltarPlaces;
		for (int Each = 0; Each < Types.Num(); Each++)
		{
			if (Types[Each] != n"BloodAltar" || !Finished[Each])
				continue;
			const FVector At = Buildings[Each].GetActorLocation();
			AltarSlots.Add(Owners[Each]);
			AltarPlaces.Add(FVector2D(At.X, At.Y));
		}
		return HOLRaiseOrder::PickSequenceNearAltars(Deaths, Place, float(Gameplay::GetTimeSeconds()), AltarSlots, AltarPlaces);
	}

	// The raise order: a Necromancer of the sender's slot with a fresh body within 12 m starts the channel (3 s, 2.25 s with the Tower, HOLRaiseRules::ChannelMs).
	void StartRaise(int Slot, int UnitId)
	{
		int Owner = -1;
		FVector Place;
		if (!HOLUnitScript::GetUnitOwner(UnitId, Owner) || Owner != Slot || HOLUnitScript::GetUnitType(UnitId) != n"Necromancer" || !HOLUnitScript::GetUnitLocation(UnitId, Place))
		{
			Log(n"LogHOLMatch", f"RpcUnitAbility: raise refused for unit {UnitId}, slot {Slot} (not its Necromancer)");
			return;
		}
		int Running = 0;
		if (PendingRaiseEndMs.Find(UnitId, Running))
		{
			return;
		}
		TArray<FHOLUnitDeathRecord> Deaths;
		HOLUnitScript::GetRecentDeaths(Deaths);
		if (PickRaiseSequence(Deaths, Place) < 0)
		{
			Log(n"LogHOLMatch", f"RpcUnitAbility: raise refused for Necromancer {UnitId}: no body within range");
			return;
		}
		TArray<FName> RaiseDone;
		HOLAITechnology::ReadAITechnologiesDone(Slot, RaiseDone);
		const bool bRaiseTower = HOLNecroTower::IsResearched(RaiseDone);
		PendingRaiseEndMs.Add(UnitId, int(Gameplay::GetTimeSeconds() * 1000.0) + HOLRaiseRules::ChannelMs(bRaiseTower, false));
		PendingRaiseSpot.Add(UnitId, Place);
		Log(n"LogHOLMatch", f"RpcUnitAbility: Necromancer {UnitId} of slot {Slot} channels a raise");
	}

	// Server tick: a channel that ended raises the nearest body into a Skeleton (the body leaves the log); a Necromancer dead or walked away loses it.
	void TickPendingRaises()
	{
		if (PendingRaiseEndMs.Num() == 0)
			return;
		TArray<int> RaiseIds;
		PendingRaiseEndMs.GetKeys(RaiseIds);
		const int RaiseNowMs = int(Gameplay::GetTimeSeconds() * 1000.0);
		for (int Each = 0; Each < RaiseIds.Num(); Each++)
		{
			const int UnitId = RaiseIds[Each];
			int EndMs = 0;
			FVector Start;
			FVector Place;
			PendingRaiseEndMs.Find(UnitId, EndMs);
			PendingRaiseSpot.Find(UnitId, Start);
			if (!HOLUnitScript::GetUnitLocation(UnitId, Place) || HOLRaiseOrder::MovedAway(Start, Place))
			{
				PendingRaiseEndMs.Remove(UnitId);
				PendingRaiseSpot.Remove(UnitId);
				Log(n"LogHOLMatch", f"RpcUnitAbility: raise of Necromancer {UnitId} cancelled (dead or moved)");
				continue;
			}
			if (RaiseNowMs < EndMs)
				continue;
			PendingRaiseEndMs.Remove(UnitId);
			PendingRaiseSpot.Remove(UnitId);
			int Owner = -1;
			HOLUnitScript::GetUnitOwner(UnitId, Owner);
			TArray<FHOLUnitDeathRecord> Deaths;
			HOLUnitScript::GetRecentDeaths(Deaths);
			const int Sequence = PickRaiseSequence(Deaths, Place);
			if (Sequence < 0)
			{
				Log(n"LogHOLMatch", f"RpcUnitAbility: raise of Necromancer {UnitId} found no body at the end of the channel");
				continue;
			}
			if (HOLUnitScript::SpawnUnitFor(Owner, HOLRaiseOrder::SkeletonType(), HOLRaiseOrder::WhereOf(Deaths, Sequence)))
			{
				HOLUnitScript::TakeDeath(Sequence);
				Log(n"LogHOLMatch", f"RpcUnitAbility: Necromancer {UnitId} of slot {Owner} raised body {Sequence} into a Skeleton");
			}
		}
	}
	// GALADRIEL-1415 (D958): the curses waiting for their Necromancer to come into range (unit id -> aimed point, expiry), ticked on the server.
	TMap<int, FVector> PendingCursePoint;
	TMap<int, int> PendingCurseExpireMs;

	// A new order given to these units cancels their waiting curse (the cool-down was never started).
	void CancelPendingCurses(const TArray<uint32>& UnitIds)
	{
		for (int Each = 0; Each < UnitIds.Num(); Each++)
		{
			PendingCursePoint.Remove(int(UnitIds[Each]));
			PendingCurseExpireMs.Remove(int(UnitIds[Each]));
		}
	}

	// The cast itself (no walk): the cool-down is written only when it reached at least one enemy. bAimed: the zone is centred on Point, else on the Necromancer.
	void CastNecroCurseNow(int Slot, int UnitId, const FVector& Point, bool bAimed)
	{
		UHOLUnitSubsystem CurseUnits = HOLUnitAbilityRead::GetUnitSubsystemOf(this);
		const int CurseNowMs = int(Gameplay::GetTimeSeconds() * 1000.0);
		int CurseReadyMs = 0;
		CurseCooldownEndMs.Find(UnitId, CurseReadyMs);
		FHOLNecroCurseDecision CurseDecision = HOLNecroCurse::Decide(true, CurseReadyMs, CurseNowMs);
		if (CurseUnits == nullptr || !CurseDecision.bAccepted)
		{
			Log(n"LogHOLMatch", f"RpcUnitAbility: Necromancer curse refused for unit {UnitId}, slot {Slot} (cool-down or no world)");
			return;
		}
		TArray<FName> CurseDone;
		HOLAITechnology::ReadAITechnologiesDone(Slot, CurseDone);
		const bool bTower = HOLNecroTower::IsResearched(CurseDone);
		const int Cursed = bAimed ? HOLNecroCurse::CastCurseAt(CurseUnits, UnitId, Slot, bTower, Point) : HOLNecroCurse::CastCurse(CurseUnits, UnitId, Slot, bTower);
		if (Cursed <= 0)
		{
			Log(n"LogHOLMatch", f"RpcUnitAbility: Necromancer curse reached nobody (unit {UnitId}, slot {Slot}), no cool-down");
			return;
		}
		CurseCooldownEndMs.Add(UnitId, CurseDecision.NewCooldownEndMs);
		// D964 (GLORFINDEL-1720): the same cast also slows the walk of the enemies in the zone (one cast, one cool-down).
		HOLNecroCurse::LaySlowAfterCast(Slot, Cursed, UnitId, bAimed, Point);
		// D1036 (GLORFINDEL-1010): the ring on the ground + a mark over each cursed enemy, 8 s (placeholder look, the Seal's model).
		HOLNecroCurse::DrawCurseVisuals(UnitId, bAimed, Point);
		FVector VisualCentre = Point;
		if (bAimed || HOLUnitScript::GetUnitLocation(UnitId, VisualCentre))
		{
			CurseVisuals.Add(HOLNecroCurse::StartVisual(UnitId, VisualCentre, Gameplay::GetTimeSeconds(), double(HOLZoneEffect::GetNecroCurseSlowDurationMs()) / 1000.0));
		}
		// CELEBORN-1530 (Q-necro-drain-1445 = B, hol.Necro.DrainMode 1): the third effect, the life drain, every second of the zone's 8 s.
		if (HOLNecroDrain::IsOn() && (bAimed || HOLUnitScript::GetUnitLocation(UnitId, VisualCentre)))
		{
			NecroDrains.Add(HOLNecroDrain::Start(UnitId, VisualCentre, Gameplay::GetTimeSeconds(), double(HOLZoneEffect::GetNecroCurseSlowDurationMs()) / 1000.0));
		}
		HOLNecroCurse::NoteCast(Cast<AHOLGameState>(Gameplay::GetGameState()), Slot, CurseDecision.NewCooldownEndMs);
		Log(n"LogHOLMatch", f"RpcUnitAbility: Necromancer curse cast by the Necromancer {UnitId} of slot {Slot}: {Cursed} enemies cursed");
	}

	// Server tick (CELEBORN-1530): one second of the life drain for every cast still running; a finished cast is dropped.
	void TickNecroDrains()
	{
		const double Now = Gameplay::GetTimeSeconds();
		for (int i = NecroDrains.Num() - 1; i >= 0; --i)
		{
			if (HOLNecroDrain::Tick(NecroDrains[i], Now))
			{
				HOLNecroDrain::ApplyNow(NecroDrains[i]);
			}
			if (!NecroDrains[i].bActive)
			{
				NecroDrains.RemoveAt(i);
			}
		}
	}

	// CELEBORN-2150 (D1089), server only: the Damned Lord announces the Great Harvest at his place; the impact comes HOLGreatHarvest::DelaySeconds later (TickGreatHarvest).
	// Returns false when the Lord is gone. The kit cell that calls this (level 10 ultimate, D681 (2)) is not written yet.
	bool StartGreatHarvestNow(int LordUnitId)
	{
		const FHOLGreatHarvestStrike Strike = HOLGreatHarvestCast::Begin(LordUnitId, Gameplay::GetTimeSeconds());
		if (!Strike.Zone.bActive)
			return false;
		GreatHarvestStrikes.Add(Strike);
		return true;
	}

	// CELEBORN-2150b (D1089, D681 (2)), the kit's level 10 cell: the sender's Damned Lord casts the Great Harvest. The unit must be the sender's own Damned Lord; the rule is
	// HOLGreatHarvest::Decide (alive, level 10, cool-down); an accepted cast is announced by StartGreatHarvestNow and the cool-down is written only then (a Lord gone costs nothing).
	// The grid cell that sends this (EHOLGridCommandKind, FHOLGridContextView) is C++: TYPES_A_EXPOSER of the report, no caller in script yet.
	UFUNCTION(Server)
	void ServerCastGreatHarvest(int LordUnitId)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		int OwnerSlot = -1;
		if (Slot < 0 || !HOLUnitScript::GetUnitOwner(LordUnitId, OwnerSlot) || OwnerSlot != Slot || HOLUnitScript::GetUnitType(LordUnitId) != n"DamnedLord")
		{
			Log(n"LogHOLMatch", f"RpcUnitAbility: Great Harvest refused for unit {LordUnitId}, slot {Slot} (not its Damned Lord)");
			return;
		}
		int ReadyMs = 0;
		GreatHarvestCooldownEndMs.Find(LordUnitId, ReadyMs);
		const int NowMs = int(Gameplay::GetTimeSeconds() * 1000.0);
		const FHOLGreatHarvestLaunch Decision = HOLGreatHarvest::Decide(HOLHero::GetHeroLevel(Slot), HOLHero::GetHeroState(Slot) == EHOLHeroState::Alive, ReadyMs, NowMs);
		if (!Decision.bAccepted)
		{
			Log(n"LogHOLMatch", f"RpcUnitAbility: Great Harvest refused for unit {LordUnitId}, slot {Slot} (refusal {Decision.Refusal})");
			return;
		}
		if (!StartGreatHarvestNow(LordUnitId))
		{
			Log(n"LogHOLMatch", f"RpcUnitAbility: Great Harvest of unit {LordUnitId} not started (Lord gone), no cool-down");
			return;
		}
		GreatHarvestCooldownEndMs.Add(LordUnitId, Decision.NewCooldownEndMs);
		// CELEBORN-0957: the end of the recharge is mirrored into the slot's replicated PowerCooldownEndMs for the clients (the grid cell shows the seconds left).
		AHOLGameState MirrorState = Cast<AHOLGameState>(Gameplay::GetGameState());
		if (MirrorState != nullptr)
			MirrorState.SetPowerCooldownEndMs(Slot, HOLGreatHarvest::MirrorCooldownIndex(), Decision.NewCooldownEndMs);
		Log(n"LogHOLMatch", f"RpcUnitAbility: Great Harvest announced by the Damned Lord {LordUnitId} of slot {Slot}");
	}

	// Server tick: every announced Great Harvest whose impact is due strikes once (executions, then the Lord's heal), then leaves the list.
	void TickGreatHarvest()
	{
		if (GreatHarvestStrikes.Num() == 0)
			return;
		const TArray<FHOLGreatHarvestStrike> Waiting = GreatHarvestStrikes;
		const TArray<int> Due = HOLGreatHarvest::TickStrikes(GreatHarvestStrikes, Gameplay::GetTimeSeconds());
		for (int Each = 0; Each < Due.Num(); Each++)
		{
			for (int Found = 0; Found < Waiting.Num(); Found++)
			{
				if (Waiting[Found].LordUnitId == Due[Each])
				{
					HOLGreatHarvestCast::ApplyNow(Due[Each], Waiting[Found].Zone);
					HOLHarvestCast::SetToCapNow(HarvestLords, Due[Each], Gameplay::GetTimeSeconds());
					break;
				}
			}
		}
	}

	// Server tick (D1036): the marks of every cast still running are redrawn over the enemies' new places; a finished cast is dropped.
	void TickCurseVisuals()
	{
		const double Now = Gameplay::GetTimeSeconds();
		for (int i = CurseVisuals.Num() - 1; i >= 0; --i)
		{
			if (HOLNecroCurse::TickVisual(CurseVisuals[i], Now))
			{
				HOLNecroCurse::DrawMarksNow(CurseVisuals[i].UnitId, CurseVisuals[i].Centre);
			}
			if (!CurseVisuals[i].bActive)
			{
				CurseVisuals.RemoveAt(i);
			}
		}
	}

	// Server tick: a waiting curse whose Necromancer is now in range is cast (once); a dead / unknown Necromancer or an expired one is dropped.
	void TickPendingCurses()
	{
		if (PendingCursePoint.Num() == 0)
			return;
		TArray<int> Ids;
		PendingCursePoint.GetKeys(Ids);
		const int NowMs = int(Gameplay::GetTimeSeconds() * 1000.0);
		for (int Each = 0; Each < Ids.Num(); Each++)
		{
			const int UnitId = Ids[Each];
			FVector Aimed;
			FVector Place;
			int ExpireMs = 0;
			PendingCursePoint.Find(UnitId, Aimed);
			PendingCurseExpireMs.Find(UnitId, ExpireMs);
			if (NowMs > ExpireMs || !HOLUnitScript::GetUnitLocation(UnitId, Place))
			{
				PendingCursePoint.Remove(UnitId);
				PendingCurseExpireMs.Remove(UnitId);
				continue;
			}
			if (HOLNecroCurse::InAimRange(Place, Aimed))
			{
				PendingCursePoint.Remove(UnitId);
				PendingCurseExpireMs.Remove(UnitId);
				CastNecroCurseNow(HOLRpcBridge::GetSenderSlot(this), UnitId, Aimed, true);
			}
		}
	}

	// S1-d (D862): the Monk's Seal of Light from the command grid. AbilityId is a HOLUnitAbilityTable id (only LightSeal is cast here), UnitId the Monk,
	// Point the aimed ground point. The slot is the sender's. The range is read from the MONK's position (HOLUnitScript::GetUnitLocation: unknown or dead
	// Monk refused), the pure rule is HOLMonkSeal::Decide, no Honor is paid; the Seal is started FIRST (a failed start costs nothing), then the slot's
	// cool-down is written (power index 0 of the slot, the same cool-down the book Seal used; S1-b replaces the book power).
	// TYPES_A_EXPOSER: the owner and the type of a unit id (script check "UnitId is a Monk of the sender's slot"): none exposed to script today, so this RPC
	// trusts UnitId for now; it has NO caller until the C++ grid button (a Monk command kind) is added, so nothing reaches it yet.
	UFUNCTION(Server)
	void ServerCastUnitAbility(int AbilityId, int UnitId, FVector Point)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		if (Slot < 0 || (AbilityId != HOLUnitAbilityTable::LightSeal && AbilityId != HOLUnitAbilityTable::KnightChallenge && AbilityId != HOLUnitAbilityTable::NecroticCurse && AbilityId != HOLRaiseOrder::AbilityId))
		{
			Log(n"LogHOLMatch", f"RpcUnitAbility: cast refused, slot {Slot} ability {AbilityId}");
			return;
		}
		if (AbilityId == HOLRaiseOrder::AbilityId)
		{
			StartRaise(Slot, UnitId);
			return;
		}
		if (AbilityId == HOLUnitAbilityTable::NecroticCurse)
		{
			// GALADRIEL-1415 (D950 / D958): a Point (not 0, 0) aims the curse at the ground: in range it is cast now, out of range the Necromancer walks to the
			// stand-off point and casts on arrival (PendingCursePoint, TickPendingCurses); a new order cancels it (CancelPendingCurses); the cool-down starts at the cast only.
			const bool bAimed = Point.X != 0.0 || Point.Y != 0.0;
			FVector CasterPlace;
			if (!bAimed || !HOLUnitScript::GetUnitLocation(UnitId, CasterPlace) || HOLNecroCurse::InAimRange(CasterPlace, Point))
			{
				CastNecroCurseNow(Slot, UnitId, Point, bAimed);
				return;
			}
			int ReadyMs = 0;
			CurseCooldownEndMs.Find(UnitId, ReadyMs);
			if (!HOLNecroCurse::Decide(true, ReadyMs, int(Gameplay::GetTimeSeconds() * 1000.0)).bAccepted)
			{
				Log(n"LogHOLMatch", f"RpcUnitAbility: Necromancer curse refused for unit {UnitId}, slot {Slot} (cool-down)");
				return;
			}
			TArray<uint32> Walker;
			Walker.Add(uint32(UnitId));
			const FVector Stand = HOLNecroCurse::StandOffPoint(CasterPlace, Point);
			HOLRpcBridge::OrderMove(this, HOLRpc::OrderIds(Walker), Stand.X, Stand.Y, Stand.Z, false);
			PendingCursePoint.Add(UnitId, Point);
			PendingCurseExpireMs.Add(UnitId, int(Gameplay::GetTimeSeconds() * 1000.0) + 60000);
			Log(n"LogHOLMatch", f"RpcUnitAbility: Necromancer {UnitId} of slot {Slot} walks into range of the aimed curse");
			return;
		}
		if (AbilityId == HOLUnitAbilityTable::KnightChallenge)
		{
			// D923: the Knight's Defi, no aim: the script rule casts it (it refuses another type, a dead Knight, another owner, a running cool-down).
			UHOLUnitSubsystem Units = HOLUnitAbilityRead::GetUnitSubsystemOf(this);
			if (Units == nullptr || !HOLKnightChallenge::CastChallenge(Units, UnitId, Slot))
			{
				Log(n"LogHOLMatch", f"RpcUnitAbility: Knight challenge refused for unit {UnitId}, slot {Slot}");
				// SAURON-1940 (D1079): the player is told (the same notice list as the power refusals; Tick sends it to the owner's client).
				HOLFactionPowerServer::NoteChallengeRefused(Slot);
				return;
			}
			// FARAMIR-1800: the client read (cell seconds, ground ring), the slot's replicated mirror.
			AHOLGameState DefiNoteState = Cast<AHOLGameState>(Gameplay::GetGameState());
			HOLKnightChallenge::NoteCast(DefiNoteState, Slot, int(Gameplay::GetTimeSeconds() * 1000.0), UnitId, HOLUnitAbilityRead::GetNearestKnightRechargeMs(Units, Slot)); // GLORFINDEL-1131 (prio:57, D1091): cell = nearest recharge of the slot's living Knights, ring = the Knight that cast.
			// FARAMIR-2230 instrumentation (L29-3): does the cast reach NoteCast, and does the mirror read back what was written (state null? authority? index ok?).
			if (DefiNoteState == nullptr)
				Log(n"LogHOLMatch", f"DefiProbe NoteCast: game state NULL, slot {Slot}");
			else
				Log(n"LogHOLMatch", f"DefiProbe NoteCast: slot {Slot} nowMs {int(Gameplay::GetTimeSeconds() * 1000.0)} readback cooldownEnd(7)={DefiNoteState.GetPowerCooldownEndMs(Slot, 7)} activeEnd(6)={DefiNoteState.GetPowerCooldownEndMs(Slot, 6)} radius(5)={DefiNoteState.GetPowerCooldownEndMs(Slot, 5)} authority={DefiNoteState.HasAuthority()}");
			Log(n"LogHOLMatch", f"RpcUnitAbility: Knight challenge cast by the Knight {UnitId} of slot {Slot}");
			return;
		}
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		if (State == nullptr)
			return;
		FVector Caster;
		if (!HOLUnitScript::GetUnitLocation(UnitId, Caster))
		{
			Log(n"LogHOLMatch", f"RpcUnitAbility: caster unit {UnitId} unknown or dead, slot {Slot}");
			return;
		}
		const int SealCooldownIndex = 0;
		const int NowMs = int(Gameplay::GetTimeSeconds() * 1000.0);
		FHOLMonkSealDecision Decision = HOLMonkSeal::Decide(State.GetSlotFaction(Slot), State.GetPowerCooldownEndMs(Slot, SealCooldownIndex), NowMs,
			int(Caster.X), int(Caster.Y), int(Point.X), int(Point.Y));
		if (!Decision.bAccepted)
		{
			Log(n"LogHOLMatch", f"RpcUnitAbility: Seal refused ({Decision.Refusal}) for slot {Slot}");
			return;
		}
		if (!HOLZoneEffect::StartLightSeal(Slot, Point))
		{
			Log(n"LogHOLMatch", f"RpcUnitAbility: Seal of Light not started for slot {Slot} (no world, subsystem or slot)");
			return;
		}
		HOLFactionPowerServer::DrawLightSealPlaceholder(Point);
		State.SetPowerCooldownEndMs(Slot, SealCooldownIndex, Decision.NewCooldownEndMs);
		Log(n"LogHOLMatch", f"RpcUnitAbility: Seal of Light put down by the Monk {UnitId} of slot {Slot}, Honor unchanged");
	}

	// Morceau 8 (NOT COMPILED): hol.Cheat.Specialization; the bridge calls AHOLPlayerController::DoCheatSpecialization (cheat guard, the board's rules, start then end at once).
	UFUNCTION(Server)
	void ServerCheatSpecialization(int Tier, int Option)
	{
		const int Sender = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::CheatRefusal(!HOLRpcBridge::CheatRefused(this, "specialization"), Sender);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: specialization refused ({Refusal}) for sender slot {Sender}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: specialization received by the server: sender slot {Sender}, tier {Tier} option {Option}");
		HOLRpcBridge::CheatSpecialization(this, Tier, Option);
	}

	UFUNCTION(Server)
	void ServerCheatUnitSpeed(float Scale)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::CheatScaleRefusal(!HOLRpcBridge::CheatRefused(this, "unit speed"), Slot, Scale);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: unit speed refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: unit speed received by the server: slot {Slot}");
		HOLRpcBridge::CheatUnitSpeed(this, Scale);
	}

	UFUNCTION(Server)
	void ServerCheatGatherSpeed(float Scale)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::CheatScaleRefusal(!HOLRpcBridge::CheatRefused(this, "gather speed"), Slot, Scale);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: gather speed refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: gather speed received by the server: slot {Slot}");
		HOLRpcBridge::CheatGatherSpeed(this, Scale);
	}

	// ---- CHEATS B (CELEBORN-1117q): T9 lot L4 cheat RPCs, no guard and no C++ RPC left (D845, lot D). Each asks the C++ IsCheatRefused through HOLRpcBridge::CheatsAllowed (R3.5), validates with the
	// HOLRpc::Cheat*Refusal functions, then the bridge calls the C++ Do<X> (the body and its "Cheat: ..." journal stay the single source). SpawnBuilding takes the type as an FString (the route fills it by CallEx).
	UFUNCTION(Server)
	void ServerCheatWound(int Percent)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::CheatWoundRefusal(HOLRpcBridge::CheatsAllowed(this, "wound"), Slot);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: wound refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: wound received by the server: slot {Slot}");
		HOLRpcBridge::CheatWound(this, Percent);
	}

	UFUNCTION(Server)
	void ServerCheatDamageBuilding(int Amount, int AttackType, FVector Point)
	{
		const int Refusal = HOLRpc::CheatDamageBuildingRefusal(HOLRpcBridge::CheatsAllowed(this, "damage building"), Amount);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: damage building refused ({Refusal})");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: damage building received by the server: amount {Amount}");
		HOLRpcBridge::CheatDamageBuilding(this, Point.X, Point.Y, Point.Z, Amount, AttackType);
	}

	UFUNCTION(Server)
	void ServerCheatSpawnBuilding(const FString& TypeName, int Slot, FVector Point)
	{
		const int Refusal = HOLRpc::CheatSpawnBuildingRefusal(HOLRpcBridge::CheatsAllowed(this, "spawn building"), TypeName, Slot);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: spawn building refused ({Refusal}) type {TypeName} slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: spawn building received by the server: type {TypeName} slot {Slot}");
		HOLRpcBridge::CheatSpawnBuilding(this, TypeName, Slot, Point.X, Point.Y, Point.Z);
	}

	UFUNCTION(Server)
	void ServerCheatDefeat(int Slot)
	{
		const int Refusal = HOLRpc::CheatSlotRefusal(HOLRpcBridge::CheatsAllowed(this, "defeat"), Slot);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: defeat refused ({Refusal}) slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: defeat received by the server: slot {Slot}");
		HOLRpcBridge::CheatDefeat(this, Slot);
	}

	UFUNCTION(Server)
	void ServerCheatFallForum(int Slot)
	{
		const int Refusal = HOLRpc::CheatSlotRefusal(HOLRpcBridge::CheatsAllowed(this, "fall forum"), Slot);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: fall forum refused ({Refusal}) slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: fall forum received by the server: slot {Slot}");
		HOLRpcBridge::CheatFallForum(this, Slot);
	}

	UFUNCTION(Server)
	void ServerCheatSkipForum(int Slot)
	{
		const int Refusal = HOLRpc::CheatSlotRefusal(HOLRpcBridge::CheatsAllowed(this, "skip forum"), Slot);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: skip forum refused ({Refusal}) slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: skip forum received by the server: slot {Slot}");
		HOLRpcBridge::CheatSkipForum(this, Slot);
	}

	// The C++ DoCheatHoldPresence has NO IsCheatRefused check (found by CELEBORN-1117q): the script RPC, now the only entry, is the one that refuses when cheats are off (R3.5).
	UFUNCTION(Server)
	void ServerCheatHoldPresence(int Slot, bool bOff, bool bAttackers, bool bDefenders, int AttackerSlot)
	{
		const int Refusal = HOLRpc::CheatHoldPresenceRefusal(HOLRpcBridge::CheatsAllowed(this, "hold presence"), Slot, bOff, bAttackers, bDefenders, AttackerSlot);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcCheat: hold presence refused ({Refusal}) slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcCheat: hold presence received by the server: slot {Slot}");
		HOLRpcBridge::CheatHoldPresence(this, Slot, bOff, bAttackers, bDefenders, AttackerSlot);
	}

	// ---- T5 lot L1 Signals and chat (HALDIR-1117p). ServerPostSignal / ServerPostChat: the only entry, no C++ RPC left, no guard (D845, lot C; the chat body keeps its ChatRefusal door, D376: a spectator may speak). The bridge calls the C++ _Implementation (board, fan-out, journal);
	// its fan-out calls the viewers' Client RPC below through their script actor (no C++ Client RPC and no cvar left, lot E: RpcRoute: ... not sent when a viewer has none). The two Client RPCs are called BY THE SERVER on the owning client: this actor is owned and bAlwaysRelevant (PLAN-MIG2-S3 section 6).
	UFUNCTION(Server)
	void ServerPostSignal(int Kind, FVector Location)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		if (HOLRpc::SignalRefusal(Slot) != 0)
		{
			Log(n"LogHOLMatch", f"RpcSignal: post refused for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcSignal: received by the server: slot {Slot} kind {Kind}");
		HOLRpcBridge::PostSignal(this, Kind, Location.X, Location.Y, Location.Z);
	}

	// GLORFINDEL-1124sb (D911): the notice of a refused power, shown to the owner (PLACEHOLDER look: the on-screen message, Placeholders.txt).
	UFUNCTION(Client)
	void ClientPowerRefused(int Refusal)
	{
		const FString Text = HOLFactionPowerServer::RefusalNoticeTextOf(Refusal).ToString();
		if (Text.Len() > 0)
		{
			Print(Text, 4.0, FLinearColor(1.0, 0.4, 0.2, 1.0));
		}
	}

	UFUNCTION(Client)
	void ClientReceiveSignal(int Sender, int Kind, FVector Location)
	{
		const int Refusal = HOLRpc::ClientSignalRefusal(Sender, Kind);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcSignal: receive refused ({Refusal}) sender {Sender} kind {Kind}");
			return;
		}
		HOLRpcBridge::ReceiveSignal(this, Sender, Kind, Location.X, Location.Y, Location.Z);
		// SG4 (D386, SAURON-1315): the short sound of its kind, once the signal is kept (minimap, ground mark, thread line); engine sound, provisional.
		HOLSignalSound::Play(Kind);
	}

	UFUNCTION(Server)
	void ServerPostChat(int Channel, const FString& Text, int TargetSlot)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::ChatRefusal(Channel, Text);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcChat: post refused ({Refusal}) for sender slot {Slot} channel {Channel}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcChat: received by the server: slot {Slot} channel {Channel}");
		HOLRpcBridge::PostChat(this, Channel, Text, TargetSlot);
	}

	UFUNCTION(Client)
	void ClientReceiveChat(int SenderSlot, int Channel, const FString& Text)
	{
		const int Refusal = HOLRpc::ClientChatRefusal(SenderSlot, Channel);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcChat: receive refused ({Refusal}) sender {SenderSlot} channel {Channel}");
			return;
		}
		HOLRpcBridge::ReceiveChat(this, SenderSlot, Channel, Text);
	}

	// ---- T8 lot L3 Economy (D845: the only entry of these 4 RPC, no C++ RPC left, no cvar). The bridge calls the C++ Do<Name> methods of the controller (builds the FHOLProductionCommand, IssueProductionOrder).
	// Building is passed as the AHOLBuilding object (replicated by net id), the type as an FName: no index needed.
	UFUNCTION(Server)
	void ServerQueueProduction(AHOLBuilding Building, FName TypeName)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::QueueProductionRefusal(Slot, Building != nullptr);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcEconomy: queue refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		const int LaneRefusal = HOLRpc::QueueProductionLaneRefusal(UHOLSpecializationBoardScript::Get(), Slot, TypeName);
		if (LaneRefusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcEconomy: queue refused ({LaneRefusal}, lane not unlocked) for sender slot {Slot} type {TypeName}");
			return;
		}
		const int ResearchRefusal = HOLRpc::QueueProductionResearchRefusal(UHOLSpecializationBoardScript::Get(), Slot, TypeName); // GALADRIEL-1254 (D1008): the Tower needs tier 2 option 1
		if (ResearchRefusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcEconomy: queue refused ({ResearchRefusal}, research lane not unlocked) for sender slot {Slot} type {TypeName}");
			return;
		}
		TArray<FName> SeatDone;
		HOLAITechnology::ReadAITechnologiesDone(Slot, SeatDone);
		const int AbominationRefusal = HOLRpc::QueueProductionAbominationRefusal(UHOLSpecializationBoardScript::Get(), SeatDone, Slot, TypeName); // GALADRIEL-1329 (D184): the Abomination needs the Suture Pit
		if (AbominationRefusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcEconomy: queue refused ({AbominationRefusal}, Suture Pit not researched) for sender slot {Slot} type {TypeName}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcEconomy: queue received by the server: slot {Slot} type {TypeName}");
		HOLRpcBridge::QueueProduction(this, Building, TypeName);
	}

	UFUNCTION(Server)
	void ServerCancelProduction(AHOLBuilding Building, int Index)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::CancelProductionRefusal(Slot, Building != nullptr, Index);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcEconomy: cancel refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcEconomy: cancel received by the server: slot {Slot} index {Index}");
		HOLRpcBridge::CancelProduction(this, Building, Index);
	}

	UFUNCTION(Server)
	void ServerTribute(AHOLBuilding Building, int Receiver, int Resource, int Amount)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::TributeRefusal(Slot, Building != nullptr, Receiver, Resource, Amount);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcEconomy: tribute refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcEconomy: tribute received by the server: slot {Slot} to {Receiver} resource {Resource} amount {Amount}");
		HOLRpcBridge::Tribute(this, Building, Receiver, Resource, Amount);
	}

	UFUNCTION(Server)
	void ServerMarketTrade(AHOLBuilding Building, int Resource, int Lots, bool bBuy)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int Refusal = HOLRpc::MarketTradeRefusal(Slot, Building != nullptr, Resource, Lots);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcEconomy: trade refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcEconomy: trade received by the server: slot {Slot} resource {Resource} lots {Lots} buy {bBuy}");
		HOLRpcBridge::MarketTrade(this, Building, Resource, Lots, bBuy);
	}
	// ---- L2 orders, first 8 (A1, D846). The C++ RequestX of AHOLPlayerController routes here (HOLRpcScriptRoute); no C++ Server RPC is left (D848). Journal "RpcOrder: <name> received by the server: slot N ..."
	// then the pure refusal (HOLRpc::UnitOrderRefusal, PointOrderRefusal, BuildingOrderRefusal, LineOrderRefusal), then the bridge calls the controller's C++ Do<X> (the rules, HOLPlayerOrders::IsAccepted: cap 200, spectator).
	UFUNCTION(Server)
	void ServerMoveUnits(TArray<uint32> UnitIds, FVector_NetQuantize Target, bool bQueue)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: move received by the server: slot {Slot} units {UnitIds.Num()} queue {bQueue}");
		const int Refusal = HOLRpc::PointOrderRefusal(Slot, UnitIds.Num(), Target.X, Target.Y, Target.Z);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: move refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		CancelPendingCurses(UnitIds);
		HOLRpcBridge::OrderMove(this, HOLRpc::OrderIds(UnitIds), Target.X, Target.Y, Target.Z, bQueue);
	}

	UFUNCTION(Server)
	void ServerAttackUnit(TArray<uint32> UnitIds, uint32 TargetUnitId, bool bQueue)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: attack unit received by the server: slot {Slot} units {UnitIds.Num()} target {int(TargetUnitId)} queue {bQueue}");
		const int Refusal = HOLRpc::UnitOrderRefusal(Slot, UnitIds.Num());
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: attack unit refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		CancelPendingCurses(UnitIds);
		HOLRpcBridge::OrderAttackUnit(this, HOLRpc::OrderIds(UnitIds), int(TargetUnitId), bQueue);
	}

	UFUNCTION(Server)
	void ServerHealUnit(TArray<uint32> UnitIds, uint32 TargetUnitId, bool bQueue)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: heal unit received by the server: slot {Slot} units {UnitIds.Num()} target {int(TargetUnitId)} queue {bQueue}");
		const int Refusal = HOLRpc::UnitOrderRefusal(Slot, UnitIds.Num());
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: heal unit refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		CancelPendingCurses(UnitIds);
		HOLRpcBridge::OrderHealUnit(this, HOLRpc::OrderIds(UnitIds), int(TargetUnitId), bQueue);
	}

	UFUNCTION(Server)
	void ServerAttackBuilding(TArray<uint32> UnitIds, AHOLBuilding Building, bool bQueue)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: attack building received by the server: slot {Slot} units {UnitIds.Num()} queue {bQueue}");
		const int Refusal = HOLRpc::BuildingOrderRefusal(Slot, UnitIds.Num(), Building != nullptr);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: attack building refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		CancelPendingCurses(UnitIds);
		HOLRpcBridge::OrderAttackBuilding(this, HOLRpc::OrderIds(UnitIds), Building, bQueue);
	}

	UFUNCTION(Server)
	void ServerAttackMove(TArray<uint32> UnitIds, FVector_NetQuantize Target, bool bQueue)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: attack move received by the server: slot {Slot} units {UnitIds.Num()} queue {bQueue}");
		const int Refusal = HOLRpc::PointOrderRefusal(Slot, UnitIds.Num(), Target.X, Target.Y, Target.Z);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: attack move refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		CancelPendingCurses(UnitIds);
		HOLRpcBridge::OrderAttackMove(this, HOLRpc::OrderIds(UnitIds), Target.X, Target.Y, Target.Z, bQueue);
	}

	UFUNCTION(Server)
	void ServerStopUnits(TArray<uint32> UnitIds, bool bHold)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: stop received by the server: slot {Slot} units {UnitIds.Num()} hold {bHold}");
		const int Refusal = HOLRpc::UnitOrderRefusal(Slot, UnitIds.Num());
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: stop refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		CancelPendingCurses(UnitIds);
		HOLRpcBridge::OrderStop(this, HOLRpc::OrderIds(UnitIds), bHold);
	}

	UFUNCTION(Server)
	void ServerToggleDeploy(TArray<uint32> UnitIds)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: toggle deploy received by the server: slot {Slot} units {UnitIds.Num()}");
		const int Refusal = HOLRpc::UnitOrderRefusal(Slot, UnitIds.Num());
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: toggle deploy refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		CancelPendingCurses(UnitIds);
		HOLRpcBridge::OrderToggleDeploy(this, HOLRpc::OrderIds(UnitIds));
	}

	UFUNCTION(Server)
	void ServerMoveUnitsInLine(TArray<uint32> UnitIds, FVector_NetQuantize Start, FVector_NetQuantize End, bool bWidth, bool bQueue)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		const int StartX = int(Start.X);
		const int StartY = int(Start.Y);
		const int EndX = int(End.X);
		const int EndY = int(End.Y);
		Log(n"LogHOLMatch", f"RpcOrder: move in line received by the server: slot {Slot} units {UnitIds.Num()} width {bWidth} queue {bQueue} start ({StartX}, {StartY}) end ({EndX}, {EndY})");
		const int Refusal = HOLRpc::LineOrderRefusal(Slot, UnitIds.Num(), Start.X, Start.Y, Start.Z, End.X, End.Y, End.Z);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: move in line refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		CancelPendingCurses(UnitIds);
		HOLRpcBridge::OrderMoveInLine(this, HOLRpc::OrderIds(UnitIds), Start.X, Start.Y, Start.Z, End.X, End.Y, End.Z, bWidth, bQueue);
	}

	// ---- L2 orders, last 8 (A2, D846). Same parameters as the former C++ ServerX (retired, D848) (same route and journal as the first 8: "RpcOrder: <name> received by the server: slot N ...", the pure refusal, then the bridge).
	UFUNCTION(Server)
	void ServerGatherUnits(TArray<uint32> UnitIds, int SourceIndex, bool bQueue)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: gather received by the server: slot {Slot} units {UnitIds.Num()} source {SourceIndex} queue {bQueue}");
		const int Refusal = HOLRpc::UnitOrderRefusal(Slot, UnitIds.Num());
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: gather refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		CancelPendingCurses(UnitIds);
		HOLRpcBridge::OrderGather(this, HOLRpc::OrderIds(UnitIds), SourceIndex, bQueue);
	}

	UFUNCTION(Server)
	void ServerPlaceBuilding(FName TypeName, FVector_NetQuantize Point, TArray<uint32> UnitIds, bool bQueue)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: place building received by the server: slot {Slot} type {TypeName} builders {UnitIds.Num()} queue {bQueue}");
		int Refusal = HOLRpc::PlaceBuildingRefusal(Slot, UnitIds.Num(), Point.X, Point.Y, Point.Z, TypeName != NAME_None);
		if (Refusal == 0)
			Refusal = HOLRpc::PlaceBuildingLaneRefusal(UHOLSpecializationBoardScript::Get(), Slot, TypeName); // ELROND-0953a: a lane building (Field Chapel) needs its tier 1 lane
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: place building refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		double Yaw = 0.0; // ELROND-1128b: the gate's axis (HOLWallLine::GatePoseAlongX, as the ghost), 0 / 90 degrees
		FVector Pose = FVector(Point.X, Point.Y, Point.Z);
		// D898 G10 (CELEBORN-1125f): a gate laid alone (the real gesture is this RPC, not the wall line) retires the finished palisades of the seat under it BEFORE it is laid, as ServerPlaceWallLine does (HOLWallLine::GatePoseRetireIndices = GateRetireIndices, one source).
		if (HOLWallLine::IsGateType(TypeName))
		{
			FIntPoint MapMin;
			FIntPoint MapMax;
			TArray<FIntPoint> Occupied;
			const int SubDivision = HOLWallLine::SubDivision();
			const double Pitch = HOLConstructionRead::GetWallLineWorldAtPitch(SubDivision, MapMin, MapMax, Occupied) / double(SubDivision);
			TArray<FIntPoint> StandingCells;
			TArray<FName> StandingTypes;
			TArray<int> StandingOwners;
			TArray<AHOLBuilding> StandingBuildings;
			TArray<bool> StandingFinished;
			HOLConstructionRead::GetStandingBuildingCells(SubDivision, StandingCells, StandingTypes, StandingOwners, StandingBuildings, StandingFinished);
			// CELEBORN-1636 (REGLAGE wall_gate_replace): a gate aimed NEAR a wall of its seat is recentred on it (hol.Wall.GateSnapRadius), then lies along it and replaces the pieces under it.
			// D1043 (CELEBORN-1726): on a wall at a free angle the gate replaces SubDivision CONSECUTIVE pieces of it (4.18 m at 16.7 degrees), turned like it (the yaw read on the pieces).
			HOLWallLine::FHOLObliqueGate Oblique = HOLWallLine::ObliqueGateOfBuildings(TypeName, Pose, Pitch, SubDivision, Slot, StandingBuildings, StandingTypes, StandingOwners);
			if (Oblique.bOblique)
			{
				if (!Oblique.bOk)
				{
					Log(n"LogHOLMatch", f"RpcOrder: gate on an oblique wall refused (no {SubDivision} consecutive pieces of the seat), sender slot {Slot}");
					return;
				}
				Pose = Oblique.Point;
				Yaw = Oblique.Yaw;
				for (int ObliqueIndex = 0; ObliqueIndex < Oblique.Indices.Num(); ObliqueIndex++)
				{
					if (!StandingFinished[Oblique.Indices[ObliqueIndex]])
						HOLRpcBridge::OrderCancelBuilding(this, StandingBuildings[Oblique.Indices[ObliqueIndex]]);
				}
				Log(n"LogHOLMatch", f"RpcOrder: gate on an oblique wall: yaw {int(Yaw)} at ({int(Pose.X)}, {int(Pose.Y)}), sender slot {Slot}");
				Log(n"LogHOLMatch", f"RpcOrder: gate pose over {Oblique.Indices.Num()} palisade pieces, kept standing until the gate's first work, sender slot {Slot}");
				HOLRpcBridge::OrderPlaceBuilding(this, TypeName, Pose.X, Pose.Y, Pose.Z, HOLRpc::OrderIds(UnitIds), bQueue, 100, 0, Yaw);
				return;
			}
			Pose = HOLWallLine::GateSnapPoint(TypeName, Pose, Pitch, SubDivision, Slot, StandingCells, StandingTypes, StandingOwners, StandingFinished);
			if (Pose.X != Point.X || Pose.Y != Point.Y)
				Log(n"LogHOLMatch", f"RpcOrder: gate snapped onto the wall from ({int(Point.X)}, {int(Point.Y)}) to ({int(Pose.X)}, {int(Pose.Y)}), sender slot {Slot}");
			TArray<int> ToRetire = HOLWallLine::GatePoseRetireIndices(TypeName, Pose, Pitch, SubDivision, Slot, StandingCells, StandingTypes, StandingOwners, StandingFinished);
			const bool bPoseAlongX = HOLWallLine::GatePoseAlongX(TypeName, Pose, Pitch, SubDivision, Slot, StandingCells, StandingTypes, StandingOwners, StandingFinished);
			Yaw = HOLWallLine::GateYawDegrees(bPoseAlongX);
			// D932 (ELROND-1036, the wall ghost): the unfinished own palisade sites under the gate are cancelled (their refund) BEFORE it is laid: the gate site replaces them.
			TArray<int> ToCancel = HOLWallLine::GateCancelIndices(TypeName, Pose, Pitch, SubDivision, bPoseAlongX, Slot, StandingCells, StandingTypes, StandingOwners, StandingFinished);
			for (int CancelIndex = 0; CancelIndex < ToCancel.Num(); CancelIndex++)
				HOLRpcBridge::OrderCancelBuilding(this, StandingBuildings[ToCancel[CancelIndex]]);
			// D932 (ELROND-1128c): the wall is NOT destroyed here any more: the gate site rises over it and the pieces disappear (no rubble, D921 credit) at its first work (HOLWallLineStart::RetireUnder).
			Log(n"LogHOLMatch", f"RpcOrder: gate pose over {ToRetire.Num()} palisade pieces, kept standing until the gate's first work, sender slot {Slot}");
		}
		HOLRpcBridge::OrderPlaceBuilding(this, TypeName, Pose.X, Pose.Y, Pose.Z, HOLRpc::OrderIds(UnitIds), bQueue, 100, 0, Yaw);
	}

	// CELEBORN-1216 (BUG wall_gate_replace part 2): a click on a wall of the seat (finished or ghost) turns it into a gate when there is room: the pose is answered by HOLWallLine::GateOnWallClick (one rule), then the
	// gate goes through ServerPlaceBuilding (its refusals, the retire of the finished pieces, the cancel of the ghost ones, the D921 credit). The client side (the click on a wall in HOLPlayerController.cpp) is C++.
	UFUNCTION(Server)
	void ServerGateOnWall(FVector_NetQuantize Click, TArray<uint32> UnitIds, bool bQueue)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		FIntPoint MapMin;
		FIntPoint MapMax;
		TArray<FIntPoint> Occupied;
		const int SubDivision = HOLWallLine::SubDivision();
		const double Pitch = HOLConstructionRead::GetWallLineWorldAtPitch(SubDivision, MapMin, MapMax, Occupied) / double(SubDivision);
		TArray<FIntPoint> StandingCells;
		TArray<FName> StandingTypes;
		TArray<int> StandingOwners;
		TArray<AHOLBuilding> StandingBuildings;
		TArray<bool> StandingFinished;
		HOLConstructionRead::GetStandingBuildingCells(SubDivision, StandingCells, StandingTypes, StandingOwners, StandingBuildings, StandingFinished);
		// D1043 (CELEBORN-1726): a click on a wall at a free angle: ServerPlaceBuilding lays the gate over its consecutive pieces (HOLWallLine::ObliqueGate) or refuses it.
		HOLWallLine::FHOLObliqueGate Oblique = HOLWallLine::ObliqueGateOfBuildings(HOLWallLine::GateTypeName(), FVector(Click.X, Click.Y, Click.Z), Pitch, SubDivision, Slot, StandingBuildings, StandingTypes, StandingOwners);
		if (Oblique.bOblique)
		{
			Log(n"LogHOLMatch", f"RpcOrder: gate on wall accepted for sender slot {Slot}, oblique wall, room {Oblique.bOk}");
			ServerPlaceBuilding(HOLWallLine::GateTypeName(), Click, UnitIds, bQueue);
			return;
		}
		HOLWallLine::FHOLGateOnWall Answer = HOLWallLine::GateOnWallClick(FVector(Click.X, Click.Y, Click.Z), Pitch, SubDivision, Slot, StandingCells, StandingTypes, StandingOwners, StandingFinished);
		if (!Answer.bOk)
		{
			Log(n"LogHOLMatch", f"RpcOrder: gate on wall refused ({Answer.Refusal}) for sender slot {Slot}");
			return;
		}
		Log(n"LogHOLMatch", f"RpcOrder: gate on wall accepted for sender slot {Slot}, along X {Answer.bAlongX}");
		FVector_NetQuantize Pose = Click;
		Pose.X = Answer.Point.X;
		Pose.Y = Answer.Point.Y;
		Pose.Z = Answer.Point.Z;
		ServerPlaceBuilding(HOLWallLine::GateTypeName(), Pose, UnitIds, bQueue);
	}

	// F4: a wall line dragged from Start to End. The pure part (seat, finite points, length cap hol.Wall.MaxLineCells, map, occupied cells) is HOLWallLine::PlanFromRequest;
	// accepted, one foundation per cell goes through the same bridge as ServerPlaceBuilding (so the board's gates, price and CheckPlacement apply to each cell). UnitIds are the client's selected Peasants (as ServerPlaceBuilding): each cell gives them its build order (HOLWallLine::BuildersForCell / QueueForCell, ARWEN-1123pe).
	// The world (map limit, cells under a building, tile size) is read by the C++ accessor HOLConstructionRead::GetWallLineWorld. TypeName is the wall type chosen by the client.
	UFUNCTION(Server)
	void ServerPlaceWallLine(FName TypeName, FVector_NetQuantize Start, FVector_NetQuantize End, TArray<uint32> UnitIds, bool bQueue)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: place wall line received by the server: slot {Slot} type {TypeName} builders {UnitIds.Num()} queue {bQueue}");
		if (TypeName == NAME_None)
		{
			Log(n"LogHOLMatch", f"RpcOrder: place wall line refused (4) for sender slot {Slot}");
			return;
		}
		FIntPoint MapMin;
		FIntPoint MapMax;
		TArray<FIntPoint> Occupied;
		const int SubDivision = HOLWallLine::SubDivision();
		const double Tile = HOLConstructionRead::GetWallLineWorldAtPitch(SubDivision, MapMin, MapMax, Occupied);
		// D898 G5: hol.Wall.SubDivision (default 1 = the 4 m tiles of today, 4 = 1 m sub-cells): the cells are then sub-cells of pitch Tile / SubDivision.
		const double Pitch = Tile / double(SubDivision);
		HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequest(Slot, FVector(Start.X, Start.Y, Start.Z), FVector(End.X, End.Y, End.Z), Pitch, MapMin, MapMax, Occupied, HOLWallLine::MaxLineCells());
		if (Plan.Refusal != HOLWallLine::EHOLWallLineRefusal::Ok)
		{
			const int RefusalCode = int(Plan.Refusal);
			const int BadX = Plan.BadCell.X;
			const int BadY = Plan.BadCell.Y;
			Log(n"LogHOLMatch", f"RpcOrder: place wall line refused ({RefusalCode}) for sender slot {Slot}, cell ({BadX}, {BadY})");
			return;
		}
		TArray<HOLWallLine::FHOLWallOrder> Orders = HOLWallLine::OrdersForLine(Plan, UnitIds, bQueue);
		// D938 (CELEBORN-0932f): hol.Wall.SmoothDiagonal 1 = a 45-degree drag is posed as pieces turned 45 / 135 degrees (HOLWallDiagonal::PoseYawOfLine, the pieces of the ghost); a gate keeps its own yaw (D935).
		const double LineYaw = HOLWallDiagonal::PoseYawOfLine(HOLWallDiagonal::SmoothIsOn(), HOLWallLine::IsGateType(TypeName), FVector(Start.X, Start.Y, Start.Z), FVector(End.X, End.Y, End.Z), Tile, SubDivision, HOLWallLine::MaxLineCells());
		const int LineYawInt = int(LineYaw);
		Log(n"LogHOLMatch", f"WALLDIAG pose yaw {LineYawInt} for {Orders.Num()} pieces, sender slot {Slot}");
		// D898 G10 (CELEBORN-1125d): a gate replaces the finished palisades of the seat under it: they are removed BEFORE the gate is laid (the cells would be taken otherwise).
		if (HOLWallLine::IsGateType(TypeName))
		{
			TArray<FIntPoint> StandingCells;
			TArray<FName> StandingTypes;
			TArray<int> StandingOwners;
			TArray<AHOLBuilding> StandingBuildings;
			TArray<bool> StandingFinished;
			HOLConstructionRead::GetStandingBuildingCells(SubDivision, StandingCells, StandingTypes, StandingOwners, StandingBuildings, StandingFinished);
			const bool bGateAlongX = HOLWallLine::GateAlongX(FVector(Start.X, Start.Y, Start.Z), FVector(End.X, End.Y, End.Z));
			TArray<FVector> GatePoints;
				TArray<int> ToCancel;
			for (int Index = 0; Index < Orders.Num(); Index++)
			{
				const FVector GatePoint = HOLWallLine::CellToPoint(Orders[Index].Cell, Pitch, Start.Z);
					// D932 (ELROND-1036, the wall ghost): the unfinished own palisade sites under the gate are cancelled (their refund) before it is laid.
					TArray<int> Sites = HOLWallLine::GateCancelIndices(TypeName, GatePoint, Pitch, SubDivision, bGateAlongX, Slot, StandingCells, StandingTypes, StandingOwners, StandingFinished);
					for (int SiteIndex = 0; SiteIndex < Sites.Num(); SiteIndex++)
					{
						if (!ToCancel.Contains(Sites[SiteIndex]))
							ToCancel.Add(Sites[SiteIndex]);
					}
				GatePoints.Add(GatePoint);
			}
			// D932 (ELROND-1128e): a gate drawn as a line keeps the finished wall standing at the pose (as the laid gate); the pieces go at its first work (GateConstructionStarted, D1003 refund).
			TArray<int> ToRetire = HOLWallLine::GateLinePoseRetireIndices(TypeName, GatePoints, Pitch, SubDivision, bGateAlongX, Slot, StandingCells, StandingTypes, StandingOwners, StandingFinished);
			for (int CancelIndex = 0; CancelIndex < ToCancel.Num(); CancelIndex++)
					HOLRpcBridge::OrderCancelBuilding(this, StandingBuildings[ToCancel[CancelIndex]]);
				// D1003: ONE call for all the pieces, the refund is taken on the total PAID (rounded down), never per piece.
			TArray<AHOLBuilding> Pieces;
			for (int RetireIndex = 0; RetireIndex < ToRetire.Num(); RetireIndex++)
				Pieces.Add(StandingBuildings[ToRetire[RetireIndex]]);
			const int Removed = HOLRpcBridge::OrderRemoveOwnBuildingsRefund(this, Pieces, HOLWallLine::GateRetireRefundPercent(TypeName));
			Log(n"LogHOLMatch", f"RpcOrder: gate line retires {Removed} palisade pieces for sender slot {Slot}");
		}
		// D1042 (walls at a free angle): a turned line lays each piece on the TRUE line of the drag (HOLWallDiagonal::PieceCenterOfCell, the ghost's pieces) and pays the straight
		// price of its length (PieceCostPercent / PieceCostRank); a straight line and a gate keep their cell centre and one share per cell.
		const bool bTurnedLine = LineYaw != 0.0 && !HOLWallLine::IsGateType(TypeName);
		const FVector DragStart = FVector(Start.X, Start.Y, Start.Z);
		const FVector DragEnd = FVector(End.X, End.Y, End.Z);
		double PieceLength = Pitch;
		if (bTurnedLine)
		{
			TArray<HOLWallDiagonal::FHOLWallPiece> LinePieces = HOLWallDiagonal::PiecesFromDrag(DragStart, DragEnd, Tile, SubDivision, HOLWallLine::MaxLineCells());
			if (LinePieces.Num() > 0)
				PieceLength = LinePieces[0].Length;
		}
		for (int Index = 0; Index < Orders.Num(); Index++)
		{
			FVector Point = HOLWallLine::CellToPoint(Orders[Index].Cell, Pitch, Start.Z);
			int Percent = HOLWallLine::LinePercent();
			int Rank = Index;
			if (bTurnedLine)
			{
				Point = HOLWallDiagonal::PieceCenterOfCell(DragStart, DragEnd, Tile, SubDivision, Orders[Index].Cell, Start.Z);
				Percent = HOLWallDiagonal::PieceCostPercent(Index, Orders.Num(), PieceLength, Pitch, HOLWallLine::LinePercent());
				Rank = HOLWallDiagonal::PieceCostRank(Index, Orders.Num(), PieceLength, Pitch);
			}
			HOLRpcBridge::OrderPlaceBuilding(this, TypeName, Point.X, Point.Y, Point.Z, HOLRpc::OrderIds(Orders[Index].Builders), Orders[Index].bQueue, Percent, Rank, HOLWallLine::IsGateType(TypeName) ? HOLWallLine::GateYawDegrees(HOLWallLine::GateAlongX(DragStart, DragEnd)) : LineYaw);
		}
	}

	UFUNCTION(Server)
	void ServerBuildUnits(TArray<uint32> UnitIds, AHOLBuilding Building, bool bQueue)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: build units received by the server: slot {Slot} units {UnitIds.Num()} queue {bQueue}");
		const int Refusal = HOLRpc::BuildingOrderRefusal(Slot, UnitIds.Num(), Building != nullptr);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: build units refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		CancelPendingCurses(UnitIds);
		HOLRpcBridge::OrderBuildUnits(this, HOLRpc::OrderIds(UnitIds), Building, bQueue);
	}

	UFUNCTION(Server)
	void ServerDropOffUnits(TArray<uint32> UnitIds, AHOLBuilding Building, FVector_NetQuantize Point, bool bQueue)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: drop off received by the server: slot {Slot} units {UnitIds.Num()} queue {bQueue}");
		const int Refusal = HOLRpc::DropOffRefusal(Slot, UnitIds.Num(), Building != nullptr, Point.X, Point.Y, Point.Z);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: drop off refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		CancelPendingCurses(UnitIds);
		HOLRpcBridge::OrderDropOff(this, HOLRpc::OrderIds(UnitIds), Building, Point.X, Point.Y, Point.Z, bQueue);
	}

	UFUNCTION(Server)
	void ServerGarrisonUnits(TArray<uint32> UnitIds, AHOLBuilding Building)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: garrison received by the server: slot {Slot} units {UnitIds.Num()}");
		const int Refusal = HOLRpc::BuildingOrderRefusal(Slot, UnitIds.Num(), Building != nullptr);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: garrison refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		CancelPendingCurses(UnitIds);
		HOLRpcBridge::OrderGarrison(this, HOLRpc::OrderIds(UnitIds), Building);
	}

	UFUNCTION(Server)
	void ServerUngarrisonAll(AHOLBuilding Building)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: ungarrison all received by the server: slot {Slot}");
		const int Refusal = HOLRpc::BuildingOnlyRefusal(Slot, Building != nullptr);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: ungarrison all refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		HOLRpcBridge::OrderUngarrisonAll(this, Building);
	}

	// One unit out of its garrison (the frame's portrait click): the server finds its building and checks that it is the sender's.
	UFUNCTION(Server)
	void ServerOrderUngarrisonUnit(int UnitId)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: ungarrison unit received by the server: slot {Slot} unit {UnitId}");
		const int Refusal = HOLRpc::UnitOrderRefusal(Slot, UnitId > 0 ? 1 : 0);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: ungarrison unit refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		HOLRpcBridge::OrderUngarrisonUnit(this, UnitId);
	}

	UFUNCTION(Server)
	void ServerCancelBuilding(AHOLBuilding Building)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: cancel building received by the server: slot {Slot}");
		const int Refusal = HOLRpc::BuildingOnlyRefusal(Slot, Building != nullptr);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: cancel building refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		HOLRpcBridge::OrderCancelBuilding(this, Building);
	}

	UFUNCTION(Server)
	void ServerSetRallyPoint(AHOLBuilding Building, FVector_NetQuantize Point, int SourceIndex, AHOLBuilding Site, bool bQueue)
	{
		const int Slot = HOLRpcBridge::GetSenderSlot(this);
		Log(n"LogHOLMatch", f"RpcOrder: set rally point received by the server: slot {Slot} source {SourceIndex} queue {bQueue}");
		const int Refusal = HOLRpc::RallyPointRefusal(Slot, Building != nullptr, Point.X, Point.Y, Point.Z);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"RpcOrder: set rally point refused ({Refusal}) for sender slot {Slot}");
			return;
		}
		HOLRpcBridge::OrderSetRallyPoint(this, Building, Point.X, Point.Y, Point.Z, SourceIndex, Site, bQueue);
	}
}
