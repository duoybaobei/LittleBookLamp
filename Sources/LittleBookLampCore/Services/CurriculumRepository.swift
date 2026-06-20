import Foundation

public struct CurriculumRepository: Sendable {
    public enum RepositoryError: LocalizedError, Equatable {
        case missingResource(String)
        case emptyCatalog

        public var errorDescription: String? {
            switch self {
            case .missingResource(let name):
                return "找不到本地课程包：\(name)。"
            case .emptyCatalog:
                return "本地课程包里还没有课程。"
            }
        }
    }

    private let bundle: Bundle
    private let resourceName: String

    public init(bundle: Bundle = .main, resourceName: String = "kindergarten_zh") {
        self.bundle = bundle
        self.resourceName = resourceName
    }

    public func loadLessons() throws -> [StoryLesson] {
        guard let url = bundle.url(forResource: resourceName, withExtension: "json", subdirectory: "Curriculum") else {
            throw RepositoryError.missingResource(resourceName)
        }
        let data = try Data(contentsOf: url)
        let document = try Self.decode(data: data)
        guard !document.lessons.isEmpty else {
            throw RepositoryError.emptyCatalog
        }
        return document.lessons
    }

    public static func decode(data: Data) throws -> CurriculumDocument {
        let decoder = JSONDecoder()
        return try decoder.decode(CurriculumDocument.self, from: data)
    }
}

