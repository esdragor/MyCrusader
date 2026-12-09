// Stealth grove look (D824 Q3 B): the low trees of a bosquet. WHERE a tree stands is the rule HOLStealth::GroveTreePositions (HOLStealthRules.as);
// this file carries it to the screen: once per match, for every zone of the map, one tree is put on each position the rule gives, in script only.
// Not here: the zones of a map (HOLStealthFilter.as), the outline of a zone (HOLStealthOutline.as).

class UHOLStealthGrove : UObject
{
	TArray<FHOLStealthZone> Zones;

	// True once the trees are placed: a second Build puts nothing more.
	bool bBuilt = false;

	// Overridden by the test: puts one low tree on the ground at this point.
	void PlaceTree(const FVector2D& At)
	{
	}

	// Places the trees of every zone and returns how many were placed (0 once built, or with no zone).
	int Build()
	{
		return 0;
	}
}
