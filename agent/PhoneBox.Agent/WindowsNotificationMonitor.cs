#if WINDOWS
using System.Text.Json;
using System.Xml.Linq;
using Microsoft.Data.Sqlite;

namespace PhoneBox.Agent;

/// <summary>
/// Watches Windows Action Center notifications (wpndatabase.db) in read-only mode and forwards new toast
/// notifications straight to the MiniDesk phone panel over USB so the screen edge lights up in the app's color.
/// Checks file timestamp/size first so idle CPU usage stays near 0%.
/// </summary>
public sealed class WindowsNotificationMonitor(PushStore push, ILogger<WindowsNotificationMonitor> log) : BackgroundService
{
    private static readonly string DbPath = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
        "Microsoft", "Windows", "Notifications", "wpndatabase.db");

    private long _lastId;
    private string _lastStamp = "";
    private bool _seeded;

    protected override async Task ExecuteAsync(CancellationToken ct)
    {
        await Task.Delay(TimeSpan.FromSeconds(2), ct);
        while (!ct.IsCancellationRequested)
        {
            try
            {
                Poll();
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                log.LogDebug("Windows notifications poll skipped: {Msg}", ex.Message);
            }
            await Task.Delay(TimeSpan.FromMilliseconds(1500), ct);
        }
    }

    private void Poll()
    {
        if (!File.Exists(DbPath)) return;
        var stamp = FileStamp(DbPath) + "|" + FileStamp(DbPath + "-wal");
        if (_seeded && stamp == _lastStamp) return;

        var connStr = new SqliteConnectionStringBuilder
        {
            DataSource = DbPath,
            Mode = SqliteOpenMode.ReadOnly,
            Cache = SqliteCacheMode.Shared,
            DefaultTimeout = 2,
        }.ToString();

        using var conn = new SqliteConnection(connStr);
        conn.Open();

        if (!_seeded)
        {
            using var maxCmd = conn.CreateCommand();
            maxCmd.CommandText = "SELECT IFNULL(MAX(Id), 0) FROM Notification";
            _lastId = Convert.ToInt64(maxCmd.ExecuteScalar() ?? 0L);
            _lastStamp = stamp;
            _seeded = true;
            log.LogInformation("WindowsNotificationMonitor ready (starting after notification Id {Id})", _lastId);
            return;
        }

        using var cmd = conn.CreateCommand();
        cmd.CommandText = """
            SELECT n.Id, IFNULL(h.PrimaryId, ''), n.Payload
            FROM Notification n
            LEFT JOIN NotificationHandler h ON n.HandlerId = h.RecordId
            WHERE n.Id > $lastId AND LOWER(IFNULL(n.Type, '')) = 'toast'
            ORDER BY n.Id ASC
            LIMIT 15
            """;
        cmd.Parameters.AddWithValue("$lastId", _lastId);

        using var reader = cmd.ExecuteReader();
        while (reader.Read())
        {
            var id = reader.GetInt64(0);
            if (id > _lastId) _lastId = id;

            var primaryId = reader.IsDBNull(1) ? "" : reader.GetString(1);
            if (primaryId.Contains("MiniDesk", StringComparison.OrdinalIgnoreCase)) continue;

            string payloadXml = "";
            if (!reader.IsDBNull(2))
            {
                var raw = reader.GetValue(2);
                payloadXml = raw switch
                {
                    byte[] bytes => System.Text.Encoding.UTF8.GetString(bytes),
                    string s => s,
                    _ => "",
                };
            }

            var (title, text) = ParseToastXml(payloadXml);
            if (string.IsNullOrWhiteSpace(title) && string.IsNullOrWhiteSpace(text)) continue;

            var app = FriendlyAppName(primaryId);
            var payload = JsonSerializer.SerializeToElement(new
            {
                title = string.IsNullOrWhiteSpace(title) ? app : title,
                text,
                app,
                pkg = primaryId,
                source = "PC",
                level = "info",
                seconds = 4.5,
            });
            push.Emit("notify", payload);
        }

        _lastStamp = stamp;
    }

    private static string FileStamp(string path)
    {
        try
        {
            if (!File.Exists(path)) return "";
            var fi = new FileInfo(path);
            return $"{fi.Length}:{fi.LastWriteTimeUtc.Ticks}";
        }
        catch { return ""; }
    }

    private static (string Title, string Text) ParseToastXml(string xml)
    {
        if (string.IsNullOrWhiteSpace(xml)) return ("", "");
        try
        {
            var doc = XDocument.Parse(xml);
            var lines = doc.Descendants()
                .Where(e => e.Name.LocalName.Equals("text", StringComparison.OrdinalIgnoreCase))
                .Select(e => e.Value?.Trim() ?? "")
                .Where(s => s.Length > 0)
                .ToList();
            if (lines.Count == 0) return ("", "");
            if (lines.Count == 1) return (lines[0], "");
            return (lines[0], string.Join(" · ", lines.Skip(1)));
        }
        catch { return ("", ""); }
    }

    private static string FriendlyAppName(string primaryId)
    {
        if (string.IsNullOrWhiteSpace(primaryId)) return "Windows";
        var s = primaryId.Trim();
        var lower = s.ToLowerInvariant();
        if (lower.Contains("whatsapp")) return "WhatsApp";
        if (lower.Contains("discord")) return "Discord";
        if (lower.Contains("brave")) return "Brave";
        if (lower.Contains("chrome")) return "Chrome";
        if (lower.Contains("msedge") || lower.Contains("edge")) return "Edge";
        if (lower.Contains("steam")) return "Steam";
        if (lower.Contains("spotify")) return "Spotify";
        if (lower.Contains("telegram")) return "Telegram";
        if (lower.Contains("instagram")) return "Instagram";
        if (lower.Contains("outlook") || lower.Contains("windowscommunicationsapps")) return "Outlook";
        if (lower.Contains("xbox") || lower.Contains("gamingapp")) return "Xbox";
        if (lower.Contains("epic")) return "Epic Games";
        if (lower.Contains("roblox")) return "Roblox";
        if (lower.Contains("antigravity")) return "Antigravity";
        if (lower.Contains("terminal")) return "Terminal";
        if (lower.Contains("defender") || lower.Contains("sechealth") || lower.Contains("security")) return "Seguridad";
        if (lower.Contains("windows.systemtoast") || lower.Contains("microsoft.windows")) return "Windows";

        // Strip package publisher suffix or path to leave a clean app name
        var bang = s.IndexOf('!');
        if (bang > 0) s = s[..bang];
        var underscore = s.IndexOf('_');
        if (underscore > 0) s = s[..underscore];
        var lastSlash = Math.Max(s.LastIndexOf('\\'), s.LastIndexOf('/'));
        if (lastSlash >= 0 && lastSlash + 1 < s.Length) s = s[(lastSlash + 1)..];
        if (s.EndsWith(".exe", StringComparison.OrdinalIgnoreCase)) s = s[..^4];
        var lastDot = s.LastIndexOf('.');
        if (lastDot >= 0 && lastDot + 1 < s.Length) s = s[(lastDot + 1)..];
        return string.IsNullOrWhiteSpace(s) ? "Windows" : s;
    }
}
#endif
