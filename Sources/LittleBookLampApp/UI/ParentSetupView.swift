import LittleBookLampCore
import SwiftData
import SwiftUI

struct ParentSetupView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var nickname = "宝贝"
    @State private var ageBand: AgeBand = .kindergartenSmall
    @State private var dailyMinutes = 15
    @State private var theme: LearningTheme = .pictureBooks

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    setupHeader

                    VStack(alignment: .leading, spacing: 16) {
                        Text("孩子昵称")
                            .font(.headline)
                        TextField("宝贝", text: $nickname)
                            .textInputAutocapitalization(.never)
                            .textFieldStyle(.roundedBorder)
                            .accessibilityIdentifier("nicknameField")

                        Text("年龄阶段")
                            .font(.headline)
                        Picker("年龄阶段", selection: $ageBand) {
                            ForEach(AgeBand.allCases) { band in
                                Text(band.rawValue).tag(band)
                            }
                        }
                        .pickerStyle(.segmented)

                        Text("每日时长")
                            .font(.headline)
                        Stepper("\(dailyMinutes) 分钟", value: $dailyMinutes, in: 5...40, step: 5)
                            .accessibilityIdentifier("dailyMinutesStepper")

                        Text("学习主题")
                            .font(.headline)
                        Picker("学习主题", selection: $theme) {
                            ForEach(LearningTheme.allCases) { theme in
                                Text(theme.rawValue).tag(theme)
                            }
                        }
                        .pickerStyle(.inline)
                    }
                    .lampCard()

                    Button {
                        saveProfile()
                    } label: {
                        Label("开始今天的陪读", systemImage: "lamp.desk.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("saveProfileButton")

                    PrivacyPromiseView()
                }
                .padding(20)
            }
            .navigationTitle("家长设置")
        }
    }

    private var setupHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("给孩子准备一盏小书灯")
                .font(.largeTitle.bold())
                .foregroundStyle(AppTheme.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text("先设置年龄、时长和主题。孩子进入后只看到故事、朗读和跟读。")
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }

    private func saveProfile() {
        let trimmed = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        let profile = ChildProfileEntity(
            nickname: trimmed.isEmpty ? "宝贝" : trimmed,
            ageBand: ageBand,
            dailyMinutes: dailyMinutes,
            theme: theme
        )
        modelContext.insert(profile)
        try? modelContext.save()
    }
}

struct PrivacyPromiseView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("默认本地保存", systemImage: "lock.shield.fill")
            Label("没有广告和第三方统计", systemImage: "hand.raised.fill")
            Label("儿童模式没有网页跳转", systemImage: "safari.fill")
            Label("语音和文本不上传", systemImage: "waveform.badge.magnifyingglass")
        }
        .font(.subheadline)
        .foregroundStyle(AppTheme.Colors.ink)
        .lampCard()
        .accessibilityIdentifier("privacyPromise")
    }
}

