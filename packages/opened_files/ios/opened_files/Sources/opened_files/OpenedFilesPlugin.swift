import Flutter
import UIKit

/// Hands over the files opened with the app. Those that come before Dart
/// listens, as when a file starts the app, wait.
public class OpenedFilesPlugin: NSObject, FlutterPlugin, FlutterStreamHandler,
  FlutterSceneLifeCycleDelegate
{
  private var sink: FlutterEventSink?
  private var waiting: [String] = []

  public static func register(with registrar: FlutterPluginRegistrar) {
    let plugin = OpenedFilesPlugin()
    FlutterEventChannel(name: "cantapp/opened_files", binaryMessenger: registrar.messenger())
      .setStreamHandler(plugin)
    registrar.addSceneDelegate(plugin)
  }

  public func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    open(connectionOptions?.urlContexts ?? [])
  }

  public func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    open(URLContexts)
  }

  private func open(_ contexts: Set<UIOpenURLContext>) -> Bool {
    let files = contexts.map(\.url).filter(\.isFileURL)
    for file in files {
      guard let path = Self.copy(file) else { continue }
      if let sink { sink(path) } else { waiting.append(path) }
    }
    return !files.isEmpty
  }

  /// A copy of the app's own: the file may be the user's original.
  private static func copy(_ file: URL) -> String? {
    let scoped = file.startAccessingSecurityScopedResource()
    defer { if scoped { file.stopAccessingSecurityScopedResource() } }
    let manager = FileManager.default
    let folder = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let copy = folder.appendingPathComponent(file.lastPathComponent)
    do {
      try manager.createDirectory(at: folder, withIntermediateDirectories: true)
      try manager.copyItem(at: file, to: copy)
    } catch {
      return nil
    }
    // What the system left in our own inbox is no longer needed.
    if file.deletingLastPathComponent().lastPathComponent == "Inbox",
      file.standardizedFileURL.path.hasPrefix(
        URL(fileURLWithPath: NSHomeDirectory()).standardizedFileURL.path)
    {
      try? manager.removeItem(at: file)
    }
    return copy.path
  }

  public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    sink = events
    waiting.forEach { events($0) }
    waiting = []
    return nil
  }

  public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    return nil
  }
}
