// HOLManager: keeps the lobbies of the multiplayer playtest and starts one dedicated server per match (M6, R2).
// The protocol is described in Manager/PROTOCOL.md.
using System.Runtime.InteropServices;
using HOLManager;
using HOLManager.Api;
using HOLManager.Lobbies;
using HOLManager.Matches;
using HOLManager.Surveys;
using HOLManager.Versions;

var builder = WebApplication.CreateBuilder(args);

// Listens on every address (Tailscale) on port 7700 unless --urls says otherwise. Set in code, not in
// appsettings.json: the startup shortcut may start the manager from any folder.
if (string.IsNullOrEmpty(builder.Configuration["urls"]))
{
    builder.WebHost.UseUrls("http://0.0.0.0:7700");
}

var settings = builder.Configuration.Get<ManagerSettings>() ?? new ManagerSettings();

// Log file next to the manager (R2.12): the startup shortcut runs it minimized, the console may be lost.
if (!string.IsNullOrWhiteSpace(settings.LogDir))
{
    builder.Logging.AddProvider(new FileLoggerProvider(Path.GetFullPath(settings.LogDir, AppContext.BaseDirectory)));
}
var gameVersion = settings.ResolveGameVersion();
// L11: read once at startup; never logged.
var accessKey = AccessKey.Read(settings.ResolveAccessKeyFile());

builder.Services.AddSingleton<IClock, SystemClock>();
// Created by the container, which disposes it at shutdown: the servers still running are stopped.
builder.Services.AddSingleton<IServerLauncher>(sp => new ProcessServerLauncher(settings, accessKey,
    sp.GetRequiredService<ILoggerFactory>().CreateLogger<ProcessServerLauncher>()));
// Versions served to the launcher (L2), with their own settings.
var versionStore = new VersionStore((builder.Configuration.Get<VersionSettings>() ?? new VersionSettings()).ResolveDir());
builder.Services.AddSingleton(versionStore);
// Launcher 5: the home page's announcements, links and key art, in <versions>/home/ (PROTOCOL.md, Accueil du lanceur).
builder.Services.AddSingleton(sp => new HomeStore(Path.Combine(versionStore.Root, HOLUpdate.HomeFiles.DirName),
    sp.GetRequiredService<ILogger<HomeStore>>()));
// D481: each new lobby takes the latest published version (latest.txt), else the starting one.
builder.Services.AddSingleton(sp => new LobbyStore(gameVersion, sp.GetRequiredService<IClock>(),
    launcher: sp.GetRequiredService<IServerLauncher>(), latestVersion: versionStore.LatestName));

// D481: servers of old versions deleted once no lobby nor match uses them (run by the housekeeping).
builder.Services.AddSingleton(sp => new ServerCleaner(Path.GetFullPath(settings.ServersDir, AppContext.BaseDirectory),
    sp.GetRequiredService<LobbyStore>(), sp.GetRequiredService<IClock>(),
    sp.GetRequiredService<ILoggerFactory>().CreateLogger<ServerCleaner>()));
// PT5 (D1118): the end-of-match surveys (POST /surveys), one file per match in SurveysDir.
builder.Services.AddSingleton(new SurveyStore(Path.GetFullPath(settings.SurveysDir, AppContext.BaseDirectory)));
// Housekeeping every second (R2.10): servers gone, silent or lingering are followed even when no one calls.
builder.Services.AddHostedService<HousekeepingService>();

var app = builder.Build();
// L12: one line per request from outside, refusals limited per address (PROTOCOL.md, Journal).
app.UseRequestLog();
app.UseLobbyErrors();
app.UseAccessKey(accessKey);

app.MapGet("/status", (LobbyStore store, IServerLauncher launcher) => new
{
    protocolVersion = ManagerSettings.ProtocolVersion,
    // D481: the latest version, the one a new lobby would take.
    gameVersion = store.GameVersion,
    lobbies = store.Count,
    servers = launcher.Running,
    maxServers = settings.MaxServers,
});

app.Lifetime.ApplicationStarted.Register(() => app.Logger.LogInformation(
    "HOLManager started: game version {GameVersion} (latest published: {Latest}), server {ServerExe}, servers per version in {ServersDir}, max {MaxServers} servers, access key: {AccessKey}.",
    gameVersion, versionStore.LatestName() ?? "none", Path.GetFullPath(settings.ServerExe, AppContext.BaseDirectory),
    Path.GetFullPath(settings.ServersDir, AppContext.BaseDirectory), settings.MaxServers, accessKey != null ? "on" : "off"));
app.Lifetime.ApplicationStopping.Register(() => app.Logger.LogInformation("HOLManager stopping."));

app.MapLobbyRoutes();
app.MapServerRoutes();
app.MapVersionRoutes();
app.MapHomeRoutes();
app.MapSurveyRoutes();

// Closing the console window (CTRL_CLOSE, SIGHUP in .NET) kills the process a few seconds later without the usual
// shutdown: stop the app and wait for it, so that the game servers still running are stopped (R2.12).
using var stopped = new ManualResetEventSlim();
using var closeWindow = PosixSignalRegistration.Create(PosixSignal.SIGHUP, context =>
{
    context.Cancel = true;
    app.Lifetime.StopApplication();
    stopped.Wait(TimeSpan.FromSeconds(4));
});

app.Run();
stopped.Set();

// Lets the tests start the app with WebApplicationFactory<Program>.
public partial class Program
{
}
