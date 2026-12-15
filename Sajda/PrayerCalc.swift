import Foundation

/// Astronomical prayer-time calculation (Muslim Board of Uzbekistan settings:
/// Fajr 15.5°, Isha 15.5°, Hanafi Asr, Maghrib = sunset + 4 min).
enum PrayerCalc {
    static func compute(date: Date, lat: Double, lng: Double, tz: TimeZone, hanafi: Bool,
                        fajrAngle: Double = 15.5, ishaAngle: Double = 15.5, maghribAdj: Double = 4) -> [Date] {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz
        let c = cal.dateComponents([.year, .month, .day], from: date)
        let start = cal.startOfDay(for: date)
        let tzH = Double(tz.secondsFromGMT(for: start.addingTimeInterval(12 * 3600))) / 3600.0
        let jd = julian(c.year!, c.month!, c.day!) - lng / (15.0 * 24.0)

        func sun(_ t: Double) -> (decl: Double, eqt: Double) { sunPosition(jd + t) }
        func midDay(_ t: Double) -> Double { fixHour(12 - sun(t).eqt) }
        func angleTime(_ angle: Double, _ t: Double, _ ccw: Bool) -> Double {
            let decl = sun(t).decl
            let noon = midDay(t)
            var x = (-dsin(angle) - dsin(decl) * dsin(lat)) / (dcos(decl) * dcos(lat))
            x = min(1, max(-1, x))
            let tt = darccos(x) / 15.0
            return noon + (ccw ? -tt : tt)
        }
        func asr(_ factor: Double, _ t: Double) -> Double {
            let decl = sun(t).decl
            let angle = -darccot(factor + dtan(abs(lat - decl)))
            return angleTime(angle, t, false)
        }

        var h: [Double] = [5, 6, 12, 13, 18, 18]
        for _ in 0..<2 {
            let p = h.map { $0 / 24.0 }
            h[0] = angleTime(fajrAngle, p[0], true)
            h[1] = angleTime(0.833, p[1], true)
            h[2] = midDay(p[2])
            h[3] = asr(hanafi ? 2 : 1, p[3])
            h[4] = angleTime(0.833, p[4], false)
            h[5] = angleTime(ishaAngle, p[5], false)
        }
        let shift = tzH - lng / 15.0
        h = h.map { $0 + shift }
        h[4] += maghribAdj / 60.0
        return h.map { hours in
            let secs = (hours * 3600.0 / 60.0).rounded() * 60.0
            return start.addingTimeInterval(secs)
        }
    }

    static func qibla(lat: Double, lng: Double) -> Double {
        let kLat = 21.4225, kLng = 39.8262
        let dl = (kLng - lng) * .pi / 180
        let a = lat * .pi / 180, b = kLat * .pi / 180
        let y = sin(dl)
        let x = cos(a) * tan(b) - sin(a) * cos(dl)
        var deg = atan2(y, x) * 180 / .pi
        if deg < 0 { deg += 360 }
        return deg
    }

    private static func julian(_ year: Int, _ month: Int, _ day: Int) -> Double {
        var y = Double(year), m = Double(month)
        if m <= 2 { y -= 1; m += 12 }
        let a = floor(y / 100)
        let b = 2 - a + floor(a / 4)
        return floor(365.25 * (y + 4716)) + floor(30.6001 * (m + 1)) + Double(day) + b - 1524.5
    }

    private static func sunPosition(_ jd: Double) -> (decl: Double, eqt: Double) {
        let d = jd - 2451545.0
        let g = fixAngle(357.529 + 0.98560028 * d)
        let q = fixAngle(280.459 + 0.98564736 * d)
        let l = fixAngle(q + 1.915 * dsin(g) + 0.020 * dsin(2 * g))
        let e = 23.439 - 0.00000036 * d
        let ra = darctan2(dcos(e) * dsin(l), dcos(l)) / 15.0
        let eqt = q / 15.0 - fixHour(ra)
        let decl = darcsin(dsin(e) * dsin(l))
        return (decl, eqt)
    }

    private static func fix(_ a: Double, _ b: Double) -> Double { let r = a - b * floor(a / b); return r < 0 ? r + b : r }
    private static func fixAngle(_ a: Double) -> Double { fix(a, 360) }
    private static func fixHour(_ a: Double) -> Double { fix(a, 24) }
    private static func rad(_ d: Double) -> Double { d * .pi / 180 }
    private static func deg(_ r: Double) -> Double { r * 180 / .pi }
    private static func dsin(_ d: Double) -> Double { sin(rad(d)) }
    private static func dcos(_ d: Double) -> Double { cos(rad(d)) }
    private static func dtan(_ d: Double) -> Double { tan(rad(d)) }
    private static func darcsin(_ x: Double) -> Double { deg(asin(x)) }
    private static func darccos(_ x: Double) -> Double { deg(acos(x)) }
    private static func darctan2(_ y: Double, _ x: Double) -> Double { deg(atan2(y, x)) }
    private static func darccot(_ x: Double) -> Double { deg(atan(1 / x)) }
}
