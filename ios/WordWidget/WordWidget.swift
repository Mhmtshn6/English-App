// Bi Bak — iPhone kilit ekranı ve ana ekran widget'ı (iOS 16+).
// Flutter tarafı (home_widget) App Group içindeki UserDefaults'a "lock_queue" yazar.
// Varsayılan: kelime cevap verilince değişir (iOS 17+ düğmeleri); istenirse belli aralıkla.
// Xcode hedefi Codemagic'te ios/scripts/add_widget_target.rb ile otomatik eklenir.

import AppIntents
import SwiftUI
import WidgetKit

private let appGroup = "group.com.mehmetsahin.english"
private let ghostName = "Bubu"

// Uygulamadaki "Çini" paleti (lib/ui/theme.dart ile aynı).
private enum Cini {
    /// Uygulamada seçilen renk teması (0xRRGGBB); yoksa lacivert.
    private static func rgb(_ key: String, _ fallback: Int) -> Int {
        let v = UserDefaults(suiteName: appGroup)?.object(forKey: key) as? Int
        return v ?? fallback
    }
    private static func color(_ v: Int, scale: Double = 1) -> Color {
        Color(red: Double((v >> 16) & 0xFF) / 255 * scale,
              green: Double((v >> 8) & 0xFF) / 255 * scale,
              blue: Double(v & 0xFF) / 255 * scale)
    }
    static var field: Color { color(rgb("widget_field", 0x17337C)) }
    static var fieldDeep: Color { color(rgb("widget_field", 0x17337C), scale: 0.72) }
    static var turquoise: Color { color(rgb("widget_accent", 0x7FD6D6)) }
    static let bole = Color(red: 0xFF / 255, green: 0x8A / 255, blue: 0x7A / 255)
    static let ochre = Color(red: 0xF2 / 255, green: 0xB8 / 255, blue: 0x4B / 255)
    static let frit = Color(red: 0xF7 / 255, green: 0xF2 / 255, blue: 0xE6 / 255)
    static let muted = Color.white.opacity(0.72)
    static let empty = Color.white.opacity(0.16)
}

struct QueueWord: Codable {
    let id: String
    let en: String
    let tr: String
    let pos: String?
    let lvl: String?
    let ex: String?
    let exTr: String?
}

struct WordEntry: TimelineEntry {
    let date: Date
    let word: QueueWord?
    let streak: Int
    let todayCount: Int
    let goal: Int
    /// Bubu'nun canlılığı (0.2–1.0); çalışılmayan günlerde solar.
    var vitality: Double = 1
}

struct Provider: TimelineProvider {
    private func load() -> ([QueueWord], Int, Int, Int) {
        let d = UserDefaults(suiteName: appGroup)
        var words: [QueueWord] = []
        if let raw = d?.string(forKey: "lock_queue"), let data = raw.data(using: .utf8) {
            words = (try? JSONDecoder().decode([QueueWord].self, from: data)) ?? []
        }
        let goal = d?.integer(forKey: "daily_goal") ?? 0
        return (words, d?.integer(forKey: "streak") ?? 0,
                d?.integer(forKey: "today_count") ?? 0, goal > 0 ? goal : 20)
    }

    /// Bubu'nun canlılığı: son çalışılan güne göre widget kendisi hesaplar
    /// (uygulama hiç açılmasa da günler geçtikçe solar). Uygulamadaki kuralın aynısı.
    static func vitality() -> Double {
        let d = UserDefaults(suiteName: appGroup)
        if let last = d?.string(forKey: "last_active_day"), let lastDate = dayFormatter.date(from: last) {
            let cal = Calendar.current
            let gap = cal.dateComponents([.day], from: cal.startOfDay(for: lastDate),
                                         to: cal.startOfDay(for: Date())).day ?? 0
            switch gap {
            case ...1: return 1
            case 2: return 0.7
            case 3: return 0.45
            default: return 0.2
            }
        }
        let v = d?.integer(forKey: "ghost_vitality") ?? 0
        return v <= 0 ? 1 : min(1, max(0.2, Double(v) / 100))
    }

