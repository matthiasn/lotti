import Flutter
import HealthKit

/// The medicines a person shares from Apple Health, for `AppleMedications` in
/// `lib/logic/apple_medications.dart`.
///
/// Only medicines picked in Apple's own sheet are ever visible here, and
/// nothing about them is logged: an error is passed on as "failed", without
/// its text, because that could name one.
final class AppleMedications {
    private let store = HKHealthStore()

    static func register(with registry: FlutterPluginRegistry) {
        guard let registrar = registry.registrar(forPlugin: "AppleMedications") else { return }
        let medications = AppleMedications()
        FlutterMethodChannel(
            name: "com.matthiasn.lotti/medications",
            binaryMessenger: registrar.messenger()
        ).setMethodCallHandler { call, result in
            medications.handle(call, result: result)
        }
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard #available(iOS 26.0, *), HKHealthStore.isHealthDataAvailable() else {
            result(call.method == "isSupported" ? false : FlutterMethodNotImplemented)
            return
        }
        let arguments = call.arguments as? [String: Any]
        Task { @MainActor in
            do {
                switch call.method {
                case "isSupported":
                    result(true)
                case "choose":
                    try await store.requestPerObjectReadAuthorization(
                        for: HKObjectType.userAnnotatedMedicationType(),
                        predicate: nil
                    )
                    result(nil)
                case "shared":
                    result(try await shared())
                case "taken":
                    guard
                        let id = arguments?["id"] as? String,
                        let from = arguments?["from"] as? NSNumber,
                        let concept = concept(from: id)
                    else {
                        result(FlutterError(code: "arguments", message: nil, details: nil))
                        return
                    }
                    let start = Date(timeIntervalSince1970: from.doubleValue / 1000)
                    result(try await taken(concept, from: start))
                default:
                    result(FlutterMethodNotImplemented)
                }
            } catch {
                result(FlutterError(code: "failed", message: nil, details: nil))
            }
        }
    }

    /// The shared medicines that are not archived, each with the unit and the
    /// size of its latest dose.
    @available(iOS 26.0, *)
    private func shared() async throws -> [[String: Any]] {
        let medications = try await HKUserAnnotatedMedicationQueryDescriptor(
            predicate: HKQuery.predicateForUserAnnotatedMedications(isArchived: false)
        ).result(for: store)
        var found: [[String: Any]] = []
        for medication in medications {
            let concept = medication.medication
            var entry: [String: Any] = [
                "id": try id(of: concept.identifier),
                "name": medication.nickname ?? concept.displayText,
            ]
            let latest = try await doses(
                HKQuery.predicateForMedicationDoseEvent(
                    medicationConceptIdentifier: concept.identifier
                ),
                limit: 1
            ).first
            if let latest {
                let unit = latest.unit.unitString
                entry["unit"] = unit == HKUnit.count().unitString ? "" : unit
                entry["dose"] = latest.scheduledDoseQuantity ?? latest.doseQuantity
            }
            found.append(entry)
        }
        return found
    }

    /// The doses logged as taken from [start] on. A dose without a quantity
    /// counts as the one that was due.
    @available(iOS 26.0, *)
    private func taken(
        _ concept: HKHealthConceptIdentifier,
        from start: Date
    ) async throws -> [[String: Any]] {
        try await doses(
            NSCompoundPredicate(andPredicateWithSubpredicates: [
                HKQuery.predicateForMedicationDoseEvent(medicationConceptIdentifier: concept),
                HKQuery.predicateForMedicationDoseEvent(status: .taken),
                HKQuery.predicateForSamples(withStart: start, end: nil),
            ]),
            limit: nil
        ).map { dose in
            [
                "at": Int64(dose.startDate.timeIntervalSince1970 * 1000),
                "quantity": dose.doseQuantity ?? dose.scheduledDoseQuantity ?? 1,
            ]
        }
    }

    @available(iOS 26.0, *)
    private func doses(
        _ predicate: NSPredicate,
        limit: Int?
    ) async throws -> [HKMedicationDoseEvent] {
        try await HKSampleQueryDescriptor(
            predicates: [
                .sample(type: HKObjectType.medicationDoseEventType(), predicate: predicate)
            ],
            sortDescriptors: [SortDescriptor(\.startDate, order: .reverse)],
            limit: limit
        ).result(for: store).compactMap { $0 as? HKMedicationDoseEvent }
    }

    /// Apple's identifier has no text form, so its archive stands for it.
    @available(iOS 26.0, *)
    private func id(of concept: HKHealthConceptIdentifier) throws -> String {
        try NSKeyedArchiver.archivedData(
            withRootObject: concept,
            requiringSecureCoding: true
        ).base64EncodedString()
    }

    @available(iOS 26.0, *)
    private func concept(from id: String) -> HKHealthConceptIdentifier? {
        guard let data = Data(base64Encoded: id) else { return nil }
        return try? NSKeyedUnarchiver.unarchivedObject(
            ofClass: HKHealthConceptIdentifier.self,
            from: data
        )
    }
}
