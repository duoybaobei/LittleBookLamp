import LittleBookLampCore
import SwiftData
import SwiftUI

@main
struct LittleBookLampApp: App {
    @State private var appModel = AppModel()
    private let modelContainer: ModelContainer

    init() {
        let schema = Schema([
            ChildProfileEntity.self,
            GrowthRecordEntity.self
        ])
        let isUITestFreshStart = ProcessInfo.processInfo.arguments.contains("-UITestFreshStart")
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: isUITestFreshStart)
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Unable to create SwiftData container: \(error.localizedDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appModel)
                .modelContainer(modelContainer)
                .tint(AppTheme.Colors.forest)
        }
    }
}
