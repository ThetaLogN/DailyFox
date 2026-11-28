import UIKit
import Flutter
import flutter_local_notifications
import WidgetKit
import CoreHaptics

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var pluginsRegistered = false

  func registerPluginsIfNeeded() {
    guard !pluginsRegistered, let controller = window?.rootViewController as? FlutterViewController else { return }
    pluginsRegistered = true
    GeneratedPluginRegistrant.register(with: self)
    FoxHapticManager.shared.register(with: controller.binaryMessenger)
  }

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    
    registerPluginsIfNeeded()

    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Il widget riapre l'app con lo schema dailyfox://. Consumiamo qui l'URL
  // restituendo true: senza gestirlo, nessun plugin lo consuma (home_widget lo
  // ignora perché privo del parametro `homeWidget`) e iOS lo tratta come non
  // gestito, re-istanziando il FlutterViewController dallo storyboard e
  // impilando una nuova home sopra quella corrente ad ogni riapertura.
  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    if url.scheme == "dailyfox" {
      return true
    }
    return super.application(app, open: url, options: options)
  }
}

/// Gestore nativo del Taptic Engine di iPhone (CoreHaptics + UIFeedbackGenerator).
final class FoxHapticManager {
  static let shared = FoxHapticManager()

  private var engine: CHHapticEngine?
  private let supportsHaptics: Bool
  private let softGenerator = UIImpactFeedbackGenerator(style: .soft)
  private let rigidGenerator = UIImpactFeedbackGenerator(style: .rigid)
  private let lightGenerator = UIImpactFeedbackGenerator(style: .light)
  private let mediumGenerator = UIImpactFeedbackGenerator(style: .medium)
  private let heavyGenerator = UIImpactFeedbackGenerator(style: .heavy)
  private let selectionGenerator = UISelectionFeedbackGenerator()
  private let notificationGenerator = UINotificationFeedbackGenerator()

  private init() {
    supportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics
    prepareEngineIfNeeded()
  }

