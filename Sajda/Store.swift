import Foundation
import SwiftUI
import UserNotifications

struct DayTimes {
    let times: [Date]   // fajr, sunrise, dhuhr, asr, maghrib, isha
    let official: Bool
}

@MainActor
final class Store: ObservableObject {
    static let coords: [(Double, Double)] = [
        (41.2995, 69.2401), (40.7821, 72.3442), (39.7747, 64.4286), (40.3864, 71.7864), (40.4897, 68.7842),
        (40.1158, 67.8422), (40.9983, 71.6726), (40.1039, 65.3792), (42.4531, 59.6103), (38.8606, 65.7891),
        (40.5286, 70.9425), (39.6542, 66.9597), (37.2242, 67.2783), (41.5500, 60.6333), (41.3783, 60.3639),
        (41.0167, 69.3667), (40.4714, 71.7247), (39.0578, 66.8342),
    ]
    static let regions = ["Toshkent", "Andijon", "Buxoro", "Farg'ona", "Guliston", "Jizzax", "Namangan", "Navoiy", "Nukus",
                          "Qarshi", "Qo'qon", "Samarqand", "Termiz", "Urganch", "Xiva", "Toshkent", "Marg'ilon", "Shahrisabz"]
    static let slugs = ["toshkent-shahri", "andijon-shahri", "buxoro-shahri", "fargona-shahri", "guliston-shahri", "jizzax-shahri",
                        "namangan-shahri", "navoiy-shahri", "nukus-shahri", "qarshi-shahri", "qoqon-shahri", "samarqand-shahri",
                        "termiz-shahri", "urganch-shahri", "xiva-shahri", "toshkent-shahri", "margilon-shahri", "shahrisabz-shahri"]
    static let uzTZ = TimeZone(identifier: "Asia/Tashkent")!

    private let d = UserDefaults.standard

    @Published var lang: String { didSet { d.set(lang, forKey: "lang"); rescheduleNotifications() } }
    @Published var cityId: Int { didSet { d.set(cityId, forKey: "cityId") } }
    @Published var lat: Double { didSet { d.set(lat, forKey: "lat") } }
    @Published var lng: Double { didSet { d.set(lng, forKey: "lng") } }
    @Published var hanafi: Bool { didSet { d.set(hanafi, forKey: "hanafi"); rescheduleNotifications() } }
    @Published var onlineTimes: Bool { didSet { d.set(onlineTimes, forKey: "onlineTimes"); rescheduleNotifications() } }
    @Published var notifyAdhan: Bool { didSet { d.set(notifyAdhan, forKey: "notifyAdhan"); rescheduleNotifications() } }
    @Published var remindBefore: Int { didSet { d.set(remindBefore, forKey: "remindBefore"); rescheduleNotifications() } }
    @Published var prayed: Set<String> { didSet { d.set(Array(prayed), forKey: "prayed") } }
    @Published var fontSize: Double { didSet { d.set(fontSize, forKey: "fontSize") } }
    @Published var showTranslation: Bool { didSet { d.set(showTranslation, forKey: "showTranslation") } }
    @Published var tasbihCount: Int { didSet { d.set(tasbihCount, forKey: "tasbihCount") } }
    @Published var tasbihTarget: Int { didSet { d.set(tasbihTarget, forKey: "tasbihTarget") } }
    @Published var tasbihDay: [String: Int] { didSet { d.set(tasbihDay, forKey: "tasbihDay") } }
    @Published var online: [String: String] { didSet { d.set(online, forKey: "online") } }
    @Published var lastSync: Date? { didSet { d.set(lastSync, forKey: "lastSync") } }
    @Published var syncing = false

    init() {
        lang = d.string(forKey: "lang") ?? (Locale.preferredLanguages.first?.hasPrefix("ru") == true ? "ru" : "uz")
        cityId = d.object(forKey: "cityId") as? Int ?? 1
        lat = d.object(forKey: "lat") as? Double ?? 40.7821
        lng = d.object(forKey: "lng") as? Double ?? 72.3442
        hanafi = d.object(forKey: "hanafi") as? Bool ?? true
        onlineTimes = d.object(forKey: "onlineTimes") as? Bool ?? true
        notifyAdhan = d.object(forKey: "notifyAdhan") as? Bool ?? true
        remindBefore = d.object(forKey: "remindBefore") as? Int ?? 10
        prayed = Set(d.stringArray(forKey: "prayed") ?? [])
        fontSize = d.object(forKey: "fontSize") as? Double ?? 26
        showTranslation = d.object(forKey: "showTranslation") as? Bool ?? true
        tasbihCount = d.integer(forKey: "tasbihCount")
        tasbihTarget = d.object(forKey: "tasbihTarget") as? Int ?? 33
        tasbihDay = d.dictionary(forKey: "tasbihDay") as? [String: Int] ?? [:]
        online = d.dictionary(forKey: "online") as? [String: String] ?? [:]
        lastSync = d.object(forKey: "lastSync") as? Date
    }

    // MARK: - Text

    func t(_ key: String) -> String {
        (lang == "ru" ? L10n.ru : L10n.uz)[key] ?? L10n.uz[key] ?? key
    }
    func prayerName(_ i: Int) -> String { t("p\(i)") }
    var cityName: String {
        if cityId >= 0, cityId < Store.coords.count { return L10n.cities[lang]![cityId] }
        return t("gps_city")
    }

    // MARK: - Times

    var timeZone: TimeZone { region != nil ? Store.uzTZ : TimeZone.current }

