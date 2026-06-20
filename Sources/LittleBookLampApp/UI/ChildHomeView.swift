import LittleBookLampCore
import SwiftData
import SwiftUI

struct ChildHomeView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.modelContext) private var modelContext
    let profile: ChildProfileEntity

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ChildGreeting(profile: profile)

                if let error = appModel.loadErrorMessage {
                    ErrorMessageView(message: error)
                } else if let lesson = appModel.selectedLesson {
                    TodayStoryView(lesson: lesson)
                    FollowReadingView(profile: profile)
                    VocabularyStrip(words: lesson.vocabulary)
                } else {
                    ProgressView("正在准备今天的故事")
                        .frame(maxWidth: .infinity)
                        .padding(.top, 80)
                }
            }
            .padding(20)
        }
        .accessibilityIdentifier("childHome")
    }
}

private struct ChildGreeting: View {
    let profile: ChildProfileEntity

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(profile.nickname)，今天一起读故事")
                .font(.title.bold())
                .foregroundStyle(AppTheme.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text("\(profile.ageBand.rawValue) · 每天 \(profile.dailyMinutes) 分钟 · \(profile.theme.rawValue)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

private struct TodayStoryView: View {
    @Environment(AppModel.self) private var appModel
    let lesson: StoryLesson

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("今日故事")
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.Colors.forest)
                    Text(lesson.title)
                        .font(.title2.bold())
                        .foregroundStyle(AppTheme.Colors.ink)
                    Text(lesson.summary)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "book.pages.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(AppTheme.Colors.sunlight)
            }

            Text(lesson.storyText)
                .font(.title3)
                .lineSpacing(8)
                .foregroundStyle(AppTheme.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 12) {
                Button {
                    Task { await appModel.speakStory() }
                } label: {
                    Label(appModel.isSpeaking ? "朗读中" : "听故事", systemImage: "speaker.wave.2.fill")
                }
                .buttonStyle(.borderedProminent)
                .disabled(appModel.isSpeaking)
                .accessibilityIdentifier("speakStoryButton")

                Button {
                    appModel.stopSpeaking()
                } label: {
                    Image(systemName: "stop.fill")
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.bordered)
                .disabled(!appModel.isSpeaking)
                .accessibilityLabel("停止朗读")
            }
        }
        .lampCard()
        .accessibilityIdentifier("todayStory")
    }
}

private struct FollowReadingView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.modelContext) private var modelContext
    let profile: ChildProfileEntity

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("跟读练习", systemImage: "mic.circle.fill")
                    .font(.headline)
                    .foregroundStyle(AppTheme.Colors.sky)
                Spacer()
                Text(appModel.promptProgressLabel)
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(AppTheme.Colors.sky.opacity(0.14))
                    .clipShape(Capsule())
            }

            if let prompt = appModel.currentPrompt {
                Text(prompt.text)
                    .font(.title2.bold())
                    .foregroundStyle(AppTheme.Colors.ink)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 12) {
                    Button {
                        Task { await appModel.speakCurrentPrompt() }
                    } label: {
                        Label("先听一句", systemImage: "ear.fill")
                    }
                    .buttonStyle(.bordered)

                    Button {
                        Task {
                            await appModel.practiceCurrentPrompt(profile: profile, modelContext: modelContext)
                        }
                    } label: {
                        Label(appModel.isRecognizing ? "听你读" : "我来读", systemImage: "mic.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(appModel.isRecognizing)
                    .accessibilityIdentifier("practiceButton")
                }
            }

            FeedbackBubble()
        }
        .lampCard()
        .accessibilityIdentifier("followReading")
    }
}

private struct FeedbackBubble: View {
    @Environment(AppModel.self) private var appModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(appModel.feedbackMessage)
                .font(.body.bold())
                .foregroundStyle(AppTheme.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)

            if !appModel.transcript.isEmpty {
                Text("我听到：\(appModel.transcript)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if let badge = appModel.lastBadgeTitle {
                Label(badge, systemImage: "star.circle.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.Colors.sunlight)
            }

            if let permission = appModel.speechPermissionMessage {
                Text(permission)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.Colors.coral)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.Colors.sunlight.opacity(0.16))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous))
    }
}

private struct VocabularyStrip: View {
    let words: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("今天练这些词", systemImage: "character.book.closed.fill")
                .font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 10)], spacing: 10) {
                ForEach(words, id: \.self) { word in
                    Text(word)
                        .font(.body.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(AppTheme.Colors.forest.opacity(0.10))
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous))
                }
            }
        }
        .lampCard()
    }
}

private struct ErrorMessageView: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(.body)
            .foregroundStyle(AppTheme.Colors.coral)
            .lampCard()
    }
}

