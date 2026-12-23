// Copyright Epic Games, Inc. All Rights Reserved.

#include "Match/HOLForumMessages.h"

#include "Internationalization/Culture.h"
#include "Internationalization/Internationalization.h"

#include "Match/HOLForumRules.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLVictoryRules.h"

FHOLForumEvent FHOLForumEvent::Make(const EHOLForumEventKind Kind, const int32 Slot, const int32 OtherSlot, const int32 Lives, const EHOLForumEventReason Reason)
{
	FHOLForumEvent Event;
	Event.Reason = Reason;
	Event.Kind = Kind;
	Event.Slot = static_cast<int8>(Slot);
	Event.OtherSlot = static_cast<int8>(OtherSlot);
	Event.Lives = static_cast<int8>(FMath::Clamp(Lives, 0, 127));
	return Event;
}

#define LOCTEXT_NAMESPACE "HOLGameScreen"

FText HOLForumMessages::GetSlotName(const int32 Slot, const int32 ViewerSlot)
{
	return Slot == ViewerSlot ? LOCTEXT("You", "Vous") : FText::Format(LOCTEXT("PlayerN", "Joueur {0}"), Slot + 1);
}

FText HOLForumMessages::GetDifficultyName(const EHOLAIDifficulty Difficulty)
{
	switch (Difficulty)
	{
	case EHOLAIDifficulty::Easy: return LOCTEXT("AIEasy", "Facile");
	case EHOLAIDifficulty::Hard: return LOCTEXT("AIHard", "Difficile");
	case EHOLAIDifficulty::Evolving: return LOCTEXT("AIEvolving", "Évolutive");
	case EHOLAIDifficulty::Initiation: return LOCTEXT("AIInitiation", "Initiation");
	default: return LOCTEXT("AINormal", "Normal");
	}
}

FText HOLForumMessages::GetAIName(const int32 Slot, const EHOLAIDifficulty Difficulty)
{
	return FText::Format(LOCTEXT("AIName", "IA {0} {1}"), GetDifficultyName(Difficulty), Slot + 1);
}

FText HOLForumMessages::GetSlotName(const int32 Slot, const int32 ViewerSlot, const FHOLMatchConfig& Config)
{
	// IA0.1-Q1: an AI slot (no lobby name) « IA <level> N »; the viewer, a human, a slot out of Config as before.
	if (Slot != ViewerSlot && Config.Slots.IsValidIndex(Slot) && Config.Slots[Slot].State == EHOLSlotState::AI)
	{
		return GetAIName(Slot, Config.Slots[Slot].Difficulty);
	}
	return GetSlotName(Slot, ViewerSlot);
}

FText HOLForumMessages::GetPlayerName(const FHOLMatchConfig& Config, const int32 Slot, const int32 ViewerSlot)
{
	if (Slot == ViewerSlot)
	{
		return LOCTEXT("You", "Vous");
	}
	const FString Name = Config.Slots.IsValidIndex(Slot) ? Config.Slots[Slot].PlayerName.TrimStartAndEnd() : FString();
	return !Name.IsEmpty() ? FText::AsCultureInvariant(Name) : GetSlotName(Slot, ViewerSlot, Config);
}

namespace
{
	bool IsFrenchVowel(const TCHAR Letter)
	{
		return FString(TEXT("aeiouyàâäéèêëîïôöùûüÿœæ")).Contains(FString::Chr(FChar::ToLower(Letter)), ESearchCase::CaseSensitive)
			|| FString(TEXT("ÀÂÄÉÈÊËÎÏÔÖÙÛÜŸŒÆ")).Contains(FString::Chr(Letter), ESearchCase::CaseSensitive);
	}

	/** The names starting with an aspirated h (no elision: « de Hans »); every other h is silent. */
	bool IsAspiratedH(const FString& Name)
	{
		static const TCHAR* const Aspirated[] = { TEXT("hans"), TEXT("harald"), TEXT("harold"), TEXT("hagen"), TEXT("hulk") };
		for (const TCHAR* Word : Aspirated)
		{
			if (Name.StartsWith(Word, ESearchCase::IgnoreCase))
			{
				return true;
			}
		}
		return false;
	}
}

bool HOLForumMessages::ElidesDe(const FString& Name)
{
	if (Name.IsEmpty())
	{
		return false;
	}
	if (FChar::ToLower(Name[0]) == TEXT('h'))
	{
		return Name.Len() > 1 && IsFrenchVowel(Name[1]) && !IsAspiratedH(Name);
	}
	return IsFrenchVowel(Name[0]);
}

