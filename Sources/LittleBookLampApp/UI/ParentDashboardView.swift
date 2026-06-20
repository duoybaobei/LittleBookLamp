import LittleBookLampCore
import SwiftData
import SwiftUI

struct ParentDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GrowthRecordEntity.date, order: .reverse) private var records: [GrowthRecordEntity]
    let profile: ChildProfileEntity

    private var todaysSummary: DailyGrowthSummary {
        let profileRecords = records.filter { $0.profileID == profile.id }
        return DailyGrowthSummary.aggregate(
            records: GrowthRecordStore.snapshots(from: profileRecords),
            on: Date()
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("家长报告")
                    .font(.largeTitle.bold())
                    .foregroundStyle(AppTheme.Colors.ink)

                TodaySummaryCard(summary: todaysSummary)
                ProfileSettingsCard(profile: profile)
                PrivacyPromiseView()
                ResetProfileButton(profile: profile)
            }
            .padding(20)
        }
        .accessibilityIdentifier("parentDashboard")
    }
}

private struct TodaySummaryCard: View {
    let summary: DailyGrowthSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("今天的成长记录", systemImage: "chart.bar.doc.horizontal.fill")
                .font(.headline)
                .foregroundStyle(AppTheme.Colors.forest)

            HStack(spacing: 12) {
                MetricTile(value: "\(summary.sentencesRead)", label: "句跟读")
                MetricTile(value: "\(summary.wordsPracticed.count)", label: "个词")
                MetricTile(value: "\(summary.badgesEarned.count)", label: "枚徽章")
            }

            if !summary.wordsPracticed.isEmpty {
                Text("练习词：\(summary.wordsPracticed.joined(separator: "、"))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if !summary.badgesEarned.isEmpty {
                Text("获得徽章：\(summary.badgesEarned.joined(separator: "、"))")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.Colors.sunlight)
            }
        }
        .lampCard()
    }
}

private struct MetricTile: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title.bold())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(AppTheme.Colors.sky.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous))
    }
}

private struct ProfileSettingsCard: View {
    let profile: ChildProfileEntity

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("当前设置", systemImage: "person.crop.circle.fill")
                .font(.headline)
                .foregroundStyle(AppTheme.Colors.sky)
            Text("孩子：\(profile.nickname)")
            Text("年龄：\(profile.ageBand.rawValue)")
            Text("每日时长：\(profile.dailyMinutes) 分钟")
            Text("主题：\(profile.theme.rawValue)")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .lampCard()
    }
}

private struct ResetProfileButton: View {
    @Environment(\.modelContext) private var modelContext
    let profile: ChildProfileEntity

    var body: some View {
        Button(role: .destructive) {
            modelContext.delete(profile)
            try? modelContext.save()
        } label: {
            Label("重新设置孩子资料", systemImage: "arrow.counterclockwise")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .accessibilityIdentifier("resetProfileButton")
    }
}

