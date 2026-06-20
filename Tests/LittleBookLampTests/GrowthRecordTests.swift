import XCTest
@testable import LittleBookLampCore

final class GrowthRecordTests: XCTestCase {
    func testDailySummaryAggregatesByDate() {
        let calendar = Calendar(identifier: .gregorian)
        let today = Date(timeIntervalSince1970: 1_800_000_000)
        let yesterday = today.addingTimeInterval(-86_400)
        let records = [
            GrowthRecordSnapshot(date: today, sentencesRead: 1, wordsPracticed: ["小灯"], badgesEarned: ["星星"]),
            GrowthRecordSnapshot(date: today.addingTimeInterval(120), sentencesRead: 2, wordsPracticed: ["小书", "小灯"], badgesEarned: ["星星", "阅读"]),
            GrowthRecordSnapshot(date: yesterday, sentencesRead: 8, wordsPracticed: ["昨天"], badgesEarned: ["旧徽章"])
        ]

        let summary = DailyGrowthSummary.aggregate(records: records, on: today, calendar: calendar)

        XCTAssertEqual(summary.sentencesRead, 3)
        XCTAssertEqual(summary.wordsPracticed, ["小书", "小灯"])
        XCTAssertEqual(summary.badgesEarned, ["星星", "阅读"])
    }
}

