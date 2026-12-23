// The script filter the network layer asks (D824 Q1 A): the C++ hook UHOLStealthFilter (HOLVisionSubsystem.h) calls BP_IsVisibleToCamp for each
// enemy camp that would receive a unit; this subclass answers with the rule HOLStealth::IsVisibleToCamp (HOLStealthRules.as), fed with the zones
// of the map and the positions of the viewing camp (UHOLVisionSubsystem::GetCampUnitPositions). The rule stays here (D836); the C++ copies nothing.
// UHOLStealthInstaller (below) sets it on the vision subsystem once the world runs.

// Seconds between two passes over the local player's own units' opacity: 4 a second (ARWEN-1122d; the first version ran at 20 Hz and cost 1 to
// 3 ms of script per read for 2000 units). THE ONLY place to change the cadence.
const float OwnOpacityPeriodSeconds = 0.25;

class UHOLStealthRuleFilter : UHOLStealthFilter
{
	// The stealth zones of the map (empty: the rule hides nothing, so the filter answers at once, without reading any unit).
	TArray<FHOLStealthZone> Zones;

	// Where the camps' units are read from (null: no viewer at all, e.g. in a test without a world).
	UHOLVisionSubsystem Vision;

	// The positions of the units of the viewing camp: ONE array copy of every unit of the camp per call, the cost of the filter (ARWEN-1353: the
	// seam the cost test of HOLStealthFilter_Test.as counts through; null Vision = no viewer).
	TArray<FVector2D> ReadViewerPositions(int ViewerCamp) const
	{
		TArray<FVector2D> Viewers;
		if (Vision != nullptr)
			Viewers = Vision.GetCampUnitPositions(ViewerCamp);
		return Viewers;
	}

	UFUNCTION(BlueprintOverride)
	bool IsVisibleToCamp(int ViewerCamp, int UnitCamp, FVector2D UnitPosition, bool bTrapRevealed) const
	{
		if (Zones.Num() == 0)
			return true;
		// A unit outside every zone is never hidden, whoever stands near it: answer before copying the viewing camp's positions (that copy,
		// once per unit and per enemy camp, made the filter N x N for N units; ARWEN-1353). Same answer as the rule: IsHiddenFrom starts with this test.
		if (ViewerCamp == UnitCamp || bTrapRevealed || !HOLStealth::IsInAnyZone(Zones, UnitPosition))
			return true;
		TArray<FVector2D> Viewers = ReadViewerPositions(ViewerCamp);
		return HOLStealth::IsVisibleToCamp(Zones, UnitCamp, UnitPosition, ViewerCamp, Viewers, HOLStealth::RevealDistance(), bTrapRevealed);
	}
}

namespace HOLStealthInstall
{
	// THE TABLE (level design, TO VALIDATE, D824 Q2 B): the groves of the Forest map, one half only; the other half is the point mirror. Each line =
	// centre offset from the map centre and half extent, as a FRACTION of the map half side (so it follows the map size). Edit only here.
	TArray<FHOLStealthZone> ForestGroveHalf()
	{
		TArray<FHOLStealthZone> Half;
		FHOLStealthZone North;
		North.Center = FVector2D(0.30, 0.35);
		North.HalfExtent = FVector2D(0.12, 0.12);
		Half.Add(North);
		FHOLStealthZone East;
		East.Center = FVector2D(0.35, -0.25);
		East.HalfExtent = FVector2D(0.10, 0.10);
		Half.Add(East);
		return Half;
	}

	// Does this map carry groves? Only the maps listed here do (Tools\Data\Maps.csv Name, compared without case; a level name "Forest_..." counts).
	bool MapHasGroves(const FString& MapName)
	{
		FString Lower = MapName.ToLower();
		return Lower == "forest" || Lower.StartsWith("forest_");
	}

