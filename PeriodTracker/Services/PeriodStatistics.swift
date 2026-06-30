import Foundation

struct PeriodInsight {
    let moodText: String
    let dischargeText: String
    let logCount: Int
}

enum PeriodStatistics {
    static func insight(
        for period: PeriodRecord,
        logs: [DailyLog],
        calendar: Calendar = .current
    ) -> PeriodInsight {
        let matchedLogs = logsInPeriod(period, logs: logs, calendar: calendar)
        let moods = matchedLogs.map(\.mood).filter { $0 != .none }
        let dischargeColors = matchedLogs.map(\.dischargeColor).filter { $0 != .none }

        let moodText: String
        if moods.isEmpty {
            moodText = "无"
        } else {
            let positiveCount = moods.filter(\.isPositive).count
            let percentage = Int((Double(positiveCount) / Double(moods.count) * 100).rounded())
            moodText = "好心情 \(percentage)%"
        }

        let dischargeText: String
        if dischargeColors.isEmpty {
            dischargeText = "无"
        } else {
            let normalCount = dischargeColors.filter(\.isUsuallyNormal).count
            let percentage = Int((Double(normalCount) / Double(dischargeColors.count) * 100).rounded())
            dischargeText = "通常正常 \(percentage)%"
        }

        return PeriodInsight(
            moodText: moodText,
            dischargeText: dischargeText,
            logCount: matchedLogs.count
        )
    }

    static func logsInPeriod(
        _ period: PeriodRecord,
        logs: [DailyLog],
        calendar: Calendar = .current
    ) -> [DailyLog] {
        let start = calendar.startOfDay(for: period.startDate)
        let end = calendar.startOfDay(for: period.endDate ?? Date())

        return logs.filter { log in
            let date = calendar.startOfDay(for: log.date)
            return date >= start && date <= end
        }
    }
}
