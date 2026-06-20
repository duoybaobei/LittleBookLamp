import Foundation
import SwiftData

public enum LearningTheme: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case pictureBooks = "绘本陪读"
    case literacy = "识字启蒙"
    case numbers = "数字颜色形状"
    case english = "英语单词"

    public var id: String { rawValue }
}

public enum AgeBand: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case kindergartenSmall = "幼儿园小班"
    case kindergartenMiddle = "幼儿园中班"
    case kindergartenLarge = "幼儿园大班"

    public var id: String { rawValue }
}

public struct StoryLesson: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let ageBand: AgeBand
    public let theme: LearningTheme
    public let summary: String
    public let storyText: String
    public let readAloudPrompts: [ReadAloudPrompt]
    public let vocabulary: [String]
    public let badgeTitle: String

    public init(
        id: String,
        title: String,
        ageBand: AgeBand,
        theme: LearningTheme,
        summary: String,
        storyText: String,
        readAloudPrompts: [ReadAloudPrompt],
        vocabulary: [String],
        badgeTitle: String
    ) {
        self.id = id
        self.title = title
        self.ageBand = ageBand
        self.theme = theme
        self.summary = summary
        self.storyText = storyText
        self.readAloudPrompts = readAloudPrompts
        self.vocabulary = vocabulary
        self.badgeTitle = badgeTitle
    }
}

public struct ReadAloudPrompt: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let text: String
    public let focusWords: [String]

    public init(id: String, text: String, focusWords: [String]) {
        self.id = id
        self.text = text
        self.focusWords = focusWords
    }
}

public struct CurriculumDocument: Codable, Hashable, Sendable {
    public let version: Int
    public let lessons: [StoryLesson]

    public init(version: Int, lessons: [StoryLesson]) {
        self.version = version
        self.lessons = lessons
    }
}

public struct PracticeFeedback: Equatable, Sendable {
    public let message: String
    public let accepted: Bool
    public let badgeTitle: String?

    public init(message: String, accepted: Bool, badgeTitle: String?) {
        self.message = message
        self.accepted = accepted
        self.badgeTitle = badgeTitle
    }
}

public struct SpeechRecognitionResult: Equatable, Sendable {
    public let text: String
    public let confidence: Float

    public init(text: String, confidence: Float) {
        self.text = text
        self.confidence = confidence
    }
}

public enum LocalSpeechError: LocalizedError, Equatable {
    case unavailable
    case permissionDenied
    case noSpeechDetected

    public var errorDescription: String? {
        switch self {
        case .unavailable:
            return "本机语音识别暂不可用。"
        case .permissionDenied:
            return "请在系统设置中允许麦克风和语音识别权限。"
        case .noSpeechDetected:
            return "没有听清楚，可以再试一次。"
        }
    }
}

@Model
public final class ChildProfileEntity {
    @Attribute(.unique) public var id: String
    public var nickname: String
    public var ageBandRawValue: String
    public var dailyMinutes: Int
    public var themeRawValue: String
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: String = UUID().uuidString,
        nickname: String,
        ageBand: AgeBand,
        dailyMinutes: Int,
        theme: LearningTheme,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.nickname = nickname
        self.ageBandRawValue = ageBand.rawValue
        self.dailyMinutes = dailyMinutes
        self.themeRawValue = theme.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    public var ageBand: AgeBand {
        get { AgeBand(rawValue: ageBandRawValue) ?? .kindergartenSmall }
        set {
            ageBandRawValue = newValue.rawValue
            updatedAt = Date()
        }
    }

    public var theme: LearningTheme {
        get { LearningTheme(rawValue: themeRawValue) ?? .pictureBooks }
        set {
            themeRawValue = newValue.rawValue
            updatedAt = Date()
        }
    }
}

@Model
public final class GrowthRecordEntity {
    public var id: String
    public var profileID: String
    public var lessonID: String
    public var lessonTitle: String
    public var date: Date
    public var sentencesRead: Int
    public var wordsPracticed: [String]
    public var badgesEarned: [String]

    public init(
        id: String = UUID().uuidString,
        profileID: String,
        lessonID: String,
        lessonTitle: String,
        date: Date = Date(),
        sentencesRead: Int,
        wordsPracticed: [String],
        badgesEarned: [String]
    ) {
        self.id = id
        self.profileID = profileID
        self.lessonID = lessonID
        self.lessonTitle = lessonTitle
        self.date = date
        self.sentencesRead = sentencesRead
        self.wordsPracticed = wordsPracticed
        self.badgesEarned = badgesEarned
    }
}

public struct DailyGrowthSummary: Equatable, Sendable {
    public let date: Date
    public let sentencesRead: Int
    public let wordsPracticed: [String]
    public let badgesEarned: [String]

    public init(date: Date, sentencesRead: Int, wordsPracticed: [String], badgesEarned: [String]) {
        self.date = date
        self.sentencesRead = sentencesRead
        self.wordsPracticed = wordsPracticed
        self.badgesEarned = badgesEarned
    }

    public static func aggregate(records: [GrowthRecordSnapshot], on date: Date, calendar: Calendar = .current) -> DailyGrowthSummary {
        let todaysRecords = records.filter { calendar.isDate($0.date, inSameDayAs: date) }
        let words = Array(Set(todaysRecords.flatMap(\.wordsPracticed))).sorted()
        let badges = Array(Set(todaysRecords.flatMap(\.badgesEarned))).sorted()
        let sentenceCount = todaysRecords.map(\.sentencesRead).reduce(0, +)
        return DailyGrowthSummary(
            date: date,
            sentencesRead: sentenceCount,
            wordsPracticed: words,
            badgesEarned: badges
        )
    }
}

public struct GrowthRecordSnapshot: Equatable, Sendable {
    public let date: Date
    public let sentencesRead: Int
    public let wordsPracticed: [String]
    public let badgesEarned: [String]

    public init(date: Date, sentencesRead: Int, wordsPracticed: [String], badgesEarned: [String]) {
        self.date = date
        self.sentencesRead = sentencesRead
        self.wordsPracticed = wordsPracticed
        self.badgesEarned = badgesEarned
    }
}
