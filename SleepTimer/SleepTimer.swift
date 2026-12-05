import SwiftUI
import AppKit
import CoreText

enum PowerAction: String, CaseIterable, Identifiable {
    case sleep = "Sleep"
    case shutDown = "Shut Down"
    var id: String { rawValue }
    var symbol: String { self == .sleep ? "moon.zzz.fill" : "power" }
}

@MainActor
final class SleepTimerModel: ObservableObject {
    @Published var action: PowerAction = .sleep {
        didSet { if action != oldValue { actionChanged() } }
    }
    @Published private(set) var endDate: Date?
    @Published private(set) var remaining: Int = 0
    @Published private(set) var total: Int = 0
    @Published var message: String?

    private var ticker: Timer?
    private var activity: NSObjectProtocol?
    private var warningPanel: NSPanel?
    private var warningShown = false

    var isRunning: Bool { endDate != nil }

    var progress: Double {
        total > 0 ? Double(remaining) / Double(total) : 0
    }

    var endTime: String {
        endDate?.formatted(date: .omitted, time: .shortened) ?? ""
    }

    var shortRemaining: String {
        remaining > 60 ? "\((remaining + 59) / 60)m" : "\(remaining)s"
    }

    var longRemaining: String {
        let h = remaining / 3600, m = (remaining % 3600) / 60, s = remaining % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s)
                     : String(format: "%d:%02d", m, s)
    }

    init() {
        // If you put the Mac to sleep yourself, drop the timer so it
        // can't shut the Mac down when you next wake it.
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.willSleepNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.cancel() }
        }
    }

    func setAction(_ newAction: PowerAction) {
        guard !isRunning else { return }
        action = newAction
    }

    func start(minutes: Int) {
        guard minutes > 0 else { return }
        message = nil
        // Ask for permission now, while you're awake, not when the timer ends.
        if action == .shutDown && !checkShutDownPermission() { return }

        cancel()
        endDate = Date().addingTimeInterval(Double(minutes * 60))
        remaining = minutes * 60
        total = remaining
        // Stop idle sleep from pausing the countdown. The screen can still turn off.
        activity = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiated, .idleSystemSleepDisabled],
            reason: "Sleep timer is counting down")
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        timer.tolerance = 0.2
        RunLoop.main.add(timer, forMode: .common)
        ticker = timer
    }

    func addFifteenMinutes() {
        guard let end = endDate else { return }
        endDate = end.addingTimeInterval(15 * 60)
        total += 15 * 60
        warningShown = false
        closeWarning()
        tick()
    }

    func cancel() {
        ticker?.invalidate()
        ticker = nil
        endDate = nil
        remaining = 0
        warningShown = false
        closeWarning()
        if let activity { ProcessInfo.processInfo.endActivity(activity) }
        activity = nil
    }

    private func tick() {
        guard let end = endDate else { return }
        remaining = max(0, Int(end.timeIntervalSinceNow.rounded(.up)))
        if remaining == 0 {
            let chosen = action
            cancel()
            perform(chosen)
        } else if remaining <= 60 && !warningShown {
            warningShown = true
            showWarning()
        }
    }

    private func actionChanged() {
        message = nil
    }

    private var permissionHelp: String {
        "Allow Iru to control System Events in System Settings > Privacy & Security > Automation."
    }

    private func runScript(_ source: String) -> Bool {
        var error: NSDictionary?
        NSAppleScript(source: source)?.executeAndReturnError(&error)
        return error == nil
    }

    private func checkShutDownPermission() -> Bool {
        let ok = runScript("tell application \"System Events\" to count processes")
        if !ok { message = permissionHelp }
        return ok
    }

    private func perform(_ chosen: PowerAction) {
        switch chosen {
        case .sleep:
            let task = Process()
            task.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
            task.arguments = ["sleepnow"]
            do { try task.run() } catch { message = "Could not put the Mac to sleep." }
        case .shutDown:
            if !runScript("tell application \"System Events\" to shut down") {
                message = "Shut down failed. " + permissionHelp
            }
        }
    }

    private func showWarning() {
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 300, height: 190),
                            styleMask: [.titled, .nonactivatingPanel],
                            backing: .buffered, defer: false)
        panel.title = "Iru"
        panel.appearance = NSAppearance(named: .darkAqua)
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.contentView = NSHostingView(rootView: WarningView(model: self))
        panel.center()
        panel.orderFrontRegardless()
        warningPanel = panel
    }

    private func closeWarning() {
        guard let panel = warningPanel else { return }
        warningPanel = nil
        panel.orderOut(nil)
        // Release it on the next pass, after any button press in it has finished.
        DispatchQueue.main.async { panel.close() }
    }
}

enum Theme {
    static let background = Color(hex: 0x0F1A1C)
    static let card = Color(hex: 0x172427)
    static let line = Color.white.opacity(0.09)
    static let text = Color(hex: 0xEEF3F2)
    static let muted = Color(hex: 0x93A4A6)
    static let teal = Color(hex: 0x7FD0C8)
    static let yellow = Color(hex: 0xF9D45C)
    static let coral = Color(hex: 0xFF8A75)
    static let lavender = Color(hex: 0xB9A7FF)

