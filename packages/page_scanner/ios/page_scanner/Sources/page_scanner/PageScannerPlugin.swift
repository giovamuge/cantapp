import AVFoundation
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
    case "readWords":
      readWords(call.arguments as? String ?? "", result)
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

  private func readWords(_ path: String, _ result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      let words = autoreleasepool { try? Self.words(in: URL(fileURLWithPath: path)) }
      DispatchQueue.main.async { result(words ?? Self.failed) }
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

  private static func words(in url: URL) throws -> [[String: Any]] {
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
    else { throw CocoaError(.fileReadCorruptFile) }
    let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
    let exif = properties?[kCGImagePropertyOrientation] as? UInt32
    let orientation = exif.flatMap(CGImagePropertyOrientation.init(rawValue:)) ?? .up

    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.recognitionLanguages = languages
    request.usesLanguageCorrection = true
    request.customWords = chordNames
    try VNImageRequestHandler(cgImage: image, orientation: orientation).perform([request])

    // Vision answers in fractions of the upright image, from the bottom.
    let sideways = orientation.rawValue >= 5
    let width = Double(sideways ? image.height : image.width)
    let height = Double(sideways ? image.width : image.height)
    func point(_ p: CGPoint) -> CGPoint { CGPoint(x: p.x * width, y: (1 - p.y) * height) }
    let lean = Self.lean(of: (request.results ?? []).map { (point($0.bottomLeft), point($0.bottomRight)) })
    var words: [[String: Any]] = []
    for line in request.results ?? [] {
      guard let text = line.topCandidates(1).first else { continue }
      // One height for the whole line: among close lines Vision often takes
      // one as slanted, and its box would cover the lines next to it.
      let rise = Double(line.topLeft.y - line.bottomLeft.y) * height
      let run = Double(line.topLeft.x - line.bottomLeft.x) * width
      let half = (rise * rise + run * run).squareRoot() / 2
      let start = point(CGPoint(x: (line.topLeft.x + line.bottomLeft.x) / 2, y: (line.topLeft.y + line.bottomLeft.y) / 2))
      let end = point(CGPoint(x: (line.topRight.x + line.bottomRight.x) / 2, y: (line.topRight.y + line.bottomRight.y) / 2))
      for word in text.string.split(separator: " ") {
        guard let box = try? text.boundingBox(for: word.startIndex..<word.endIndex)?.boundingBox else { continue }
        // Where the word stands on its line, with the page set straight.
        let x = Double(box.midX) * width
        let along = end.x > start.x ? min(1, max(0, (x - start.x) / (end.x - start.x))) : 0
        let y = Double(start.y + (end.y - start.y) * along)
        let middle = y * cos(lean) - (x - width / 2) * sin(lean)
        let centre = width / 2 + (x - width / 2) * cos(lean) + y * sin(lean)
        let reach = Double(box.width) * width / 2
        words.append([
          "text": String(word),
          "left": centre - reach,
          "top": middle - half,
          "right": centre + reach,
          "bottom": middle + half,
        ])
      }
    }
    return words
  }

  /// How much the page leans, in radians: what most of its lines do. A photo is
  /// never quite straight, and chords would end up over the wrong line.
  private static func lean(of lines: [(CGPoint, CGPoint)]) -> Double {
    let angles = lines.filter { $1.x - $0.x > 0 }
      .map { (angle: Double(atan2($1.y - $0.y, $1.x - $0.x)), length: Double($1.x - $0.x)) }
      .filter { abs($0.angle) < 0.35 }
      .sorted { $0.angle < $1.angle }
    var rest = angles.reduce(0) { $0 + $1.length } / 2
    for line in angles {
      rest -= line.length
      if rest <= 0 { return line.angle }
    }
    return 0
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
