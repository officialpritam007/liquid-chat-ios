import XCTest
@testable import LiquidChat
final class LiquidChatTests: XCTestCase {
    func testErrorMessagesAreUserFacing() {
        XCTAssertFalse(AppError.notConfigured.localizedDescription.isEmpty)
        XCTAssertEqual(AppError.server("nope").localizedDescription, "nope")
    }
    func testMessageDecoding() throws {
        let json = #"{"id":"11111111-1111-1111-1111-111111111111","conversation_id":"22222222-2222-2222-2222-222222222222","sender_id":"33333333-3333-3333-3333-333333333333","body":"hi"}"#
        let msg = try JSONDecoder().decode(Message.self, from: Data(json.utf8))
        XCTAssertEqual(msg.body, "hi")
    }
}
