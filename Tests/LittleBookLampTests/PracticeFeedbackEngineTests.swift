import XCTest
@testable import LittleBookLampCore

final class PracticeFeedbackEngineTests: XCTestCase {
    func testFeedbackAcceptsCloseReadingWithoutOpenEndedChat() {
        let prompt = ReadAloudPrompt(id: "p1", text: "小灯亮起来。", focusWords: ["小灯"])
        let recognition = SpeechRecognitionResult(text: "小灯亮起来", confidence: 0.8)

        let feedback = PracticeFeedbackEngine.feedback(
            target: prompt,
            recognition: recognition,
            badgeTitle: "小小朗读星"
        )

        XCTAssertTrue(feedback.accepted)
        XCTAssertEqual(feedback.badgeTitle, "小小朗读星")
        XCTAssertFalse(feedback.message.contains("聊天"))
        XCTAssertFalse(feedback.message.contains("你想问"))
        XCTAssertFalse(feedback.message.contains("随便"))
    }

    func testFeedbackAsksRetryWhenEmpty() {
        let prompt = ReadAloudPrompt(id: "p1", text: "小灯亮起来。", focusWords: ["小灯"])
        let recognition = SpeechRecognitionResult(text: "", confidence: 0)

        let feedback = PracticeFeedbackEngine.feedback(
            target: prompt,
            recognition: recognition,
            badgeTitle: "小小朗读星"
        )

        XCTAssertFalse(feedback.accepted)
        XCTAssertNil(feedback.badgeTitle)
    }
}

