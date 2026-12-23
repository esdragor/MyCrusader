// PT5 (D725, D1118): the end-of-match survey's rules, written once for the server, the solo game and the screen (Script/Net/HOLSurveyServer.as,
// Script/UI/HOLSurveyScreen.as). 13 questions: the 10 of GDD § 17.1 in their order, then the match's length (1 too short, 3 right, 5 too long), fun and
// readability; each answer is -1 (no answer), 0 (not applicable) or 1 to 5; a free note of 280 characters at most. The server refuses a spectator, a value
// out of range, a note too long, an incomplete answer, and everything while hol.Survey.Enabled is 0. "Not applicable" is preselected from what the client
// knows (FHOLSurveyFacts): without PT1 / PT2 only the Catastrophe option and the factions played are known; duels and the hero's deaths stay open (no data).
// The file Saved/Surveys/<MatchId>.json holds one section per player named after him; a new answer of the same player replaces the previous one.
// Tested in Script/Match/HOLSurveyRules_Test.as.

// What the client knows when the survey opens, for the "not applicable" preselection. A fact not known (no data yet without PT1 / PT2) leaves its question open.
struct FHOLSurveyFacts
{
	bool bCatastropheKnown = false;
	bool bCatastrophe = false;
	// Factions played by the slots held (0: not known).
	int Factions = 0;
	bool bDuelsKnown = false;
	int Duels = 0;
	bool bHeroDeathsKnown = false;
	int HeroDeaths = 0;
}

// One player's answer as the server keeps it.
struct FHOLSurveyEntry
{
	FString Name;
	int Slot = -1;
	TArray<int> Answers;
	FString Note;
}

// The answers of one match on the server (or the solo game): the file's id and one entry per player.
struct FHOLSurveyBookState
{
	FString MatchId;
	TArray<FHOLSurveyEntry> Entries;
}

namespace HOLSurvey
{
	int QuestionCount() { return 13; }
	int NoAnswer() { return -1; }
	int NotApplicable() { return 0; }
	int MaxScore() { return 5; }
	int MaxNoteLength() { return 280; }

	// The questions' ids, in the file's and the manager's order (Manager/PROTOCOL.md, "Questionnaire de fin de partie").
	FString QuestionId(int Index)
	{
		switch (Index)
		{
			case 0: return "hero";
			case 1: return "death";
			case 2: return "resurrection";
			case 3: return "duel";
			case 4: return "progression";
			case 5: return "economy";
			case 6: return "army";
			case 7: return "volcano";
			case 8: return "snowball";
			case 9: return "factions";
			case 10: return "length";
			case 11: return "fun";
			case 12: return "readability";
		}
		return "";
	}

	int QuestionIndex(const FString& Id)
	{
		for (int Index = 0; Index < QuestionCount(); Index++)
		{
			if (QuestionId(Index) == Id)
				return Index;
		}
		return -1;
	}

	// The questions as GDD § 17.1 words them, then the 3 general ones (D725).
	FText QuestionText(int Index)
	{
		switch (Index)
		{
			case 0: return NSLOCTEXT("HOLSurvey", "QHero", "Héros : est-il important sans être obligatoire ?");
			case 1: return NSLOCTEXT("HOLSurvey", "QDeath", "Mort : est-elle suffisamment punitive ?");
			case 2: return NSLOCTEXT("HOLSurvey", "QResurrection", "Résurrection : le délai crée-t-il une fenêtre intéressante ?");
			case 3: return NSLOCTEXT("HOLSurvey", "QDuel", "Duel : apporte-t-il une vraie décision plutôt qu'une obligation ?");
			case 4: return NSLOCTEXT("HOLSurvey", "QProgression", "Progression : le niveau donne-t-il une sensation de progression sans ressembler à un système d'âges ?");
			case 5: return NSLOCTEXT("HOLSurvey", "QEconomy", "Économie : les ressources créent-elles suffisamment de décisions ?");
			case 6: return NSLOCTEXT("HOLSurvey", "QArmy", "Armée : les combats restent-ils intéressants sans le héros ?");
			case 7: return NSLOCTEXT("HOLSurvey", "QVolcano", "Volcan : l'événement crée-t-il une opportunité plutôt qu'une frustration ?");
			case 8: return NSLOCTEXT("HOLSurvey", "QSnowball", "Snowball : un avantage est-il puissant sans devenir irréversible ?");
			case 9: return NSLOCTEXT("HOLSurvey", "QFactions", "Factions : chaque faction offre-t-elle une façon réellement différente de jouer ?");
			case 10: return NSLOCTEXT("HOLSurvey", "QLength", "Durée : la partie était-elle trop courte (1), bien (3) ou trop longue (5) ?");
			case 11: return NSLOCTEXT("HOLSurvey", "QFun", "Plaisir : avez-vous pris plaisir à cette partie ?");
			case 12: return NSLOCTEXT("HOLSurvey", "QReadability", "Lisibilité : compreniez-vous ce qui se passait à l'écran ?");
		}
		return FText();
	}

