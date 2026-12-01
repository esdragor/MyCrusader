// The worker of a seat's faction, as the AI names it (ELROND-2240, D966; Auto_Journey_File prio:14). The AI used to write n"Peasant" in the
// production queue, the soldier counts and the opening figures; the Templars' worker is the Lay Brother (`LayBrother`), the Dawn's the Peasant. The
// type is the Worker role of the faction in the built-in roles table (HOLFactionRules::GetBuiltInTable, the table the CSV is checked against).
// STUB (red commit): every faction still reads as the Peasant.
namespace HOLAIWorker
{
	// The type the faction's Worker role names; a summary without a faction (None) keeps the Peasant.
	FName TypeOf(FName FactionKey)
	{
		return n"Peasant";
	}

	// Whether a unit of the seat's own army is its worker (not a soldier).
	bool IsWorkerOf(FName FactionKey, FName Type)
	{
		return Type == n"Peasant";
	}

	// Whether an enemy unit of unknown faction is a Peasant-like worker (the Dawn's or the Templars'): a scout or a builder is no attack.
	bool IsEnemyWorker(FName Type)
	{
		return Type == n"Peasant";
	}
}
