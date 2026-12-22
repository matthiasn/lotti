import SwiftUI
import WidgetKit

/// Lotti's home screen widgets. The app writes one JSON snapshot into the
/// shared App Group (`HomeWidgetPublisher` in Dart); these only draw it.
private let appGroupId = "group.com.matthiasn.lotti"
private let snapshotKey = "snapshot"
private let companionKey = "companion"

struct Snapshot: Decodable {
    struct Task: Decodable, Identifiable {
        let id: String
        let overdue: Bool
        let title: String?
    }

    struct Day: Decodable {
        let day: String
        let tasks: [Task]
        let dueCount: Int
        let overdueCount: Int
        let habitsDone: Int
        let habitsTotal: Int
        let more: String?
    }

    let days: [Day]
    let labels: [String: String]
    /// False while the widgets are switched off in the app; absent otherwise.
    var enabled: Bool? = nil

    /// A day to show in the add-widget gallery before the app has written one,
    /// in the app's words where it has written those.
    static func sample(on date: Date, labels: [String: String] = [:]) -> Snapshot {
        Snapshot(
            days: [
                Day(
                    day: dayKey(date), tasks: [], dueCount: 4, overdueCount: 1,
                    habitsDone: 3, habitsTotal: 5, more: nil
                ),
            ],
            labels: labels
        )
    }

    static func load() -> Snapshot? {
        guard
            let json = UserDefaults(suiteName: appGroupId)?.string(forKey: snapshotKey),
            let data = json.data(using: .utf8)
        else { return nil }
        return try? JSONDecoder().decode(Snapshot.self, from: data)
    }
}

/// The portraits of the companion the user chose, drawn by the app into the
/// shared container: just her, and her at each kind of capture. Empty when
/// she is switched off or the app has not run.
private func loadPortraits() -> [String: UIImage] {
    guard
        let defaults = UserDefaults(suiteName: appGroupId),
        let container = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupId
        )
    else { return [:] }
    var portraits: [String: UIImage] = [:]
    for name in ["companion", "voice", "note", "photo", "task"] {
        let key = "\(companionKey)_\(name)"
        guard defaults.string(forKey: key) != nil else { continue }
        portraits[name] = UIImage(
            contentsOfFile: container.appendingPathComponent("home_widget/\(key).png").path
        )
    }
    return portraits
}

struct Entry: TimelineEntry {
    let date: Date
    let snapshot: Snapshot?
    var portraits: [String: UIImage] = [:]

    var companion: UIImage? { portraits["companion"] }

    /// The user has the widgets switched off in the app.
    var off: Bool { snapshot?.enabled == false }

    /// The numbers for this entry's day, or nil when the app has not written
    /// any: the widget then asks to be opened instead of showing an older day.
    var day: Snapshot.Day? {
        let today = dayKey(date)
        return snapshot?.days.first { $0.day == today }
    }

    /// The app's word for [key], in the language chosen in the app; until it
    /// has written one, [fallback] in the phone's language, from
    /// `Localizable.xcstrings`.
    func label(_ key: String, _ fallback: String) -> String {
        snapshot?.labels[key] ?? NSLocalizedString(fallback, comment: "")
    }
}

private func dayKey(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter.string(from: date)
}

/// One entry now, one at midnight, when the snapshot's next day applies, and
/// one a day later, when it has no day left and the widgets ask to be opened.
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry {
        Entry(date: Date(), snapshot: Snapshot.sample(on: Date()))
    }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        let now = Date()
        var entry = Entry(date: now, snapshot: Snapshot.load(), portraits: loadPortraits())
        if context.isPreview, entry.day == nil {
            // The gallery shows what the widget is for, not a request.
            entry = Entry(
                date: now,
                snapshot: Snapshot.sample(on: now, labels: entry.snapshot?.labels ?? [:]),
                portraits: entry.portraits
            )
        }
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let now = Date()
        let snapshot = Snapshot.load()
        let portraits = loadPortraits()
        let calendar = Calendar.current
        let midnight = calendar.startOfDay(
            for: calendar.date(byAdding: .day, value: 1, to: now) ?? now
        )
        let expiry = calendar.startOfDay(
            for: calendar.date(byAdding: .day, value: 2, to: now) ?? now
        )
        completion(
            Timeline(
                entries: [
                    Entry(date: now, snapshot: snapshot, portraits: portraits),
                    Entry(date: midnight, snapshot: snapshot, portraits: portraits),
                    Entry(date: expiry, snapshot: snapshot, portraits: portraits),
                ],
                policy: .atEnd
            )
        )
    }
}

