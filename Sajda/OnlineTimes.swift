import Foundation

/// Official monthly timetable: namoz-vaqti.uz (HTML), fallback islomapi.uz (JSON).
enum OnlineTimes {
    /// Returns "yyyy-MM-dd" -> "HH:mm,HH:mm,..." (6 times).
    static func month(slug: String, region: String, year: Int, month: Int) async -> [String: String] {
        if let d = await fromNamozVaqti(slug: slug, year: year, month: month) { return d }
        if let d = await fromIslomApi(region: region, year: year, month: month) { return d }
        return [:]
    }

    private static func get(_ url: String) async -> String? {
        guard let u = URL(string: url) else { return nil }
        var r = URLRequest(url: u, timeoutInterval: 20)
        r.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) Sajda/1.0", forHTTPHeaderField: "User-Agent")
        guard let res = try? await URLSession.shared.data(for: r) else { return nil }
        guard let http = res.1 as? HTTPURLResponse, http.statusCode == 200 else { return nil }
        return String(data: res.0, encoding: .utf8)
    }

    private static func matches(_ pattern: String, _ s: String, _ range: NSRange) -> [NSTextCheckingResult] {
        guard let re = try? NSRegularExpression(pattern: pattern) else { return [] }
        return re.matches(in: s, range: range)
    }

    static func fromNamozVaqti(slug: String, year: Int, month: Int) async -> [String: String]? {
        let path = "namoz-vaqtlari/\(slug)/oylik/" + String(format: "%04d-%02d", year, month)
        for prefix in ["en/", "", "ru/", "uz/"] {
            guard let html = await get("https://namoz-vaqti.uz/\(prefix)\(path)") else { continue }
            if let d = parse(html, year: year, month: month) { return d }
        }
        return nil
    }

    static func parse(_ html: String, year: Int, month: Int) -> [String: String]? {
        let ns = html as NSString
        let dates = matches("(\\d{2})\\.(\\d{2})\\.(\\d{4})", html, NSRange(location: 0, length: ns.length))
        var out: [String: String] = [:]
        for (i, m) in dates.enumerated() {
            let day = ns.substring(with: m.range(at: 1))
            guard Int(ns.substring(with: m.range(at: 2))) == month, Int(ns.substring(with: m.range(at: 3))) == year else { continue }
            let from = m.range.location + m.range.length
            let stop = i + 1 < dates.count ? dates[i + 1].range.location : min(ns.length, from + 2000)
            guard stop > from else { continue }
            let times = matches("\\b(\\d{1,2}:\\d{2})\\b", html, NSRange(location: from, length: stop - from))
                .prefix(6).map { ns.substring(with: $0.range(at: 1)) }
            if times.count == 6 {
                out[String(format: "%04d-%02d-%@", year, month, day)] = times.joined(separator: ",")
            }
        }
        return out.count >= 20 ? out : nil
    }

    static func fromIslomApi(region: String, year: Int, month: Int) async -> [String: String]? {
        let r = region.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? region
        guard let body = await get("https://islomapi.uz/api/monthly?region=\(r)&month=\(month)"),
              let data = body.data(using: .utf8),
              let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return nil }
        var out: [String: String] = [:]
        let keys = ["tong_saharlik", "quyosh", "peshin", "asr", "shom_iftor", "hufton"]
        for (i, o) in arr.enumerated() {
            let day = o["day"] as? Int ?? (i + 1)
            guard let t = o["times"] as? [String: Any] else { continue }
            let v = keys.compactMap { t[$0] as? String }
            guard v.count == 6 else { continue }
            out[String(format: "%04d-%02d-%02d", year, month, day)] = v.joined(separator: ",")
        }
        return out.isEmpty ? nil : out
    }
}
