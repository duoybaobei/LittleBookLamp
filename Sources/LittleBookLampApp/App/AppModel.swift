import Foundation
import LittleBookLampCore
import Observation
import SwiftData

@MainActor
@Observable
final class AppModel {
    enum Mode: String, CaseIterable, Identifiable {
        case child = "儿童"
        case parent = "家长"

        var id: String { rawValue }
    }

    var mode: Mode = .child
    var lessons: [StoryLesson] = []
    var selectedLesson: StoryLesson?
    var currentPromptIndex = 0
    var isSpeaking = false
    var isRecognizing = false
    var transcript = ""
    var feedbackMessage = "跟着故事老师，一句一句慢慢读。"
    var lastBadgeTitle: String?
    var loadErrorMessage: String?
    var speechPermissionMessage: String?

    @ObservationIgnored private let curriculumRepository: CurriculumRepository
    @ObservationIgnored private let storyGenerator: any StoryGenerating
    @ObservationIgnored private let speechSynthesizer: any SpeechSynthesisServicing
    @ObservationIgnored private let speechRecognizer: any SpeechRecognitionServicing

    init(
        curriculumRepository: CurriculumRepository = CurriculumRepository(),
        storyGenerator: (any StoryGenerating)? = nil,
        speechSynthesizer: (any SpeechSynthesisServicing)? = nil,
        speechRecognizer: (any SpeechRecognitionServicing)? = nil
    ) {
        self.curriculumRepository = curriculumRepository
        self.storyGenerator = storyGenerator ?? LocalCurriculumStoryGenerator()
        self.speechSynthesizer = speechSynthesizer ?? SystemSpeechSynthesizer()
        self.speechRecognizer = speechRecognizer ?? SystemSpeechRecognizer()
        loadLessons()
    }

    var currentPrompt: ReadAloudPrompt? {
        guard let selectedLesson, selectedLesson.readAloudPrompts.indices.contains(currentPromptIndex) else {
            return nil
        }
        return selectedLesson.readAloudPrompts[currentPromptIndex]
    }

    var promptProgressLabel: String {
        guard let selectedLesson, !selectedLesson.readAloudPrompts.isEmpty else { return "0/0" }
        return "\(currentPromptIndex + 1)/\(selectedLesson.readAloudPrompts.count)"
    }

    func loadLessons() {
        do {
            lessons = try curriculumRepository.loadLessons()
            selectedLesson = lessons.first
            loadErrorMessage = nil
        } catch {
            lessons = []
            selectedLesson = nil
            loadErrorMessage = error.localizedDescription
        }
    }

    func prepareTodayLesson(for profile: ChildProfileEntity) async {
        do {
            selectedLesson = try await storyGenerator.story(for: profile, lessons: lessons)
            currentPromptIndex = 0
            feedbackMessage = "今天的故事准备好了。"
            transcript = ""
            lastBadgeTitle = nil
        } catch {
            loadErrorMessage = error.localizedDescription
        }
    }

    func speakStory() async {
        guard let selectedLesson else { return }
        await speak(selectedLesson.storyText)
    }

    func speakCurrentPrompt() async {
        guard let currentPrompt else { return }
        await speak(currentPrompt.text)
    }

    func stopSpeaking() {
        speechSynthesizer.stop()
        isSpeaking = false
    }

    func practiceCurrentPrompt(profile: ChildProfileEntity, modelContext: ModelContext) async {
        guard let selectedLesson, let currentPrompt else { return }
        isRecognizing = true
        transcript = ""
        speechPermissionMessage = nil
        defer { isRecognizing = false }

        do {
            let result = try await speechRecognizer.recognizeOnce(localeIdentifier: "zh-CN")
            transcript = result.text
            let feedback = PracticeFeedbackEngine.feedback(
                target: currentPrompt,
                recognition: result,
                badgeTitle: selectedLesson.badgeTitle
            )
            feedbackMessage = feedback.message
            lastBadgeTitle = feedback.badgeTitle
            GrowthRecordStore.recordPractice(
                profileID: profile.id,
                lesson: selectedLesson,
                prompt: currentPrompt,
                feedback: feedback,
                modelContext: modelContext
            )
            if feedback.accepted {
                advancePrompt()
            }
        } catch {
            feedbackMessage = "我们先休息一下，稍后再试。"
            speechPermissionMessage = error.localizedDescription
        }
    }

    func stopRecognition() {
        speechRecognizer.stop()
        isRecognizing = false
    }

    private func speak(_ text: String) async {
        stopSpeaking()
        isSpeaking = true
        defer { isSpeaking = false }

        do {
            try await speechSynthesizer.speak(text, localeIdentifier: "zh-CN")
        } catch {
            feedbackMessage = "朗读暂时不可用，请稍后再试。"
        }
    }

    private func advancePrompt() {
        guard let selectedLesson else { return }
        if currentPromptIndex < selectedLesson.readAloudPrompts.count - 1 {
            currentPromptIndex += 1
        }
    }
}
