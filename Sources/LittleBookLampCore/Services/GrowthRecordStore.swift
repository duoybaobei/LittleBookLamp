import Foundation
import SwiftData

public enum GrowthRecordStore {
    public static func recordPractice(
        profileID: String,
        lesson: StoryLesson,
        prompt: ReadAloudPrompt,
        feedback: PracticeFeedback,
        modelContext: ModelContext,
        date: Date = Date()
    ) {
        guard feedback.accepted else { return }

        let record = GrowthRecordEntity(
            profileID: profileID,
            lessonID: lesson.id,
            lessonTitle: lesson.title,
            date: date,
            sentencesRead: 1,
            wordsPracticed: prompt.focusWords,
            badgesEarned: feedback.badgeTitle.map { [$0] } ?? []
        )
        modelContext.insert(record)
        try? modelContext.save()
    }

    public static func snapshots(from records: [GrowthRecordEntity]) -> [GrowthRecordSnapshot] {
        records.map {
            GrowthRecordSnapshot(
                date: $0.date,
                sentencesRead: $0.sentencesRead,
                wordsPracticed: $0.wordsPracticed,
                badgesEarned: $0.badgesEarned
            )
        }
    }
}