    static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    /// Bir sonraki gece yarısı (Bubu'nun solması için günlük yenileme).
    static func nextMidnight() -> Date {
        let cal = Calendar.current
        return cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: Date())) ?? Date().addingTimeInterval(86400)
    }

    static let sample = QueueWord(
        id: "s", en: "opportunity", tr: "fırsat", pos: "isim", lvl: "B1",
        ex: "This is a great opportunity.", exTr: "Bu harika bir fırsat.")

    func placeholder(in context: Context) -> WordEntry {
        WordEntry(date: Date(), word: Self.sample, streak: 5, todayCount: 8, goal: 20, vitality: 1)
    }

    func getSnapshot(in context: Context, completion: @escaping (WordEntry) -> Void) {
        let (w, s, t, g) = load()
        // Widget galerisinde gerçek veri yoksa örnek göster.
        completion(WordEntry(date: Date(), word: w.first ?? Self.sample,
                             streak: w.isEmpty ? 5 : s, todayCount: w.isEmpty ? 8 : t, goal: g,
                             vitality: w.isEmpty ? 1 : Self.vitality()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WordEntry>) -> Void) {
        let (words, streak, today, goal) = load()
        let d = UserDefaults(suiteName: appGroup)
        let pool0 = Array(words.prefix(40))
        let vitality0 = Self.vitality()
        // Kilit ekranındaki düğmeye her basışta sıra bir kelime ilerler (iOS 17+).
        let offset0 = d?.integer(forKey: "widget_offset") ?? 0

        // Kelime ne zaman değişsin (uygulama ayarı, dakika). 0 = yalnızca cevap verince:
        // iPhone kilitlenmeyi widget'lara bildirmediği için en yakın davranış bu.
        // iOS 16'da düğme olmadığından o modda 30 dakikaya düşülür.
        let stored = d?.integer(forKey: "widget_minutes") ?? 0
        if stored <= 0 {
            if #available(iOS 17.0, *) {
                let w = pool0.isEmpty ? nil : pool0[offset0 % pool0.count]
                let entry = WordEntry(date: Date(), word: w, streak: streak, todayCount: today,
                                      goal: goal, vitality: vitality0)
                // Uygulama yeni sıra gönderince, düğmeye basılınca ve her gece (Bubu'nun
                // solması için) yenilenir; kelime zamanla değişmez.
                completion(Timeline(entries: [entry], policy: .after(Self.nextMidnight())))
                return
            }
        }
        let minutes = stored <= 0 ? 30 : stored
        // Aynı anda en fazla ~60 kayıt: dakikalıkta 1 saat, 30 dakikalıkta 8 saat.
        let count = minutes == 1 ? 60 : max(8, min(48, (8 * 60) / minutes))

        let cal = Calendar.current
        let now = Date()
        // Dakika başına hizala; sıra saate göre ilerlesin ki yenilemede başa dönmesin.
        let start = Date(timeIntervalSince1970: (now.timeIntervalSince1970 / 60).rounded(.down) * 60)
        let slot0 = Int(start.timeIntervalSince1970 / 60) / minutes
        let pool = pool0
        let vitality = vitality0
        let offset = offset0

        var entries: [WordEntry] = []
        for i in 0..<count {
            let date = cal.date(byAdding: .minute, value: minutes * i, to: start)!
            let w = pool.isEmpty ? nil : pool[(slot0 + offset + i) % pool.count]
            entries.append(WordEntry(date: date, word: w, streak: streak, todayCount: today, goal: goal,
                                     vitality: vitality))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

// MARK: - Çini karosu (dört yapraklı rozet, uygulamadaki Tile ile aynı motif)

struct TileRosette: View {
    var color: Color
    var body: some View {
        GeometryReader { g in
            let s = min(g.size.width, g.size.height)
            ZStack {
                RoundedRectangle(cornerRadius: s * 0.18).fill(color)
                ForEach(0..<4) { i in
                    Ellipse()
                        .fill(Cini.frit.opacity(0.9))
                        .frame(width: s * 0.22, height: s * 0.42)
                        .offset(y: -s * 0.2)
                        .rotationEffect(.degrees(Double(i) * 90))
                }
                Circle().fill(color).frame(width: s * 0.16, height: s * 0.16)
            }
            .frame(width: s, height: s)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

/// Bugünkü pano: en fazla 10 karo, sırlananlar renkli.
struct DayPanel: View {
    let today: Int
    let goal: Int
    var count: Int = 10
    var body: some View {
        let filled = goal <= 0 ? 0 : min(count, Int((Double(today) / Double(goal) * Double(count)).rounded(.down)))
        HStack(spacing: 3) {
            ForEach(0..<count, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2)
                    .fill(i < filled ? Cini.turquoise : Cini.empty)
                    .frame(height: 6)
            }
        }
    }
}

// MARK: - Bubu (uygulamadaki hayaletin aynısı, sade hali)

struct GhostBody: Shape {
    func path(in r: CGRect) -> Path {
        let sx = r.width / 100, sy = r.height / 124
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * sx, y: r.minY + y * sy) }
        var path = Path()
        path.move(to: p(0, 60))
        path.addCurve(to: p(100, 60), control1: p(0, 4), control2: p(100, 4))
        path.addLine(to: p(100, 118))
        path.addQuadCurve(to: p(81, 118), control: p(91, 106))
        path.addQuadCurve(to: p(61, 118), control: p(71, 130))
        path.addQuadCurve(to: p(39, 118), control: p(50, 106))
        path.addQuadCurve(to: p(19, 118), control: p(29, 130))
        path.addQuadCurve(to: p(0, 118), control: p(9, 106))
        path.closeSubpath()
        return path
    }
}

struct GhostView: View {
    var vitality: Double

    /// Bugünün özel günü kıyafeti (uygulama App Group'a "special_days" olarak yazar).
    static func todayOutfit() -> String? {
        guard let raw = UserDefaults(suiteName: appGroup)?.string(forKey: "special_days"),
              let data = raw.data(using: .utf8),
              let map = try? JSONSerialization.jsonObject(with: data) as? [String: String]
        else { return nil }
        return map[Provider.dayFormatter.string(from: Date())]
    }

    var body: some View {
        let outfit = GhostView.todayOutfit()
        GeometryReader { g in
            let s = g.size.width / 100
            let alive = vitality >= 0.75
            let a = 0.45 + 0.55 * vitality
            let ink = Color(red: 0.18, green: 0.19, blue: 0.26).opacity(a)
            ZStack(alignment: .topLeading) {
                // Canlıyken parlak, soldukça gri ve saydam.
                GhostBody().fill(alive
                    ? Color(red: 0.95, green: 0.96, blue: 0.99)
                    : Color(red: 0.80, green: 0.81, blue: 0.85).opacity(a))
                GhostBody().stroke(Color(red: 0.55, green: 0.56, blue: 0.63).opacity(a),
                                   lineWidth: max(0.8, 2 * s))
                ForEach([34.0, 68.0], id: \.self) { x in
                    if vitality < 0.5 {
                        Capsule().fill(ink)
                            .frame(width: 14 * s, height: max(1, 3 * s))
                            .position(x: x * s, y: 60 * s)
                    } else {
                        Ellipse().fill(ink)
                            .frame(width: 14 * s, height: 20 * s)
                            .position(x: x * s, y: 58 * s)
                        // Göz parıltısı
                        Circle().fill(Color.white.opacity(0.9))
                            .frame(width: 5 * s, height: 5 * s)
                            .position(x: (x + 3) * s, y: 53 * s)
                    }
                }
                if alive {
                    // Yanaklar ve gülümseme
                    ForEach([24.0, 78.0], id: \.self) { x in
                        Ellipse().fill(Color(red: 1.0, green: 0.62, blue: 0.67).opacity(0.55))
                            .frame(width: 12 * s, height: 7 * s)
                            .position(x: x * s, y: 72 * s)
                    }
                    Path { p in
                        p.move(to: CGPoint(x: 42 * s, y: 74 * s))
                        p.addQuadCurve(to: CGPoint(x: 58 * s, y: 74 * s),
                                       control: CGPoint(x: 50 * s, y: 84 * s))
                    }
                    .stroke(ink, style: StrokeStyle(lineWidth: max(1, 3 * s), lineCap: .round))
                }
                GhostOutfit(outfit: outfit, s: s)
            }
        }
        .aspectRatio(100.0 / 124.0, contentMode: .fit)
        .accessibilityLabel(vitality < 0.75 ? "\(ghostName) soluyor" : ghostName)
    }
}

/// Özel gün kıyafeti: şapkalar başın üstünde, diğerleri sol altta.
struct GhostOutfit: View {
    let outfit: String?
    let s: CGFloat
    static let emoji: [String: String] = [
        "flag": "🇹🇷", "pumpkin": "🎃", "heart": "❤️", "candy": "🍬", "apple": "🍎",
    ]
    var body: some View {
        switch outfit ?? "" {
        case "partyHat":
            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: 34 * s, y: 16 * s))
                    p.addLine(to: CGPoint(x: 66 * s, y: 16 * s))
                    p.addLine(to: CGPoint(x: 52 * s, y: -18 * s))
                    p.closeSubpath()
                }.fill(Color(red: 0.12, green: 0.29, blue: 0.66))
                Circle().fill(Color(red: 0.78, green: 0.22, blue: 0.18))
                    .frame(width: 8 * s, height: 8 * s)
                    .position(x: 52 * s, y: -18 * s)
            }
        case "exam":
            Path { p in
                p.move(to: CGPoint(x: 18 * s, y: 6 * s))
                p.addLine(to: CGPoint(x: 50 * s, y: -6 * s))
                p.addLine(to: CGPoint(x: 82 * s, y: 6 * s))
                p.addLine(to: CGPoint(x: 50 * s, y: 16 * s))
                p.closeSubpath()
            }.fill(Color(red: 0.18, green: 0.19, blue: 0.26))
        case "flag", "pumpkin", "heart", "candy", "apple":
            Text(GhostOutfit.emoji[outfit ?? ""] ?? "")
                .font(.system(size: 30 * s))
                .position(x: 12 * s, y: 100 * s)
        default:
            EmptyView()
        }
    }
}

