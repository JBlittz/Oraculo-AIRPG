import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AirpgDeviceChannel") {
      DeviceChannel.register(messenger: registrar.messenger())
    }
  }
}

/// Canal `airpg/device`: espaço livre, memória física e exclusão de backup.
enum DeviceChannel {
  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "airpg/device", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any]
      switch call.method {
      case "storageInfo":
        let path = (args?["path"] as? String) ?? NSHomeDirectory()
        do {
          let values = try URL(fileURLWithPath: path).resourceValues(forKeys: [
            .volumeAvailableCapacityForImportantUsageKey, .volumeTotalCapacityKey,
          ])
          result([
            "freeBytes": values.volumeAvailableCapacityForImportantUsage ?? 0,
            "totalBytes": values.volumeTotalCapacity ?? 0,
          ])
        } catch {
          result(FlutterError(code: "storage", message: error.localizedDescription, details: nil))
        }
      case "memoryInfo":
        result([
          "totalBytes": ProcessInfo.processInfo.physicalMemory,
          "availableBytes": os_proc_available_memory(),
          "lowMemory": false,
        ])
      case "excludeFromBackup":
        guard let path = args?["path"] as? String else {
          result(nil)
          return
        }
        var url = URL(fileURLWithPath: path)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? url.setResourceValues(values)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