private func link(_ path: String) -> URL {
    URL(string: "lotti://\(path)?homeWidget")!
}

/// The companion's face in a round card, as on the app's AI summary card.
/// Drawn in full colour only: a tinted home screen would flatten her.
private struct Avatar: View {
    let image: UIImage
    let size: CGFloat

    var body: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .background(LottiColor.card)
            .clipShape(Circle())
            .overlay(Circle().strokeBorder(LottiColor.border, lineWidth: 1))
            .accessibilityHidden(true)
    }
}

/// A glyph in the column every row of a widget shares, so words line up
/// under the title.
private struct Glyph: View {
    let symbol: String
    let color: Color
    var weight: Font.Weight = .semibold

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: LottiSize.glyph, weight: weight))
            .foregroundStyle(color)
            .frame(width: LottiSpace.step5)
    }
}

/// A state with no numbers to show: a glyph that says which state, and the
/// sentence, where the numbers would be. The companion stands beside it
/// only where [companion] is set: she marks the good news, never a widget
/// that needs attention.
private struct Note: View {
    let entry: Entry
    let symbol: String
    let text: String
    let color: Color
    var glyphColor: Color? = nil
    var strong = false
    var companion = false
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode

    var body: some View {
        let small = family == .systemSmall
        let layout = small
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(spacing: LottiSpace.step5))
        layout {
            // On the small size she and her sentence sit together, low.
            if small { Spacer(minLength: 0) }
            if companion, let image = entry.companion, renderingMode == .fullColor {
                Avatar(image: image, size: small ? LottiSize.avatarSmall : LottiSize.avatarMedium)
                if small { Spacer().frame(height: LottiSpace.step3) }
            }
            HStack(alignment: .firstTextBaseline, spacing: LottiSpace.step3) {
                Glyph(symbol: symbol, color: glyphColor ?? color).widgetAccentable()
                Text(text)
                    .lottiType(strong ? .subtitle2 : .bodySmall)
                    .foregroundStyle(color)
                    .lineLimit(small ? 2 : 1)
                    .minimumScaleFactor(LottiSize.shrink)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: small ? .bottomLeading : .leading)
    }
}

/// The line every widget opens with: the glyph, the title, and on the right
/// what the body has no room for.
private struct Header<Trailing: View>: View {
    let symbol: String
    let title: String
    var count: Int? = nil
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: LottiSpace.step3) {
            Glyph(symbol: symbol, color: LottiColor.interactive).widgetAccentable()
            Text(title)
                .lottiType(.subtitle2)
                .foregroundStyle(LottiColor.textHigh)
                .lineLimit(1)
                .minimumScaleFactor(LottiSize.shrink)
            if let count {
                Text("\(count)")
                    .lottiType(.subtitle2)
                    .monospacedDigit()
                    .foregroundStyle(LottiColor.textHigh)
                    .privacySensitive()
            }
            Spacer(minLength: LottiSpace.step3)
            trailing()
        }
        .frame(height: LottiSize.header)
    }
}

extension Header where Trailing == EmptyView {
    init(symbol: String, title: String) {
        self.init(symbol: symbol, title: title, count: nil) { EmptyView() }
    }
}

/// Shown when the snapshot has no numbers for today: a way in, not a number.
private struct OpenLotti: View {
    let entry: Entry

    var body: some View {
        // Not good news: neutral words, and only the arrow says "tap".
        Note(
            entry: entry,
            symbol: "arrow.up.forward",
            text: entry.label("stale", "Open Lotti to refresh"),
            color: LottiColor.textHigh,
            glyphColor: LottiColor.interactive,
            strong: true
        )
    }
}

/// Shown while the widgets are switched off in the app: where to turn them on.
private struct WidgetsOff: View {
    let entry: Entry

    var body: some View {
        Note(
            entry: entry,
            symbol: "gearshape",
            text: entry.label("off", "Turn on widgets in Lotti"),
            color: LottiColor.textHigh,
            glyphColor: LottiColor.interactive,
            strong: true
        )
    }
}