    static func accent(_ action: PowerAction) -> Color {
        action == .sleep ? teal : coral
    }

    static func hand(_ size: CGFloat) -> Font { .custom("Caveat", size: size) }

    static func registerFont() {
        guard let url = Bundle.main.url(forResource: "Caveat", withExtension: "ttf") else { return }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}

struct GridBackground: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            for x in stride(from: CGFloat(20), to: size.width, by: 40) {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
            }
            for y in stride(from: CGFloat(20), to: size.height, by: 40) {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }
            context.stroke(path, with: .color(.white.opacity(0.05)), lineWidth: 1)
        }
        .background(Theme.background)
    }
}

/// A hand-drawn arrow curving up and to the right.
struct DoodleArrow: Shape {
    func path(in r: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: r.minX + x * r.width, y: r.minY + y * r.height)
        }
        var path = Path()
        path.move(to: p(0.08, 1))
        path.addCurve(to: p(0.96, 0.18), control1: p(0.0, 0.55), control2: p(0.45, 0.2))
        path.move(to: p(0.68, 0.0))
        path.addLine(to: p(0.96, 0.18))
        path.addLine(to: p(0.78, 0.52))
        return path
    }
}

/// Reports whether the window holding this view is actually on screen,
/// so the animation stops (and uses no CPU) when the menu is closed.
struct WindowVisibility: NSViewRepresentable {
    @Binding var isVisible: Bool

    func makeNSView(context: Context) -> Probe {
        let probe = Probe()
        probe.onChange = { isVisible = $0 }
        return probe
    }

    func updateNSView(_ probe: Probe, context: Context) {}

    final class Probe: NSView {
        var onChange: ((Bool) -> Void)?
        private nonisolated(unsafe) var observer: NSObjectProtocol?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if let observer { NotificationCenter.default.removeObserver(observer) }
            observer = nil
            guard let window else { return report(false) }
            observer = NotificationCenter.default.addObserver(
                forName: NSWindow.didChangeOcclusionStateNotification,
                object: window, queue: .main
            ) { [weak self, weak window] _ in
                MainActor.assumeIsolated {
                    self?.report(window?.occlusionState.contains(.visible) ?? false)
                }
            }
            report(window.occlusionState.contains(.visible))
        }

        private func report(_ visible: Bool) {
            DispatchQueue.main.async { [weak self] in self?.onChange?(visible) }
        }

        deinit {
            if let observer { NotificationCenter.default.removeObserver(observer) }
        }
    }
}

struct Note: View {
    let text: String
    @State private var isVisible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion || !isVisible)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            // A slow pulse from 0 to 1 and back, every 2 seconds.
            let pulse = reduceMotion ? 1 : (sin(time * .pi) + 1) / 2
            // The arrow draws itself, then holds, every 3 seconds.
            let drawn = reduceMotion ? 1 : min(time.truncatingRemainder(dividingBy: 3) / 0.9, 1)

            HStack(alignment: .top, spacing: 8) {
                DoodleArrow()
                    .trim(from: 0, to: drawn)
                    .stroke(Theme.yellow, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                    .frame(width: 30, height: 26)
                Text(text)
                    .font(Theme.hand(19))
                    .foregroundStyle(Theme.yellow)
                    .opacity(0.45 + 0.55 * pulse)
                    .rotationEffect(.degrees(-2))
                    .offset(y: reduceMotion ? 0 : -3 * pulse)
                    .padding(.top, 8)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
        }
        .background(WindowVisibility(isVisible: $isVisible))
    }
}

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(14)
            .frame(maxWidth: .infinity)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.line))
    }
}

struct PillButton: ButtonStyle {
    var color: Color
    var filled = true
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(filled ? Theme.background : color)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(filled ? color : color.opacity(0.14), in: Capsule())
            .contentShape(Capsule())
            .opacity(!isEnabled ? 0.4 : configuration.isPressed ? 0.7 : 1)
    }
}

struct ProgressBar: View {
    let value: Double
    let color: Color

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.08))
                Capsule().fill(color)
                    .frame(width: geo.size.width * min(max(value, 0), 1))
            }
        }
        .frame(height: 6)
    }
}

struct WarningView: View {
    @ObservedObject var model: SleepTimerModel

    var body: some View {
        let accent = Theme.accent(model.action)
        VStack(spacing: 8) {
            Text(model.action == .sleep ? "still awake?" : "about to shut down!")
                .font(Theme.hand(26))
                .foregroundStyle(Theme.yellow)
                .rotationEffect(.degrees(-2))
            Text(model.longRemaining)
                .font(.system(size: 40, weight: .semibold, design: .rounded).monospacedDigit())
                .foregroundStyle(Theme.text)
            ProgressBar(value: Double(model.remaining) / 60, color: accent)
            HStack(spacing: 8) {
                Button("Cancel Timer") { model.cancel() }
                    .buttonStyle(PillButton(color: Theme.muted, filled: false))
                Button("+15 Minutes") { model.addFifteenMinutes() }
                    .buttonStyle(PillButton(color: accent))
            }
            .padding(.top, 4)
        }
        .padding(18)
        .frame(width: 300, height: 190)
        .background(GridBackground())
        .environment(\.colorScheme, .dark)
    }
}

