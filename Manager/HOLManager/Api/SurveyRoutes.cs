using System.Text.Json;
using HOLManager.Lobbies;
using HOLManager.Surveys;

namespace HOLManager.Api;

/**
 * PT5 (D1118): POST /surveys, the end-of-match survey of one player, sent by a game server launched by this manager
 * (from 127.0.0.1) or by a tester's solo game (from outside, with the kit's key like every route: UseAccessKey).
 * Answer 204; a refused survey is a bad_request and nothing is written.
 */
public static class SurveyRoutes
{
    private static readonly JsonSerializerOptions WebJson = new(JsonSerializerDefaults.Web);

    public static void MapSurveyRoutes(this WebApplication app)
    {
        app.MapPost("/surveys", async (HttpRequest request, SurveyStore store, IClock clock) =>
        {
            var text = await new StreamReader(request.Body).ReadToEndAsync();
            SurveyRequest? survey;
            try
            {
                survey = string.IsNullOrWhiteSpace(text) ? null : JsonSerializer.Deserialize<SurveyRequest>(text, WebJson);
            }
            catch (JsonException e)
            {
                throw new LobbyException(LobbyErrors.BadRequest, $"Illegal JSON: {e.Message}");
            }
            if (survey == null)
            {
                throw new LobbyException(LobbyErrors.BadRequest, "Empty body.");
            }
            store.Save(survey, clock.UtcNow, request.HttpContext.Connection.RemoteIpAddress?.ToString() ?? "");
            return Results.NoContent();
        });
    }
}
