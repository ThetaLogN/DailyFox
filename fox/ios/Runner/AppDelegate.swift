import UIKit
import Flutter
import flutter_local_notifications
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var pluginsRegistered = false

  func registerPluginsIfNeeded() {
    guard !pluginsRegistered, window?.rootViewController is FlutterViewController else { return }
    pluginsRegistered = true
    GeneratedPluginRegistrant.register(with: self)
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