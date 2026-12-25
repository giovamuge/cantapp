import AVFoundation
import Accelerate
import Flutter
import NaturalLanguage
import Speech

/// Microphone analysis for following a singer.
///
/// Audio never leaves this file: AVAudioEngine taps the input, each buffer is
/// reduced to its loudness (RMS) and zero-crossing rate with Accelerate, and
/// only those two numbers and a timestamp cross to Dart, about 20 times a
/// second. Where the system can recognize speech by itself, without its
/// servers, the words cross too. Nothing is recorded or stored.
public final class VoiceInputPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = VoiceInputPlugin()
    let methods = FlutterMethodChannel(name: "cantapp/voice", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(instance, channel: methods)
    FlutterEventChannel(name: "cantapp/voice/frames", binaryMessenger: registrar.messenger())
      .setStreamHandler(instance)
    FlutterEventChannel(name: "cantapp/voice/words", binaryMessenger: registrar.messenger())
      .setStreamHandler(instance.words)
  }

  /// About 50 ms at 48 kHz: the hop sent to Dart.
  private static let tapSize: AVAudioFrameCount = 2048

  private let engine = AVAudioEngine()
  private let words = WordStream()
  private var sink: FlutterEventSink?
  private var running = false
  private var configObserver: NSObjectProtocol?
  private var interruptionObserver: NSObjectProtocol?

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "start":
      let arguments = call.arguments as? [String: Any]
      start(lines: arguments?["lines"] as? [String] ?? [], result)
    case "stop":
      stop()
      result(nil)
    default: result(FlutterMethodNotImplemented)
    }
  }

  // MARK: Stream

  public func onListen(withArguments _: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    return nil
  }

  public func onCancel(withArguments _: Any?) -> FlutterError? {
    sink = nil
    stop()
    return nil
  }

  // MARK: Capture

  private func start(lines: [String], _ result: @escaping FlutterResult) {
    if running { return result("started") }
    let ask: (@escaping (Bool) -> Void) -> Void
    if #available(iOS 17.0, *) {
      ask = AVAudioApplication.requestRecordPermission
    } else {
      ask = AVAudioSession.sharedInstance().requestRecordPermission
    }
    ask { granted in
      DispatchQueue.main.async {
        guard granted else { return result("denied") }
        do {
          try self.startEngine()
          result("started")
          // Loudness is enough to start; the words come when they can.
          self.words.prepare(lines)
        } catch {
          self.stop()
          result("unavailable")
        }
      }
    }
  }

  private func startEngine() throws {
    let session = AVAudioSession.sharedInstance()
    // Mixes with a backing track instead of silencing it; measurement mode
    // turns off automatic gain, which would flatten the pauses we look for.
    try session.setCategory(.playAndRecord, mode: .measurement,
                            options: [.mixWithOthers, .defaultToSpeaker, .allowBluetoothA2DP])
    try session.setActive(true)

    let input = engine.inputNode
    let format = input.outputFormat(forBus: 0)
    guard format.sampleRate > 0, format.channelCount > 0 else { throw VoiceError.noInput }
    input.installTap(onBus: 0, bufferSize: Self.tapSize, format: format) { [weak self] buffer, _ in
      self?.analyze(buffer)
      self?.words.append(buffer)
    }
    engine.prepare()
    try engine.start()
    running = true

    // A headset plugged in or a call ends: the engine stops, start it again.
    configObserver = NotificationCenter.default.addObserver(
      forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main
    ) { [weak self] _ in self?.restart() }
    interruptionObserver = NotificationCenter.default.addObserver(
      forName: AVAudioSession.interruptionNotification, object: session, queue: .main
    ) { [weak self] note in
      let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
      if raw == AVAudioSession.InterruptionType.ended.rawValue { self?.restart() }
    }
  }

  private func restart() {
    guard running else { return }
    let lines = words.lines
    stop()
    guard (try? startEngine()) != nil else { return }
    words.prepare(lines)
  }

  private func stop() {
    [configObserver, interruptionObserver].compactMap { $0 }.forEach(NotificationCenter.default.removeObserver)
    configObserver = nil
    interruptionObserver = nil
    guard running else { return }
    words.finish()
    engine.inputNode.removeTap(onBus: 0)
    engine.stop()
    running = false
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
  }

  /// Runs on the audio thread: reduces the buffer to one small message.
  private func analyze(_ buffer: AVAudioPCMBuffer) {
    guard let samples = buffer.floatChannelData?[0] else { return }
    let n = vDSP_Length(buffer.frameLength)
    guard n > 1 else { return }
    var rms: Float = 0
    vDSP_rmsqv(samples, 1, &rms, n)
    var crossings: vDSP_Length = 0
    var last: vDSP_Length = 0
    vDSP_nzcros(samples, 1, n, &last, &crossings, n)
    let zcr = Double(crossings) / Double(n)
    let seconds = ProcessInfo.processInfo.systemUptime
    let frame = FlutterStandardTypedData(float64: [seconds, Double(rms), zcr].withUnsafeBufferPointer { Data(buffer: $0) })
    DispatchQueue.main.async { [weak self] in self?.sink?(frame) }
  }
}

