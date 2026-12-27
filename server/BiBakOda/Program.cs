// Bi Bak sunucusu: web sürümünü (wwwroot) sunar ve canlı odada iki telefon
// arasında Kelime bulmaca hamlelerini taşır.
// Oyun kurallarını bilmez; hesap, ad, serbest metin ve veritabanı yoktur.
// Odalar bellekte durur, 30 dakika sessiz kalınca silinir.
// İsimsiz kullanım sayaçları data/ klasöründe cihaz başına bir dosyadır.
using System.Collections.Concurrent;
using System.Security.Cryptography;
using System.Text.RegularExpressions;
using System.Threading.RateLimiting;

var builder = WebApplication.CreateBuilder(args);
builder.WebHost.ConfigureKestrel(o => o.Limits.MaxRequestBodySize = 256 * 1024);
builder.Services.AddCors(o => o.AddDefaultPolicy(p => p.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod()));
builder.Services.AddRateLimiter(o =>
{
    o.RejectionStatusCode = 429;
    static string Ip(HttpContext c) => c.Connection.RemoteIpAddress?.ToString() ?? "-";
    static FixedWindowRateLimiterOptions PerMinute(int n) => new() { PermitLimit = n, Window = TimeSpan.FromMinutes(1) };
    // Genel sınır: iki telefon aynı ağda olsa da saniyelik sorgular sığar.
    o.GlobalLimiter = PartitionedRateLimiter.Create<HttpContext, string>(
        c => RateLimitPartition.GetFixedWindowLimiter(Ip(c), _ => PerMinute(400)));
    // Oda numarası deneyerek bulmayı yavaşlat.
    o.AddPolicy("giris", c => RateLimitPartition.GetFixedWindowLimiter(Ip(c), _ => PerMinute(10)));
    // Panel şifresini deneyerek bulmayı yavaşlat.
    o.AddPolicy("panel", c => RateLimitPartition.GetFixedWindowLimiter("p" + Ip(c), _ => PerMinute(30)));
});

var app = builder.Build();
app.UseCors();
// Dosyalar sınırlayıcıdan önce: web sürümü açılırken çok dosya ister.
var types = new Microsoft.AspNetCore.StaticFiles.FileExtensionContentTypeProvider();
types.Mappings[".bin"] = "application/octet-stream";
types.Mappings[".frag"] = "application/octet-stream";
app.UseDefaultFiles();
app.UseStaticFiles(new StaticFileOptions { ContentTypeProvider = types, ServeUnknownFileTypes = true });
app.UseRouting();
app.UseRateLimiter();

var rooms = new ConcurrentDictionary<string, Room>();
var word = new Regex("^[a-z]{4,6}$");
var typed = new Regex("^[a-z]{0,6}$");
var move = new Regex("^(g:[a-z]{4,6}|t|n)$");
const int maxRooms = 500;

void Sweep()
{
    var limit = DateTime.UtcNow.AddMinutes(-30);
    foreach (var (code, r) in rooms)
        if (r.Touched < limit) rooms.TryRemove(code, out _);
}

app.MapGet("/durum", () => "Bi Bak oda sunucusu");

// Kullanım ölçümü ve rapor paneli (Stats.cs).
app.MapStats(builder.Configuration["DataDir"] ?? Path.Combine(app.Environment.ContentRootPath, "data"));

app.MapPost("/oda", (NewRoom body) =>
{
    if (body.Words is not { Length: 6 } || !body.Words.All(w => w is not null && word.IsMatch(w)))
        return Results.BadRequest();
    Sweep();
    if (rooms.Count >= maxRooms) return Results.StatusCode(503);
    var room = new Room { Seed = body.Seed, Words = body.Words };
    for (var i = 0; i < 50; i++)
    {
        var code = RandomNumberGenerator.GetInt32(1000, 10000).ToString();
        if (rooms.TryAdd(code, room))
            return Results.Ok(new { code, token = room.Tokens[0] = NewToken(), player = 0 });
    }
    return Results.StatusCode(503);
}).RequireRateLimiting("giris");

app.MapPost("/oda/{code}/katil", (string code) =>
{
    if (!rooms.TryGetValue(code, out var room)) return Results.NotFound();
    lock (room)
    {
        if (room.Tokens[1] is not null || room.Closed) return Results.Conflict();
        room.Tokens[1] = NewToken();
        room.Touch(0);
        room.Touch(1);
        return Results.Ok(new { code, token = room.Tokens[1], player = 1 });
    }
}).RequireRateLimiting("giris");

app.MapGet("/oda/{code}", (string code, string token) => With(code, token, (room, p) => Results.Ok(room.State(p))));

app.MapPost("/oda/{code}/hamle", (string code, Play body) => With(code, body.Token, (room, p) =>
{
    if (body.Move is null || !move.IsMatch(body.Move)) return Results.BadRequest();
    // Araya başka hamle girdiyse reddet; istemci güncel durumu alıp karar verir.
    if (body.Seq != room.Moves.Count || room.Moves.Count >= 200 || room.Tokens[1] is null)
        return Results.Json(room.State(p), statusCode: 409);
    room.Moves.Add(new Move(p, body.Move));
    room.Typing = "";
    return Results.Ok(room.State(p));
}));

app.MapPost("/oda/{code}/yaz", (string code, Typed body) => With(code, body.Token, (room, p) =>
{
    if (body.Text is null || !typed.IsMatch(body.Text)) return Results.BadRequest();
    room.Typing = body.Text;
    room.TypingBy = p;
    return Results.NoContent();
}));

app.MapPost("/oda/{code}/cik", (string code, Leave body) => With(code, body.Token, (room, _) =>
{
    room.Closed = true;
    return Results.NoContent();
}));

app.Run();

static string NewToken() => Convert.ToHexString(RandomNumberGenerator.GetBytes(16));

IResult With(string code, string? token, Func<Room, int, IResult> run)
{
    if (!rooms.TryGetValue(code, out var room)) return Results.NotFound();
    lock (room)
    {
        var p = token is null ? -1 : Array.IndexOf(room.Tokens, token);
        if (p < 0) return Results.NotFound();
        room.Touch(p);
        return run(room, p);
    }
}

record NewRoom(int Seed, string[]? Words);
record Play(string? Token, int Seq, string? Move);
record Typed(string? Token, string? Text);
record Leave(string? Token);
record Move(int P, string M);

class Room
{
    public int Seed;
    public string[] Words = [];
    public readonly string?[] Tokens = new string?[2];
    public readonly List<Move> Moves = [];
    public string Typing = "";
    public int TypingBy;
    public bool Closed;
    public DateTime Touched = DateTime.UtcNow;
    private readonly DateTime[] _seen = [DateTime.UtcNow, DateTime.UtcNow];

    public void Touch(int p) => Touched = _seen[p] = DateTime.UtcNow;

    public object State(int me) => new
    {
        joined = Tokens[1] is not null,
        closed = Closed,
        seed = Seed,
        words = Words,
        moves = Moves,
        typing = TypingBy == me ? "" : Typing,
        // Rakip kaç saniyedir ses vermiyor.
        idle = (int)(DateTime.UtcNow - _seen[1 - me]).TotalSeconds,
    };
}
