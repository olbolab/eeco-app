import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var channel: FlutterMethodChannel?
  private var protecting = false

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // iOS не позволяет запретить скриншот, но сообщает о нём и о записи экрана — Flutter скрывает материал и пишет в журнал.
    let ch = FlutterMethodChannel(name: "eu.eeco/screen_protect", binaryMessenger: engineBridge.applicationRegistrar.messenger())
    channel = ch
    ch.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "enable":
        self?.protecting = true
        if UIScreen.main.isCaptured { self?.channel?.invokeMethod("captureStarted", arguments: nil) }
        result(nil)
      case "disable":
        self?.protecting = false
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    NotificationCenter.default.addObserver(forName: UIApplication.userDidTakeScreenshotNotification, object: nil, queue: .main) { [weak self] _ in
      if self?.protecting == true { self?.channel?.invokeMethod("screenshot", arguments: nil) }
    }
    NotificationCenter.default.addObserver(forName: UIScreen.capturedDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
      guard self?.protecting == true else { return }
      self?.channel?.invokeMethod(UIScreen.main.isCaptured ? "captureStarted" : "captureStopped", arguments: nil)
    }
  }
}