    var region: Int? {
        if cityId >= 0, cityId < Store.coords.count { return cityId }
        var best = -1
        var bestD = Double.greatestFiniteMagnitude
        for (i, c) in Store.coords.enumerated() {
            let dl = (c.1 - lng) * cos(c.0 * .pi / 180)
            let dd = (c.0 - lat) * (c.0 - lat) + dl * dl
            if dd < bestD { bestD = dd; best = i }
        }
        return (best >= 0 && bestD < 1.0) ? best : nil
    }

    static func dayKey(_ date: Date, _ tz: TimeZone) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz
        let c = cal.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    }

    func times(for date: Date) -> DayTimes {
        if onlineTimes, let r = region,
           let csv = online["\(Store.regions[r])|\(Store.dayKey(date, Store.uzTZ))"] {
            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = Store.uzTZ
            let start = cal.startOfDay(for: date)
            let parts = csv.split(separator: ",").compactMap { p -> Date? in
                let hm = p.split(separator: ":").compactMap { Int($0) }
                guard hm.count == 2 else { return nil }
                return start.addingTimeInterval(Double(hm[0] * 3600 + hm[1] * 60))
            }
            if parts.count == 6 { return DayTimes(times: parts, official: true) }
        }
        let tz = timeZone
        return DayTimes(times: PrayerCalc.compute(date: date, lat: lat, lng: lng, tz: tz, hanafi: hanafi), official: false)
    }

    /// Next of the five obligatory prayers after `now`: (index, time).
    func nextPrayer(after now: Date) -> (Int, Date) {
        let today = times(for: now).times
        for i in [0, 2, 3, 4, 5] where today[i] > now { return (i, today[i]) }
        let tomorrow = times(for: now.addingTimeInterval(86400)).times
        return (0, tomorrow[0])
    }

    // MARK: - Prayed tracking

    func prayedKey(_ date: Date, _ i: Int) -> String { "\(Store.dayKey(date, timeZone))|\(i)" }
    func isPrayed(_ date: Date, _ i: Int) -> Bool { prayed.contains(prayedKey(date, i)) }
    func togglePrayed(_ date: Date, _ i: Int) {
        let k = prayedKey(date, i)
        if prayed.contains(k) { prayed.remove(k) } else { prayed.insert(k) }
    }
    func prayedCount(_ date: Date) -> Int { [0, 2, 3, 4, 5].filter { isPrayed(date, $0) }.count }
    var streak: Int {
        var n = 0
        var day = Date()
        if prayedCount(day) < 5 { day = day.addingTimeInterval(-86400) }
        while prayedCount(day) == 5 { n += 1; day = day.addingTimeInterval(-86400) }
        return n
    }

    // MARK: - Tasbih

    func addTasbih() {
        tasbihCount += 1
        let k = Store.dayKey(Date(), timeZone)
        tasbihDay = [k: (tasbihDay[k] ?? 0) + 1]
    }
    var tasbihToday: Int { tasbihDay[Store.dayKey(Date(), timeZone)] ?? 0 }

    // MARK: - Online sync

    var isFresh: Bool {
        guard let r = region else { return true }
        for add in 0..<8 {
            let day = Date().addingTimeInterval(Double(add) * 86400)
            if online["\(Store.regions[r])|\(Store.dayKey(day, Store.uzTZ))"] == nil { return false }
        }
        return true
    }

    @discardableResult
    func sync(force: Bool = false) async -> Bool {
        guard onlineTimes, let r = region, !syncing else { return false }
        if !force && isFresh { return false }
        syncing = true
        defer { syncing = false }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = Store.uzTZ
        var ok = false
        var merged = online
        for add in 0...1 {
            guard let first = cal.date(byAdding: .month, value: add, to: Date()) else { continue }
            let c = cal.dateComponents([.year, .month], from: first)
            let days = await OnlineTimes.month(slug: Store.slugs[r], region: Store.regions[r], year: c.year!, month: c.month!)
            for (k, v) in days { merged["\(Store.regions[r])|\(k)"] = v; ok = true }
        }
        if ok {
            online = merged
            lastSync = Date()
            rescheduleNotifications()
        }
        return ok
    }

    // MARK: - Notifications

    func requestNotifications() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
            Task { @MainActor in self.rescheduleNotifications() }
        }
    }

    func rescheduleNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard notifyAdhan || remindBefore > 0 else { return }
        let now = Date()
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone.current
        var count = 0
        for day in 0..<6 {
            let t = times(for: now.addingTimeInterval(Double(day) * 86400)).times
            for i in [0, 2, 3, 4, 5] {
                let name = prayerName(i)
                if notifyAdhan, t[i] > now, count < 60 {
                    let c = UNMutableNotificationContent()
                    c.title = String(format: self.t("time_of"), name)
                    c.body = self.t("notify_body")
                    c.sound = .default
                    add(center, c, t[i], "p\(day)-\(i)", cal); count += 1
                }
                let before = t[i].addingTimeInterval(Double(-remindBefore * 60))
                if remindBefore > 0, before > now, count < 60 {
                    let c = UNMutableNotificationContent()
                    c.title = "Sajda"
                    c.body = String(format: self.t("remind_body"), name, remindBefore)
                    c.sound = .default
                    add(center, c, before, "r\(day)-\(i)", cal); count += 1
                }
            }
        }
    }

    private func add(_ center: UNUserNotificationCenter, _ c: UNMutableNotificationContent, _ date: Date, _ id: String, _ cal: Calendar) {
        let comps = cal.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        center.add(UNNotificationRequest(identifier: id, content: c, trigger: trigger))
    }
}
