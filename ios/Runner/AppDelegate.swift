import AVFAudio
import AudioToolbox
import CallKit
import Flutter
import PushKit
import UIKit
import UserNotifications
import WebRTC
import flutter_callkit_incoming

/// The app's one Flutter engine runs from the start of the process, not
/// from the first screen: an incoming call wakes a closed app with no
/// screen at all, and the call is answered and talked through like that
/// while the phone stays locked.
@main
@objc class AppDelegate: FlutterAppDelegate {
  lazy var flutterEngine = FlutterEngine(name: "main")

  private var voipRegistry: PKPushRegistry?

  /// Calls told to CallKit, by id, until they are over.
  private var systemCalls: [UUID: flutter_callkit_incoming.Data] = [:]

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    flutterEngine.run()
    GeneratedPluginRegistrant.register(with: flutterEngine)
    setUpChannels()
    // After the plugins: a push that started the app is handed over as
    // soon as someone listens, and must show its call at once.
    let registry = PKPushRegistry(queue: .main)
    registry.delegate = self
    registry.desiredPushTypes = [.voIP]
    voipRegistry = registry
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func setUpChannels() {

    // A link copied in a browser or the YouTube app is often only a URL on
    // the pasteboard, with no plain text that Flutter's clipboard reads.
    let registrar = flutterEngine.registrar(forPlugin: "SinaiClipboard")
    let channel = FlutterMethodChannel(
      name: "sinai/clipboard", binaryMessenger: registrar!.messenger())
    channel.setMethodCallHandler { call, result in
      if call.method == "inviteLink" {
        // Installed from an invite page, which copied its link: read the
        // pasteboard only when it holds a web address, so nobody else is
        // asked to allow pasting.
        let board = UIPasteboard.general
        guard board.hasURLs || board.hasStrings else {
          result(nil)
          return
        }
        board.detectPatterns(for: [\UIPasteboard.DetectedValues.probableWebURL]) { found in
          DispatchQueue.main.async {
            guard case .success(let patterns) = found, patterns.contains(\UIPasteboard.DetectedValues.probableWebURL)
            else {
              result(nil)
              return
            }
            let text = board.url?.absoluteString ?? board.string
            result(text?.contains("sinaisar.app/") == true ? text : nil)
          }
        }
        return
      }
      guard call.method == "link" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let board = UIPasteboard.general
      result(board.url?.absoluteString ?? board.string)
    }

    // Short chat sounds (sent, received, typing) from the app's assets, as
    // system sounds: silent with the Ring/Silent switch, and they leave
    // the audio session (voice messages, calls, video) alone.
    let sounds = FlutterMethodChannel(
      name: "sinai/sounds", binaryMessenger: registrar!.messenger())
    sounds.setMethodCallHandler { call, result in
      guard call.method == "play" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let args = call.arguments as? [String: Any] ?? [:]
      if let asset = args["asset"] as? String { Self.playChatSound(asset) }
      result(nil)
    }

    // Calls ring through CallKit (below). The system sound here, which the
    // Dart side repeats, is for when its push doesn't come and the open app
    // rings by itself. Also the proximity sensor during calls (no ringback here yet).
    let ringtone = FlutterMethodChannel(
      name: "sinai/ringtone", binaryMessenger: registrar!.messenger())
    ringtone.setMethodCallHandler { [weak self] call, result in
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "callSetup":
        // For what happens before the Dart side is up.
        UserDefaults.standard.set(args["api"] as? String, forKey: "calls.api")
        UserDefaults.standard.set(args["missed"] as? String, forKey: "calls.missed")
        result(nil)
      case "systemCallOver":
        // Over for a reason other than this phone's own End button.
        if let id = UUID(uuidString: args["id"] as? String ?? "") {
          self?.systemCallOver(
            id, reason: args["reason"] as? Int ?? 2, missed: args["missed"] as? Bool ?? false)
        }
        result(nil)
      case "ownAudio":
        // A call outside CallKit: WebRTC turns the sound on itself.
        RTCAudioSession.sharedInstance().useManualAudio = false
        result(nil)
      case "start":
        AudioServicesPlaySystemSound(1005)
        result(nil)
      case "importMessageSound":
        // The message sound of one's own (Profile → Message sound).
        let path = args["path"] as? String ?? ""
        DispatchQueue.global(qos: .userInitiated).async {
          let uri = Self.importMessageSound(from: URL(fileURLWithPath: path))
          DispatchQueue.main.async { result(uri) }
        }
      case "clearMessageSound":
        try? FileManager.default.removeItem(at: Self.messageSoundURL)
        result(nil)
      case "preview":
        self?.playPreview(args["ringtone"] as? String)
        result(nil)
      case "stopPreview":
        self?.stopPreview()
        result(nil)
      case "stop", "ringback", "stopRingback", "ongoingStart", "ongoingStop", "overLockScreen":
        result(nil)
      case "proximity":
        // The screen goes dark at the ear during a voice call.
        let on = args["on"] as? Bool ?? false
        UIDevice.current.isProximityMonitoringEnabled = on
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    // Google Sign-In crashes the app when it lacks its client ID or the
    // URL scheme for it, so the app asks first.
    let setup = FlutterMethodChannel(
      name: "sinai/setup", binaryMessenger: registrar!.messenger())
    setup.setMethodCallHandler { call, result in
      guard call.method == "googleSignInReady" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard
        let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
        let config = NSDictionary(contentsOfFile: path),
        let reversed = config["REVERSED_CLIENT_ID"] as? String,
        config["CLIENT_ID"] is String
      else {
        result(false)
        return
      }
      let types = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]] ?? []
      let schemes = types.flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
      result(schemes.contains(reversed))
    }
  }
}