	// The screen's other texts by key: Heading, Intro, NotApplicable, NoteLabel, Send, Skip.
	FText Text(const FString& Key)
	{
		if (Key == "Heading") return NSLOCTEXT("HOLSurvey", "Heading", "Questionnaire de fin de partie (prototype)");
		if (Key == "Intro") return NSLOCTEXT("HOLSurvey", "Intro", "1 = pas du tout, 5 = tout à fait ; « Sans objet » si la question ne vous concerne pas. Échap : passer.");
		if (Key == "NotApplicable") return NSLOCTEXT("HOLSurvey", "NotApplicable", "Sans objet");
		if (Key == "NoteLabel") return NSLOCTEXT("HOLSurvey", "NoteLabel", "Note libre (280 caractères au plus) :");
		if (Key == "Send") return NSLOCTEXT("HOLSurvey", "Send", "Envoyer");
		if (Key == "Skip") return NSLOCTEXT("HOLSurvey", "Skip", "Passer");
		return FText();
	}

	// Why the server refuses an answer: 0 accepted, 1 the survey switched off (hol.Survey.Enabled 0), 2 no slot (a spectator), 3 not 13 answers,
	// 4 a value out of -1..5, 5 a note over 280 characters, 6 no player name. Checked in this order.
	int Refusal(bool bEnabled, int Slot, const FString& Name, const TArray<int>& Answers, const FString& Note)
	{
		if (!bEnabled)
			return 1;
		if (Slot < 0)
			return 2;
		if (Answers.Num() != QuestionCount())
			return 3;
		for (int Index = 0; Index < Answers.Num(); Index++)
		{
			if (Answers[Index] < NoAnswer() || Answers[Index] > MaxScore())
				return 4;
		}
		if (Note.Len() > MaxNoteLength())
			return 5;
		if (Name.IsEmpty())
			return 6;
		return 0;
	}

	FString RefusalName(int Refusal)
	{
		switch (Refusal)
		{
			case 0: return "accepted";
			case 1: return "survey off";
			case 2: return "spectator";
			case 3: return "not 13 answers";
			case 4: return "value out of range";
			case 5: return "note too long";
			case 6: return "no name";
		}
		return "unknown";
	}

	// "Not applicable" where the facts say the question has no matter (D725): no duel played (4), no Catastrophe (8), one faction (10), the hero never
	// dead (2); everything else, and every fact not known, left open (-1).
	TArray<int> Preselect(const FHOLSurveyFacts& Facts)
	{
		TArray<int> Answers;
		for (int Index = 0; Index < QuestionCount(); Index++)
			Answers.Add(NoAnswer());
		if (Facts.bDuelsKnown && Facts.Duels == 0)
			Answers[QuestionIndex("duel")] = NotApplicable();
		if (Facts.bCatastropheKnown && !Facts.bCatastrophe)
			Answers[QuestionIndex("volcano")] = NotApplicable();
		if (Facts.Factions == 1)
			Answers[QuestionIndex("factions")] = NotApplicable();
		if (Facts.bHeroDeathsKnown && Facts.HeroDeaths == 0)
			Answers[QuestionIndex("death")] = NotApplicable();
		return Answers;
	}

