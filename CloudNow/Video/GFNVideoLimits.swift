import Darwin
import Foundation

/// The A10X supports HEVC Main and Main10 up to 2160p.
nonisolated struct GFNVideoLimits: Sendable {
    static let current: Self = {
        var info = utsname()
        guard uname(&info) == 0 else { return Self(model: "") }
        let model = withUnsafeBytes(of: &info.machine) { bytes in
            String(bytes: bytes.prefix { $0 != 0 }, encoding: .utf8) ?? ""
        }
        return Self(model: model)
    }()

    let model: String

    private var isFirstGeneration4K: Bool {
        model == "AppleTV6,2"
    }

    var defaultChromaFormat: ChromaFormat {
        isFirstGeneration4K ? .yuv420 : .yuv444
    }

    func supportsResolution(_ resolution: String) -> Bool {
        guard isFirstGeneration4K else { return true }
        let dimensions = resolution.split(separator: "x", omittingEmptySubsequences: false)
        guard dimensions.count == 2, let width = Int(dimensions[0]), let height = Int(dimensions[1]) else {
            return false
        }
        return (1 ... 3840).contains(width) && (1 ... 2160).contains(height)
    }

    func normalizedResolution(_ resolution: String) -> String {
        supportsResolution(resolution) ? resolution : "1920x1080"
    }
}
