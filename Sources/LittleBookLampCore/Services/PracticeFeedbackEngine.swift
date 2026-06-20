import Foundation

public enum PracticeFeedbackEngine {
    private static let encouragements = [
        "读得很认真，声音也很清楚。",
        "太棒了，这一句完成啦。",
        "很好，我们继续点亮下一句。",
        "你把重点词读出来了，真不错。"
    ]

    public static func feedback(
        target: ReadAloudPrompt,
        recognition: SpeechRecognitionResult,
        badgeTitle: String
    ) -> PracticeFeedback {
        let spoken = normalize(recognition.text)
        let expected = normalize(target.text)

        guard !spoken.isEmpty else {
            return PracticeFeedback(message: "没有听清楚，我们慢慢再试一次。", accepted: false, badgeTitle: nil)
        }

        let accepted = overlapScore(expected: expected, spoken: spoken) >= 0.45 || recognition.confidence >= 0.35
        if accepted {
            let index = abs(spoken.hashValue) % encouragements.count
            return PracticeFeedback(
                message: encouragements[index],
                accepted: true,
                badgeTitle: badgeTitle
            )
        }

        return PracticeFeedback(
            message: "已经很接近啦，跟着故事老师再读一遍。",
            accepted: false,
            badgeTitle: nil
        )
    }

    public static func normalize(_ text: String) -> String {
        text
            .lowercased()
            .filter { character in
                character.isLetter || character.isNumber || character.isWhitespace
            }
            .replacingOccurrences(of: "\\s+", with: "", options: .regularExpression)
    }

    private static func overlapScore(expected: String, spoken: String) -> Double {
        guard !expected.isEmpty, !spoken.isEmpty else { return 0 }
        let expectedCharacters = Set(expected)
        let spokenCharacters = Set(spoken)
        let shared = expectedCharacters.intersection(spokenCharacters)
        return Double(shared.count) / Double(expectedCharacters.count)
    }
}

