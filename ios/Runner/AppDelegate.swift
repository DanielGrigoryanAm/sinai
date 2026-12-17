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
      guard call.method == "link" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let board = UIPasteboard.general
      result(board.url?.absoluteString ?? board.string)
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
