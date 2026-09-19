import Foundation
import os

/// Tiny timing probe used to *verify* smoothness claims instead of asserting them.
/// Prints elapsed milliseconds in DEBUG; free in release.
/// Emits os_log (not just stdout) so measurements survive into `log show` —
/// automated runs capture evidence, not anecdotes.
@MainActor
enum PerfProbe {
    private static var marks: [String: CFAbsoluteTime] = [:]
    private static let logger = Logger(subsystem: "com.krishnapathensemble.krishnapathendaily",
                                       category: "perf")

    /// Start (or restart) a named timer.
    static func mark(_ name: String) {
        marks[name] = CFAbsoluteTimeGetCurrent()
        #if DEBUG
        print("⏱ mark \(name)")
        record("mark \(name)")
        #endif
    }

    #if DEBUG
    /// File channel: `log stream`/`log show` proved unreliable for this app on
    /// the simulator, but the app's own tmp container is always readable via
    /// `simctl get_app_container`. Every mark and measurement lands here.
    private static func record(_ line: String) {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("perfprobe.txt")
        let stamped = "\(String(format: "%.1f", (CFAbsoluteTimeGetCurrent() - processStart) * 1000)) ms  \(line)\n"
        if let handle = FileHandle(forWritingAtPath: url.path) {
            handle.seekToEndOfFile()
            handle.write(stamped.data(using: .utf8)!)
            handle.closeFile()
        } else {
            try? stamped.write(to: url, atomically: true, encoding: .utf8)
        }
    }

    private static let processStart = CFAbsoluteTimeGetCurrent()
    #endif

    /// Milliseconds since `mark(name)`. Prints in DEBUG.
    @discardableResult
    static func since(_ name: String, _ label: String? = nil) -> Double {
        guard let start = marks[name] else { return 0 }
        let ms = (CFAbsoluteTimeGetCurrent() - start) * 1000
        #if DEBUG
        print(String(format: "⏱ %@ — %.1f ms", label ?? name, ms))
        // .notice, not .debug — debug-level messages are memory-only and never
        // reach `log show`, so automated runs would see nothing.
        logger.notice("⏱ \(label ?? name, privacy: .public) — \(String(format: "%.1f", ms), privacy: .public) ms")
        record(String(format: "%@ — %.1f ms", label ?? name, ms))
        #endif
        return ms
    }
}