// MARK: - Kilit ekranından cevap (iOS 17+)

/// "Biliyorum / Bilmiyorum" düğmesi. Cevap App Group'taki "lock_answers" listesine
/// yazılır (Android kilit kartıyla aynı biçim); uygulama açılınca aralıklı tekrara işlenir.
/// Sıra bir kelime ilerler, widget hemen sıradaki kelimeyi gösterir.
@available(iOS 17.0, *)
struct AnswerIntent: AppIntent {
    static let title: LocalizedStringResource = "Kelimeyi cevapla"
    static let isDiscoverable: Bool = false

    @Parameter(title: "Kelime") var wordId: String
    @Parameter(title: "Cevap") var grade: Int

    init() {}
    init(wordId: String, grade: Int) {
        self.wordId = wordId
        self.grade = grade
    }

    func perform() async throws -> some IntentResult {
        let d = UserDefaults(suiteName: appGroup)
        var answers: [[String: Any]] = []
        if let raw = d?.string(forKey: "lock_answers"), let data = raw.data(using: .utf8),
           let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
            answers = arr
        }
        answers.append([
            "id": wordId,
            "g": grade,
            "t": Int(Date().timeIntervalSince1970 * 1000),
        ])
        if let data = try? JSONSerialization.data(withJSONObject: answers),
           let s = String(data: data, encoding: .utf8) {
            d?.set(s, forKey: "lock_answers")
        }
        d?.set((d?.integer(forKey: "widget_offset") ?? 0) + 1, forKey: "widget_offset")
        d?.set((d?.integer(forKey: "today_count") ?? 0) + 1, forKey: "today_count")
        // Bugün çalışıldı: Bubu'nun rengi geri gelir.
        d?.set(100, forKey: "ghost_vitality")
        d?.set(Provider.dayFormatter.string(from: Date()), forKey: "last_active_day")
        return .result()
    }
}

