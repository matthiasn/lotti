import Flutter
import SwiftUI
import UIKit

#if canImport(JournalingSuggestions)
import CoreLocation
import HealthKit
@preconcurrency import JournalingSuggestions
#endif

/// The moments a person picks in Apple's Journaling Suggestions, for
/// `AppleMoments` in `lib/logic/apple_moments.dart`.
///
/// The picker runs in a process of the system. Lotti gets the one moment that
/// was picked in it and nothing else, neither what else was offered nor why
/// nothing was picked. Nothing about it is logged.
///
/// `canImport` is false for the simulator, whose SDK has no such framework.
final class AppleMoments: NSObject, FlutterSceneLifeCycleDelegate {
    private let channel: FlutterMethodChannel
    private var host: UIViewController?

    /// The id in the last notification of Apple's that was tapped, until Dart
    /// asks for it. Empty for one that only reminds to write.
    private var tapped: String?

    private init(channel: FlutterMethodChannel) {
        self.channel = channel
        super.init()
    }

    static func register(with registry: FlutterPluginRegistry) {
        guard let registrar = registry.registrar(forPlugin: "AppleMoments") else { return }
        let channel = FlutterMethodChannel(
            name: "com.matthiasn.lotti/moments",
            binaryMessenger: registrar.messenger()
        )
        let moments = AppleMoments(channel: channel)
        channel.setMethodCallHandler { call, result in
            moments.handle(call, result: result)
        }
        registrar.addSceneDelegate(moments)
    }

    /// A notification that starts Lotti brings its link along here.
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions?
    ) -> Bool {
        connectionOptions?.userActivities.contains(where: take) ?? false
    }

    /// While Lotti is running it comes here.
    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) -> Bool {
        guard take(userActivity) else { return false }
        channel.invokeMethod("tapped", arguments: nil)
        return true
    }

    /// Keeps the id of a link that has the form of `JSNotificationURLFormat` in
    /// `Info.plist`.
    private func take(_ activity: NSUserActivity) -> Bool {
        guard activity.activityType == NSUserActivityTypeBrowsingWeb,
            let url = activity.webpageURL,
            url.path == "/lotti/moment"
        else { return false }
        tapped = URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?.first { $0.name == "suggestion" }?.value ?? ""
        return true
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        #if canImport(JournalingSuggestions)
        if #available(iOS 17.2, *) {
            Task { @MainActor in
                switch call.method {
                case "isSupported":
                    result(Self.isSupported)
                case "pick":
                    result(self.pick(call.arguments as? [String: Any] ?? [:]))
                case "takeTapped":
                    result(self.tapped)
                    self.tapped = nil
                default:
                    result(FlutterMethodNotImplemented)
                }
            }
            return
        }
        #endif
        result(call.method == "isSupported" ? false : FlutterMethodNotImplemented)
    }

    #if canImport(JournalingSuggestions)
    /// An iPad has suggestions from iPadOS 26 on, a Mac that runs the app has none.
    @available(iOS 17.2, *)
    @MainActor
    private static var isSupported: Bool {
        if ProcessInfo.processInfo.isiOSAppOnMac { return false }
        if UIDevice.current.userInterfaceIdiom == .phone { return true }
        if #available(iOS 26.0, *) {
            return UIDevice.current.userInterfaceIdiom == .pad
        }
        return false
    }

    /// Opens Apple's picker. Whether it could be opened is the answer; what is
    /// picked follows as `picked`, as Apple hands it over only once the picker
    /// is closed, with the `number` of this call. With a `suggestion`, the id from
    /// a notification, the picker opens at that moment.
    @available(iOS 17.2, *)
    @MainActor
    private func pick(_ call: [String: Any]) -> Bool {
        let root = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .rootViewController
        guard Self.isSupported, let root else { return false }
        remove()
        // The picker only exists as a SwiftUI modifier, so an empty view that
        // nobody sees or can touch carries it.
        let host = UIHostingController(
            rootView: MomentPicker(
                notified: (call["suggestion"] as? String).flatMap(UUID.init)
            ) { [weak self] suggestion in
                var moment = await MomentReader.read(suggestion)
                moment["pick"] = call["number"]
                let picked = moment
                await MainActor.run {
                    self?.channel.invokeMethod("picked", arguments: picked)
                }
            }
        )
        host.view.backgroundColor = .clear
        host.view.isUserInteractionEnabled = false
        host.view.accessibilityElementsHidden = true
        host.view.frame = .zero
        root.addChild(host)
        root.view.addSubview(host.view)
        host.didMove(toParent: root)
        self.host = host
        return true
    }

    /// Takes the carrier of the last picker away. It stays until the next one,
    /// because the picked moment arrives through it after the picker is gone.
    @MainActor
    private func remove() {
        host?.willMove(toParent: nil)
        host?.view.removeFromSuperview()
        host?.removeFromParent()
        host = nil
    }
    #endif
}

