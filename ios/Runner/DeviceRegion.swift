import Flutter

/// Exposes the iOS date formats to Flutter, for `DeviceRegion` in
/// `lib/utils/device_region.dart`.
///
/// Flutter's locale is the preferred *language*. `DateFormatter` applies the
/// Region and the 24-Hour Time setting. The macOS runner has its own copy.
enum DeviceRegion {
    static func register(with registry: FlutterPluginRegistry) {
        guard let registrar = registry.registrar(forPlugin: "DeviceRegion") else { return }
        FlutterMethodChannel(
            name: "com.matthiasn.lotti/device_region",
            binaryMessenger: registrar.messenger()
        ).setMethodCallHandler { call, result in
            switch call.method {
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