/// iOS 17 ve üstünde cevap düğmeleri; daha eski sürümlerde hiçbir şey göstermez.
struct AnswerButtons: View {
    let wordId: String
    let compact: Bool

    var body: some View {
        if #available(iOS 17.0, *) {
            let layout = compact
                ? AnyLayout(VStackLayout(spacing: 4))
                : AnyLayout(HStackLayout(spacing: 6))
            layout {
                button(grade: 0, icon: "checkmark", label: "Biliyorum")
                button(grade: 2, icon: "xmark", label: "Bilmiyorum")
            }
        }
    }

    @available(iOS 17.0, *)
    private func button(grade: Int, icon: String, label: String) -> some View {
        Button(intent: AnswerIntent(wordId: wordId, grade: grade)) {
            if compact {
                Image(systemName: icon)
                    .font(.caption.weight(.bold))
                    .frame(width: 26, height: 22)
            } else {
                Label(label, systemImage: icon)
                    .labelStyle(.iconOnly)
                    .font(.subheadline.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 28)
            }
        }
        .buttonStyle(.plain)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(grade == 0 ? Color.green.opacity(0.35) : Color.white.opacity(0.18))
        )
        .accessibilityLabel(label)
    }
}

/// Küçük widget'ın alt kısmı: iOS 17+ cevap düğmeleri, daha eskide günlük pano.
struct SmallFooter: View {
    let wordId: String?
    let today: Int
    let goal: Int

    var body: some View {
        if let id = wordId {
            if #available(iOS 17.0, *) {
                AnswerButtons(wordId: id, compact: false)
            } else {
                DayPanel(today: today, goal: goal)
            }
        } else {
            DayPanel(today: today, goal: goal)
        }
    }
}

// MARK: - Görünümler

