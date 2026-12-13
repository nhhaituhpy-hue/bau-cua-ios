import SwiftUI
#if os(iOS)
import UIKit
#endif

@main
struct BauCuaApp: App {
    #if os(iOS)
    @UIApplicationDelegateAdaptor(OrientationAppDelegate.self) private var appDelegate
    #endif

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

#if os(iOS)
/// Khóa hướng hiển thị màn hình ngang (Landscape Left & Landscape Right) đồng nhất với chuỗi game dân gian Việt Nam.
final class OrientationAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        .landscape
    }
}
#endif
