// The "How to play" screen's rules (Tutoriel.md prio:308, D1063 form 4, D1064): six pages outside a match (Economy, Base, Units, Hero,
// Duel, Victory), a short text and an image per page, the navigation (Next, Previous, Back) and a pointer to the Factions page instead
// of faction sheets. Texts: French source here (NSLOCTEXT, namespace HOLHowToPlay, gathered from Script/), English and Japanese in
// Tools/Localization/fill_po.py and Content/Localization/Game/{en,ja}/Game.po. The screen is HOLHowToPlayScreen.as.
// Images: none yet (Placeholders.txt, one line per page); ImageKey names the one each page will show.

struct FHOLHowToPlayState
{
	int Page = 0;
	bool bOpen = false;
}

namespace HOLHowToPlayRules
{
	int PageCount()
	{
		return 6;
	}

	FName PageId(int Page)
	{
		if (Page == 0) return n"Economy";
		if (Page == 1) return n"Base";
		if (Page == 2) return n"Units";
		if (Page == 3) return n"Hero";
		if (Page == 4) return n"Duel";
		if (Page == 5) return n"Victory";
		return NAME_None;
	}

	// The image the page will show (none yet: the screen draws an empty frame, Placeholders.txt).
	FString ImageKey(int Page)
	{
		return "HowToPlay_" + PageId(Page).ToString();
	}

	FHOLHowToPlayState Open()
	{
		FHOLHowToPlayState State;
		State.Page = 0;
		State.bOpen = true;
		return State;
	}

	bool IsFirst(int Page)
	{
		return Page <= 0;
	}

	bool IsLast(int Page)
	{
		return Page >= PageCount() - 1;
	}

	// Next and Previous stop on the last and first page; Back closes the screen; any other action changes nothing.
	FHOLHowToPlayState Apply(FHOLHowToPlayState State, FName Action)
	{
		FHOLHowToPlayState Out = State;
		if (!Out.bOpen)
			return Out;
		if (Action == n"Next" && !IsLast(Out.Page))
			Out.Page++;
		else if (Action == n"Previous" && !IsFirst(Out.Page))
			Out.Page--;
		else if (Action == n"Back")
			Out.bOpen = false;
		return Out;
	}

	// Every key of the screen: a title and a body per page, the Factions note, the heading and the three buttons.
	TArray<FString> TextKeys()
	{
		TArray<FString> Keys;
		for (int Page = 0; Page < PageCount(); Page++)
		{
			Keys.Add("Title_" + PageId(Page).ToString());
			Keys.Add("Body_" + PageId(Page).ToString());
		}
		Keys.Add("Factions");
		Keys.Add("Heading");
		Keys.Add("Previous");
		Keys.Add("Next");
		Keys.Add("Back");
		return Keys;
	}

	FText Title(int Page)
	{
		return Text("Title_" + PageId(Page).ToString());
	}

	FText Body(int Page)
	{
		return Text("Body_" + PageId(Page).ToString());
	}

	// The French source of each key (NSLOCTEXT: the gather reads the literals, so one line per key).
	FText Text(const FString& Key)
	{
		if (Key == "Heading") return NSLOCTEXT("HOLHowToPlay", "Heading", "Comment jouer");
		if (Key == "Previous") return NSLOCTEXT("HOLHowToPlay", "Previous", "Précédent");
		if (Key == "Next") return NSLOCTEXT("HOLHowToPlay", "Next", "Suivant");
		if (Key == "Back") return NSLOCTEXT("HOLHowToPlay", "Back", "Retour");
		if (Key == "Factions") return NSLOCTEXT("HOLHowToPlay", "Factions", "Chaque faction a ses unités et ses pouvoirs : voyez la page Factions de l'écran titre.");
		if (Key == "Title_Economy") return NSLOCTEXT("HOLHowToPlay", "Title_Economy", "Économie");
		if (Key == "Body_Economy") return NSLOCTEXT("HOLHowToPlay", "Body_Economy", "Vos paysans récoltent la nourriture, le bois, la pierre et l'or, et les rapportent au Forum ou à un dépôt. Formez des paysans sans arrêt au début de la partie.");
		if (Key == "Title_Base") return NSLOCTEXT("HOLHowToPlay", "Title_Base", "Construction et base");
		if (Key == "Body_Base") return NSLOCTEXT("HOLHowToPlay", "Body_Base", "Choisissez des paysans, puis un bâtiment dans la grille en bas de l'écran, et posez-le sur le sol. Les maisons logent votre population ; les autres bâtiments forment des unités ou recherchent des technologies.");
		if (Key == "Title_Units") return NSLOCTEXT("HOLHowToPlay", "Title_Units", "Unités et contrôle");
		if (Key == "Body_Units") return NSLOCTEXT("HOLHowToPlay", "Body_Units", "Clic gauche ou rectangle pour choisir, clic droit pour déplacer ou attaquer. Maj et un chiffre créent un groupe ; le chiffre seul le rappelle.");
		if (Key == "Title_Hero") return NSLOCTEXT("HOLHowToPlay", "Title_Hero", "Héros");
		if (Key == "Body_Hero") return NSLOCTEXT("HOLHowToPlay", "Body_Hero", "Votre héros gagne de l'expérience en combattant et en explorant ; chaque niveau lui donne un point de talent, et les niveaux 3, 6 et 9 ouvrent un nouveau palier. Mort, il revient au Forum après un délai ; de l'or le ramène plus tôt.");
		if (Key == "Title_Duel") return NSLOCTEXT("HOLHowToPlay", "Title_Duel", "Duel de héros");
		if (Key == "Body_Duel") return NSLOCTEXT("HOLHowToPlay", "Body_Duel", "Votre héros peut défier un héros ennemi proche, loin de tout Forum. L'adversaire accepte ou refuse ; refuser baisse un peu le moral de ses troupes. Nul ne peut aider les duellistes : le vaincu meurt, les troupes du vainqueur reprennent courage.");
		if (Key == "Title_Victory") return NSLOCTEXT("HOLHowToPlay", "Title_Victory", "Victoire");
		if (Key == "Body_Victory") return NSLOCTEXT("HOLHowToPlay", "Body_Victory", "Le Forum de chaque joueur a des vies : 2 au départ, une de plus à chaque palier. Abattu, il perd une vie puis se relève ; tenez ses ruines pour lui en prendre une autre. Le joueur dont le Forum n'a plus de vie a perdu.");
		return FText::FromString("");
	}
}
