import Flutter
import UIKit
import AVFoundation
import UserNotifications
import alarm

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var previewPlayer: AVAudioPlayer?
  private var streamPlayer: AVPlayer?
  private var endObserver: NSObjectProtocol?
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // alarm plugin: foreground notifications + background refresh task
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    SwiftAlarmPlugin.registerBackgroundTasks()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // Small native bridge used by lib/services/system_channel.dart
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "RijalSystemChannel") else { return }
    let channel = FlutterMethodChannel(name: "rijal_alfajr/system", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "playAsset":
        if let asset = call.arguments as? String,
           let path = Bundle.main.path(forResource: registrar.lookupKey(forAsset: asset), ofType: nil) {
          self.previewPlayer = try? AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
          self.previewPlayer?.play()
        }
        result(nil)
      case "playUrl":
        self.previewPlayer?.stop()
        if let s = call.arguments as? String, let url = URL(string: s) {
          let item = AVPlayerItem(url: url)
          if let o = self.endObserver { NotificationCenter.default.removeObserver(o) }
          self.endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main
          ) { _ in channel.invokeMethod("audioState", arguments: "done") }
          self.streamPlayer = AVPlayer(playerItem: item)
          self.streamPlayer?.play()
          channel.invokeMethod("audioState", arguments: "playing")
        }
        result(nil)
      case "stopAsset":
        self.previewPlayer?.stop()
        self.previewPlayer = nil
        self.streamPlayer?.pause()
        self.streamPlayer = nil
        result(nil)
      case "keepScreenOn":
        UIApplication.shared.isIdleTimerDisabled = (call.arguments as? Bool) ?? false
        result(nil)
      case "openAppSettings", "openNotificationSettings":
        if let url = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(url)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
