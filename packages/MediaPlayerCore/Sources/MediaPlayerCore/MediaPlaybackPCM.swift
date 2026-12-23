enum MediaPlaybackPCM {
    static let sampleRate = 44_100
    static let channels = 2
    static let bytesPerFrame = channels * MemoryLayout<Int16>.size

    static func accepts(sampleRate: Int, channels: Int, sampleCount: Int, byteCount: Int) -> Bool {
        sampleRate == Self.sampleRate && channels == Self.channels && sampleCount > 0
            && byteCount.isMultiple(of: bytesPerFrame) && byteCount / bytesPerFrame == sampleCount
    }
}
