import SwiftUI

/// The app delegate touches LocationStore.shared at launch so that, when iOS
/// relaunches the app in the background for a significant location change,
/// monitoring resumes even though no SwiftUI view has appeared.
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        _ = LocationStore.shared
        return true
    }
}

@main
struct TheftGuardApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(LocationStore.shared)
        }
    }
}