struct MenuView: View {
    @ObservedObject var model: SleepTimerModel
    @State private var customText = "45"

    private var customMinutes: Int? {
        guard let value = Int(customText.trimmingCharacters(in: .whitespaces)),
              (1...1440).contains(value) else { return nil }
        return value
    }

    private var accent: Color { Theme.accent(model.action) }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "moon.zzz.fill")
                    .foregroundStyle(Theme.yellow)
                Text("Iru")
                    .font(.system(size: 15, weight: .bold))
                Spacer()
                Button("Quit") { NSApplication.shared.terminate(nil) }
                    .buttonStyle(.plain)
                    .foregroundStyle(Theme.muted)
                    .keyboardShortcut("q")
            }

            actionSwitch

            if model.isRunning {
                running
                Note(text: "sweet dreams, I'm counting")
            } else {
                idle
                Note(text: model.action == .sleep
                     ? "pick a time, then drift off"
                     : "save your work first!")
            }

            if let message = model.message {
                Label(message, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(Theme.coral)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .foregroundStyle(Theme.text)
        .padding(16)
        .frame(width: 300)
        .background(GridBackground())
        .environment(\.colorScheme, .dark)
    }

    private var actionSwitch: some View {
        HStack(spacing: 4) {
            ForEach(PowerAction.allCases) { action in
                let selected = model.action == action
                Button { model.setAction(action) } label: {
                    Label(action.rawValue, systemImage: action.symbol)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(selected ? Theme.background : Theme.muted)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(selected ? Theme.accent(action) : Color.clear, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                // The choice is fixed once a timer starts; cancel to change it.
                .disabled(model.isRunning)
                .opacity(model.isRunning && !selected ? 0.35 : 1)
            }
        }
        .padding(4)
        .background(Theme.card, in: Capsule())
        .overlay(Capsule().strokeBorder(Theme.line))
    }

    private var idle: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                preset(30, Theme.teal)
                preset(60, Theme.yellow)
                preset(90, Theme.lavender)
            }
            HStack(spacing: 8) {
                Text("Custom")
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                TextField("45", text: $customText)
                    .textFieldStyle(.plain)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 40)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Theme.background, in: RoundedRectangle(cornerRadius: 7))
                    .onSubmit(startCustom)
                Text("min")
                    .foregroundStyle(Theme.muted)
                Button("Start", action: startCustom)
                    .buttonStyle(PillButton(color: accent))
                    .disabled(customMinutes == nil)
            }
            .modifier(CardStyle())
        }
    }

    private func preset(_ minutes: Int, _ color: Color) -> some View {
        Button { model.start(minutes: minutes) } label: {
            VStack(spacing: 0) {
                Text("\(minutes)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(color)
                Text("min")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                Capsule().fill(color)
                    .frame(width: 28, height: 4)
                    .padding(.top, 6)
            }
            .modifier(CardStyle())
            .contentShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    private var running: some View {
        VStack(spacing: 10) {
            HStack {
                Text(model.action == .sleep ? "Sleeping" : "Shutting down")
                    .font(.system(size: 13, weight: .bold))
                Spacer()
                Text("at \(model.endTime)")
                    .foregroundStyle(Theme.muted)
            }
            Text(model.longRemaining)
                .font(.system(size: 46, weight: .semibold, design: .rounded).monospacedDigit())
                .foregroundStyle(accent)
            ProgressBar(value: model.progress, color: accent)
            HStack(spacing: 8) {
                Button("Cancel") { model.cancel() }
                    .buttonStyle(PillButton(color: Theme.muted, filled: false))
                Spacer()
                Button("+15 Minutes") { model.addFifteenMinutes() }
                    .buttonStyle(PillButton(color: accent))
            }
        }
        .modifier(CardStyle())
    }

    private func startCustom() {
        if let minutes = customMinutes { model.start(minutes: minutes) }
    }
}

@main
struct SleepTimerApp: App {
    @StateObject private var model = SleepTimerModel()

    init() {
        // If another copy is already running, bring nothing up and quit this one.
        let me = NSRunningApplication.current
        let others = NSRunningApplication.runningApplications(
            withBundleIdentifier: Bundle.main.bundleIdentifier ?? "")
            .filter { $0.processIdentifier != me.processIdentifier }
        if !others.isEmpty { exit(0) }
        Theme.registerFont()
    }

    var body: some Scene {
        MenuBarExtra {
            MenuView(model: model)
        } label: {
            Image(systemName: "moon.zzz.fill")
            if model.isRunning { Text(model.shortRemaining) }
        }
        .menuBarExtraStyle(.window)
    }
}
