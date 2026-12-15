import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: Store
    @State private var showBlockInfo = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HeroCard()
                    TodayCard()
                    StatsRow()
                    BlockInfoCard()
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarHidden(true)
        }
    }
}

struct HeroCard: View {
    @EnvironmentObject var store: Store

    var body: some View {
        TimelineView(.periodic(from: Date(), by: 1)) { ctx in
            let now = ctx.date
            let next = store.nextPrayer(after: now)
            let day = store.times(for: now)
            ZStack {
                Theme.hero
                PatternBackground()
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(store.t("greeting")).font(.title3.weight(.semibold))
                            Label(store.cityName, systemImage: "mappin.and.ellipse").font(.subheadline).opacity(0.85)
                        }
                        Spacer()
                        Image(systemName: "moon.stars.fill").font(.system(size: 30)).foregroundColor(Theme.gold)
                    }
                    Text(dateLine(now)).font(.footnote).opacity(0.85)
                    Divider().overlay(Theme.gold.opacity(0.5))
                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(store.t("next_prayer")).font(.caption).opacity(0.8)
                            Text(store.prayerName(next.0)).font(.system(size: 32, weight: .bold, design: .serif))
                            Text(hm(next.1)).font(.headline).foregroundColor(Theme.gold)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(countdown(next.1.timeIntervalSince(now)))
                                .font(.system(size: 30, weight: .semibold, design: .monospaced))
                            Text(store.t("remaining")).font(.caption).opacity(0.8)
                        }
                    }
                    Label(store.t(day.official ? "source_official" : "source_calc"),
                          systemImage: day.official ? "checkmark.seal.fill" : "function")
                        .font(.caption2).opacity(0.8)
                }
                .padding(20)
                .foregroundColor(.white)
            }
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Theme.gold.opacity(0.6), lineWidth: 1.2))
            .shadow(color: Theme.deep.opacity(0.35), radius: 12, y: 6)
        }
    }

    private func dateLine(_ now: Date) -> String {
        var g = Calendar(identifier: .gregorian)
        g.timeZone = store.timeZone
        let c = g.dateComponents([.year, .month, .day, .weekday], from: now)
        var h = Calendar(identifier: .islamicUmmAlQura)
        h.timeZone = store.timeZone
        let hc = h.dateComponents([.year, .month, .day], from: now)
        let lang = store.lang
        let wd = L10n.weekdays[lang]![(c.weekday ?? 1) - 1]
        let mon = L10n.months[lang]![(c.month ?? 1) - 1]
        let hmon = L10n.hijri[lang]![max(0, min(11, (hc.month ?? 1) - 1))]
        let greg = lang == "ru" ? "\(c.day!) \(mon) \(c.year!)" : "\(c.year!)-yil \(c.day!)-\(mon)"
        return "\(wd), \(greg) · \(hc.day!) \(hmon) \(hc.year!)"
    }
}

struct TodayCard: View {
    @EnvironmentObject var store: Store

    var body: some View {
        let now = Date()
        let day = store.times(for: now)
        let next = store.nextPrayer(after: now)
        Card(store.t("today")) {
            VStack(spacing: 6) {
                ForEach(0..<6, id: \.self) { i in
                    PrayerRow(index: i, time: day.times[i], highlighted: i == next.0 && Calendar.current.isDate(next.1, inSameDayAs: now))
                }
            }
        }
    }
}

struct PrayerRow: View {
    @EnvironmentObject var store: Store
    let index: Int
    let time: Date
    let highlighted: Bool

    var body: some View {
        let now = Date()
        HStack(spacing: 12) {
            PrayerGlyph(index: index)
            Text(store.prayerName(index)).font(.body.weight(highlighted ? .bold : .regular))
            Spacer()
            Text(hm(time)).font(.system(.body, design: .monospaced).weight(.semibold))
            if index != 1 {
                let done = store.isPrayed(now, index)
                Button {
                    withAnimation(.spring(response: 0.3)) { store.togglePrayed(now, index) }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    Image(systemName: done ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(done ? Theme.green : .secondary)
                }
                .buttonStyle(.plain)
                .disabled(time > now)
                .opacity(time > now ? 0.35 : 1)
            } else {
                Image(systemName: "circle").font(.title2).hidden()
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .background(RoundedRectangle(cornerRadius: 12).fill(highlighted ? Theme.gold.opacity(0.18) : Color.clear))
    }
}

struct StatsRow: View {
    @EnvironmentObject var store: Store
    var body: some View {
        HStack(spacing: 12) {
            stat(value: "\(store.prayedCount(Date()))/5", label: store.t("prayed_today"), icon: "checkmark.seal.fill")
            stat(value: "\(store.streak)", label: store.t("streak"), icon: "flame.fill")
            stat(value: "\(store.tasbihToday)", label: store.t("tasbih"), icon: "circle.hexagongrid.fill")
        }
    }

    private func stat(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).foregroundColor(Theme.gold)
            Text(value).font(.title2.weight(.bold))
            Text(label).font(.caption2).foregroundColor(.secondary).multilineTextAlignment(.center).lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color(.secondarySystemGroupedBackground)))
    }
}

struct BlockInfoCard: View {
    @EnvironmentObject var store: Store
    var body: some View {
        Card(store.t("block_title")) {
            Text(store.t("block_body")).font(.footnote).foregroundColor(.secondary)
            Button {
                if let u = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(u) }
            } label: {
                Label(store.t("tab_settings"), systemImage: "hourglass")
            }
            .buttonStyle(.bordered)
        }
    }
}
