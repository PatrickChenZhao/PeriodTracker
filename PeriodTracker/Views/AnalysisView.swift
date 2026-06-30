import Charts
import SwiftData
import SwiftUI

struct AnalysisView: View {
    @Query(sort: \PeriodRecord.startDate, order: .forward) private var periods: [PeriodRecord]
    @Query(sort: \DailyLog.date, order: .forward) private var logs: [DailyLog]
    @State private var selectedPeriodID: UUID?

    private var selectedPeriod: PeriodRecord? {
        if let selectedPeriodID {
            return periods.first { $0.id == selectedPeriodID }
        }
        return periods.last
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if periods.isEmpty {
                        ContentUnavailableView(
                            "暂无统计",
                            systemImage: "chart.bar",
                            description: Text("记录至少一次经期后，这里会显示历史柱状图和状态比例。")
                        )
                    } else {
                        chart
                        periodSelector

                        if let selectedPeriod {
                            insightView(for: selectedPeriod)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("统计")
            .onAppear {
                selectedPeriodID = selectedPeriod?.id
            }
        }
    }

    private var chart: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("历史月经天数")
                .font(.headline)

            Chart(periods) { period in
                BarMark(
                    x: .value("开始日期", period.startDate, unit: .day),
                    y: .value("天数", period.dayCount())
                )
                .foregroundStyle(period.id == selectedPeriod?.id ? .pink : .pink.opacity(0.45))
            }
            .frame(height: 220)
            .chartYAxisLabel("天数")
        }
    }

    private var periodSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("选择经期")
                .font(.headline)

            ForEach(Array(periods.reversed())) { period in
                Button {
                    selectedPeriodID = period.id
                } label: {
                    HStack {
                        Text(period.startDate.formatted(date: .abbreviated, time: .omitted))
                        Spacer()
                        Text("\(period.dayCount()) 天")
                            .foregroundStyle(.secondary)
                    }
                }
                .buttonStyle(.bordered)
                .tint(period.id == selectedPeriod?.id ? .pink : .secondary)
            }
        }
    }

    private func insightView(for period: PeriodRecord) -> some View {
        let insight = PeriodStatistics.insight(for: period, logs: logs)

        return VStack(alignment: .leading, spacing: 12) {
            Text("本次记录分析")
                .font(.headline)

            HStack(spacing: 10) {
                AnalysisMetric(title: "心情", value: insight.moodText)
                AnalysisMetric(title: "白带状态", value: insight.dischargeText)
            }

            Text("状态记录：\(insight.logCount == 0 ? "无" : "\(insight.logCount) 条")")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.pink.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct AnalysisMetric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    AnalysisView()
        .modelContainer(PreviewData.container)
}
