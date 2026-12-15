import SwiftUI

enum Theme {
    static let green = Color(red: 0.05, green: 0.36, blue: 0.27)
    static let deep = Color(red: 0.06, green: 0.22, blue: 0.17)
    static let gold = Color(red: 0.87, green: 0.72, blue: 0.33)
    static let cream = Color(red: 0.98, green: 0.96, blue: 0.90)
    static let hero = LinearGradient(colors: [green, deep], startPoint: .topLeading, endPoint: .bottomTrailing)
}

/// Eight-pointed star outline used as decoration.
struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2
        var p = Path()
        p.addRect(CGRect(x: c.x - r * 0.7, y: c.y - r * 0.7, width: r * 1.4, height: r * 1.4))
        p.addPath(Path(CGRect(x: -r * 0.7, y: -r * 0.7, width: r * 1.4, height: r * 1.4))
            .applying(CGAffineTransform(rotationAngle: .pi / 4))
            .applying(CGAffineTransform(translationX: c.x, y: c.y)))
        return p
    }
}

struct PatternBackground: View {
    var body: some View {
        GeometryReader { geo in
            let step: CGFloat = 46
            let cols = Int(geo.size.width / step) + 2
            let rows = Int(geo.size.height / step) + 2
            ZStack {
                ForEach(0..<(cols * rows), id: \.self) { i in
                    StarShape()
                        .stroke(Theme.gold.opacity(0.10), lineWidth: 1)
                        .frame(width: step * 0.8, height: step * 0.8)
                        .position(x: CGFloat(i % cols) * step, y: CGFloat(i / cols) * step)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct Card<Content: View>: View {
    let title: String?
    @ViewBuilder let content: Content
    init(_ title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let title {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 2).fill(Theme.gold).frame(width: 4, height: 18)
                    Text(title).font(.headline)
                }
            }
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color(.secondarySystemGroupedBackground)))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Theme.gold.opacity(0.25), lineWidth: 1))
    }
}

struct PrayerGlyph: View {
    let index: Int
    var body: some View {
        let names = ["sunrise.fill", "sun.horizon.fill", "sun.max.fill", "sun.min.fill", "sunset.fill", "moon.stars.fill"]
        ZStack {
            Circle().fill(Theme.green.opacity(0.15))
            Image(systemName: names[index]).foregroundColor(Theme.gold)
        }
        .frame(width: 36, height: 36)
    }
}

func hm(_ d: Date) -> String {
    let f = DateFormatter()
    f.dateFormat = "HH:mm"
    f.locale = Locale(identifier: "en_US_POSIX")
    return f.string(from: d)
}

func countdown(_ s: TimeInterval) -> String {
    let t = max(0, Int(s))
    return String(format: "%d:%02d:%02d", t / 3600, (t % 3600) / 60, t % 60)
}
