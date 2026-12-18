// The duel's challenge window texts (CELEBORN-1155, Tutoriel / localisation prio:313): the title of a challenge received or sent, the
// countdown and the two buttons. French source here (NSLOCTEXT, namespace HOLDuelWindow, gathered from Script/), English and Japanese in
// Tools/Localization/fill_po.py and Content/Localization/Game/{en,ja}/Game.po. The window is built in HOLGameScreenScript.as (BuildDuelWindow,
// ShowDuel). Helpers live in a namespace (a function name twice in the script folder drops the whole compilation).

namespace HOLDuelWindowTexts
{
	TArray<FString> TextKeys()
	{
		TArray<FString> Keys;
		Keys.Add("Accept");
		Keys.Add("Refuse");
		Keys.Add("TitleIncoming");
		Keys.Add("TitleSent");
		Keys.Add("Timer");
		return Keys;
	}

	// The French source of each key (NSLOCTEXT: the gather reads the literals, so one line per key).
	FText Text(const FString& Key)
	{
		if (Key == "Accept") return NSLOCTEXT("HOLDuelWindow", "Accept", "Accepter");
		if (Key == "Refuse") return NSLOCTEXT("HOLDuelWindow", "Refuse", "Refuser");
		if (Key == "TitleIncoming") return NSLOCTEXT("HOLDuelWindow", "TitleIncoming", "Le héros du joueur {0} te défie en duel");
		if (Key == "TitleSent") return NSLOCTEXT("HOLDuelWindow", "TitleSent", "Défi envoyé au héros du joueur {0}");
		if (Key == "Timer") return NSLOCTEXT("HOLDuelWindow", "Timer", "{0} s");
		return FText::FromString("");
	}

	// The window's title: the opponent is named by his player number (OpponentSlot is zero-based).
	FText Title(bool bIncoming, int OpponentSlot)
	{
		return FText::Format(Text(bIncoming ? "TitleIncoming" : "TitleSent"), FText::FromString(f"{OpponentSlot + 1}"));
	}

	// The countdown line under the title.
	FText Timer(int SecondsLeft)
	{
		return FText::Format(Text("Timer"), FText::FromString(f"{SecondsLeft}"));
	}
}
