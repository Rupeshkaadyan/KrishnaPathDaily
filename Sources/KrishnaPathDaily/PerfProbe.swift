import Foundation

/// Tiny timing probe used to *verify* smoothness claims instead of asserting them.
/// Prints elapsed milliseconds in DEBUG; free in release.
@MainActor
enum PerfProbe {
    private static var marks: [String: CFAbsoluteTime] = [:]

    /// Start (or restart) a named timer.
    static func mark(_ name: String) {
        marks[name] = CFAbsoluteTimeGetCurrent()
        #if DEBUG
        print("⏱ mark \(name)")
        #endif
    }

    /// Milliseconds since `mark(name)`. Prints in DEBUG.
    @discardableResult
    static func since(_ name: String, _ label: String? = nil) -> Double {
        guard let start = marks[name] else { return 0 }
        let ms = (CFAbsoluteTimeGetCurrent() - start) * 1000
        #if DEBUG
        print(String(format: "⏱ %@ — %.1f ms", label ?? name, ms))
        #endif
        return ms
    }
}