/// Puts the app's engine on the screen when there is one.
class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    if let windowScene = scene as? UIWindowScene,
      let app = UIApplication.shared.delegate as? AppDelegate
    {
      // One engine shows on one screen: let go of an earlier one.
      app.flutterEngine.viewController = nil
      let controller = FlutterViewController(
        engine: app.flutterEngine, nibName: nil, bundle: nil)
      controller.loadDefaultSplashScreenView()
      let window = UIWindow(windowScene: windowScene)
      window.rootViewController = controller
      self.window = window
      window.makeKeyAndVisible()
    }
    super.scene(scene, willConnectTo: session, options: connectionOptions)
  }
}

// MARK: - Incoming calls: the VoIP push

extension AppDelegate: PKPushRegistryDelegate {
  func pushRegistry(
    _ registry: PKPushRegistry, didUpdate credentials: PKPushCredentials, for type: PKPushType
  ) {
    let token = credentials.token.map { String(format: "%02x", $0) }.joined()
    SwiftFlutterCallkitIncomingPlugin.sharedInstance?.setDevicePushTokenVoIP(token)
  }

  func pushRegistry(_ registry: PKPushRegistry, didInvalidatePushTokenFor type: PKPushType) {
    SwiftFlutterCallkitIncomingPlugin.sharedInstance?.setDevicePushTokenVoIP("")
  }

  /// Rings. Every such push must show a call right here, whatever it says:
  /// iOS ends an app that doesn't, and soon stops waking it.
  func pushRegistry(
    _ registry: PKPushRegistry, didReceiveIncomingPushWith payload: PKPushPayload,
    for type: PKPushType, completion: @escaping () -> Void
  ) {
    let push = payload.dictionaryPayload
    let callId = push["callId"] as? String ?? ""
    let uuid = Self.uuid(callId) ?? UUID()
    let name = (push["callerName"] as? String ?? "").trimmingCharacters(in: .whitespaces)
    let video = push["video"] as? String == "true"
    let deadline = Double(push["deadline"] as? String ?? "") ?? 0
    let left = deadline / 1000 - Date().timeIntervalSince1970

    let call = flutter_callkit_incoming.Data(
      id: uuid.uuidString.lowercased(), nameCaller: name.isEmpty ? "S-Kap" : name,
      handle: "S-Kap", type: video ? 1 : 0)
    call.appName = "S-Kap"
    call.iconName = ""
    call.duration = Int(max(1, min(left, 60)) * 1000)
    call.supportsHolding = false
    call.supportsDTMF = false
    call.supportsGrouping = false
    call.supportsUngrouping = false
    call.maximumCallGroups = 1
    call.includesCallsInRecents = false
    // Both are done here: the sound by WebRTC, "missed" in the user's
    // language.
    call.configureAudioSession = false
    call.isShowMissedCallNotification = false
    // As SystemCall.showIncoming fills it on Android.
    call.extra = [
      "callId": callId,
      "chat": push["chat"] as? String ?? "",
      "video": video,
      "callerName": name,
      "declineToken": push["declineToken"] as? String ?? "",
    ]
    systemCalls[uuid] = call

    // CallKit turns the sound on when the call is answered, not WebRTC.
    let audio = RTCAudioSession.sharedInstance()
    audio.useManualAudio = true
    audio.isAudioEnabled = false

    guard let plugin = SwiftFlutterCallkitIncomingPlugin.sharedInstance else {
      completion()
      return
    }
    plugin.showCallkitIncoming(call, fromPushKit: true) { [weak self] in
      completion()
      // Came too late, or makes no sense: shown, as iOS wants, and gone.
      if left < 2 || callId.isEmpty {
        DispatchQueue.main.async {
          self?.systemCallOver(uuid, reason: 3, missed: !callId.isEmpty)
        }
      }
    }
  }

