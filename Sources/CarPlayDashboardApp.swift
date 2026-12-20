import SwiftUI

@main
struct CarPlayDashboardApp: App {
    @State private var store = CarPlayStore()

    var body: some Scene {
        WindowGroup {
            CarPlayRootView()
                .environment(store)
                .preferredColorScheme(store.colorScheme)
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
        }
    }
}
