import ExpoModulesCore
import UIKit

public class ExpoPusherAppDelegateSubscriber: ExpoAppDelegateSubscriber {
  static var onToken: ((Data) -> Void)?
  static var onTokenError: ((Error) -> Void)?
  static var onNotification: (([AnyHashable: Any], String) -> Void)?
  /// Token cached even before the module is created (e.g. cold start).
  static var lastToken: Data?
  /// A push tapped while the app was closed. Set at launch (launch options, or the scene
  /// connection options via the app's scene delegate) and read by getInitialNotification,
  /// because the module, and its notification delegate, only exist once JS loads it.
  public static var launchNotification: [AnyHashable: Any]?

  public func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
    if let userInfo = launchOptions?[.remoteNotification] as? [AnyHashable: Any] {
      Self.launchNotification = userInfo
    }
    return true
  }

  public func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
    Self.lastToken = deviceToken
    Self.onToken?(deviceToken)
  }

  public func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
    Self.onTokenError?(error)
  }

  public func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any],
                          fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
    let state = application.applicationState == .active ? "foreground" : "background"
    Self.onNotification?(userInfo, state)
    completionHandler(.newData)
  }
}