FString HOLForumMessages::ElidePattern(const FString& Pattern, const int32 NameIndex, const FString& Name)
{
	if (!ElidesDe(Name))
	{
		return Pattern;
	}
	return Pattern.Replace(*FString::Printf(TEXT(" de {%d}"), NameIndex), *FString::Printf(TEXT(" d'{%d}"), NameIndex), ESearchCase::CaseSensitive);
}

FHOLForumMessage HOLForumMessages::GetMessage(const FHOLForumEvent& Event, const FHOLMatchConfig& Config, const int32 ViewerSlot, const bool bSeesForum)
{
	FHOLForumMessage Message;
	const int32 Slot = Event.Slot;
	const bool bOwn = ViewerSlot != INDEX_NONE && Slot == ViewerSlot;
	// V4-Q3: its camp alone (itself and its allies) has the major alert; a spectator never.
	const int32 Camp = HOLVictoryRules::GetCamp(Config, Slot);
	Message.bAlert = ViewerSlot != INDEX_NONE && Camp != INDEX_NONE && HOLVictoryRules::GetCamp(Config, ViewerSlot) == Camp;
	// F6e.4 (D353): the show follows the vision. Whoever sees the forum, or is the ally of the one who holds its ruin, has the alert too.
	const bool bForumEvent = Event.Kind == EHOLForumEventKind::Fell || Event.Kind == EHOLForumEventKind::HoldStarted || Event.Kind == EHOLForumEventKind::Razed;
	if (ViewerSlot != INDEX_NONE && bForumEvent)
	{
		const int32 ViewerCamp = HOLVictoryRules::GetCamp(Config, ViewerSlot);
		const bool bAttackersAlly = Event.Kind == EHOLForumEventKind::HoldStarted && Event.OtherSlot != INDEX_NONE && Event.OtherSlot != ViewerSlot
			&& ViewerCamp != INDEX_NONE && HOLVictoryRules::GetCamp(Config, Event.OtherSlot) == ViewerCamp;
		Message.bAlert = Message.bAlert || bSeesForum || bAttackersAlly;
	}
	// V4.5b: no alert of its own loss (its defeat, its last life gone by a fall or a razing): its Defeat banner comes, the
	// thread's line is enough, whatever the order the multicast and the end's state arrive in. An ally's loss stays an alert.
	const bool bOwnLoss = Event.Kind == EHOLForumEventKind::Defeated || Event.Kind == EHOLForumEventKind::KingDied
		|| ((Event.Kind == EHOLForumEventKind::Fell || Event.Kind == EHOLForumEventKind::Razed) && Event.Lives <= 0);
	if (bOwn && bOwnLoss)
	{
		Message.bAlert = false;
	}
	// CELEBORN-2245b (D88): the call of a crusade is an alert for the ADVERSARIES of the caller (another camp), never for the caller or its ally.
	if (Event.Kind == EHOLForumEventKind::CrusadeCalled)
	{
		const int32 ViewerCamp = ViewerSlot != INDEX_NONE ? HOLVictoryRules::GetCamp(Config, ViewerSlot) : INDEX_NONE;
		Message.bAlert = ViewerCamp != INDEX_NONE && Camp != INDEX_NONE && ViewerCamp != Camp;
	}
	// The singular for exactly 1, the plural for 0 (as the players' table, V2.3d).
	const FText Lives = FText::Format(Event.Lives == 1 ? LOCTEXT("TableLife", "{0} vie") : LOCTEXT("TableLives", "{0} vies"), Event.Lives);
	const FText Name = GetPlayerName(Config, Slot, ViewerSlot);
	// V4 (answer B): « de {NameIndex} » before a name starting with a vowel or a silent h is « d'... », in French only (English and Japanese patterns have no « de »).
	const bool bFrench = FInternationalization::Get().GetCurrentLanguage()->GetTwoLetterISOLanguageName() == TEXT("fr");
	const auto FormatDe = [bFrench](const FText& Pattern, const int32 NameIndex, const FText& NameShown, FFormatOrderedArguments Args)
	{
		if (bFrench)
		{
			const FString Elided = ElidePattern(Pattern.ToString(), NameIndex, NameShown.ToString());
			if (Elided != Pattern.ToString())
			{
				return FText::Format(FText::FromString(Elided), Args);
			}
		}
		return FText::Format(Pattern, Args);
	};
	switch (Event.Kind)
	{
	case EHOLForumEventKind::Fell:
		if (bOwn)
		{
			Message.Text = FText::Format(LOCTEXT("MessageOwnFell", "Votre forum est tombé — {0}"), Lives);
		}
		else
		{
			Message.Text = FormatDe(LOCTEXT("MessageFell", "Le forum de {0} est tombé — {1}"), 0, Name, { Name, Lives });
			Message.NamedSlots.Add(Slot);
		}
		break;
	case EHOLForumEventKind::HoldStarted:
	{
		const int32 Attacker = Event.OtherSlot;
		const bool bAttacker = ViewerSlot != INDEX_NONE && Attacker == ViewerSlot;
		const FText AttackerName = GetPlayerName(Config, Attacker, ViewerSlot);
		if (bOwn)
		{
			Message.Text = FText::Format(LOCTEXT("MessageOwnHeld", "{0} tient votre ruine"), AttackerName);
			Message.NamedSlots.Add(Attacker);
		}
		else if (bAttacker)
		{
			Message.Text = FormatDe(LOCTEXT("MessageYouHold", "Vous tenez la ruine de {0}"), 0, Name, { Name });
			Message.NamedSlots.Add(Slot);
		}
		else
		{
			Message.Text = FormatDe(LOCTEXT("MessageHeld", "{0} tient la ruine de {1}"), 1, Name, { AttackerName, Name });
			Message.NamedSlots.Add(Attacker);
			Message.NamedSlots.Add(Slot);
		}
		break;
	}
	case EHOLForumEventKind::Razed:
		if (bOwn)
		{
			Message.Text = FText::Format(LOCTEXT("MessageOwnRazed", "Vos fondations sont rasées — {0}"), Lives);
		}
		else
		{
			Message.Text = FormatDe(LOCTEXT("MessageRazed", "Fondations de {0} rasées — {1}"), 0, Name, { Name, Lives });
			Message.NamedSlots.Add(Slot);
		}
		break;
	case EHOLForumEventKind::KingDied:
		if (bOwn)
		{
			Message.Text = LOCTEXT("MessageOwnKingDied", "Votre Roi est mort");
		}
		else
		{
			Message.Text = FormatDe(LOCTEXT("MessageKingDied", "Le Roi de {0} est mort"), 0, Name, { Name });
			Message.NamedSlots.Add(Slot);
		}
		break;
	case EHOLForumEventKind::CrusadeCalled:
	{
		const int32 Target = Event.OtherSlot;
		if (bOwn)
		{
			Message.Text = LOCTEXT("MessageOwnCrusade", "Vous lancez une croisade");
		}
		else if (Target != INDEX_NONE && Target == ViewerSlot)
		{
			Message.Text = FText::Format(LOCTEXT("MessageCrusadeAgainstYou", "{0} lance une croisade contre vous"), Name);
			Message.NamedSlots.Add(Slot);
		}
		else if (Target != INDEX_NONE)
		{
			Message.Text = FText::Format(LOCTEXT("MessageCrusadeAgainst", "{0} lance une croisade contre {1}"), Name, GetPlayerName(Config, Target, ViewerSlot));
			Message.NamedSlots.Add(Slot);
			Message.NamedSlots.Add(Target);
		}
		else
		{
			Message.Text = FText::Format(LOCTEXT("MessageCrusade", "{0} lance une croisade"), Name);
			Message.NamedSlots.Add(Slot);
		}
		break;
	}
	case EHOLForumEventKind::Defeated:
	default:
		// Answer B (Q-disconnect-left): one kind for every defeat, the reason picks the text.
		if (Event.Reason == EHOLForumEventReason::Disconnected)
		{
			if (bOwn)
			{
				Message.Text = LOCTEXT("MessageOwnLeft", "Vous avez quitt\u00e9 la partie");
			}
			else
			{
				Message.Text = FText::Format(LOCTEXT("MessageLeft", "{0} a quitt\u00e9 la partie"), Name);
				Message.NamedSlots.Add(Slot);
			}
		}
		else if (bOwn)
		{
			Message.Text = LOCTEXT("MessageOwnDefeated", "Vous êtes vaincu");
		}
		else
		{
			Message.Text = FText::Format(LOCTEXT("MessageDefeated", "{0} est vaincu"), Name);
			Message.NamedSlots.Add(Slot);
		}
		break;
	}
	Message.Shown = FString::Printf(TEXT("Message: %s%s"), *Message.Text.ToString(), Message.bAlert ? TEXT(" (alert)") : TEXT(""));
	return Message;
}

