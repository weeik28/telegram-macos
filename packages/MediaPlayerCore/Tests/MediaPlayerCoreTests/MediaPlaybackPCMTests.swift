import XCTest
@testable import MediaPlayerCore

final class MediaPlaybackPCMTests: XCTestCase {
    func testStereoPCM16RequiresWholeFramesWithoutOverflow() {
        func accepts(_ samples: Int, _ bytes: Int, rate: Int = 44100, channels: Int = 2) -> Bool {
            MediaPlaybackPCM.accepts(sampleRate: rate, channels: channels, sampleCount: samples, byteCount: bytes)
        }
        XCTAssertTrue(accepts(1, 4))
        XCTAssertTrue(accepts(441, 1764))
        XCTAssertFalse(accepts(1, 4, rate: 48000))
        XCTAssertFalse(accepts(1, 4, channels: 1))
        for (samples, bytes) in [(0, 0), (-1, 4), (1, 3), (1, 5), (1, 8), (2, 4), (Int.max, 4), (Int.max / 4 + 2, 4)] {
            XCTAssertFalse(accepts(samples, bytes), "\(samples) samples, \(bytes) bytes")
        }
    }
}
