import AVFoundation
import CoreImage
import Flutter
import ImageIO
import UIKit
import Vision
import VisionKit

/// The document camera of the system (the one in Notes), whose pages come
/// back as a PDF in the temporary folder.
public final class PageScannerPlugin: NSObject, FlutterPlugin, VNDocumentCameraViewControllerDelegate {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "cantapp/page_scanner", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(PageScannerPlugin(), channel: channel)
  }

  private var pending: FlutterResult?

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isSupported":
      result(VNDocumentCameraViewController.isSupported)
    case "scan":
      scan(result)
    case "photosToPdf":
      let paths = call.arguments as? [String] ?? []
      write(pages: paths.count, result) { UIImage(contentsOfFile: paths[$0]) }
    case "readLines":
      let arguments = call.arguments as? [String: Any]
      readLines(arguments?["path"] as? String ?? "", turns: arguments?["turns"] as? Int ?? 0, result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: Camera

  private func scan(_ result: @escaping FlutterResult) {
    guard pending == nil, VNDocumentCameraViewController.isSupported, let host = Self.topController() else {
      return result(Self.failed)
    }
    switch AVCaptureDevice.authorizationStatus(for: .video) {
    case .denied, .restricted:
      return result(FlutterError(code: "denied", message: nil, details: nil))
    default:
      break
    }
    pending = result
    let camera = VNDocumentCameraViewController()
    camera.delegate = self
    host.present(camera, animated: true)
  }

  public func documentCameraViewController(
    _ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan
  ) {
    controller.dismiss(animated: true)
    guard let result = take() else { return }
    write(pages: scan.pageCount, result) { scan.imageOfPage(at: $0) }
  }

  public func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
    controller.dismiss(animated: true)
    take()?(nil)
  }

  public func documentCameraViewController(
    _ controller: VNDocumentCameraViewController, didFailWithError _: Error
  ) {
    controller.dismiss(animated: true)
    let denied = AVCaptureDevice.authorizationStatus(for: .video) == .denied
    take()?(denied ? FlutterError(code: "denied", message: nil, details: nil) : Self.failed)
  }

  private func take() -> FlutterResult? {
    defer { pending = nil }
    return pending
  }

  // MARK: Text

  /// Chord names, so that the language correction leaves them alone.
  private static let chordNames: [String] = {
    let notes = ["Do", "Re", "Mi", "Fa", "Sol", "La", "Si", "DO", "RE", "MI", "FA", "SOL", "LA", "SI"]
      + ["C", "D", "E", "F", "G", "A", "B"]
    return notes.flatMap { note in ["", "m", "-", "7", "m7", "-7", "maj7", "4", "sus4", "#", "b", "#m"].map { note + $0 } }
  }()

  private func readLines(_ path: String, turns: Int, _ result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      let page = autoreleasepool { try? Self.lines(in: URL(fileURLWithPath: path), turns: turns) }
      DispatchQueue.main.async { result(page ?? Self.failed) }
    }
  }

  /// The user's own languages come first, among those the app speaks.
  private static let languages: [String] = {
    let known = ["it": "it-IT", "en": "en-US", "es": "es-ES", "fr": "fr-FR", "de": "de-DE"]
    let spoken = Locale.preferredLanguages.compactMap { known[String($0.prefix(2))] }
    var languages: [String] = []
    for language in spoken + ["it-IT", "en-US"] where !languages.contains(language) {
      languages.append(language)
    }
    return languages
  }()

  /// The lines of an image that is turned clockwise by so many quarters.
  private static func lines(in url: URL, turns: Int) throws -> [String: Any] {
    guard let upright = CIImage(contentsOf: url, options: [.applyOrientationProperty: true])
    else { throw CocoaError(.fileReadCorruptFile) }
    let back: [CGImagePropertyOrientation] = [.up, .left, .down, .right]
    let image = upright.oriented(back[turns])

    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.recognitionLanguages = languages
    request.usesLanguageCorrection = true
    request.customWords = chordNames
    try VNImageRequestHandler(ciImage: image).perform([request])

    // Vision answers in fractions of the image, from the bottom.
    let width = Double(image.extent.width)
    let height = Double(image.extent.height)
    var lines: [[String: Any]] = []
    for line in request.results ?? [] {
      guard let text = line.topCandidates(1).first else { continue }
      var words: [[String: Any]] = []
      for word in text.string.split(separator: " ") {
        guard let box = try? text.boundingBox(for: word.startIndex..<word.endIndex)?.boundingBox else { continue }
        words.append(["text": String(word), "left": Double(box.minX) * width, "right": Double(box.maxX) * width])
      }
      let corners = [line.topLeft, line.topRight, line.bottomRight, line.bottomLeft]
      lines.append([
        "corners": corners.flatMap { [Double($0.x) * width, Double(1 - $0.y) * height] },
        "words": words,
      ])
    }
    return ["width": width, "height": height, "lines": lines]
  }

  // MARK: PDF

  /// Longest side kept: about 300 dpi on A4 is not needed to read it, and
  /// a songbook has many pages.
  private static let maxSide: CGFloat = 2400

  /// One page at a time, so that a long songbook does not fill the memory.
  private func write(pages count: Int, _ result: @escaping FlutterResult, image: @escaping (Int) -> UIImage?) {
    DispatchQueue.global(qos: .userInitiated).async {
      let url = FileManager.default.temporaryDirectory.appendingPathComponent("scan_\(UUID().uuidString).pdf")
      var written = 0
      let done: Void? = try? UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 595, height: 842)).writePDF(to: url) { context in
        for index in 0..<count {
          autoreleasepool {
            guard let page = image(index).flatMap(Self.compressed) else { return }
            // A4 width in points; the height follows the paper.
            let bounds = CGRect(x: 0, y: 0, width: 595, height: 595 * page.size.height / page.size.width)
            context.beginPage(withBounds: bounds, pageInfo: [:])
            page.draw(in: bounds)
            written += 1
          }
        }
      }
      let success = done != nil && written > 0
      if !success { try? FileManager.default.removeItem(at: url) }
      DispatchQueue.main.async { result(success ? url.path : Self.failed) }
    }
  }

  /// Upright, not larger than needed and as JPEG, which the PDF embeds as is.
  private static func compressed(_ image: UIImage) -> UIImage? {
    guard image.size.width > 0, image.size.height > 0 else { return nil }
    let scale = min(1, maxSide / (max(image.size.width, image.size.height) * image.scale))
    let size = CGSize(width: image.size.width * image.scale * scale, height: image.size.height * image.scale * scale)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = true
    let data = UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.8) { _ in
      image.draw(in: CGRect(origin: .zero, size: size))
    }
    return UIImage(data: data)
  }

  private static let failed = FlutterError(code: "failed", message: nil, details: nil)

  private static func topController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    var top = scenes.flatMap(\.windows).first(where: \.isKeyWindow)?.rootViewController
    while let next = top?.presentedViewController { top = next }
    return top
  }
}