FHOLForumMessage HOLForumMessages::GetTributeMessage(const int32 GiverSlot, const int32 Resource, const int32 Arrives, const int32 Tax, const FHOLMatchConfig& Config, const int32 ReceiverSlot)
{
	FText Name;
	switch (Resource)
	{
	case 0:
		Name = LOCTEXT("TributeFood", "nourriture");
		break;
	case 1:
		Name = LOCTEXT("TributeWood", "bois");
		break;
	case 2:
		Name = LOCTEXT("TributeStone", "pierre");
		break;
	default:
		Name = LOCTEXT("TributeGold", "or");
		break;
	}
	FHOLForumMessage Message;
	Message.Text = FText::Format(LOCTEXT("MessageTribute", "{0} vous a offert {1} {2} (taxe {3})"), GetPlayerName(Config, GiverSlot, ReceiverSlot), Arrives, Name, Tax);
	Message.NamedSlots.Add(GiverSlot);
	Message.Shown = FString::Printf(TEXT("Tribute message: %s"), *Message.Text.ToString());
	return Message;
}

FHOLForumMessage HOLForumMessages::GetSignalMessage(const int32 SenderSlot, const int32 Kind, const FHOLMatchConfig& Config, const int32 ViewerSlot)
{
	FText Label;
	switch (Kind)
	{
	case 1:
		Label = LOCTEXT("SignalAttack", "Attaque ici");
		break;
	case 2:
		Label = LOCTEXT("SignalDefend", "Défends ici");
		break;
	case 3:
		Label = LOCTEXT("SignalNeedHelp", "Besoin d'aide");
		break;
	case 4:
		Label = LOCTEXT("SignalRally", "Regroupement");
		break;
	case 5:
		Label = LOCTEXT("SignalScout", "Éclaire ici");
		break;
	default:
		Label = LOCTEXT("SignalNeutral", "Signal");
		break;
	}
	FHOLForumMessage Message;
	Message.Text = FText::Format(LOCTEXT("MessageSignal", "{0} : {1}"), GetPlayerName(Config, SenderSlot, ViewerSlot), Label);
	Message.NamedSlots.Add(SenderSlot);
	Message.Shown = FString::Printf(TEXT("Signal message: %s"), *Message.Text.ToString());
	return Message;
}
FHOLForumMessage HOLForumMessages::GetChatMessage(const int32 SenderSlot, const int32 Channel, const FString& ChatText, const FHOLMatchConfig& Config, const int32 ViewerSlot)
{
	// The channel's tag before the text; All has none (the look is the user's, Retours/Q-chat-ui.md).
	FText Tag;
	if (Channel == 1)
	{
		Tag = LOCTEXT("ChatAllies", "(Alliés) ");
	}
	else if (Channel == 2)
	{
		Tag = LOCTEXT("ChatPrivate", "(Privé) ");
	}
	FHOLForumMessage Message;
	Message.Text = FText::Format(LOCTEXT("MessageChat", "{0} : {1}{2}"), GetPlayerName(Config, SenderSlot, ViewerSlot), Tag, FText::AsCultureInvariant(ChatText));
	Message.NamedSlots.Add(SenderSlot);
	Message.Shown = FString::Printf(TEXT("Chat message: %s"), *Message.Text.ToString());
	return Message;
}

