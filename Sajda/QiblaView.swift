import SwiftUI
import CoreLocation

final class Compass: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var heading: Double = 0
    @Published var available = CLLocationManager.headingAvailable()
    @Published var location: CLLocation?
    var onLocation: ((CLLocation) -> Void)?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }
    func start() {
        if available { manager.startUpdatingHeading() }
    }
    func stop() { manager.stopUpdatingHeading() }
    func requestLocation() {
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
    }
    func locationManager(_ m: CLLocationManager, didUpdateHeading h: CLHeading) {
        heading = h.trueHeading >= 0 ? h.trueHeading : h.magneticHeading
    }
    func locationManager(_ m: CLLocationManager, didUpdateLocations locs: [CLLocation]) {
        guard let l = locs.last else { return }
        location = l
        onLocation?(l)
        onLocation = nil
    }
    func locationManager(_ m: CLLocationManager, didFailWithError error: Error) {}
    func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
        if onLocation != nil { m.requestLocation() }
    }
}

struct QiblaView: View {
    @EnvironmentObject var store: Store
    @StateObject private var compass = Compass()
    @State private var lastBuzz = false

    var body: some View {
        let qibla = PrayerCalc.qibla(lat: store.lat, lng: store.lng)
        let rel = qibla - compass.heading
        let norm = ((rel.truncatingRemainder(dividingBy: 360)) + 540).truncatingRemainder(dividingBy: 360) - 180
        let facing = compass.available && abs(norm) < 4
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()
                ZStack {
                    Circle().fill(Theme.hero)
                    PatternBackground().clipShape(Circle())
                    Circle().stroke(facing ? Theme.gold : Theme.gold.opacity(0.4), lineWidth: facing ? 6 : 2)
                    ZStack {
                        ForEach(0..<4, id: \.self) { i in
                            Text(["N", "E", "S", "W"][i])
                                .font(.caption.weight(.bold)).foregroundColor(.white.opacity(0.8))
                                .offset(y: -130)
                                .rotationEffect(.degrees(Double(i) * 90))
                        }
                    }
                    .rotationEffect(.degrees(-compass.heading))
                    VStack(spacing: 0) {
                        Image(systemName: "building.columns.fill").font(.system(size: 26)).foregroundColor(Theme.gold)
                        Image(systemName: "arrowtriangle.up.fill").font(.system(size: 34)).foregroundColor(Theme.gold)
                        Rectangle().fill(Theme.gold).frame(width: 5, height: 90)
                        Spacer().frame(height: 130)
                    }
                    .rotationEffect(.degrees(rel))
                    Circle().fill(Theme.gold).frame(width: 14, height: 14)
                }
                .frame(width: 300, height: 300)
                .animation(.easeOut(duration: 0.25), value: compass.heading)

                VStack(spacing: 6) {
                    Text(String(format: "%.0f°", qibla)).font(.system(size: 40, weight: .bold, design: .rounded))
                    Text(store.t("qibla_from_north")).font(.caption).foregroundColor(.secondary)
                    if facing {
                        Label(store.t("qibla_facing"), systemImage: "checkmark.seal.fill").foregroundColor(Theme.green).font(.headline)
                    }
                    if !compass.available {
                        Text(store.t("no_compass")).foregroundColor(.red)
                    }
                }
                Text(store.t("qibla_hint")).font(.footnote).foregroundColor(.secondary)
                    .multilineTextAlignment(.center).padding(.horizontal, 32)
                Spacer()
            }
            .navigationTitle(store.t("qibla_title"))
            .onAppear { compass.start() }
            .onDisappear { compass.stop() }
            .onChange(of: facing) { f in
                if f { UINotificationFeedbackGenerator().notificationOccurred(.success) }
            }
        }
    }
}
