import SwiftData
import SwiftUI

@main
struct PeriodTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(Self.modelContainer)
    }

    private static var modelContainer: ModelContainer = {
        let schema = Schema([
            PeriodRecord.self,
            DailyLog.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Unable to create local SwiftData container: \(error)")
        }
    }()
}