	// The zones of a map by its name (D824 Q2 B: only the maps with groves; an open map has none). Centre = point of symmetry (CenterOfCamps),
	// MapHalfExtent = half side of the playable square, in cm. Each grove and its mirror through Center: 2 to 4 zones, all inside the square.
	TArray<FHOLStealthZone> ZonesForMap(const FString& MapName, const FVector2D& Center, float MapHalfExtent)
	{
		TArray<FHOLStealthZone> Zones;
		if (!MapHasGroves(MapName) || MapHalfExtent <= 0.0)
			return Zones;
		for (const FHOLStealthZone& Grove : ForestGroveHalf())
		{
			FHOLStealthZone Zone;
			Zone.Center = Center + Grove.Center * MapHalfExtent;
			Zone.HalfExtent = Grove.HalfExtent * MapHalfExtent;
			Zones.Add(Zone);
			FHOLStealthZone Mirror;
			Mirror.Center = Center - Grove.Center * MapHalfExtent;
			Mirror.HalfExtent = Zone.HalfExtent;
			Zones.Add(Mirror);
		}
		return Zones;
	}

	// The symmetry centre = mean of the camps' start positions; no position known = the centre of the map.
	FVector2D CenterOfCamps(const TArray<FVector2D>& CampPositions, const FVector2D& MapCenter)
	{
		if (CampPositions.Num() == 0)
			return MapCenter;
		FVector2D Sum = FVector2D(0.0, 0.0);
		for (const FVector2D& Position : CampPositions)
			Sum += Position;
		return Sum / CampPositions.Num();
	}

	// The zones of a map centred on its camps' start positions (D824 Q2 B: the symmetry follows the camps, not the map bounds). The installer
	// gathers the positions (AHOLStartSlot, as HOLBiomeDecorLayer.as does) and passes them here; no position known = the map centre.
	TArray<FHOLStealthZone> ZonesAtCamps(const FString& MapName, const TArray<FVector2D>& CampPositions, const FVector2D& MapCenter, float MapHalfExtent)
	{
		return ZonesForMap(MapName, CenterOfCamps(CampPositions, MapCenter), MapHalfExtent);
	}
	UHOLStealthRuleFilter MakeFilter(UObject Outer, UHOLVisionSubsystem Vision, const TArray<FHOLStealthZone>& Zones)
	{
		UHOLStealthRuleFilter Filter = Cast<UHOLStealthRuleFilter>(NewObject(Outer, UHOLStealthRuleFilter::StaticClass()));
		Filter.Zones = Zones;
		Filter.Vision = Vision;
		return Filter;
	}
}

// Installs the filter at the start of the match: the first tick of the world where the vision subsystem exists (the same way the biome applier
// waits for its inputs). Once installed it does nothing more. Installed on every machine: a client never replicates units, and with no zone
// the filter returns at once.
class UHOLStealthInstaller : UScriptWorldSubsystem
{
	bool bInstalled = false;

	// The stealth zones of the current map: the level name (Gameplay::GetCurrentLevelName) and the bounds of the map (AHOLMapBounds, as the biome
	// applier reads them) feed the rule HOLStealthInstall::ZonesAtCamps. The centre is the mean of the camps' start positions (AHOLStartSlot, one
	// per place, as HOLBiomeDecorLayer.as reads them); no slot = the middle of the map bounds. No bounds or an open map: empty list, the game
	// plays as before.
	TArray<FHOLStealthZone> ZonesOfMap()
	{
		FVector2D MapCenter = FVector2D(0.0, 0.0);
		float Half = 0.0;
		TArray<AHOLMapBounds> Bounds;
		GetAllActorsOfClass(Bounds);
		if (Bounds.Num() > 0)
		{
			FVector Origin;
			FVector Extent;
			Bounds[0].GetActorBounds(false, Origin, Extent);
			MapCenter = FVector2D(Origin.X, Origin.Y);
			Half = Math::Max(Extent.X, Extent.Y);
		}
		TArray<FVector2D> Camps;
		TArray<AHOLStartSlot> Slots;
		GetAllActorsOfClass(Slots);
		for (AHOLStartSlot Slot : Slots)
		{
			FVector At = Slot.GetActorLocation();
			Camps.Add(FVector2D(At.X, At.Y));
		}
		FString MapName = Gameplay::GetCurrentLevelName(true);
		return HOLStealthInstall::ZonesAtCamps(MapName, Camps, MapCenter, Half);
	}