  /// CallKit wants a UUID; call ids are 32 hex digits, the same digits.
  private static func uuid(_ callId: String) -> UUID? {
    guard callId.count == 32 else { return nil }
    var id = callId
    for at in [20, 16, 12, 8] {
      id.insert("-", at: id.index(id.startIndex, offsetBy: at))
    }
    return UUID(uuidString: id)
  }

  /// Takes a call off the system's screens. [reason] as the plugin's
  /// saveEndCall has it: 2 ended, 3 unanswered, 4 answered elsewhere.
  private func systemCallOver(_ id: UUID, reason: Int, missed: Bool) {
    guard let call = systemCalls.removeValue(forKey: id) else { return }
    SwiftFlutterCallkitIncomingPlugin.sharedInstance?.saveEndCall(call.uuid, reason)
    if missed { showMissed(call) }
  }

  private func showMissed(_ call: flutter_callkit_incoming.Data) {
    let content = UNMutableNotificationContent()
    content.title = call.nameCaller
    content.body = UserDefaults.standard.string(forKey: "calls.missed") ?? "Missed call"
    content.sound = .default
    UNUserNotificationCenter.current().add(
      UNNotificationRequest(identifier: "missed-\(call.uuid)", content: content, trigger: nil))
  }

  /// Declines on the backend with the push's token: the Dart side may not
  /// be up yet.
  private func decline(_ call: flutter_callkit_incoming.Data) {
    guard
      let callId = call.extra["callId"] as? String, !callId.isEmpty,
      let token = call.extra["declineToken"] as? String, !token.isEmpty,
      let api = UserDefaults.standard.string(forKey: "calls.api"),
      let url = URL(string: "\(api)/v1/calls/\(callId)/decline")
    else { return }
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try? JSONSerialization.data(withJSONObject: ["token": token])
    // The app may be put to sleep the moment the ringing stops.
    let app = UIApplication.shared
    var task = UIBackgroundTaskIdentifier.invalid
    let done = {
      DispatchQueue.main.async {
        guard task != .invalid else { return }
        app.endBackgroundTask(task)
        task = .invalid
      }
    }
    task = app.beginBackgroundTask(expirationHandler: { done() })
    URLSession.shared.dataTask(with: request) { _, _, _ in done() }.resume()
  }
}

// MARK: - Incoming calls: what CallKit says

extension AppDelegate: CallkitIncomingAppDelegate {
  func onAccept(_ call: Call, _ action: CXAnswerCallAction) {
    // The kind of sound is set before CallKit turns it on (didActivate).
    let audio = RTCAudioSession.sharedInstance()
    audio.lockForConfiguration()
    try? audio.setCategory(
      .playAndRecord, with: [.allowBluetooth, .allowBluetoothA2DP, .allowAirPlay])
    try? audio.setMode(call.data.type > 0 ? .videoChat : .voiceChat)
    audio.unlockForConfiguration()
    action.fulfill()
  }

  func onDecline(_ call: Call, _ action: CXEndCallAction) {
    systemCalls[call.uuid] = nil
    decline(call.data)
    action.fulfill()
  }

  func onEnd(_ call: Call, _ action: CXEndCallAction) {
    systemCalls[call.uuid] = nil
    action.fulfill()
  }

  /// Rang until its time was up; the plugin asks for calls long over too.
  func onTimeOut(_ call: Call) {
    guard let call = systemCalls.removeValue(forKey: call.uuid) else { return }
    showMissed(call)
  }

  func didActivateAudioSession(_ audioSession: AVAudioSession) {
    let audio = RTCAudioSession.sharedInstance()
    audio.audioSessionDidActivate(audioSession)
    audio.isAudioEnabled = true
  }

  func didDeactivateAudioSession(_ audioSession: AVAudioSession) {
    let audio = RTCAudioSession.sharedInstance()
    audio.isAudioEnabled = false
    audio.audioSessionDidDeactivate(audioSession)
  }

