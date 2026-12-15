import Foundation

struct Surah: Identifiable {
    let number: Int
    let latin: String
    let arabic: String
    let ayahs: Int
    let meccan: Bool
    let firstIndex: Int
    var id: Int { number }
}

struct Hadith: Identifiable {
    let id: Int
    let number: String
    let section: Int
    let text: String
    let arabic: String
}

struct Dua: Identifiable {
    let id: Int
    let surah: Int
    let ayah: Int
    let arabic: String
    let uz: String
    let ru: String
}

/// Bundled Quran, hadith and dua texts (Data folder), cached in memory.
final class Library {
    static let shared = Library()
    private var cache: [String: [String]] = [:]
    private var hadithCache: [String: [Hadith]] = [:]
    private let lock = NSLock()

    private func lines(_ path: String) -> [String] {
        lock.lock(); defer { lock.unlock() }
        if let c = cache[path] { return c }
        let parts = path.split(separator: "/")
        let dir = "Data/" + parts.dropLast().joined(separator: "/")
        let file = String(parts.last!)
        let name = (file as NSString).deletingPathExtension
        let ext = (file as NSString).pathExtension
        var out: [String] = []
        if let url = Bundle.main.url(forResource: name, withExtension: ext, subdirectory: dir),
           let s = try? String(contentsOf: url, encoding: .utf8) {
            out = s.components(separatedBy: "\n").filter { !$0.isEmpty }
        }
        cache[path] = out
        return out
    }

    lazy var surahs: [Surah] = {
        var idx = 0
        return lines("quran/surahs.tsv").compactMap { l in
            let p = l.components(separatedBy: "\t")
            guard p.count >= 5, let n = Int(p[0]), let a = Int(p[3]) else { return nil }
            let s = Surah(number: n, latin: p[1], arabic: p[2], ayahs: a, meccan: p[4] == "Mecca", firstIndex: idx)
            idx += a
            return s
        }
    }()

    func surahNames(_ lang: String) -> [String] { lines("quran/names_\(lang == "ru" ? "ru" : "uz").txt") }

    /// lang: ar, uz, ru
    func quran(_ lang: String) -> [String] { lines("quran/\(lang).txt") }

    func ayahs(_ s: Surah, _ lang: String) -> [String] {
        let all = quran(lang)
        guard s.firstIndex + s.ayahs <= all.count else { return [] }
        return Array(all[s.firstIndex..<(s.firstIndex + s.ayahs)])
    }

    func hadiths(_ coll: String) -> [Hadith] {
        if let c = hadithCache[coll] { return c }
        var out: [Hadith] = []
        if coll == "nawawi" {
            for (i, l) in lines("hadith/nawawi.tsv").enumerated() {
                let p = l.components(separatedBy: "\t")
                out.append(Hadith(id: i, number: p[0], section: 0,
                                  text: p.count > 2 ? p[2] : "", arabic: p.count > 1 ? p[1] : ""))
            }
        } else {
            for (i, l) in lines("hadith/\(coll)_ru.tsv").enumerated() {
                let p = l.split(separator: "\t", maxSplits: 2, omittingEmptySubsequences: false).map(String.init)
                guard p.count == 3 else { continue }
                out.append(Hadith(id: i, number: p[0], section: Int(p[1]) ?? 0,
                                  text: p[2].replacingOccurrences(of: "\\n", with: "\n"), arabic: ""))
            }
        }
        hadithCache[coll] = out
        return out
    }

    func sections(_ coll: String) -> [(Int, String)] {
        lines("hadith/\(coll)_sections.tsv").compactMap { l in
            let p = l.split(separator: "\t", maxSplits: 1).map(String.init)
            guard p.count == 2, let n = Int(p[0]) else { return nil }
            return (n, p[1])
        }
    }

    lazy var duas: [Dua] = {
        lines("quran/duas.tsv").enumerated().compactMap { (i, l) in
            let p = l.components(separatedBy: "\t")
            guard p.count >= 5 else { return nil }
            return Dua(id: i, surah: Int(p[0]) ?? 0, ayah: Int(p[1]) ?? 0, arabic: p[2], uz: p[3], ru: p[4])
        }
    }()
}
