import Cocoa
import FlutterMacOS

/// Exposes the macOS System-Settings *Region* and date formats to Flutter.
///
/// Flutter's locale APIs report the preferred *language* (often `en_US` for
/// GUI apps, regardless of the configured region), so the calendar reads the
/// region directly from `Locale.current` to decide the first day of the week,
/// and timestamps read their patterns from `DateFormatter`, which applies the
/// Region, the date format and the 24-hour setting. The iOS runner has its
/// own copy of `dateFormats`.
class DeviceRegion {
    static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "com.matthiasn.lotti/device_region",
            binaryMessenger: registrar.messenger
        )

        channel.setMethodCallHandler { call, result in
            switch call.method {
            case "getRegionCode":
                if #available(macOS 13.0, *) {
                    result(Locale.current.region?.identifier)
                } else {
                    result(Locale.current.regionCode)
                }
            case "getDateFormats":
                result(DeviceRegion.dateFormats())
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    private static func dateFormats() -> [String: String] {
        let formatter = DateFormatter()
        func pattern(_ date: DateFormatter.Style, _ time: DateFormatter.Style) -> String {
            formatter.dateStyle = date
            formatter.timeStyle = time
            return formatter.dateFormat
        }
        return [
            "locale": Locale.current.identifier,
            "date": pattern(.short, .none),
            "time": pattern(.none, .short),
            "dateTime": pattern(.short, .short),
            "longDateTime": pattern(.full, .long),
        ]
    }
}