private enum VoiceError: Error { case noInput }

/// The words of the singer, recognized on the device only.
///
/// Lives on the main thread, but for [append], called by the audio thread.
private final class WordStream: NSObject, FlutterStreamHandler {
  private(set) var lines: [String] = []

  private var sink: FlutterEventSink?
  private var recognizer: SFSpeechRecognizer?
  private var task: SFSpeechRecognitionTask?
  private var active = false
  private var failures = 0

  /// Counts the tasks: what an old one still says is ignored.
  private var turn = 0

  private let lock = NSLock()
  private var request: SFSpeechAudioBufferRecognitionRequest?

  func onListen(withArguments _: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    return nil
  }

  func onCancel(withArguments _: Any?) -> FlutterError? {
    sink = nil
    return nil
  }

  /// Starts to listen for [lines], if the user agrees and the system can.
  func prepare(_ lines: [String]) {
    self.lines = lines
    active = true
    failures = 0
    SFSpeechRecognizer.requestAuthorization { status in
      DispatchQueue.main.async {
        guard self.active, status == .authorized,
              let recognizer = Self.recognizer(for: lines) else { return }
        self.recognizer = recognizer
        self.sink?("")
        self.listen()
      }
    }
  }

  func append(_ buffer: AVAudioPCMBuffer) {
    lock.lock()
    defer { lock.unlock() }
    request?.append(buffer)
  }

  func finish() {
    active = false
    turn += 1
    replace(with: nil)?.endAudio()
    task?.cancel()
    task = nil
    recognizer = nil
  }

  private func replace(with next: SFSpeechAudioBufferRecognitionRequest?) -> SFSpeechAudioBufferRecognitionRequest? {
    lock.lock()
    defer { lock.unlock() }
    let old = request
    request = next
    return old
  }

  /// One request at a time; when the system closes it, another begins.
  private func listen() {
    guard active, let recognizer else { return }
    let request = SFSpeechAudioBufferRecognitionRequest()
    request.requiresOnDeviceRecognition = true
    request.shouldReportPartialResults = true
    request.taskHint = .dictation
    // The system reads at most a hundred of them.
    request.contextualStrings = Array(lines.prefix(100))
    _ = replace(with: request)
    turn += 1
    let turn = turn
    task = recognizer.recognitionTask(with: request) { [weak self] result, error in
      DispatchQueue.main.async {
        guard let self, self.active, self.turn == turn else { return }
        if let result {
          let text = result.bestTranscription.formattedString
          if !text.isEmpty {
            self.failures = 0
            self.sink?(text)
          }
        }
        guard error != nil || result?.isFinal == true else { return }
        // Silence too ends with an error: try again, more slowly each time.
        if error != nil { self.failures += 1 }
        self.turn += 1
        _ = self.replace(with: nil)
        let wait = min(0.1 * Double(self.failures), 2)
        DispatchQueue.main.asyncAfter(deadline: .now() + wait) { [weak self] in
          guard let self, self.turn == turn + 1 else { return }
          self.listen()
        }
      }
    }
  }

  /// For the language of the song, else for that of the phone; nil when it
  /// would need a server.
  private static func recognizer(for lines: [String]) -> SFSpeechRecognizer? {
    let detector = NLLanguageRecognizer()
    detector.processString(lines.joined(separator: "\n"))
    var locales: [Locale] = []
    if let language = detector.dominantLanguage?.rawValue.prefix(2) {
      let preferred = Locale.preferredLanguages.map(Locale.init(identifier:))
      let supported = SFSpeechRecognizer.supportedLocales().sorted { $0.identifier < $1.identifier }
      // "it-IT" before "it-CH": the variant the user speaks, or the main one.
      locales = (preferred + [Locale(identifier: "\(language)-\(language.uppercased())")] + supported)
        .filter { $0.identifier.prefix(2) == language }
    }
    locales.append(.current)
    for locale in locales {
      if let recognizer = SFSpeechRecognizer(locale: locale), recognizer.supportsOnDeviceRecognition {
        return recognizer
      }
    }
    return nil
  }
}
