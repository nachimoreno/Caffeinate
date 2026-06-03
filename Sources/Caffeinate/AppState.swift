import Foundation
import AppKit

@MainActor
final class AppState: ObservableObject {
    @Published var isActive = false
    @Published var remainingSeconds: Int = 0
    @Published var isIndefinite = false

    private var process: Process?
    private var timer: Timer?

    var menuBarText: String? {
        guard isActive, !isIndefinite, remainingSeconds > 0 else { return nil }
        let h = remainingSeconds / 3600
        let m = (remainingSeconds % 3600) / 60
        if h > 0 { return "\(h)h\(m > 0 ? "\(m)m" : "")" }
        return "\(m)m"
    }

    var formattedRemaining: String {
        let h = remainingSeconds / 3600
        let m = (remainingSeconds % 3600) / 60
        let s = remainingSeconds % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        return String(format: "%02d:%02d", m, s)
    }

    func start(hours: Int, minutes: Int, indefinite: Bool, keepDisplay: Bool) {
        stop()

        var args = ["-i"]
        if keepDisplay { args.append("-d") }

        if indefinite {
            isIndefinite = true
        } else {
            let total = hours * 3600 + minutes * 60
            guard total > 0 else { return }
            args += ["-t", "\(total)"]
            remainingSeconds = total
            isIndefinite = false

            let t = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    if self.remainingSeconds > 0 {
                        self.remainingSeconds -= 1
                    } else {
                        self.stop()
                    }
                }
            }
            timer = t
        }

        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        proc.arguments = args
        proc.terminationHandler = { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isActive = false
                self.timer?.invalidate()
                self.timer = nil
                self.isIndefinite = false
            }
        }

        do {
            try proc.run()
            process = proc
            isActive = true
        } catch {
            timer?.invalidate()
            timer = nil
        }
    }

    func stop() {
        process?.terminate()
        process = nil
        timer?.invalidate()
        timer = nil
        isActive = false
        remainingSeconds = 0
        isIndefinite = false
    }

    func quit() {
        stop()
        NSApplication.shared.terminate(nil)
    }
}
