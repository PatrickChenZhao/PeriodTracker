import Foundation
import SwiftData

enum PreviewData {
    @MainActor
    static var container: ModelContainer = {
        let schema = Schema([
            PeriodRecord.self,
            DailyLog.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [configuration])
        let context = container.mainContext
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        for offset in [-84, -56, -28, 0] {
            let start = calendar.date(byAdding: .day, value: offset, to: today)!
            let end = calendar.date(byAdding: .day, value: 4, to: start)!
            context.insert(PeriodRecord(startDate: start, endDate: end))
        }

        context.insert(DailyLog(date: today, dischargeColor: .white, mood: .calm, painAreas: [.lowerAbdomen]))
        context.insert(DailyLog(date: calendar.date(byAdding: .day, value: -1, to: today)!, dischargeColor: .clear, mood: .happy))

        return container
    }()
}