struct WordWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: WordEntry

    private var word: QueueWord? { entry.word }

    var body: some View {
        switch family {
        case .accessoryInline:
            if let w = word {
                Text("\(w.en) · \(w.tr)")
            } else {
                Text("Bi Bak · \(entry.streak) gün seri")
            }

        case .accessoryCircular:
            Gauge(value: Double(min(entry.todayCount, entry.goal)),
                  in: 0...Double(max(entry.goal, 1))) {
                Image(systemName: "flame.fill")
            } currentValueLabel: {
                Text("\(entry.streak)")
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .widgetAccentable()

        case .accessoryRectangular:
            HStack(spacing: 6) {
                // Uzun kelime ya da anlamda hayalet çekilir, yazıya yer kalır.
                if max(word?.en.count ?? 0, word?.tr.count ?? 0) <= 9 {
                    GhostView(vitality: entry.vitality)
                        .frame(width: 24)
                        .widgetAccentable()
                }
                lockText
                if let w = word { AnswerButtons(wordId: w.id, compact: true) }
            }

        case .systemSmall:
            VStack(alignment: .leading, spacing: 4) {
                header
                Spacer(minLength: 0)
                Text(word?.en ?? "Bi Bak")
                    .font(.system(size: 24, weight: .bold, design: .serif))
                    .foregroundStyle(Cini.frit)
                    .lineLimit((word?.en.contains(" ") ?? false) ? 2 : 1)
                    .minimumScaleFactor(0.5)
                Text(word?.tr ?? "Başlamak için aç")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Cini.turquoise)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                SmallFooter(wordId: word?.id, today: entry.todayCount, goal: entry.goal)
            }

        default: // systemMedium
            VStack(alignment: .leading, spacing: 6) {
                header
                Spacer(minLength: 0)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(word?.en ?? "Bi Bak")
                        .font(.system(size: 28, weight: .bold, design: .serif))
                        .foregroundStyle(Cini.frit)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    if let pos = word?.pos, !pos.isEmpty {
                        Text(pos).font(.caption).foregroundStyle(Cini.muted)
                    }
                }
                Text(word?.tr ?? "Başlamak için uygulamayı aç")
                    .font(.headline)
                    .foregroundStyle(Cini.turquoise)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                HStack(spacing: 8) {
                    DayPanel(today: entry.todayCount, goal: entry.goal)
                    Text("\(entry.todayCount)/\(entry.goal)")
                        .font(.caption2.weight(.semibold).monospacedDigit())
                        .foregroundStyle(Cini.muted)
                    if let w = word { AnswerButtons(wordId: w.id, compact: true) }
                }
            }
        }
    }

    /// Kilit ekranı dikdörtgen widget'ının yazı kısmı.
    private var lockText: some View {
            VStack(alignment: .leading, spacing: 0) {
                Text(word?.en ?? "Bi Bak")
                    .font(.system(.headline, design: .serif))
                    .widgetAccentable()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(word?.tr ?? "Uygulamayı aç, ilk kelimeni öğren")
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(entry.vitality < 0.75 ? 1 : 2)
                    .minimumScaleFactor(0.7)
                if entry.vitality < 0.75 {
                    Text("\(ghostName) soluyor · 1 kelime yeter")
                        .font(.caption2.weight(.semibold))
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

    }

    private var header: some View {
        HStack(spacing: 6) {
            GhostView(vitality: entry.vitality).frame(width: 30)
            if let lvl = word?.lvl, !lvl.isEmpty {
                Text(lvl)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Cini.frit)
            }
            Spacer(minLength: 0)
            HStack(spacing: 2) {
                Image(systemName: "flame.fill")
                Text("\(entry.streak)")
            }
            .font(.caption2.weight(.bold))
            .foregroundStyle(Cini.bole)
        }
    }
}

private struct CiniBackground: View {
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            LinearGradient(colors: [Cini.field, Cini.fieldDeep],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            // Köşede soluk bir karo, uygulamanın imzası.
            TileRosette(color: Cini.ochre.opacity(0.18))
                .frame(width: 54, height: 54)
                .opacity(0.5)
                .offset(x: 14, y: 14)
        }
    }
}

/// Kobalt zemin yalnızca ana ekran widget'larında; kilit ekranında sistem kendi
/// yarı saydam görünümünü kullanır.
private struct WidgetChrome: ViewModifier {
    @Environment(\.widgetFamily) var family
    private var isHome: Bool { family == .systemSmall || family == .systemMedium }

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content.containerBackground(for: .widget) {
                if isHome { CiniBackground() } else { Color.clear }
            }
        } else if isHome {
            content.padding().background(CiniBackground())
        } else {
            content
        }
    }
}

@main
struct WordWidget: Widget {
    let kind = "WordWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            WordWidgetView(entry: entry).modifier(WidgetChrome())
        }
        .configurationDisplayName("Bi Bak")
        .description("Kilit ekranında İngilizce kelime. Bildiysen ✓, bilmediysen ✕.")
        .supportedFamilies([.accessoryRectangular, .accessoryInline, .accessoryCircular,
                            .systemSmall, .systemMedium])
    }
}
