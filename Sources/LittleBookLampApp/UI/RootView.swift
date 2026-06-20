import LittleBookLampCore
import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var appModel
    @Query(sort: \ChildProfileEntity.createdAt) private var profiles: [ChildProfileEntity]

    var body: some View {
        Group {
            if let profile = profiles.first {
                MainLearningShell(profile: profile)
                    .task {
                        await appModel.prepareTodayLesson(for: profile)
                    }
            } else {
                ParentSetupView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppBackground())
    }
}

private struct AppBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                AppTheme.Colors.paper,
                Color(red: 0.90, green: 0.96, blue: 0.94),
                Color(red: 0.94, green: 0.96, blue: 1.0)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

private struct MainLearningShell: View {
    @Environment(AppModel.self) private var appModel
    let profile: ChildProfileEntity

    var body: some View {
        @Bindable var appModel = appModel

        NavigationStack {
            VStack(spacing: 0) {
                Picker("模式", selection: $appModel.mode) {
                    ForEach(AppModel.Mode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .accessibilityIdentifier("modePicker")

                if appModel.mode == .child {
                    ChildHomeView(profile: profile)
                } else {
                    ParentDashboardView(profile: profile)
                }
            }
            .navigationTitle("小书灯")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    RootView()
        .environment(AppModel())
}

