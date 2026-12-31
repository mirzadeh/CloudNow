import Darwin
import Foundation

/// The A10X supports HEVC Main and Main10 up to 2160p60. Keep its stream
/// requests within that envelope, including settings restored from other devices.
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

    var isFirstGeneration4K: Bool {
        model == "AppleTV6,2"
    }

    var codecs: [VideoCodec] {
        VideoCodec.allCases.filter { !isFirstGeneration4K || $0 != .av1 }
    }

    func supportsResolution(_ resolution: String) -> Bool {
        guard isFirstGeneration4K else { return true }
        let dimensions = resolution.split(separator: "x", omittingEmptySubsequences: false)
        guard dimensions.count == 2, let width = Int(dimensions[0]), let height = Int(dimensions[1]) else {
            return false
        }
        return (1 ... 3840).contains(width) && (1 ... 2160).contains(height)
    }

    func maximumFrameRate(display: Int) -> Int {
        isFirstGeneration4K ? min(display, 60) : display
    }

    func apply(to settings: inout StreamSettings) {
        guard isFirstGeneration4K else { return }
        if !supportsResolution(settings.resolution) {
            settings.resolution = "1920x1080"
        }
        settings.fps = maximumFrameRate(display: settings.fps)
        if settings.codec == .av1 {
            settings.codec = .automatic
        }
        settings.chromaFormat = .yuv420
    }
}
