// The worker of a seat's faction, as the AI names it (ELROND-2240, D966; Auto_Journey_File prio:14). The AI used to write n"Peasant" in the
// production queue, the soldier counts and the opening figures; the Templars' worker is the Lay Brother (`LayBrother`), the Dawn's the Peasant. The
// type is the Worker role of the faction in the built-in roles table (HOLFactionRulesRead::FindBuiltInRoleType = HOLFactionRules::GetBuiltInTable().
// FindRoleType, the table the Factions.csv is checked against; the text-reading FindRoleType would need the file at each call).
namespace HOLAIWorker
{
	// The type the faction's Worker role names; a summary without a faction (None), or a faction without the role, keeps the Peasant.
	FName TypeOf(FName FactionKey)
	{
		if (FactionKey == NAME_None)
		{
			return n"Peasant";
		}
		const FName Type = FName(HOLFactionRulesRead::FindBuiltInRoleType(FactionKey.ToString(), "Worker"));
		return Type == NAME_None ? n"Peasant" : Type;
	}

	// Whether a unit of the seat's own army is its worker (not a soldier).
	bool IsWorkerOf(FName FactionKey, FName Type)
	{
		return Type == TypeOf(FactionKey);
	}

	// Whether an enemy unit of unknown faction is a Peasant-like worker (the Dawn's Peasant, the Templars' Lay Brother or the Legions' Zombie): a scout or a
	// builder is no attack (DIAG-ZOMBIE-2305: the Zombie has the Peasant's melee 3, UnitTypes.csv, and no other role in the Legions' roster). The Zombie is
	// a worker by default A of Retours\Q-ia-zombie-ennemi-1815.md; B = drop the third comparison.
	bool IsEnemyWorker(FName Type)
	{
		return Type == TypeOf(n"Dawn") || Type == TypeOf(n"Templars") || Type == TypeOf(n"Legions");
	}
}
