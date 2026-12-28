import AppKit
import SwiftUI

// Launch splash: the logo draws itself (stem, lens, handle), then the name and tagline rise in.
// Driven by time since launch through TimelineView, since the Command Line Tools can't compile @State.
@MainActor
enum Splash {
    static let duration: TimeInterval = 2.6
    private static let fadeOut: TimeInterval = 0.4
    private static let chimeAt: TimeInterval = 1.05

    static var skipped: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

    static func schedule(from start: Date, done: @escaping @MainActor () -> Void) {
        Task { @MainActor in
            await sleep(until: start.addingTimeInterval(chimeAt))
            NSSound(named: "Glass")?.play()
            await sleep(until: start.addingTimeInterval(duration))
            done()
        }
    }

    private static func sleep(until date: Date) async {
        let wait = date.timeIntervalSinceNow
        if wait > 0 { try? await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000)) }
    }

    // 0…1 over [start, start + length], eased out.
    static func progress(_ t: TimeInterval, _ start: TimeInterval, _ length: TimeInterval) -> Double {
        let x = min(max((t - start) / length, 0), 1)
        return 1 - pow(1 - x, 3)
    }

    static func opacity(_ t: TimeInterval) -> Double {
        1 - progress(t, duration - fadeOut, fadeOut)
    }
}

struct SplashView: View {
    // Read every frame: RootView sets the start when the window appears, after this view is first built.
    let start: () -> Date
    let theme: Theme
    private let name = Array("Partly")

    var body: some View {
        TimelineView(.animation) { context in
            let t = context.date.timeIntervalSince(start())
            VStack(spacing: 22) {
                LogoMark(t: t).frame(width: 148, height: 148)
                HStack(spacing: 0) {
                    ForEach(name.indices, id: \.self) { i in
                        let p = Splash.progress(t, 1.0 + Double(i) * 0.06, 0.35)
                        Text(String(name[i]))
                            .opacity(p)
                            .offset(y: (1 - p) * 14)
                    }
                }
                .font(.system(size: 46, weight: .bold))
                .foregroundStyle(theme.text)
                Text("Remote part-time jobs, kept on your Mac.")
                    .font(.system(size: 16))
                    .foregroundStyle(theme.secondary)
                    .opacity(Splash.progress(t, 1.45, 0.4))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(theme.bg)
            .opacity(Splash.opacity(t))
        }
        .accessibilityLabel("Partly")
    }
}

// The app icon (docs/brand/icon.svg) drawn in SwiftUI, in the SVG's coordinates relative to the 824-point tile.
private struct LogoMark: View {
    let t: TimeInterval

    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width / 824
            let pop = Splash.progress(t, 0, 0.4)
            ZStack {
                RoundedRectangle(cornerRadius: 190 * s, style: .continuous)
                    .fill(LinearGradient(colors: [Color(red: 123 / 255, green: 107 / 255, blue: 1), Color(red: 59 / 255, green: 47 / 255, blue: 207 / 255)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                stroke(LogoPart.stem, width: 100 * s, scale: s, drawn: Splash.progress(t, 0.3, 0.4))
                stroke(LogoPart.lens, width: 92 * s, scale: s, drawn: Splash.progress(t, 0.55, 0.45))
                stroke(LogoPart.handle, width: 92 * s, scale: s, drawn: Splash.progress(t, 0.9, 0.2))
            }
            .shadow(color: Color(red: 30 / 255, green: 21 / 255, blue: 128 / 255).opacity(0.3), radius: 18 * s, y: 12 * s)
            .scaleEffect(0.6 + 0.4 * pop)
            .opacity(pop)
        }
    }

    private func stroke(_ part: LogoPart, width: CGFloat, scale: CGFloat, drawn: Double) -> some View {
        part.path(scale: scale)
            .trim(from: 0, to: drawn)
            .stroke(Color.white, style: StrokeStyle(lineWidth: width, lineCap: .round))
            .opacity(drawn > 0 ? 1 : 0)
    }
}

private enum LogoPart {
    case stem, lens, handle

    func path(scale s: CGFloat) -> Path {
        var path = Path()
        switch self {
        case .stem:
            path.move(to: CGPoint(x: 272 * s, y: 190 * s))
            path.addLine(to: CGPoint(x: 272 * s, y: 634 * s))
        case .lens:
            // Starts where the lens meets the stem, so it grows out of the P.
            path.addArc(center: CGPoint(x: 422 * s, y: 336 * s), radius: 150 * s, startAngle: .degrees(180), endAngle: .degrees(540), clockwise: false)
        case .handle:
            path.move(to: CGPoint(x: 530 * s, y: 444 * s))
            path.addLine(to: CGPoint(x: 616 * s, y: 530 * s))
        }
        return path
    }
}
