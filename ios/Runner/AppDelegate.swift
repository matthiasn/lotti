import UIKit
import Flutter

/// The app adopts the UIScene lifecycle, which UIKit requires of anything
/// built with the iOS 27 SDK: without a scene manifest in `Info.plist` the
/// process is trapped at launch, before any Dart code runs. The window and
/// its Flutter view controller come from `FlutterSceneDelegate` and
/// `Main.storyboard`, so plugins are registered when the storyboard's
/// implicit engine exists rather than in `didFinishLaunchingWithOptions`.
@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
        AppleMedications.register(with: engineBridge.pluginRegistry)
        AppleMoments.register(with: engineBridge.pluginRegistry)
        DeviceRegion.register(with: engineBridge.pluginRegistry)
    }
}
