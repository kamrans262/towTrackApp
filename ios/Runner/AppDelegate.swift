import Flutter
import GoogleMaps
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Google Maps must be initialized before the Flutter plugin creates a map view.
    if let apiKey = Bundle.main.object(forInfoDictionaryKey: "GMSServicesAPIKey") as? String {
      GMSServices.provideAPIKey(apiKey)
    }

    GeneratedPluginRegistrant.register(with: self)
    let didLaunch = super.application(
      application,
      didFinishLaunchingWithOptions: launchOptions
    )

    // Keep the native area behind Flutter's safe area consistent with the app.
    window?.backgroundColor = UIColor.white
    window?.rootViewController?.view.backgroundColor = UIColor.white

    return didLaunch
  }
}
