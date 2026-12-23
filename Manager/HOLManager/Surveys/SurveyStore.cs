using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.RegularExpressions;
using HOLManager.Lobbies;

namespace HOLManager.Surveys;

/** One player's end-of-match survey as POST /surveys sends it (PROTOCOL.md, "Questionnaire de fin de partie", D1118). */
public sealed record SurveyRequest(string? MatchId, string? PlayerName, int[]? Answers, string? Note, string? GameVersion = null, bool? Solo = null);

/**
 * PT5 (D725, D1118): the surveys of the matches, one file per match <Dir>\<matchId>.json, one section per player named after
 * him; a new answer of the same player replaces the previous one; each write goes to a file beside, then over the old one.
 */
public sealed partial class SurveyStore(string dir)
{
    /** The 10 questions of GDD § 17.1 and the 3 general ones (Script/Match/HOLSurveyRules.as, HOLSurvey::QuestionCount). */
    public const int QuestionCount = 13;
    /** -1 no answer, 0 not applicable, 1 to 5 the score. */
    public const int NoAnswer = -1;
    public const int MaxScore = 5;
    public const int MaxNoteLength = 280;
    public const int MaxNameLength = 64;

    private static readonly JsonSerializerOptions Indented = new() { WriteIndented = true };
    private readonly object gate = new();

    public string Dir { get; } = dir;

    [GeneratedRegex("^[A-Za-z0-9_-]{1,64}$")]
    private static partial Regex SafeMatchId();

    /** Why the survey is refused (bad_request), or null. */
    public static string? Refusal(SurveyRequest survey)
    {
        if (survey.MatchId == null || !SafeMatchId().IsMatch(survey.MatchId))
        {
            return "matchId must be 1 to 64 letters, digits, '-' or '_'.";
        }
        if (string.IsNullOrWhiteSpace(survey.PlayerName) || survey.PlayerName.Length > MaxNameLength)
        {
            return $"playerName must be 1 to {MaxNameLength} characters.";
        }
        if (survey.Answers == null || survey.Answers.Length != QuestionCount)
        {
            return $"answers must hold {QuestionCount} values.";
        }
        if (survey.Answers.Any(a => a < NoAnswer || a > MaxScore))
        {
            return $"each answer is {NoAnswer} (no answer), 0 (not applicable) or 1 to {MaxScore}.";
        }
        if ((survey.Note ?? "").Length > MaxNoteLength)
        {
            return $"note is at most {MaxNoteLength} characters.";
        }
        return null;
    }

    /** Throws LobbyException(bad_request) on a refused survey and writes nothing. */
    public void Save(SurveyRequest survey, DateTimeOffset receivedAt, string from)
    {
        if (Refusal(survey) is { } why)
        {
            throw new LobbyException(LobbyErrors.BadRequest, why);
        }
        lock (gate)
        {
            Directory.CreateDirectory(Dir);
            var path = Path.Combine(Dir, survey.MatchId + ".json");
            var file = Read(path) ?? new JsonObject { ["matchId"] = survey.MatchId };
            if (file["players"] is not JsonObject players)
            {
                players = new JsonObject();
                file["players"] = players;
            }
            players[survey.PlayerName!] = new JsonObject
            {
                ["answers"] = new JsonArray(survey.Answers!.Select(a => (JsonNode?)a).ToArray()),
                ["note"] = survey.Note ?? "",
                ["gameVersion"] = survey.GameVersion ?? "",
                ["solo"] = survey.Solo == true,
                ["receivedAt"] = receivedAt.ToString("o"),
                ["from"] = from,
            };
            var temporary = path + ".tmp";
            File.WriteAllText(temporary, file.ToJsonString(Indented));
            File.Move(temporary, path, overwrite: true);
        }
    }

    /** The file of a match, or null (absent or unreadable: a new file is started). */
    private static JsonObject? Read(string path)
    {
        try
        {
            return File.Exists(path) ? JsonNode.Parse(File.ReadAllText(path)) as JsonObject : null;
        }
        catch (JsonException)
        {
            return null;
        }
    }
}
