using System.Net;
using System.Text;
using System.Text.Json.Nodes;
using Microsoft.AspNetCore.Mvc.Testing;

namespace HOLManager.Tests;

/**
 * PT5 (D725, D1118): POST /surveys keeps each player's end-of-match survey in <SurveysDir>\<matchId>.json, one section per
 * player named after him, a new answer replacing the previous one; a refused survey (value out of 1..5 / 0 not applicable /
 * -1 no answer, note over 280 characters, not 13 answers, no player, unsafe match id) is a bad_request and writes nothing.
 */
public sealed class SurveyRoutesTests : IClassFixture<WebApplicationFactory<Program>>, IDisposable
{
    private readonly string dir = Directory.CreateTempSubdirectory("hol-surveys-").FullName;
    private readonly HttpClient client;

    public SurveyRoutesTests(WebApplicationFactory<Program> factory) =>
        client = factory.WithWebHostBuilder(b => b.UseSetting("SurveysDir", dir)).CreateClient();

    public void Dispose() => Directory.Delete(dir, true);

    private static int[] Answers(int value) => Enumerable.Repeat(value, 13).ToArray();

    private async Task<HttpResponseMessage> Post(string matchId, string playerName, int[] answers, string note = "")
    {
        var body = new JsonObject
        {
            ["matchId"] = matchId,
            ["playerName"] = playerName,
            ["answers"] = new JsonArray(answers.Select(a => (JsonNode?)a).ToArray()),
            ["note"] = note,
            ["gameVersion"] = "0.1.2",
            ["solo"] = false,
        };
        return await client.PostAsync("/surveys", new StringContent(body.ToJsonString(), Encoding.UTF8, "application/json"));
    }

    private JsonNode ReadFile(string matchId) => JsonNode.Parse(File.ReadAllText(Path.Combine(dir, matchId + ".json")))!;

    private static async Task AssertBadRequest(HttpResponseMessage response)
    {
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Equal("bad_request", (string?)JsonNode.Parse(await response.Content.ReadAsStringAsync())!["error"]);
    }

    [Fact]
    public async Task ASurveyIsKeptUnderThePlayersName()
    {
        var answers = new[] { 4, 3, 0, -1, 5, 2, 1, 0, 3, 0, 2, 5, 4 };
        Assert.Equal(HttpStatusCode.NoContent, (await Post("M20261223-170000-1", "Alice", answers, "Bien.")).StatusCode);
        var alice = ReadFile("M20261223-170000-1")["players"]!["Alice"]!;
        Assert.Equal(answers, alice["answers"]!.AsArray().Select(n => (int)n!).ToArray());
        Assert.Equal("Bien.", (string?)alice["note"]);
        Assert.Equal("0.1.2", (string?)alice["gameVersion"]);
        Assert.False(File.Exists(Path.Combine(dir, "M20261223-170000-1.json.tmp")));
    }

    [Fact]
    public async Task ASecondAnswerReplacesTheFirstAndKeepsTheOtherPlayers()
    {
        await Post("Solo-20261223-170000-ab12", "Alice", Answers(2));
        await Post("Solo-20261223-170000-ab12", "Bob", Answers(5));
        await Post("Solo-20261223-170000-ab12", "Alice", Answers(4), "Revu.");
        var players = ReadFile("Solo-20261223-170000-ab12")["players"]!.AsObject();
        Assert.Equal(2, players.Count);
        Assert.Equal(Answers(4), players["Alice"]!["answers"]!.AsArray().Select(n => (int)n!).ToArray());
        Assert.Equal("Revu.", (string?)players["Alice"]!["note"]);
        Assert.Equal(Answers(5), players["Bob"]!["answers"]!.AsArray().Select(n => (int)n!).ToArray());
    }

    [Theory]
    [InlineData(6)]
    [InlineData(-2)]
    public async Task AValueOutOfRangeIsRefused(int value)
    {
        var answers = Answers(3);
        answers[5] = value;
        await AssertBadRequest(await Post("M1", "Alice", answers));
        Assert.False(File.Exists(Path.Combine(dir, "M1.json")));
    }

    [Fact]
    public async Task ANoteOf500CharactersIsRefusedAndOf280Accepted()
    {
        await AssertBadRequest(await Post("M2", "Alice", Answers(3), new string('a', 500)));
        Assert.False(File.Exists(Path.Combine(dir, "M2.json")));
        Assert.Equal(HttpStatusCode.NoContent, (await Post("M2", "Alice", Answers(3), new string('a', 280))).StatusCode);
    }

    [Theory]
    [InlineData("M3", "", 13)]
    [InlineData("M3", "Alice", 12)]
    [InlineData("../evil", "Alice", 13)]
    [InlineData("", "Alice", 13)]
    public async Task AnIncompleteOrUnsafeSurveyIsRefused(string matchId, string playerName, int count)
    {
        await AssertBadRequest(await Post(matchId, playerName, Enumerable.Repeat(3, count).ToArray()));
        Assert.Empty(Directory.GetFiles(dir));
    }
}
