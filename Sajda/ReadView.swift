import SwiftUI

struct ReadView: View {
    @EnvironmentObject var store: Store
    @State private var tab = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("", selection: $tab) {
                    Text(store.t("quran")).tag(0)
                    Text(store.t("hadith")).tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                if tab == 0 { SurahList() } else { HadithBooks() }
            }
            .navigationTitle(store.t(tab == 0 ? "quran" : "hadith"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct SurahList: View {
    @EnvironmentObject var store: Store
    @State private var query = ""

    var body: some View {
        let names = Library.shared.surahNames(store.lang)
        let all = Library.shared.surahs
        let q = query.lowercased()
        let list = q.isEmpty ? all : all.filter { s in
            String(s.number) == q || s.latin.lowercased().contains(q)
                || (s.number - 1 < names.count && names[s.number - 1].lowercased().contains(q))
        }
        List(list) { s in
            NavigationLink {
                SurahView(surah: s, title: s.number - 1 < names.count ? names[s.number - 1] : s.latin)
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        StarShape().stroke(Theme.gold, lineWidth: 1.2).frame(width: 34, height: 34)
                        Text("\(s.number)").font(.caption.weight(.bold))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(s.number - 1 < names.count ? names[s.number - 1] : s.latin).font(.body.weight(.semibold))
                        Text("\(store.t(s.meccan ? "meccan" : "medinan")) · \(s.ayahs) \(store.t("ayahs"))")
                            .font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                    Text(s.arabic).font(.system(size: 18)).foregroundColor(Theme.green)
                }
            }
        }
        .listStyle(.plain)
        .searchable(text: $query, prompt: store.t("search"))
    }
}

struct SurahView: View {
    @EnvironmentObject var store: Store
    let surah: Surah
    let title: String

    var body: some View {
        let ar = Library.shared.ayahs(surah, "ar")
        let tr = Library.shared.ayahs(surah, store.lang == "ru" ? "ru" : "uz")
        List {
            if surah.number != 1 && surah.number != 9 {
                Text("بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ")
                    .font(.system(size: store.fontSize))
                    .frame(maxWidth: .infinity)
                    .foregroundColor(Theme.green)
                    .listRowSeparator(.hidden)
            }
            ForEach(ar.indices, id: \.self) { i in
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("\(surah.number):\(i + 1)").font(.caption.weight(.bold)).foregroundColor(Theme.gold)
                        Spacer()
                    }
                    Text(ar[i])
                        .font(.system(size: store.fontSize))
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .environment(\.layoutDirection, .rightToLeft)
                    if store.showTranslation, i < tr.count {
                        Text(tr[i]).font(.callout).foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 6)
            }
        }
        .listStyle(.plain)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button { store.fontSize = max(18, store.fontSize - 2) } label: { Image(systemName: "textformat.size.smaller") }
                Button { store.fontSize = min(44, store.fontSize + 2) } label: { Image(systemName: "textformat.size.larger") }
                Button { store.showTranslation.toggle() } label: {
                    Image(systemName: store.showTranslation ? "character.book.closed.fill" : "character.book.closed")
                }
            }
        }
    }
}

struct HadithBooks: View {
    @EnvironmentObject var store: Store
    var body: some View {
        List {
            NavigationLink { HadithList(coll: "nawawi", section: nil, title: store.t("nawawi")) } label: { book("nawawi") }
            NavigationLink { HadithSections(coll: "bukhari") } label: { book("bukhari") }
            NavigationLink { HadithSections(coll: "muslim") } label: { book("muslim") }
            Section { Text(store.t("hadith_note")).font(.footnote).foregroundColor(.secondary) }
        }
    }
    private func book(_ k: String) -> some View {
        Label { Text(store.t(k)).font(.body.weight(.semibold)) } icon: {
            Image(systemName: "books.vertical.fill").foregroundColor(Theme.gold)
        }
        .padding(.vertical, 6)
    }
}

struct HadithSections: View {
    @EnvironmentObject var store: Store
    let coll: String
    var body: some View {
        List(Library.shared.sections(coll), id: \.0) { sec in
            NavigationLink {
                HadithList(coll: coll, section: sec.0, title: sec.1)
            } label: {
                HStack {
                    Text("\(sec.0)").font(.caption.weight(.bold)).foregroundColor(Theme.gold).frame(width: 30)
                    Text(sec.1)
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(store.t(coll))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct HadithList: View {
    let coll: String
    let section: Int?
    let title: String
    var body: some View {
        let all = Library.shared.hadiths(coll)
        let list = section == nil ? all : all.filter { $0.section == section }
        List(list) { h in
            VStack(alignment: .leading, spacing: 8) {
                Text("№ \(h.number)").font(.caption.weight(.bold)).foregroundColor(Theme.gold)
                if !h.arabic.isEmpty {
                    Text(h.arabic).font(.system(size: 20))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .multilineTextAlignment(.trailing)
                }
                Text(h.text).font(.callout)
            }
            .padding(.vertical, 6)
            .textSelection(.enabled)
        }
        .listStyle(.plain)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
