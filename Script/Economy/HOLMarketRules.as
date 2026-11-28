// The market's exchange rule (MarketInProgress.md M1, GDD 5.5, D70, D84): pure functions of a settings struct and a book of
// prices, tested alone in script (HOLMarketRules_Test.as). Whole numbers only, so that the server and the clients agree
// to the last gold piece. Resources by index as everywhere in script: 0 food, 1 wood, 2 stone, 3 gold (gold is the
// money: it has no price). The book is the game's single common price list (D84, one for every player, allies and
// enemies); the match keeps it (M4), this file only says how a trade moves it.

// The numbers of the exchange, one place (MK-Q1: the values are not settled, two presets are ready).
struct FHOLMarketSettings
{
	// Gold for one lot of each resource at rest (index = resource; the gold entry is unused).
	TArray<int> BasePrices;

	// How far one lot sold or bought moves its price (gold per lot).
	int Step = 0;

	// The tax, in percent of the price: a sale pays the price minus it, a purchase costs the price plus it.
	int FeePercent = 0;

	// The price never leaves [MinPrice, MaxPrice].
	int MinPrice = 0;
	int MaxPrice = 0;

	// The way back to the base: every RecoverEverySeconds seconds a price moves RecoverPoints toward its base. The match
	// counts the intervals (M4) and hands them to HOLMarket::Recover.
	int RecoverPoints = 0;
	int RecoverEverySeconds = 0;
}

// The common prices: gold for one lot, by resource.
struct FHOLMarketBook
{
	TArray<int> Prices;
}

// What one trade did, or why it did not.
struct FHOLMarketTrade
{
	// True when the trade is done.
	bool bOk = false;

	// Why not: "lots", "resource", "stock" (not enough to sell) or "gold" (not enough to buy); empty when done.
	FString Reason;

	// The gold that moved: earned by a sale, paid by a purchase; 0 when refused.
	int Gold = 0;

	// The goods that moved: leaving the stock in a sale, arriving in a purchase; 0 when refused.
	int Units = 0;

	// The book after the trade (the book given, unchanged, when refused).
	FHOLMarketBook Book;
}

namespace HOLMarket
{
	// Goods in one lot: trades are made of whole lots.
	const int Lot = 100;

	// The goods that can be traded: food, wood, stone (index 0 to 2); gold is what they trade against.
	const int TradableResources = 3;

	// The preset nobody asked for by name: C (MK-Q1 = C, D582).
	const int DefaultOption = 2;

	// The values of MK-Q1: option 0 = A (AoE2 style: every base price 100, tax 30 %, 3 points a lot, 1 point back every 10 s),
	// 1 = B (gentler: base 100, tax 20 %, 2 points a lot, 1 point back every 5 s), 2 = C (the user's answer, D582: base
	// prices food 80, wood 80, stone 120, gold 100, then as A). Anything else: C, the default.
	FHOLMarketSettings Preset(int Option)
	{
		FHOLMarketSettings Settings;
		for (int Resource = 0; Resource < 4; Resource++)
		{
			Settings.BasePrices.Add(100);
		}
		Settings.MinPrice = 20;
		Settings.MaxPrice = 300;
		Settings.RecoverPoints = 1;
		if (Option == 1)
		{
			Settings.FeePercent = 20;
			Settings.Step = 2;
			Settings.RecoverEverySeconds = 5;
		}
		else
		{
			Settings.FeePercent = 30;
			Settings.Step = 3;
			Settings.RecoverEverySeconds = 10;
			if (Option != 0)
			{
				Settings.BasePrices[0] = 80;
				Settings.BasePrices[1] = 80;
				Settings.BasePrices[2] = 120;
			}
		}
		return Settings;
	}

	// The settings the match plays with.
	FHOLMarketSettings DefaultSettings()
	{
		return Preset(DefaultOption);
	}
	// A book at rest: every price at its base.
	FHOLMarketBook NewBook(const FHOLMarketSettings& Settings)
	{
		FHOLMarketBook Book;
		for (int Resource = 0; Resource < 4; Resource++)
		{
			// A short array (a bridge struct) counts a missing price as 0.
			Book.Prices.Add(Resource < Settings.BasePrices.Num() ? Settings.BasePrices[Resource] : 0);
		}
		return Book;
	}

	// What a lot at this price pays when sold: the price minus the tax, rounded down.
	int SaleGold(int Price, int FeePercent)
	{
		return Price * (100 - FeePercent) / 100;
	}

	// What a lot at this price costs when bought: the price plus the tax, rounded up.
	int PurchaseGold(int Price, int FeePercent)
	{
		return (Price * (100 + FeePercent) + 99) / 100;
	}

	int ClampPrice(const FHOLMarketSettings& Settings, int Price)
	{
		return Math::Clamp(Price, Settings.MinPrice, Settings.MaxPrice);
	}

	// A refused trade: nothing moves, the book is the one given.
	FHOLMarketTrade Refuse(const FHOLMarketBook& Book, FString Reason)
	{
		FHOLMarketTrade Trade;
		Trade.Reason = Reason;
		Trade.Book = Book;
		return Trade;
	}

	// The refusal that comes before any price is read: lots not positive, or a resource that is not tradable. Empty if none.
	FString CheckRequest(int Resource, int Lots)
	{
		if (Lots <= 0)
		{
			return "lots";
		}
		if (Resource < 0 || Resource >= TradableResources)
		{
			return "resource";
		}
		return "";
	}

