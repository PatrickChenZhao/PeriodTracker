import Foundation

struct CyclePrediction {
    let statusTitle: String
    let statusSubtitle: String
    let nextPeriodStart: Date
    let nextPeriodEnd: Date
    let averageCycleLength: Int
    let averagePeriodLength: Int
    let isColdStart: Bool
}

enum CyclePredictor {
    static let defaultCycleLength = 28
    static let defaultPeriodLength = 5

    static func prediction(
        from records: [PeriodRecord],
        today: Date = Date(),
        calendar: Calendar = .current
    ) -> CyclePrediction {
        let todayStart = calendar.startOfDay(for: today)
        let sorted = records.sorted { $0.startDate < $1.startDate }
        let isColdStart = sorted.count < 4
        let cycleLength = averageCycleLength(from: sorted, calendar: calendar) ?? defaultCycleLength
        let periodLength = averagePeriodLength(from: sorted, today: todayStart, calendar: calendar) ?? defaultPeriodLength

        if let current = sorted.last(where: { $0.contains(todayStart, calendar: calendar, fallbackEnd: todayStart) }) {
            let day = current.dayCount(calendar: calendar, fallbackEnd: todayStart)
            let nextStart = nextStartDate(after: current.startDate, today: todayStart, cycleLength: cycleLength, calendar: calendar)
            let nextEnd = calendar.date(byAdding: .day, value: periodLength - 1, to: nextStart) ?? nextStart
            return CyclePrediction(
                statusTitle: "月经第 \(day) 天",
                statusSubtitle: isColdStart ? "预测基于默认平均值，仅供参考" : "已根据本地历史记录动态修正",
                nextPeriodStart: nextStart,
                nextPeriodEnd: nextEnd,
                averageCycleLength: isColdStart ? defaultCycleLength : cycleLength,
                averagePeriodLength: isColdStart ? defaultPeriodLength : periodLength,
                isColdStart: isColdStart
            )
        }

        guard let latest = sorted.last else {
            let nextStart = calendar.date(byAdding: .day, value: defaultCycleLength, to: todayStart) ?? todayStart
            let nextEnd = calendar.date(byAdding: .day, value: defaultPeriodLength - 1, to: nextStart) ?? nextStart
            return CyclePrediction(
                statusTitle: "尚未记录经期",
                statusSubtitle: "记录一次开始日期后，本地预测会更准确",
                nextPeriodStart: nextStart,
                nextPeriodEnd: nextEnd,
                averageCycleLength: defaultCycleLength,
                averagePeriodLength: defaultPeriodLength,
                isColdStart: true
            )
        }

        let nextStart = nextStartDate(after: latest.startDate, today: todayStart, cycleLength: cycleLength, calendar: calendar)
        let nextEnd = calendar.date(byAdding: .day, value: periodLength - 1, to: nextStart) ?? nextStart
        let daysUntil = max(0, calendar.dateComponents([.day], from: todayStart, to: nextStart).day ?? 0)

        return CyclePrediction(
            statusTitle: "距离下次月经还有 \(daysUntil) 天",
            statusSubtitle: isColdStart ? "预测基于默认平均值，仅供参考" : "已根据本地历史记录动态修正",
            nextPeriodStart: nextStart,
            nextPeriodEnd: nextEnd,
            averageCycleLength: isColdStart ? defaultCycleLength : cycleLength,
            averagePeriodLength: isColdStart ? defaultPeriodLength : periodLength,
            isColdStart: isColdStart
        )
    }

    private static func averageCycleLength(from sortedRecords: [PeriodRecord], calendar: Calendar) -> Int? {
        guard sortedRecords.count >= 4 else { return nil }

        let intervals = zip(sortedRecords, sortedRecords.dropFirst()).compactMap { previous, next in
            calendar.dateComponents(
                [.day],
                from: calendar.startOfDay(for: previous.startDate),
                to: calendar.startOfDay(for: next.startDate)
            ).day
        }

        guard !intervals.isEmpty else { return nil }
        let average = Double(intervals.reduce(0, +)) / Double(intervals.count)

        // 周期长度使用所有相邻开始日期的间隔平均值，并限制在常见范围内，避免误点日期导致预测严重漂移。
        return min(45, max(18, Int(average.rounded())))
    }

    private static func averagePeriodLength(
        from sortedRecords: [PeriodRecord],
        today: Date,
        calendar: Calendar
    ) -> Int? {
        guard sortedRecords.count >= 4 else { return nil }

        let lengths = sortedRecords.map {
            $0.dayCount(calendar: calendar, fallbackEnd: today)
        }
        let average = Double(lengths.reduce(0, +)) / Double(lengths.count)

        // 行经天数按起止日期闭区间计算，例如 1 日到 5 日记为 5 天。
        return min(10, max(1, Int(average.rounded())))
    }

    private static func nextStartDate(
        after anchor: Date,
        today: Date,
        cycleLength: Int,
        calendar: Calendar
    ) -> Date {
        var candidate = calendar.startOfDay(for: anchor)

        // 使用 Calendar.current 逐周期推进，避免直接用秒数计算带来的夏令时、跨月、跨年边界误差。
        while candidate <= today {
            candidate = calendar.date(byAdding: .day, value: cycleLength, to: candidate) ?? candidate
        }

        return candidate
    }
}