struct CaptureView: View {
    let entry: Entry
    @Environment(\.widgetRenderingMode) private var renderingMode

    private let tiles = [
        ("voice", "mic", "Voice"),
        ("note", "square.and.pencil", "Note"),
        ("photo", "photo.on.rectangle", "Photo"),
        ("task", "text.badge.plus", "Task"),
    ]

    var body: some View {
        if entry.off {
            WidgetsOff(entry: entry)
        } else if entry.snapshot == nil {
            // Nothing from the app yet, or it was withdrawn: the app has not
            // said the widgets are on, so no button promises a capture.
            OpenLotti(entry: entry)
        } else {
            buttons
        }
    }

    private var buttons: some View {
        HStack(spacing: LottiSpace.step3) {
            ForEach(tiles, id: \.0) { key, symbol, fallback in
                // Recording is the one capture that cannot wait for a second
                // tap, so it is the filled tile.
                let primary = key == "voice" && renderingMode == .fullColor
                Link(destination: link("capture/\(key)")) {
                    VStack(spacing: 0) {
                        if let portrait = entry.portraits[key], renderingMode == .fullColor {
                            // She shows what the button does; the tile's
                            // shape crops her at the shoulders.
                            Text(entry.label(key, fallback))
                                .lottiType(.subtitle2)
                                .foregroundStyle(primary ? LottiColor.onInteractive : LottiColor.textHigh)
                                .lineLimit(1)
                                .minimumScaleFactor(LottiSize.shrink)
                                .padding(.top, LottiSpace.step3)
                                .padding(.horizontal, LottiSpace.step2)
                            Spacer(minLength: 0)
                            Image(uiImage: portrait)
                                .resizable()
                                .scaledToFit()
                                .accessibilityHidden(true)
                        } else {
                            Spacer(minLength: 0)
                            Image(systemName: symbol)
                                .font(.system(size: LottiSize.tileGlyph, weight: .medium))
                                .frame(width: LottiSpace.step6, height: LottiSpace.step6)
                                .foregroundStyle(primary ? LottiColor.onInteractive : LottiColor.interactive)
                                .widgetAccentable()
                            Text(entry.label(key, fallback))
                                .lottiType(.subtitle2)
                                .foregroundStyle(primary ? LottiColor.onInteractive : LottiColor.textHigh)
                                .lineLimit(1)
                                .minimumScaleFactor(LottiSize.shrink)
                                .padding(.top, LottiSpace.step3)
                            Spacer(minLength: 0)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background {
                        let shape = RoundedRectangle(cornerRadius: LottiRadius.m)
                        if primary {
                            shape.fill(LottiColor.interactive)
                        } else if renderingMode == .fullColor {
                            shape.fill(LottiColor.card)
                            shape.strokeBorder(LottiColor.border, lineWidth: 1)
                        } else {
                            shape.strokeBorder(LottiColor.border, lineWidth: 1)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: LottiRadius.m))
                }
            }
        }
    }
}

/// One line of the due breakdown: a glyph that says which, the word, the count.
private struct DueStat: View {
    let symbol: String
    let label: String
    let count: Int
    let alert: Bool

    var body: some View {
        HStack(spacing: LottiSpace.step3) {
            Glyph(
                symbol: symbol,
                color: alert ? LottiColor.error : LottiColor.textLow,
                weight: alert ? .semibold : .regular
            )
            Text(label)
                .lottiType(.bodySmall)
                .foregroundStyle(LottiColor.textMedium)
                .lineLimit(1)
                .minimumScaleFactor(LottiSize.shrink)
            Spacer(minLength: LottiSpace.step2)
            Text("\(count)")
                .lottiType(.subtitle2)
                .monospacedDigit()
                .foregroundStyle(alert ? LottiColor.error : LottiColor.textHigh)
                .privacySensitive()
        }
    }
}

struct TasksView: View {
    let entry: Entry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        let day = entry.day
        let titled = family == .systemMedium && (day?.tasks.contains { $0.title != nil } ?? false)
        VStack(alignment: .leading, spacing: LottiSpace.step4) {
            Header(
                symbol: "checklist",
                title: entry.label("due", "Tasks due"),
                // The medium body holds the parts, so the sum sits up here.
                count: family == .systemMedium && (day?.dueCount ?? 0) > 0 ? day?.dueCount : nil
            ) {
                if titled, let more = day?.more {
                    Text(more)
                        .lottiType(.caption)
                        .foregroundStyle(LottiColor.textMedium)
                        .lineLimit(1)
                }
            }
            if let day {
                if day.dueCount == 0 {
                    nothingDue
                } else if titled {
                    rows(day)
                } else if family == .systemSmall {
                    VStack(alignment: .leading, spacing: 0) {
                        total(day)
                        Spacer(minLength: LottiSpace.step2)
                        breakdown(day)
                    }
                } else {
                    // One statement in two parts, not two buttons: the
                    // whole widget opens the list.
                    HStack(spacing: LottiSpace.step5) {
                        cell(
                            symbol: "exclamationmark.circle.fill",
                            label: entry.label("overdue", "Overdue"),
                            count: day.overdueCount,
                            alert: day.overdueCount > 0
                        )
                        Rectangle().fill(LottiColor.border).frame(width: 1)
                        cell(
                            symbol: "calendar",
                            label: entry.label("today", "Today"),
                            count: day.dueCount - day.overdueCount,
                            alert: false
                        )
                    }
                }
            } else if entry.off {
                WidgetsOff(entry: entry)
            } else {
                OpenLotti(entry: entry)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(link("tasks"))
    }

    private var nothingDue: some View {
        Note(
            entry: entry,
            symbol: "checkmark.circle.fill",
            text: entry.label("nothingDue", "Nothing due"),
            color: LottiColor.interactive,
            strong: true,
            companion: true
        )
    }

    /// One half of the medium widget's statement: how many, and of what.
    private func cell(symbol: String, label: String, count: Int, alert: Bool) -> some View {
        VStack(alignment: .leading, spacing: LottiSpace.step2) {
            Text("\(count)")
                .lottiType(.heading1)
                .monospacedDigit()
                .foregroundStyle(
                    alert ? LottiColor.error : count == 0 ? LottiColor.textLow : LottiColor.textHigh
                )
                .widgetAccentable()
                .privacySensitive()
            HStack(spacing: LottiSpace.step3) {
                Glyph(
                    symbol: symbol,
                    color: alert ? LottiColor.error : LottiColor.textLow,
                    weight: alert ? .semibold : .regular
                )
                Text(label)
                    .lottiType(.bodySmall)
                    .foregroundStyle(LottiColor.textMedium)
                    .lineLimit(1)
                    .minimumScaleFactor(LottiSize.shrink)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    /// Every open task due by today; the rows below say how many are late.
    private func total(_ day: Snapshot.Day) -> some View {
        Text("\(day.dueCount)")
            .lottiType(.heading1)
            .monospacedDigit()
            .foregroundStyle(LottiColor.textHigh)
            .widgetAccentable()
            .privacySensitive()
    }

    private func breakdown(_ day: Snapshot.Day) -> some View {
        VStack(spacing: LottiSpace.step2) {
            DueStat(
                symbol: "exclamationmark.circle.fill",
                label: entry.label("overdue", "Overdue"),
                count: day.overdueCount,
                alert: day.overdueCount > 0
            )
            DueStat(
                symbol: "calendar",
                label: entry.label("today", "Today"),
                count: day.dueCount - day.overdueCount,
                alert: false
            )
        }
    }

    /// The tasks due longest in one card, each a full-width band that opens
    /// its task.
    private func rows(_ day: Snapshot.Day) -> some View {
        let tasks = day.tasks.filter { $0.title != nil }
        return VStack(spacing: 0) {
            ForEach(Array(tasks.enumerated()), id: \.element.id) { index, task in
                if index > 0 {
                    Rectangle().fill(LottiColor.border).frame(height: 1)
                }
                Link(destination: link("tasks/\(task.id)")) {
                    HStack(spacing: LottiSpace.step3) {
                        Glyph(
                            symbol: task.overdue ? "exclamationmark.circle.fill" : "calendar",
                            color: task.overdue ? LottiColor.error : LottiColor.textLow,
                            weight: task.overdue ? .semibold : .regular
                        )
                        Text(task.title ?? "")
                            .lottiType(.bodySmall)
                            .foregroundStyle(LottiColor.textHigh)
                            .lineLimit(1)
                            .privacySensitive()
                    }
                    .padding(.horizontal, LottiSpace.step4)
                    .frame(maxWidth: .infinity, maxHeight: LottiSize.row, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .accessibilityLabel(
                    task.overdue
                        ? "\(entry.label("overdue", "Overdue")), \(task.title ?? "")"
                        : task.title ?? ""
                )
            }
        }
        .background {
            let shape = RoundedRectangle(cornerRadius: LottiRadius.m)
            shape.fill(LottiColor.card)
            shape.strokeBorder(LottiColor.border, lineWidth: 1)
        }
    }
}

/// The ring of the app's "Habits done today" card: a quiet track, the done
/// share in the accent.
private struct HabitRing<Center: View>: View {
    let fraction: Double
    @ViewBuilder let center: () -> Center

    var body: some View {
        ZStack {
            Circle().stroke(LottiColor.border, lineWidth: LottiSpace.step3)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(
                    LottiColor.interactive,
                    style: StrokeStyle(lineWidth: LottiSpace.step3, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .widgetAccentable()
            center()
        }
        .padding(LottiSpace.step2)
    }
}

struct HabitsView: View {
    let entry: Entry
    @Environment(\.widgetRenderingMode) private var renderingMode

    var body: some View {
        VStack(alignment: .leading, spacing: LottiSpace.step4) {
            Header(symbol: "repeat", title: entry.label("habits", "Habits today"))
            if let day = entry.day {
                if day.habitsTotal == 0 {
                    Note(
                        entry: entry,
                        symbol: "moon.zzz",
                        text: entry.label("noHabits", "No habits today"),
                        color: LottiColor.textMedium,
                        companion: true
                    )
                } else if day.habitsDone >= day.habitsTotal {
                    VStack(spacing: LottiSpace.step2) {
                        HabitRing(fraction: 1) {
                            if let companion = entry.companion, renderingMode == .fullColor {
                                Image(uiImage: companion)
                                    .resizable()
                                    .scaledToFit()
                                    .clipShape(Circle())
                                    .padding(LottiSpace.step3)
                                    .accessibilityHidden(true)
                            } else {
                                Image(systemName: "checkmark")
                                    .font(.system(size: LottiSize.tileGlyph, weight: .bold))
                                    .foregroundStyle(LottiColor.interactive)
                                    .widgetAccentable()
                            }
                        }
                        Text(entry.label("allDone", "All done today"))
                            .lottiType(.subtitle2)
                            .foregroundStyle(LottiColor.interactive)
                            .lineLimit(1)
                            .minimumScaleFactor(LottiSize.shrink)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    HabitRing(fraction: Double(day.habitsDone) / Double(day.habitsTotal)) {
                        HStack(alignment: .firstTextBaseline, spacing: LottiSpace.step2) {
                            Text("\(day.habitsDone)")
                                .lottiType(.heading2)
                                .foregroundStyle(LottiColor.interactive)
                                .widgetAccentable()
                            Text("/ \(day.habitsTotal)")
                                .lottiType(.bodySmall)
                                .foregroundStyle(LottiColor.textLow)
                        }
                        .monospacedDigit()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else if entry.off {
                WidgetsOff(entry: entry)
            } else {
                OpenLotti(entry: entry)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(link("habits"))
    }
}

struct CaptureWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "LottiCapture", provider: Provider()) { entry in
            CaptureView(entry: entry).containerBackground(LottiColor.background, for: .widget)
        }
        .configurationDisplayName("Capture")
        .description("Start a voice note, note, photo or task.")
        .supportedFamilies([.systemMedium])
    }
}

struct TasksWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "LottiTasks", provider: Provider()) { entry in
            TasksView(entry: entry).containerBackground(LottiColor.background, for: .widget)
        }
        .configurationDisplayName("Tasks due")
        .description("Tasks that are due today or overdue.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct HabitsWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "LottiHabits", provider: Provider()) { entry in
            HabitsView(entry: entry).containerBackground(LottiColor.background, for: .widget)
        }
        .configurationDisplayName("Habits today")
        .description("How many of today's habits are done.")
        .supportedFamilies([.systemSmall])
    }
}

@main
struct LottiWidgets: WidgetBundle {
    var body: some Widget {
        CaptureWidget()
        TasksWidget()
        HabitsWidget()
    }
}
