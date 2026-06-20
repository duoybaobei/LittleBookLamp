import Foundation

@MainActor
public protocol SpeechSynthesisServicing: AnyObject {
    func speak(_ text: String, localeIdentifier: String) async throws
    func stop()
}

@MainActor
public protocol SpeechRecognitionServicing: AnyObject {
    func recognizeOnce(localeIdentifier: String) async throws -> SpeechRecognitionResult
    func stop()
}

public protocol StoryGenerating: Sendable {
    func story(for profile: ChildProfileEntity, lessons: [StoryLesson]) async throws -> StoryLesson
}

public struct LocalCurriculumStoryGenerator: StoryGenerating {
    public init() {}

    public func story(for profile: ChildProfileEntity, lessons: [StoryLesson]) async throws -> StoryLesson {
        if let matched = lessons.first(where: { $0.ageBand == profile.ageBand && $0.theme == profile.theme }) {
            return matched
        }
        if let fallback = lessons.first {
            return fallback
        }
        throw CurriculumRepository.RepositoryError.emptyCatalog
    }
}

public struct LocalModelStoryGeneratorPlaceholder: StoryGenerating {
    public init() {}

    public func story(for profile: ChildProfileEntity, lessons: [StoryLesson]) async throws -> StoryLesson {
        try await LocalCurriculumStoryGenerator().story(for: profile, lessons: lessons)
    }
}