#if canImport(JournalingSuggestions)
@available(iOS 17.2, *)
private struct MomentPicker: View {
    /// The moment a notification was about.
    let notified: UUID?
    let onPicked: (JournalingSuggestion) async -> Void

    @State private var isPresented = false

    var body: some View {
        picker.onAppear { isPresented = true }
    }

    @ViewBuilder
    private var picker: some View {
        if #available(iOS 26.0, *), let notified {
            Color.clear.journalingSuggestionsPicker(
                isPresented: $isPresented,
                journalingSuggestionToken: JournalingSuggestionPresentationToken(
                    suggestionIdentifier: notified
                )
            ) { suggestion in
                await onPicked(suggestion)
            }
        } else {
            Color.clear.journalingSuggestionsPicker(isPresented: $isPresented) { suggestion in
                await onPicked(suggestion)
            }
        }
    }
}

/// Turns a picked moment into what `AppleMoment.fromChannel` reads.
@available(iOS 17.2, *)
private enum MomentReader {
    static func read(_ suggestion: JournalingSuggestion) async -> [String: Any] {
        var photos: [[String: Any]] = []
        var places: [[String: Any]] = []
        var people: [String] = []
        var heard: [[String: Any]] = []
        var workouts: [[String: Any]] = []
        var steps = 0
        var moment: [String: Any] = ["title": suggestion.title]
        if let date = suggestion.date {
            moment["from"] = milliseconds(date.start)
            moment["to"] = milliseconds(date.end)
        }

        for item in suggestion.items {
            // A live photo is offered as a photo as well.
            if let live = try? await item.content(forType: JournalingSuggestion.LivePhoto.self) {
                photos.append(copy(live.image, at: live.date))
            } else if let video = try? await item.content(forType: JournalingSuggestion.Video.self) {
                photos.append(
                    copy(video.url, at: video.date).merging(["video": true]) { found, _ in found }
                )
            } else if let still = try? await item.content(forType: JournalingSuggestion.Photo.self) {
                photos.append(copy(still.photo, at: still.date))
            } else if item.hasContent(ofType: JournalingSuggestion.LivePhoto.self)
                || item.hasContent(ofType: JournalingSuggestion.Video.self)
                || item.hasContent(ofType: JournalingSuggestion.Photo.self)
            {
                photos.append(["missing": true])
            }
            if let one = try? await item.content(forType: JournalingSuggestion.Location.self) {
                places.append(place(one))
            } else if let group = try? await item.content(
                forType: JournalingSuggestion.LocationGroup.self
            ) {
                places += group.locations.map(place)
            }
            if let contact = try? await item.content(forType: JournalingSuggestion.Contact.self) {
                people.append(contact.name)
            }
            if let song = try? await item.content(forType: JournalingSuggestion.Song.self) {
                heard.append(work(song.song, by: song.artist))
            } else if let podcast = try? await item.content(
                forType: JournalingSuggestion.Podcast.self
            ) {
                heard.append(work(podcast.episode, by: podcast.show))
            }
            if let one = try? await item.content(forType: JournalingSuggestion.Workout.self) {
                workouts.append(workout(one))
            } else if let group = try? await item.content(
                forType: JournalingSuggestion.WorkoutGroup.self
            ) {
                workouts += group.workouts.map(workout)
            }
            if let walked = try? await item.content(
                forType: JournalingSuggestion.MotionActivity.self
            ) {
                steps += walked.steps
            }
            if #available(iOS 18.0, *) {
                if let media = try? await item.content(
                    forType: JournalingSuggestion.GenericMedia.self
                ) {
                    heard.append(work(media.title, by: media.artist))
                }
                if let mind = try? await item.content(
                    forType: JournalingSuggestion.StateOfMind.self
                ) {
                    moment["mood"] = mood(mind.state.valenceClassification)
                }
                if let reflection = try? await item.content(
                    forType: JournalingSuggestion.Reflection.self
                ) {
                    moment["question"] = reflection.prompt
                }
            }
            if #available(iOS 26.0, *) {
                if let poster = try? await item.content(
                    forType: JournalingSuggestion.EventPoster.self
                ) {
                    moment["title"] = String(poster.title.characters)
                    if let start = poster.eventStart {
                        moment["from"] = milliseconds(start)
                        moment["to"] = milliseconds(poster.eventEnd ?? start)
                    }
                    if let name = poster.placeName { places.append(["name": name]) }
                }
            }
        }
        moment["photos"] = photos
        moment["places"] = places
        moment["people"] = people
        moment["heard"] = heard
        moment["workouts"] = workouts
        moment["steps"] = steps
        return moment
    }

    /// Copies the photo or video, because how long the file of the system stays is not
    /// documented. Lotti deletes the copy when the draft is saved or replaced.
    private static func copy(_ source: URL, at date: Date?) -> [String: Any] {
        let scoped = source.startAccessingSecurityScopedResource()
        defer { if scoped { source.stopAccessingSecurityScopedResource() } }
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("moments", isDirectory: true)
        let copy = folder
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension(source.pathExtension)
        do {
            try FileManager.default.createDirectory(
                at: folder,
                withIntermediateDirectories: true
            )
            try FileManager.default.copyItem(at: source, to: copy)
        } catch {
            return ["missing": true]
        }
        var found: [String: Any] = ["path": copy.path]
        if let date { found["at"] = milliseconds(date) }
        return found
    }

    private static func place(_ location: JournalingSuggestion.Location) -> [String: Any] {
        var found: [String: Any] = [:]
        if let name = location.place ?? location.city { found["name"] = name }
        if let coordinate = location.location?.coordinate,
            CLLocationCoordinate2DIsValid(coordinate)
        {
            found["latitude"] = coordinate.latitude
            found["longitude"] = coordinate.longitude
        }
        return found
    }

    private static func work(_ title: String?, by maker: String?) -> [String: Any] {
        var found: [String: Any] = [:]
        if let title { found["title"] = title }
        if let maker { found["by"] = maker }
        return found
    }

    private static func workout(_ workout: JournalingSuggestion.Workout) -> [String: Any] {
        var found: [String: Any] = [:]
        guard let details = workout.details else { return found }
        if #available(iOS 26.0, *), let name = details.localizedName { found["name"] = name }
        if let distance = details.distance, distance.is(compatibleWith: .meter()) {
            found["metres"] = distance.doubleValue(for: .meter())
        }
        if let date = details.date { found["seconds"] = Int(date.duration) }
        return found
    }

    @available(iOS 18.0, *)
    private static func mood(_ valence: HKStateOfMind.ValenceClassification) -> String {
        switch valence {
        case .veryUnpleasant: "veryUnpleasant"
        case .unpleasant: "unpleasant"
        case .slightlyUnpleasant: "slightlyUnpleasant"
        case .slightlyPleasant: "slightlyPleasant"
        case .pleasant: "pleasant"
        case .veryPleasant: "veryPleasant"
        default: "neutral"
        }
    }

    private static func milliseconds(_ date: Date) -> Int64 {
        Int64(date.timeIntervalSince1970 * 1000)
    }
}
#endif
