namespace HOLManager.Surveys;

/** One player's end-of-match survey as POST /surveys sends it (PROTOCOL.md, "Questionnaire de fin de partie", D1118). */
public sealed record SurveyRequest(string? MatchId, string? PlayerName, int[]? Answers, string? Note, string? GameVersion = null, bool? Solo = null);

/**
 * PT5 (D725, D1118): the surveys of the matches, one file per match <Dir>\<matchId>.json, one section per player named after
 * him; a new answer of the same player replaces the previous one; each write goes to a file beside, then over the old one.
 */
public sealed class SurveyStore(string dir)
{
    public string Dir { get; } = dir;

    /** Throws LobbyException(bad_request) on a refused survey and writes nothing. */
    public void Save(SurveyRequest survey, DateTimeOffset receivedAt, string from)
    {
    }
}
