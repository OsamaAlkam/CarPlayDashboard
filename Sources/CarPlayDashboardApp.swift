import SwiftUI
import UIKit

@main
struct CarPlayDashboardApp: App {
    @State private var store = CarPlayStore()

    var body: some Scene {
        WindowGroup {
            CarPlayRootView()
                .environment(store)
                .preferredColorScheme(store.colorScheme)
                .environment(\.colorScheme, store.colorScheme)
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
                .onAppear {
                    UIDevice.current.isBatteryMonitoringEnabled = true
                    UIApplication.shared.isIdleTimerDisabled = store.keepScreenAwake
                    store.locationNav.requestPermissionAndStart()
                }
                .onChange(of: store.keepScreenAwake) { _, newValue in
                    UIApplication.shared.isIdleTimerDisabled = newValue
                }
        }
    }
}