	// Sells Lots lots of Resource out of a stock of Stock, at the tax FeePercent (the settings' own for a usual player; a
	// lower one for the black market, D69). Each lot is paid at the price the one before left, and lowers it by a step.
	FHOLMarketTrade Sell(const FHOLMarketSettings& Settings, const FHOLMarketBook& Book, int Resource, int Lots, int Stock,
		int FeePercent)
	{
		FString Bad = CheckRequest(Resource, Lots);
		if (!Bad.IsEmpty())
		{
			return Refuse(Book, Bad);
		}
		if (Stock < Lots * Lot)
		{
			return Refuse(Book, "stock");
		}

		FHOLMarketTrade Trade;
		Trade.Book = Book;
		for (int Index = 0; Index < Lots; Index++)
		{
			int Price = Trade.Book.Prices[Resource];
			Trade.Gold += SaleGold(Price, FeePercent);
			Trade.Book.Prices[Resource] = ClampPrice(Settings, Price - Settings.Step);
		}
		Trade.Units = Lots * Lot;
		Trade.bOk = true;
		return Trade;
	}

	// Buys Lots lots of Resource with GoldStock gold, at the tax FeePercent. Each lot costs the price the one before left,
	// and raises it by a step.
	FHOLMarketTrade Buy(const FHOLMarketSettings& Settings, const FHOLMarketBook& Book, int Resource, int Lots, int GoldStock,
		int FeePercent)
	{
		FString Bad = CheckRequest(Resource, Lots);
		if (!Bad.IsEmpty())
		{
			return Refuse(Book, Bad);
		}

		FHOLMarketTrade Trade;
		Trade.Book = Book;
		for (int Index = 0; Index < Lots; Index++)
		{
			int Price = Trade.Book.Prices[Resource];
			Trade.Gold += PurchaseGold(Price, FeePercent);
			Trade.Book.Prices[Resource] = ClampPrice(Settings, Price + Settings.Step);
		}
		if (Trade.Gold > GoldStock)
		{
			return Refuse(Book, "gold");
		}
		Trade.Units = Lots * Lot;
		Trade.bOk = true;
		return Trade;
	}

	// Buys Lots lots of 100 GOLD of Resource (what the interface shows: "100 gold for X goods"; the user's correction of
	// 2026-11-01), at the tax FeePercent. Each lot gives Lot * Lot / (the lot's price plus the tax) goods, rounded down, at
	// the price the one before left, and raises it by a step. Gold = 100 per lot, Units = the goods that arrive.
	FHOLMarketTrade BuyWithGold(const FHOLMarketSettings& Settings, const FHOLMarketBook& Book, int Resource, int Lots,
		int GoldStock, int FeePercent)
	{
		FString Bad = CheckRequest(Resource, Lots);
		if (!Bad.IsEmpty())
		{
			return Refuse(Book, Bad);
		}
		if (GoldStock < Lots * Lot)
		{
			return Refuse(Book, "gold");
		}

		FHOLMarketTrade Trade;
		Trade.Book = Book;
		for (int Index = 0; Index < Lots; Index++)
		{
			int Price = Trade.Book.Prices[Resource];
			Trade.Units += Lot * Lot / PurchaseGold(Price, FeePercent);
			Trade.Book.Prices[Resource] = ClampPrice(Settings, Price + Settings.Step);
		}
		Trade.Gold = Lots * Lot;
		Trade.bOk = true;
		return Trade;
	}

	// One trade on a stock, the order's end of the chain (MIG-C++-FINAL): a sale is Sell, a purchase is BuyWithGold. Stock is
	// what is given up: the goods of Resource for a sale, the gold for a purchase. The caller moves the stock by the trade.
	FHOLMarketTrade Apply(const FHOLMarketSettings& Settings, const FHOLMarketBook& Book, int Resource, int Lots, bool bBuy,
		int Stock, int FeePercent)
	{
		if (bBuy)
		{
			return BuyWithGold(Settings, Book, Resource, Lots, Stock, FeePercent);
		}
		return Sell(Settings, Book, Resource, Lots, Stock, FeePercent);
	}

	// The way back to rest: after Intervals intervals (RecoverEverySeconds seconds each) every price has moved
	// RecoverPoints per interval toward its base, never past it.
	FHOLMarketBook Recover(const FHOLMarketSettings& Settings, const FHOLMarketBook& Book, int Intervals)
	{
		FHOLMarketBook Later = Book;
		int Move = Math::Max(0, Intervals) * Settings.RecoverPoints;
		for (int Resource = 0; Resource < Later.Prices.Num() && Resource < Settings.BasePrices.Num(); Resource++)
		{
			int Base = Settings.BasePrices[Resource];
			int Price = Later.Prices[Resource];
			if (Price < Base)
			{
				Later.Prices[Resource] = Math::Min(Base, Price + Move);
			}
			else if (Price > Base)
			{
				Later.Prices[Resource] = Math::Max(Base, Price - Move);
			}
		}
		return Later;
	}

	// D69 (GDD 13.5, "marche noir"): the Shadow Circle trades at a better rate than the other factions; the market and its book stay common (D70).
	// The tax a faction pays: the settings' own for everybody, the black market's for the Shadow Circle (never above the settings' own).
	// The black market's tax: 20 %, the gentle preset's own (Preset 1), PROVISIONAL (D345: the user has not chosen the value).
	int BlackMarketFeePercent()
	{
		return 20;
	}

	int FeePercentFor(const FHOLMarketSettings& Settings, EHOLFaction Faction)
	{
		if (Faction == EHOLFaction::ShadowCircle)
		{
			return Math::Min(Settings.FeePercent, BlackMarketFeePercent());
		}
		return Settings.FeePercent;
	}
}