	// The zones kept once installed (the same list the filter holds): the opacity of the local player's own units is posed from them.
	TArray<FHOLStealthZone> Zones;

	float ApplySeconds = 0.0;

	// D824 Q3 B: the local player's own units are drawn half transparent inside a zone, opaque outside. One pass (UHOLStealthOwnApplier,
	// HOLStealthOpacityApply.as: reads the units only with a zone, writes only the changes) per OwnOpacityPeriodSeconds, not per frame.
	UHOLStealthOwnApplier Applier;

	void ApplyOwnUnitOpacity()
	{
		if (Applier == nullptr)
		{
			Applier = Cast<UHOLStealthOwnApplier>(NewObject(this, UHOLStealthOwnApplier::StaticClass()));
			Applier.WorldObject = this;
			Applier.SetZones(Zones);
		}
		Applier.Pass();
	}

	// D824 Q3 B: the discreet ground outline of the zones under the cursor or holding an own unit (UHOLStealthOutline, HOLStealthOutline.as), at the same cadence.
	UHOLStealthOutline Outline;

	// The trees of the groves (kept so that they stay referenced for the match).
	UHOLStealthGrove Grove;

	void DrawZoneOutlines()
	{
		if (Outline == nullptr)
		{
			Outline = Cast<UHOLStealthOutline>(NewObject(this, UHOLStealthOutline::StaticClass()));
			Outline.WorldObject = this;
			Outline.Zones = Zones;
			Outline.LineSeconds = OwnOpacityPeriodSeconds + 0.05;
		}
		Outline.Pass();
	}

	UFUNCTION(BlueprintOverride)
	void Tick(float DeltaTime)
	{
		if (bInstalled)
		{
			// No zone on the map: no work at all (no read of any unit).
			if (Zones.Num() == 0)
				return;
			ApplySeconds += DeltaTime;
			if (ApplySeconds < OwnOpacityPeriodSeconds)
				return;
			ApplySeconds = 0.0;
			ApplyOwnUnitOpacity();
			DrawZoneOutlines();
			return;
		}
		UHOLVisionSubsystem Vision = UHOLVisionSubsystem::Get();
		if (Vision == nullptr)
			return;
		Zones = ZonesOfMap();
		// One line per zone at install (the scenario stealth_zones reads the real level name and the real zone positions here).
		Log(n"LogHOLMatch", f"StealthZones level {Gameplay::GetCurrentLevelName(true)} zones {Zones.Num()}");
		for (int ZoneIndex = 0; ZoneIndex < Zones.Num(); ZoneIndex++)
			Log(n"LogHOLMatch", f"StealthZone {ZoneIndex} center {Zones[ZoneIndex].Center.X} {Zones[ZoneIndex].Center.Y} half {Zones[ZoneIndex].HalfExtent.X} {Zones[ZoneIndex].HalfExtent.Y}");
		Vision.SetStealthFilter(HOLStealthInstall::MakeFilter(this, Vision, Zones));
		bInstalled = true;
		// D824 Q3 B: the low trees of the groves, placed once (HOLStealthGrove.as; no zone, no tree).
		Grove = Cast<UHOLStealthGrove>(NewObject(this, UHOLStealthGrove::StaticClass()));
		Grove.Zones = Zones;
		int TreeCount = Grove.Build();
		Log(n"LogHOLMatch", f"StealthGrove trees {TreeCount}");
	}
}
