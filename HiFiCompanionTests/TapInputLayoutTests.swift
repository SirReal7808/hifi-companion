import XCTest
@testable import HiFiCompanion

final class TapInputLayoutTests: XCTestCase {
    func testPlainDACReadsFirstBuffer() {
        XCTAssertEqual(TapInputLayout.tapBufferStart(inputBufferCount: 1, tapBufferCount: 1), 0)
    }

    func testInterfaceInputsComeBeforeTap() {
        // Audient EVO8: one 6-channel input stream, then the interleaved tap.
        XCTAssertEqual(TapInputLayout.tapBufferStart(inputBufferCount: 2, tapBufferCount: 1), 1)
    }

    func testNonInterleavedTapTakesTheLastBuffers() {
        let tapBuffers = TapInputLayout.tapBufferCount(interleaved: false, channels: 2)
        XCTAssertEqual(tapBuffers, 2)
        XCTAssertEqual(TapInputLayout.tapBufferStart(inputBufferCount: 3, tapBufferCount: tapBuffers), 1)
    }

    func testInterleavedTapIsOneBuffer() {
        XCTAssertEqual(TapInputLayout.tapBufferCount(interleaved: true, channels: 6), 1)
    }

    func testNoFullTapInCycle() {
        XCTAssertNil(TapInputLayout.tapBufferStart(inputBufferCount: 0, tapBufferCount: 1))
        XCTAssertNil(TapInputLayout.tapBufferStart(inputBufferCount: 1, tapBufferCount: 2))
    }
}