FHOLForumMessage HOLForumMessages::GetHeroReadyMessage()
{
	FHOLForumMessage Message;
	Message.Text = LOCTEXT("MessageHeroReady", "Votre héros est prêt à revenir");
	Message.Shown = FString::Printf(TEXT("Hero message: %s"), *Message.Text.ToString());
	return Message;
}

TArray<FHOLForumMessage> HOLForumMessages::GetHeroLevelMessages(const int32 OldLevel, const int32 NewLevel, const FText& HeroName)
{
	TArray<FHOLForumMessage> Messages;
	if (NewLevel <= OldLevel)
	{
		return Messages;
	}
	FHOLForumMessage Level;
	// CELEBORN-1925: the hero's own name (the Damned Lord for the Legions), given by the caller from the faction table.
	Level.Text = FText::Format(LOCTEXT("MessageHeroLevel", "{0} : niveau {1}"), HeroName, FText::AsNumber(NewLevel));
	Messages.Add(Level);
	for (int32 Tier = 0; Tier < UE_ARRAY_COUNT(HeroTierLevels); ++Tier)
	{
		if (OldLevel < HeroTierLevels[Tier] && NewLevel >= HeroTierLevels[Tier])
		{
			FHOLForumMessage Reached;
			Reached.Text = FText::Format(LOCTEXT("MessageHeroTier", "Palier {0} atteint"), FText::AsNumber(Tier + 1));
			Messages.Add(Reached);
		}
	}
	for (FHOLForumMessage& Message : Messages)
	{
		Message.Shown = FString::Printf(TEXT("Hero message: %s"), *Message.Text.ToString());
	}
	return Messages;
}

