// Stealth grove look (D824 Q3 B): the low trees of a bosquet. WHERE a tree stands is the rule HOLStealth::GroveTreePositions (HOLStealthRules.as);
// this file carries it to the screen: once per match, for every zone of the map, one tree is put on each position the rule gives, in script only.
// Not here: the zones of a map (HOLStealthFilter.as), the outline of a zone (HOLStealthOutline.as).

// Holds the trees of the groves (one instanced mesh, purely visual: no collision, no shadow, no navigation, as the biome decor, D656 / D258).
class AHOLStealthGroveActor : AActor
{
	UPROPERTY(DefaultComponent, RootComponent)
	USceneComponent Root;
}

class UHOLStealthGrove : UObject
{
	TArray<FHOLStealthZone> Zones;

	// True once the trees are placed: a second Build puts nothing more.
	bool bBuilt = false;

	// The actor and the instanced mesh the trees are added to (made at the first tree).
	AHOLStealthGroveActor Layer;
	UHierarchicalInstancedStaticMeshComponent Trees;

	// PLACEHOLDER look (not the final low tree): the engine's cone, 100 cm wide, stretched to 200 cm tall, plain green.
	// The pivot of the engine cone is taken at its middle, so the tree is raised by half its height (ground plane Z = 0, as the outline).
	void MakeTrees()
	{
		Layer = Cast<AHOLStealthGroveActor>(SpawnActor(AHOLStealthGroveActor::StaticClass(), FVector::ZeroVector));
		Trees = UHierarchicalInstancedStaticMeshComponent::Create(Layer, n"StealthGroveTrees");
		Trees.SetStaticMesh(Cast<UStaticMesh>(LoadObject(nullptr, "/Engine/BasicShapes/Cone.Cone")));
		Trees.SetCollisionEnabled(ECollisionEnabled::NoCollision);
		Trees.SetCollisionProfileName(n"NoCollision");
		Trees.SetGenerateOverlapEvents(false);
		Trees.SetCastShadow(false);
		Trees.SetCullDistances(8000, 12000);
		UMaterialInterface Matte = Cast<UMaterialInterface>(LoadObject(nullptr, "/Game/Rendering/M_MatteColor.M_MatteColor"));
		UMaterialInstanceDynamic Paint = Trees.CreateDynamicMaterialInstance(0, Matte);
		if (Paint != nullptr)
			Paint.SetVectorParameterValue(n"Color", FLinearColor(0.12, 0.38, 0.14, 1.0));
	}

	// Overridden by the test: puts one low tree on the ground at this point.
	void PlaceTree(const FVector2D& At)
	{
		if (Trees == nullptr)
			MakeTrees();
		Trees.AddInstance(FTransform(FRotator(0.0f, 0.0f, 0.0f), FVector(At.X, At.Y, 100.0), FVector(1.0f, 1.0f, 2.0f)), true);
	}

	// Places the trees of every zone and returns how many were placed (0 once built, or with no zone).
	int Build()
	{
		if (bBuilt || Zones.Num() == 0)
			return 0;
		bBuilt = true;
		int Placed = 0;
		for (const FHOLStealthZone& Zone : Zones)
		{
			for (const FVector2D& At : HOLStealth::GroveTreePositions(Zone))
			{
				PlaceTree(At);
				Placed++;
			}
		}
		return Placed;
	}
}
