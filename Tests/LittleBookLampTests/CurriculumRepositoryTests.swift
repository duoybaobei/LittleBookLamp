import XCTest
@testable import LittleBookLampCore

final class CurriculumRepositoryTests: XCTestCase {
    func testCurriculumJSONDecodes() throws {
        let json = """
        {
          "version": 1,
          "lessons": [
            {
              "id": "lesson-1",
              "title": "小灯",
              "ageBand": "幼儿园小班",
              "theme": "绘本陪读",
              "summary": "短故事",
              "storyText": "小灯亮起来。",
              "readAloudPrompts": [
                { "id": "p1", "text": "小灯亮起来。", "focusWords": ["小灯"] }
              ],
              "vocabulary": ["小灯"],
              "badgeTitle": "小小朗读星"
            }
          ]
        }
        """

        let document = try CurriculumRepository.decode(data: Data(json.utf8))
        XCTAssertEqual(document.version, 1)
        XCTAssertEqual(document.lessons.first?.title, "小灯")
        XCTAssertEqual(document.lessons.first?.readAloudPrompts.first?.focusWords, ["小灯"])
    }
}