  func providerDidReset() {
    systemCalls.removeAll()
  }
}

// Chat sounds: one system sound id per asset, made once.
extension AppDelegate {
  private static var chatSoundIds: [String: SystemSoundID] = [:]

  static func playChatSound(_ asset: String) {
    if let id = chatSoundIds[asset] {
      AudioServicesPlaySystemSound(id)
      return
    }
    let key = FlutterDartProject.lookupKey(forAsset: asset)
    guard let path = Bundle.main.path(forResource: key, ofType: nil) else { return }
    var id: SystemSoundID = 0
    guard AudioServicesCreateSystemSoundID(URL(fileURLWithPath: path) as CFURL, &id) == noErr
    else { return }
    chatSoundIds[asset] = id
    AudioServicesPlaySystemSound(id)
  }
}

// The sound of message notifications picked in the profile. iOS plays a
// push's sound from the app's Library/Sounds; the backend names this file
// in every push (`skap_message.caf`), and without it iOS plays its own.
extension AppDelegate {
  private static var previewPlayer: AVAudioPlayer?

  static var messageSoundURL: URL {
    let library = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
    return library.appendingPathComponent("Sounds/skap_message.caf")
  }

  /// The picked file as a notification sound: 16-bit PCM in CAF, at most
  /// 29 s (iOS plays the default sound for longer ones). Its file:// URI,
  /// or nil when the file can't be read.
  static func importMessageSound(from source: URL) -> String? {
    let target = messageSoundURL
    let temp = target.deletingLastPathComponent().appendingPathComponent("skap_message.tmp.caf")
    do {
      try FileManager.default.createDirectory(
        at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
      try? FileManager.default.removeItem(at: temp)
      let input = try AVAudioFile(forReading: source)
      let format = input.processingFormat
      let channels = min(format.channelCount, 2)
      guard
        let pcm = AVAudioFormat(
          commonFormat: .pcmFormatFloat32, sampleRate: format.sampleRate,
          channels: channels, interleaved: false)
      else { return nil }
      let output = try AVAudioFile(
        forWriting: temp,
        settings: [
          AVFormatIDKey: kAudioFormatLinearPCM,
          AVSampleRateKey: format.sampleRate,
          AVNumberOfChannelsKey: channels,
          AVLinearPCMBitDepthKey: 16,
          AVLinearPCMIsFloatKey: false,
          AVLinearPCMIsBigEndianKey: false,
        ],
        commonFormat: .pcmFormatFloat32, interleaved: false)
      let limit = AVAudioFramePosition(format.sampleRate * 29)
      let fade = AVAudioFramePosition(format.sampleRate * 0.3)
      let total = min(input.length, limit)
      var written: AVAudioFramePosition = 0
      let chunk: AVAudioFrameCount = 8192
      guard let read = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: chunk),
        let write = AVAudioPCMBuffer(pcmFormat: pcm, frameCapacity: chunk)
      else { return nil }
      while written < total {
        let want = AVAudioFrameCount(min(AVAudioFramePosition(chunk), total - written))
        try input.read(into: read, frameCount: want)
        let n = Int(read.frameLength)
        if n == 0 { break }
        write.frameLength = AVAudioFrameCount(n)
        for c in 0..<Int(channels) {
          let from = read.floatChannelData![c]
          let to = write.floatChannelData![c]
          for i in 0..<n {
            // A short fade at a cut end, so it doesn't click.
            let left = total - written - AVAudioFramePosition(i)
            let gain: Float = input.length > limit && left < fade ? Float(left) / Float(fade) : 1
            to[i] = from[i] * gain
          }
        }
        try output.write(from: write)
        written += AVAudioFramePosition(n)
      }
      if written == 0 { return nil }
      try? FileManager.default.removeItem(at: target)
      try FileManager.default.moveItem(at: temp, to: target)
      return target.absoluteString
    } catch {
      try? FileManager.default.removeItem(at: temp)
      return nil
    }
  }

  /// Plays a picked sound once on the profile's sound screen.
  func playPreview(_ uri: String?) {
    stopPreview()
    guard let uri = uri, let url = URL(string: uri), url.isFileURL,
      FileManager.default.fileExists(atPath: url.path)
    else { return }
    try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
    try? AVAudioSession.sharedInstance().setActive(true)
    Self.previewPlayer = try? AVAudioPlayer(contentsOf: url)
    Self.previewPlayer?.play()
  }

  func stopPreview() {
    Self.previewPlayer?.stop()
    Self.previewPlayer = nil
  }
}
