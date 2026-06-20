import SwiftData
import XCTest
@testable import LittleBookLampCore

final class ProfilePersistenceTests: XCTestCase {
    func testChildProfileCanPersistInMemory() throws {
        let schema = Schema([ChildProfileEntity.self, GrowthRecordEntity.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let context = ModelContext(container)

        let profile = ChildProfileEntity(
            nickname: "豆豆",
            ageBand: .kindergartenSmall,
            dailyMinutes: 15,
            theme: .pictureBooks
        )
        context.insert(profile)
        try context.save()

        let descriptor = FetchDescriptor<ChildProfileEntity>()
        let profiles = try context.fetch(descriptor)

        XCTAssertEqual(profiles.count, 1)
        XCTAssertEqual(profiles.first?.nickname, "豆豆")
        XCTAssertEqual(profiles.first?.dailyMinutes, 15)
        XCTAssertEqual(profiles.first?.theme, .pictureBooks)
    }
}