  func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.giorgiomartucci.DailyFox/haptics",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
  }

  private func prepareEngineIfNeeded() {
    guard supportsHaptics, engine == nil else { return }
    do {
      let created = try CHHapticEngine()
      created.playsHapticsOnly = true
      created.isAutoShutdownEnabled = true
      created.resetHandler = { [weak self] in
        try? self?.engine?.start()
      }
      try created.start()
      engine = created
    } catch {
      engine = nil
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    switch call.method {
    case "ratingTick":
      let rating = (args?["rating"] as? Int) ?? 5
      playRatingTick(rating: rating)
      result(nil)
    case "saveSuccess":
      playSaveSuccess()
      result(nil)
    case "celebration":
      playCelebration()
      result(nil)
    case "notification":
      let type = (args?["type"] as? String) ?? "success"
      playNotification(type: type)
      result(nil)
    case "impact":
      let style = (args?["style"] as? String) ?? "medium"
      let intensity = CGFloat((args?["intensity"] as? Double) ?? 0.7)
      playImpact(style: style, intensity: intensity)
      result(nil)
    case "selection":
      selectionGenerator.selectionChanged()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// Scala progressiva per lo slider 1..10:
  /// - 1..3: colpo morbido e grave (bassa sharpness)
  /// - 4..7: colpo equilibrato e rotondo
  /// - 8..9: colpo nitido e deciso
  /// - 10: doppio scatto cristallino di fondo scala
  private func playRatingTick(rating: Int) {
    let clamped = max(1, min(10, rating))
    let t = Float(clamped - 1) / 9.0
    let intensity = 0.35 + t * 0.65
    let sharpness = 0.15 + t * 0.80

    if supportsHaptics, playPattern(events: ratingEvents(clamped: clamped, intensity: intensity, sharpness: sharpness)) {
      return
    }

    // Fallback con UIImpactFeedbackGenerator a intensità variabile
    if clamped <= 4 {
      softGenerator.impactOccurred(intensity: CGFloat(intensity))
    } else if clamped < 10 {
      rigidGenerator.impactOccurred(intensity: CGFloat(intensity))
    } else {
      rigidGenerator.impactOccurred(intensity: 1.0)
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.055) { [weak self] in
        self?.softGenerator.impactOccurred(intensity: 0.75)
      }
    }
  }

  private func ratingEvents(clamped: Int, intensity: Float, sharpness: Float) -> [CHHapticEvent] {
    var events = [
      CHHapticEvent(
        eventType: .hapticTransient,
        parameters: [
          CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
          CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
        ],
        relativeTime: 0
      )
    ]
    if clamped == 10 {
      events.append(
        CHHapticEvent(
          eventType: .hapticTransient,
          parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.85),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: 1.0)
          ],
          relativeTime: 0.055
        )
      )
    }
    return events
  }

  /// Rituale tattile al salvataggio della giornata: un tocco morbido di preparazione
  /// seguito da uno scatto armonico luminoso.
  private func playSaveSuccess() {
    let events: [CHHapticEvent] = [
      CHHapticEvent(
        eventType: .hapticTransient,
        parameters: [
          CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.55),
          CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.35)
        ],
        relativeTime: 0
      ),
      CHHapticEvent(
        eventType: .hapticTransient,
        parameters: [
          CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.95),
          CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.85)
        ],
        relativeTime: 0.09
      )
    ]
    if supportsHaptics, playPattern(events: events) {
      return
    }
    notificationGenerator.notificationOccurred(.success)
  }

  /// Pattern "fuoco d'artificio / coriandoli" per lo sblocco di Badge, Streak e Caffè.
  private func playCelebration() {
    let events: [CHHapticEvent] = [
      // Pop iniziale
      CHHapticEvent(
        eventType: .hapticTransient,
        parameters: [
          CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
          CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
        ],
        relativeTime: 0.0
      ),
      // Cascata di scintille sincronizzata con l'apertura dei coriandoli
      CHHapticEvent(
        eventType: .hapticTransient,
        parameters: [
          CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.75),
          CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.9)
        ],
        relativeTime: 0.11
      ),
      CHHapticEvent(
        eventType: .hapticTransient,
        parameters: [
          CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.65),
          CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.85)
        ],
        relativeTime: 0.19
      ),
      CHHapticEvent(
        eventType: .hapticTransient,
        parameters: [
          CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.80),
          CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.95)
        ],
        relativeTime: 0.28
      ),
      CHHapticEvent(
        eventType: .hapticTransient,
        parameters: [
          CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.50),
          CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.75)
        ],
        relativeTime: 0.39
      ),
      CHHapticEvent(
        eventType: .hapticTransient,
        parameters: [
          CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.40),
          CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.65)
        ],
        relativeTime: 0.52
      )
    ]
    if supportsHaptics, playPattern(events: events) {
      return
    }
    notificationGenerator.notificationOccurred(.success)
  }

  private func playNotification(type: String) {
    switch type {
    case "warning":
      notificationGenerator.notificationOccurred(.warning)
    case "error":
      notificationGenerator.notificationOccurred(.error)
    default:
      notificationGenerator.notificationOccurred(.success)
    }
  }

  private func playImpact(style: String, intensity: CGFloat) {
    let clamped = max(0.1, min(1.0, intensity))
    switch style {
    case "soft":
      softGenerator.impactOccurred(intensity: clamped)
    case "rigid":
      rigidGenerator.impactOccurred(intensity: clamped)
    case "light":
      lightGenerator.impactOccurred(intensity: clamped)
    case "heavy":
      heavyGenerator.impactOccurred(intensity: clamped)
    default:
      mediumGenerator.impactOccurred(intensity: clamped)
    }
  }

  private func playPattern(events: [CHHapticEvent]) -> Bool {
    prepareEngineIfNeeded()
    guard let engine = engine else { return false }
    do {
      try engine.start()
      let pattern = try CHHapticPattern(events: events, parameters: [])
      let player = try engine.makePlayer(with: pattern)
      try player.start(atTime: CHHapticTimeImmediate)
      return true
    } catch {
      return false
    }
  }
}

@objc class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard scene is UIWindowScene else { return }
    if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
      appDelegate.window = self.window
      appDelegate.registerPluginsIfNeeded()
    }
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    for context in URLContexts {
      let url = context.url
      if url.scheme == "dailyfox" {
        continue
      }
      if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
        _ = appDelegate.application(
          UIApplication.shared,
          open: url,
          options: [:]
        )
      }
    }
  }
}