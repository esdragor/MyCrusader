// SAURON-1315 (GDD 15 Signaux, D386 SG4): the short sound of a received signal, one per kind (neutral, Attack, Defend, NeedHelp, Rally, Scout).
// Presentation only: the plan (path, volume, pitch) is a pure function of the kind; Play loads the engine sound and plays it in 2D when the
// signal reaches this machine (HOLRpcPlayer::ClientReceiveSignal, after the controller kept it for the minimap, the ground mark and the thread).
// PROVISIONAL: the engine ships a single short wave (/Engine/EngineSounds/1kSineTonePing, the Forum alert's stand-in too), so the kinds differ by
// pitch and volume only; a real sound per kind replaces the path later (line in Placeholders.txt).

// What to play for a kind. bPlay false: unknown kind, nothing is played.
struct FHOLSignalSoundPlan
{
	bool bPlay = false;
	int Kind = -1;
	FString Name = "";
	FString Path = "";
	int VolumePercent = 0;
	int PitchPercent = 100;
}

namespace HOLSignalSound
{
	// The plan of a kind (stub: nothing plays, red first).
	FHOLSignalSoundPlan PlanFor(int Kind)
	{
		return FHOLSignalSoundPlan();
	}

	// The journal line of a played plan (a test and the user's trial read it).
	FString PlayedLine(FHOLSignalSoundPlan Plan)
	{
		return "";
	}

	// Plays the sound of a received signal of this kind; true when a sound was started.
	bool Play(int Kind)
	{
		return false;
	}
}
