import SwiftUI

@main
struct SajdaApp: App {
    @StateObject private var store = Store()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(Theme.green)
                .onChange(of: phase) { p in
                    if p == .active {
                        store.rescheduleNotifications()
                        Task { await store.sync() }
                    }
                }
                .task {
                    store.requestNotifications()
                    await store.sync()
                }
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: Store
    var body: some View {
        TabView {
            HomeView().tabItem { Label(store.t("tab_home"), systemImage: "house.fill") }
            ReadView().tabItem { Label(store.t("tab_read"), systemImage: "book.fill") }
            DhikrView().tabItem { Label(store.t("tab_dhikr"), systemImage: "circle.hexagongrid.fill") }
            QiblaView().tabItem { Label(store.t("tab_qibla"), systemImage: "location.north.line.fill") }
            SettingsView().tabItem { Label(store.t("tab_settings"), systemImage: "gearshape.fill") }
        }
    }
}
