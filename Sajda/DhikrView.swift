import SwiftUI

struct DhikrView: View {
    @EnvironmentObject var store: Store
    @State private var selected = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(L10n.dhikr.indices, id: \.self) { i in
                                let d = L10n.dhikr[i]
                                Button {
                                    selected = i
                                    store.tasbihCount = 0
                                } label: {
                                    Text(store.lang == "ru" ? d.ru : d.uz)
                                        .font(.subheadline.weight(.semibold))
                                        .padding(.horizontal, 14).padding(.vertical, 8)
                                        .background(Capsule().fill(selected == i ? Theme.green : Color(.secondarySystemGroupedBackground)))
                                        .foregroundColor(selected == i ? .white : .primary)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    counter
                    HStack {
                        Text(store.t("target")).foregroundColor(.secondary)
                        Picker("", selection: $store.tasbihTarget) {
                            Text("33").tag(33)
                            Text("99").tag(99)
                            Text("100").tag(100)
                            Text("∞").tag(0)
                        }
                        .pickerStyle(.segmented)
                        Button(store.t("reset")) { store.tasbihCount = 0 }.buttonStyle(.bordered)
                    }
                    .padding(.horizontal, 16)
                    Text("\(store.t("today_total")): \(store.tasbihToday)").font(.footnote).foregroundColor(.secondary)
                    duas
                }
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.t("tasbih"))
        }
    }

    private var counter: some View {
        let target = store.tasbihTarget
        let progress = target > 0 ? Double(store.tasbihCount % target) / Double(target) : 0
        return Button {
            store.addTasbih()
            let hitTarget = target > 0 && store.tasbihCount % target == 0
            UIImpactFeedbackGenerator(style: hitTarget ? .heavy : .light).impactOccurred()
        } label: {
            ZStack {
                Circle().fill(Theme.hero)
                PatternBackground().clipShape(Circle())
                Circle().stroke(Theme.gold.opacity(0.25), lineWidth: 10).padding(10)
                Circle().trim(from: 0, to: progress)
                    .stroke(Theme.gold, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .padding(10)
                    .animation(.easeOut(duration: 0.2), value: progress)
                VStack(spacing: 8) {
                    Text(L10n.dhikr[selected].arabic).font(.system(size: 24)).foregroundColor(Theme.gold)
                    Text("\(store.tasbihCount)").font(.system(size: 64, weight: .bold, design: .rounded)).foregroundColor(.white)
                    Text(store.t("tap_hint")).font(.caption).foregroundColor(.white.opacity(0.7))
                }
            }
            .frame(width: 270, height: 270)
        }
        .buttonStyle(.plain)
    }

    private var duas: some View {
        Card(store.t("duas")) {
            ForEach(Library.shared.duas) { d in
                VStack(alignment: .leading, spacing: 6) {
                    Text(d.arabic).font(.system(size: 20)).frame(maxWidth: .infinity, alignment: .trailing)
                        .multilineTextAlignment(.trailing)
                    Text(store.lang == "ru" ? d.ru : d.uz).font(.callout)
                    Text("\(d.surah):\(d.ayah)").font(.caption2).foregroundColor(Theme.gold)
                }
                .padding(.vertical, 4)
                Divider()
            }
        }
        .padding(.horizontal, 16)
    }
}
