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
	// The one engine wave all kinds share until a real sound per kind exists (the Forum alert's stand-in too, HOLAlertBanner::SoundPath).
	FString EngineSound()
	{
		return "/Engine/EngineSounds/1kSineTonePing.1kSineTonePing";
	}

	// The plan of a kind: ONE line per kind, name, volume % and pitch % (the settings to change by ear). Pitches are far apart so that the six are told apart:
	// Defend low, Neutral at the wave's own pitch, Rally and NeedHelp rising, Attack high, Scout the highest and softest.
	FHOLSignalSoundPlan PlanFor(int Kind)
	{
		FHOLSignalSoundPlan Plan;
		if (!HOLSignal::IsValidKind(Kind))
			return Plan;
		Plan.bPlay = true;
		Plan.Kind = Kind;
		Plan.Path = EngineSound();
		if (Kind == HOLSignal::Neutral)
		{
			Plan.Name = "Neutral";
			Plan.VolumePercent = 60;
			Plan.PitchPercent = 100;
		}
		else if (Kind == HOLSignal::Attack)
		{
			Plan.Name = "Attack";
			Plan.VolumePercent = 90;
			Plan.PitchPercent = 160;
		}
		else if (Kind == HOLSignal::Defend)
		{
			Plan.Name = "Defend";
			Plan.VolumePercent = 80;
			Plan.PitchPercent = 70;
		}
		else if (Kind == HOLSignal::NeedHelp)
		{
			Plan.Name = "NeedHelp";
			Plan.VolumePercent = 100;
			Plan.PitchPercent = 140;
		}
		else if (Kind == HOLSignal::Rally)
		{
			Plan.Name = "Rally";
			Plan.VolumePercent = 80;
			Plan.PitchPercent = 115;
		}
		else
		{
			Plan.Name = "Scout";
			Plan.VolumePercent = 50;
			Plan.PitchPercent = 200;
		}
		return Plan;
	}

	// The journal line of a played plan (a test and the user's trial read it).
	FString PlayedLine(FHOLSignalSoundPlan Plan)
	{
		return f"Signal sound: {Plan.Name} (kind {Plan.Kind}) pitch {Plan.PitchPercent} % volume {Plan.VolumePercent} % ({Plan.Path})";
	}

	// Plays the sound of a received signal of this kind; true when a sound was started. A kind the board refuses, or a wave that cannot be
	// loaded ("missing" in the journal), plays nothing.
	bool Play(int Kind)
	{
		FHOLSignalSoundPlan Plan = PlanFor(Kind);
		if (!Plan.bPlay)
			return false;
		USoundBase Sound = Cast<USoundBase>(LoadObject(nullptr, Plan.Path));
		if (Sound == nullptr)
		{
			Log(n"LogHOLMatch", f"Signal sound: missing {Plan.Path} for {Plan.Name} (kind {Kind})");
			return false;
		}
		Gameplay::PlaySound2D(Sound, float(Plan.VolumePercent) / 100.0, float(Plan.PitchPercent) / 100.0);
		Log(n"LogHOLMatch", PlayedLine(Plan));
		return true;
	}
}