#undef LOCTEXT_NAMESPACE

int32 FHOLHeroLevelWatch::Update(const int32 Slot, const int32 Level)
{
	if (Slot < 0)
	{
		return 0;
	}
	if (!Seen.IsValidIndex(Slot))
	{
		Seen.SetNumZeroed(Slot + 1);
	}
	const int32 Before = Seen[Slot];
	Seen[Slot] = Level;
	// Up from a level seen (1 at least); the first one seen, or none (0), is no level up.
	return Before >= 1 && Level > Before ? Before : 0;
}

bool FHOLHeroCryWatch::Update(const int32 Slot, const int32 Cries)
{
	if (Slot < 0)
	{
		return false;
	}
	while (!Seen.IsValidIndex(Slot))
	{
		Seen.Add(INDEX_NONE);
	}
	const int32 Before = Seen[Slot];
	Seen[Slot] = Cries;
	// Forward of the count seen, within half the wrap of 256 (a count going back is a reset, not a cry).
	const int32 Forward = (Cries - Before + 256) % 256;
	return Before >= 0 && Forward >= 1 && Forward < 128;
}

bool FHOLHeroReadyWatch::Update(const int32 ViewerSlot, const EHOLHeroState State)
{
	// A spectator has no hero: never (its Seen forgotten).
	const EHOLHeroState Now = ViewerSlot == INDEX_NONE ? EHOLHeroState::None : State;
	const bool bNewlyReady = Now == EHOLHeroState::ReadyToReturn && Seen != EHOLHeroState::ReadyToReturn;
	Seen = Now;
	return bNewlyReady;
}

const TCHAR* HOLForumMessages::GetKindName(const EHOLForumEventKind Kind)
{
	switch (Kind)
	{
	case EHOLForumEventKind::Fell: return TEXT("Fell");
	case EHOLForumEventKind::HoldStarted: return TEXT("HoldStarted");
	case EHOLForumEventKind::Razed: return TEXT("Razed");
	case EHOLForumEventKind::Defeated: return TEXT("Defeated");
	case EHOLForumEventKind::KingDied: return TEXT("KingDied");
	case EHOLForumEventKind::CrusadeCalled: return TEXT("CrusadeCalled");
	default: return TEXT("?");
	}
}

bool HOLForumMessages::ShouldAnnounceHold(const FHOLForumState& State, uint8& Announced)
{
	// The count back at 0, or no hold: the ruin's announcements forgotten.
	if (!State.IsDown() || State.Hold == EHOLForumHold::None || (State.HoldSteps <= 0 && State.Hold != EHOLForumHold::Holding))
	{
		Announced = 0;
		return false;
	}
	const int32 Holder = State.HolderSlot;
	if (State.Hold != EHOLForumHold::Holding || Holder < 0 || Holder >= FHOLMatchConfig::MaxSlots || (Announced & (1 << Holder)))
	{
		return false;
	}
	Announced |= 1 << Holder;
	return true;
}

TArray<HOLForumMessages::FPiece> HOLForumMessages::SplitNames(const FHOLForumMessage& Message, const int32 ViewerSlot)
{
	return SplitNames(Message, ViewerSlot, FHOLMatchConfig());
}

TArray<HOLForumMessages::FPiece> HOLForumMessages::SplitNames(const FHOLForumMessage& Message, const int32 ViewerSlot, const FHOLMatchConfig& Config)
{
	TArray<FPiece> Pieces;
	const FString Text = Message.Text.ToString();
	int32 From = 0;
	for (const int32 Slot : Message.NamedSlots)
	{
		const FString Name = GetPlayerName(Config, Slot, ViewerSlot).ToString();
		const int32 At = Name.IsEmpty() ? INDEX_NONE : Text.Find(Name, ESearchCase::CaseSensitive, ESearchDir::FromStart, From);
		if (At == INDEX_NONE)
		{
			continue;
		}
		if (At > From)
		{
			Pieces.Add({ Text.Mid(From, At - From), INDEX_NONE });
		}
		Pieces.Add({ Name, Slot });
		From = At + Name.Len();
	}
	if (From < Text.Len() || Pieces.IsEmpty())
	{
		Pieces.Add({ Text.Mid(From), INDEX_NONE });
	}
	return Pieces;
}

