// İsimsiz kullanım sayaçları ve şifreli rapor paneli.
// Her cihaz (uygulamanın ürettiği rastgele numara) için data/devices/{id}.json.
// IP adresi yazılmaz.
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;

static class Stats
{
    const int MaxDevices = 30000;
    static readonly object Gate = new();
    static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);
    static readonly Regex Id = new("^[0-9a-f]{32}$");
    static readonly Regex Date = new(@"^20\d\d-\d\d-\d\d$");
    static readonly Regex Short = new(@"^[A-Za-z0-9_.+\-]{0,20}$");

    public static void MapStats(this WebApplication app, string dataDir)
    {
        var devices = Path.Combine(dataDir, "devices");
        // Panel şifresi: sunucu sahibi bu dosyaya kendisi yazar (en az 10 harf).
        var passwordFile = Path.Combine(dataDir, "panel-sifre.txt");

        string File_(string id) => Path.Combine(devices, id + ".json");

        Device? Load(string path)
        {
            try { return JsonSerializer.Deserialize<Device>(File.ReadAllText(path), Json); }
            catch (Exception e) when (e is IOException or JsonException) { return null; }
        }

        app.MapPost("/olcum", (Report r) =>
        {
            if (r.Id is null || !Id.IsMatch(r.Id) || !Ok(r.Os) || !Ok(r.V) ||
                r.First is null || !Date.IsMatch(r.First) ||
                r.Days is not { Count: > 0 and <= 15 } || r.Info is { Count: > 20 })
                return Results.BadRequest();
            foreach (var (date, day) in r.Days)
                if (!Date.IsMatch(date) || day is null || !day.Valid())
                    return Results.BadRequest();
            var info = new Dictionary<string, string>();
            foreach (var (k, v) in r.Info ?? [])
            {
                var text = v.ToString();
                if (!Short.IsMatch(k) || !Text(text, 40)) return Results.BadRequest();
                info[k] = text;
            }
            lock (Gate)
            {
                Directory.CreateDirectory(devices);
                var path = File_(r.Id);
                var old = File.Exists(path) ? Load(path) : null;
                if (old is null && Directory.EnumerateFiles(devices).Count() >= MaxDevices)
                    return Results.StatusCode(503);
                var d = old ?? new Device { Id = r.Id, First = r.First };
                d.Os = r.Os!;
                d.V = r.V!;
                d.Info = info;
                d.Seen = DateTime.UtcNow;
                // Aynı gün yeniden gelirse üstüne yazılır: sayılar şişmez.
                foreach (var (date, day) in r.Days) d.Days[date] = day;
                while (d.Days.Count > 400) d.Days.Remove(d.Days.Keys.First());
                var tmp = path + ".tmp";
                File.WriteAllText(tmp, JsonSerializer.Serialize(d, Json));
                File.Move(tmp, path, true);
            }
            return Results.NoContent();
        });

        app.MapPost("/olcum/sil", (Forget f) =>
        {
            if (f.Id is null || !Id.IsMatch(f.Id)) return Results.BadRequest();
            lock (Gate)
            {
                if (File.Exists(File_(f.Id))) File.Delete(File_(f.Id));
            }
            return Results.NoContent();
        });

        app.MapGet("/panel", () =>
        {
            using var s = typeof(Stats).Assembly.GetManifestResourceStream("panel.html")!;
            using var reader = new StreamReader(s);
            return Results.Content(reader.ReadToEnd(), "text/html; charset=utf-8");
        });

        app.MapGet("/panel/veri", (HttpContext c) =>
        {
            if (!File.Exists(passwordFile)) return Results.StatusCode(503);
            var want = File.ReadAllText(passwordFile).Trim();
            if (want.Length < 10) return Results.StatusCode(503);
            // Başlıkta şifre: adres satırına ve sunucu kayıtlarına düşmez.
            byte[] got;
            try { got = Convert.FromBase64String(c.Request.Headers["X-Sifre"].ToString()); }
            catch (FormatException) { return Results.StatusCode(401); }
            if (!CryptographicOperations.FixedTimeEquals(
                    SHA256.HashData(got), SHA256.HashData(Encoding.UTF8.GetBytes(want))))
                return Results.StatusCode(401);
            var list = new List<Device>();
            lock (Gate)
            {
                if (Directory.Exists(devices))
                    foreach (var path in Directory.EnumerateFiles(devices, "*.json"))
                    {
                        // Bir yıldır görünmeyen cihazın kaydı silinir.
                        if (File.GetLastWriteTimeUtc(path) < DateTime.UtcNow.AddDays(-365))
                            File.Delete(path);
                        else if (Load(path) is { } d)
                            list.Add(d);
                    }
            }
            c.Response.Headers.CacheControl = "no-store";
            return Results.Json(new { devices = list }, Json);
        }).RequireRateLimiting("panel");
    }

    static bool Ok(string? s) => s is not null && Short.IsMatch(s);

    /// Uygulamanın kendi ekran, olay ve soru adları; denetim karakteri yok.
    public static bool Text(string? s, int max) =>
        s is not null && s.Length <= max && !s.Any(char.IsControl) && !s.Contains('<') && !s.Contains('>');
}

record Report(string? Id, string? Os, string? V, string? First,
    Dictionary<string, JsonElement>? Info, Dictionary<string, Day>? Days);

record Forget(string? Id);

class Day
{
    public int Sessions { get; set; }
    public Dictionary<string, int> Sec { get; set; } = [];
    public Dictionary<string, int> Open { get; set; } = [];
    public Dictionary<string, int> Ev { get; set; } = [];
    public Dictionary<string, int> Hours { get; set; } = [];
    public List<string[]> Trail { get; set; } = [];
    public string Last { get; set; } = "";

    public bool Valid()
    {
        static bool Map(Dictionary<string, int>? m) =>
            m is { Count: <= 600 } && m.All(e => Stats.Text(e.Key, 120) && e.Value is >= 0 and <= 10_000_000);
        return Sessions is >= 0 and <= 10_000 && Map(Sec) && Map(Open) && Map(Ev) && Map(Hours) &&
            Stats.Text(Last, 60) &&
            Trail is { Count: <= 300 } &&
            Trail.All(t => t is { Length: 3 } && t.All(x => Stats.Text(x, 60)));
    }
}

class Device
{
    public string Id { get; set; } = "";
    public string Os { get; set; } = "";
    public string V { get; set; } = "";
    public string First { get; set; } = "";
    public DateTime Seen { get; set; }
    public Dictionary<string, string> Info { get; set; } = [];
    public SortedDictionary<string, Day> Days { get; set; } = [];
}