	// D1118: the survey opens by itself when the statistics screen closes: switched on, the match known and over, the local player holding a slot.
	// D1119: once per match: after Send or Skip (Escape) it does not open again, even when the statistics are opened again.
	bool ShouldOpenAfterStats(bool bEnabled, bool bKnown, bool bMatchOver, int MySlot, bool bAlreadyDone)
	{
		return bEnabled && bKnown && bMatchOver && MySlot >= 0 && !bAlreadyDone;
	}

	// D1119: the name an answer carries: in the solo game the name saved in the game's settings (the Multiplayer screen's), when one is saved, instead of
	// the PlayerState's default (a number such as "257"); on a network server the player's name there, as it is.
	FString NameForAnswer(bool bSolo, const FString& PlayerStateName, const FString& SettingsName)
	{
		const FString Saved = SettingsName.TrimStartAndEnd();
		if (bSolo && !Saved.IsEmpty())
			return Saved;
		return PlayerStateName;
	}

	// A JSON string, quoted: backslashes, quotes, new lines, returns and tabs escaped.
	FString JsonString(const FString& Text)
	{
		FString Escaped = Text.Replace("\\", "\\\\");
		Escaped = Escaped.Replace("\"", "\\\"");
		Escaped = Escaped.Replace("\n", "\\n");
		Escaped = Escaped.Replace("\r", "\\r");
		Escaped = Escaped.Replace("\t", "\\t");
		return "\"" + Escaped + "\"";
	}

	FString AnswersJson(const TArray<int>& Answers)
	{
		FString Json = "[";
		for (int Index = 0; Index < Answers.Num(); Index++)
		{
			if (Index > 0)
				Json += ",";
			Json += f"{Answers[Index]}";
		}
		return Json + "]";
	}

	// Saved/Surveys/<MatchId>.json: the match's id, the questions' ids, one section per player named after him.
	FString FileJson(const FHOLSurveyBookState& Book)
	{
		FString Questions = "[";
		for (int Index = 0; Index < QuestionCount(); Index++)
		{
			if (Index > 0)
				Questions += ", ";
			Questions += JsonString(QuestionId(Index));
		}
		Questions += "]";
		FString Json = "{\n  \"matchId\": " + JsonString(Book.MatchId) + ",\n  \"questions\": " + Questions + ",\n  \"players\": {";
		for (int Index = 0; Index < Book.Entries.Num(); Index++)
		{
			const FHOLSurveyEntry& Entry = Book.Entries[Index];
			Json += Index > 0 ? ",\n    " : "\n    ";
			const FString SlotText = f"{Entry.Slot}";
			Json += JsonString(Entry.Name) + ": {\"slot\": " + SlotText + ", \"answers\": " + AnswersJson(Entry.Answers) + ", \"note\": " + JsonString(Entry.Note) + "}";
		}
		return Json + "\n  }\n}\n";
	}

	// The body of POST /surveys (Manager/PROTOCOL.md).
	FString ManagerBody(const FString& MatchId, const FHOLSurveyEntry& Entry, const FString& GameVersion, bool bSolo)
	{
		return "{\"matchId\": " + JsonString(MatchId) + ", \"playerName\": " + JsonString(Entry.Name) + ", \"answers\": " + AnswersJson(Entry.Answers)
			+ ", \"note\": " + JsonString(Entry.Note) + ", \"gameVersion\": " + JsonString(GameVersion) + ", \"solo\": " + (bSolo ? "true" : "false") + "}";
	}

	// One entry per player: a new answer of the same name replaces the previous one in its place.
	void Put(TArray<FHOLSurveyEntry>& Entries, const FHOLSurveyEntry& Entry)
	{
		for (int Index = 0; Index < Entries.Num(); Index++)
		{
			if (Entries[Index].Name == Entry.Name)
			{
				Entries[Index] = Entry;
				return;
			}
		}
		Entries.Add(Entry);
	}

	// The answers as the logs and the test command write them: "4,3,0,-1,...".
	FString AnswersLine(const TArray<int>& Answers)
	{
		FString Line = "";
		for (int Index = 0; Index < Answers.Num(); Index++)
		{
			if (Index > 0)
				Line += ",";
			Line += f"{Answers[Index]}";
		}
		return Line;
	}
}