void FHOLForumThread::Add(const FHOLForumMessage& Message, const double NowSeconds, const int32 Slot)
{
	Lines.Add({ Message, NowSeconds, Slot });
	if (Lines.Num() > MaxLines)
	{
		Lines.RemoveAt(0, Lines.Num() - MaxLines);
	}
}

void FHOLForumThread::AddText(const FText& Text, const double Seconds, const double NowSeconds)
{
	FHOLForumMessage Message;
	Message.Text = Text;
	Message.LineSeconds = Seconds > 0.0 ? Seconds : FHOLForumMessage::DefaultLineSeconds;
	Add(Message, NowSeconds);
}

bool FHOLForumThread::Expire(const double NowSeconds)
{
	return Lines.RemoveAll([NowSeconds](const FHOLForumThreadLine& Line) { return NowSeconds - Line.AddedSeconds >= Line.Message.LineSeconds; }) > 0;
}

float FHOLForumThread::GetOpacity(const FHOLForumThreadLine& Line, const double NowSeconds)
{
	const double Left = Line.Message.LineSeconds - (NowSeconds - Line.AddedSeconds);
	return static_cast<float>(FMath::Clamp(Left / FadeSeconds, 0.0, 1.0));
}

FString FHOLForumThread::Describe() const
{
	return FString::Printf(TEXT("[%s]"), *FString::JoinBy(Lines, TEXT(" | "), [](const FHOLForumThreadLine& Line) { return Line.Message.Text.ToString(); }));
}

bool FHOLForumAlert::Show(const FHOLForumMessage& InMessage, const int32 InSlot, const bool bMatchOverForViewer, const double NowSeconds)
{
	// D202: the end banner holds the screen then; a spectator's messages are never alerts (GetMessage).
	if (!InMessage.bAlert || bMatchOverForViewer)
	{
		return false;
	}
	// V4.5b: one sound for alerts coming less than SoundGapSeconds apart (it goes with the first one's banner).
	const bool bWithSound = NowSeconds - LastArrivalSeconds >= SoundGapSeconds;
	LastArrivalSeconds = NowSeconds;
	Waiting.Add({ InMessage, InSlot, bWithSound });
	if (Waiting.Num() > MaxWaiting)
	{
		// The oldest waiting dropped; its sound, if it had one, goes to the next (a burst keeps its one sound).
		const bool bDroppedSound = Waiting[0].bSound;
		Waiting.RemoveAt(0);
		Waiting[0].bSound = Waiting[0].bSound || bDroppedSound;
	}
	return Advance(NowSeconds, bMatchOverForViewer);
}

bool FHOLForumAlert::Advance(const double NowSeconds, const bool bMatchOverForViewer)
{
	if (bMatchOverForViewer)
	{
		Waiting.Reset();
		return false;
	}
	// The shown banner kept MinSeconds at least before the next waiting one replaces it.
	if (Waiting.IsEmpty() || (bShown && NowSeconds - AddedSeconds < MinSeconds))
	{
		return false;
	}
	const FWaiting Next = Waiting[0];
	Waiting.RemoveAt(0);
	Message = Next.Message;
	Slot = Next.Slot;
	bSound = Next.bSound;
	AddedSeconds = NowSeconds;
	bShown = true;
	return true;
}

bool FHOLForumAlert::Expire(const double NowSeconds)
{
	if (!bShown || NowSeconds - AddedSeconds < ShowSeconds || !Waiting.IsEmpty())
	{
		return false;
	}
	bShown = false;
	return true;
}

float FHOLForumAlert::GetOpacity(const double NowSeconds) const
{
	if (!bShown)
	{
		return 0.f;
	}
	const double Left = ShowSeconds - (NowSeconds - AddedSeconds);
	return static_cast<float>(FMath::Clamp(Left / FadeSeconds, 0.0, 1.0));
}

FString FHOLForumAlert::Describe() const
{
	return bShown ? FString::Printf(TEXT("%s (slot %d)"), *Message.Text.ToString(), Slot) : FString(TEXT("none"));
}
