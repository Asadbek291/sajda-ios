import SwiftUI
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject var store: Store
    @StateObject private var compass = Compass()
    @State private var message: String?
    @State private var denied = false

    var body: some View {
        NavigationStack {
            Form {
                Section(store.t("lang")) {
                    Picker(store.t("lang"), selection: $store.lang) {
                        Text("O‘zbekcha").tag("uz")
                        Text("Русский").tag("ru")
                    }
                    .pickerStyle(.segmented)
                }

                Section(store.t("city")) {
                    Picker(store.t("city"), selection: cityBinding) {
                        ForEach(0..<Store.coords.count, id: \.self) { i in
                            Text(L10n.cities[store.lang]![i]).tag(i)
                        }
                        if store.cityId < 0 { Text(store.t("gps_city")).tag(-1) }
                    }
                    Button {
                        compass.onLocation = { l in
                            Task { @MainActor in
                                store.lat = l.coordinate.latitude
                                store.lng = l.coordinate.longitude
                                store.cityId = -1
                                store.rescheduleNotifications()
                                await store.sync(force: true)
                            }
                        }
                        compass.requestLocation()
                    } label: {
                        Label(store.t("use_gps"), systemImage: "location.fill")
                    }
                }

                Section {
                    Toggle(isOn: $store.onlineTimes) {
                        VStack(alignment: .leading) {
                            Text(store.t("online"))
                            Text(store.t("online_sub")).font(.caption).foregroundColor(.secondary)
                        }
                    }
                    if store.onlineTimes {
                        Button {
                            Task {
                                let ok = await store.sync(force: true)
                                message = store.t(ok ? "sync_ok" : "sync_fail")
                            }
                        } label: {
                            HStack {
                                Label(store.t(store.syncing ? "syncing" : "sync_now"), systemImage: "arrow.clockwise")
                                Spacer()
                                if store.syncing { ProgressView() }
                            }
                        }
                        .disabled(store.syncing)
                        HStack {
                            Text(store.t("synced_at")).foregroundColor(.secondary)
                            Spacer()
                            Text(syncText).foregroundColor(.secondary)
                        }
                        .font(.footnote)
                        if let message { Text(message).font(.footnote).foregroundColor(Theme.green) }
                    }
                }

                Section(store.t("notify")) {
                    Toggle(store.t("notify_adhan"), isOn: $store.notifyAdhan)
                    Picker(store.t("remind_before"), selection: $store.remindBefore) {
                        Text(store.t("off")).tag(0)
                        ForEach([5, 10, 15, 20, 30], id: \.self) { m in Text("\(m) \(store.t("min"))").tag(m) }
                    }
                    if denied {
                        Text(store.t("notify_denied")).font(.footnote).foregroundColor(.red)
                        Button(store.t("tab_settings")) {
                            if let u = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(u) }
                        }
                    }
                }

                Section(store.t("calc")) {
                    Toggle(store.t("hanafi"), isOn: $store.hanafi)
                }

                Section(store.t("about")) {
                    Text(store.t("about_body")).font(.footnote)
                    Text("Sajda iOS 1.0").font(.footnote).foregroundColor(.secondary)
                }
            }
            .navigationTitle(store.t("tab_settings"))
            .task {
                let s = await UNUserNotificationCenter.current().notificationSettings()
                denied = s.authorizationStatus == .denied
            }
        }
    }

    private var cityBinding: Binding<Int> {
        Binding(get: { store.cityId }, set: { i in
            guard i >= 0, i < Store.coords.count else { return }
            store.cityId = i
            store.lat = Store.coords[i].0
            store.lng = Store.coords[i].1
            store.rescheduleNotifications()
            Task { await store.sync(force: true) }
        })
    }

    private var syncText: String {
        guard let d = store.lastSync else { return store.t("never") }
        let f = DateFormatter()
        f.dateFormat = "dd.MM.yyyy HH:mm"
        return f.string(from: d)
    }
}
