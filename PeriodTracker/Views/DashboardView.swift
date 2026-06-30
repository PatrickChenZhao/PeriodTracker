import SwiftData
import SwiftUI

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PeriodRecord.startDate, order: .reverse) private var periods: [PeriodRecord]
    @State private var isLoggingPresented = false

    private var prediction: CyclePrediction {
        CyclePredictor.prediction(from: periods)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    StatusCard(prediction: prediction)

                    Button {
                        isLoggingPresented = true
                    } label: {
                        Label("日历与状态编辑", systemImage: "calendar.badge.plus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)

                    Toggle(isOn: quickPeriodBinding) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("今天姨妈来了 / 走了")
                                .font(.headline)
                            Text("开启表示今天开始，关闭会把当前经期结束日期设为今天。")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                    .background(.pink.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("本地隐私")
                            .font(.headline)
                        Label("所有记录仅保存在本机 SwiftData 中", systemImage: "lock")
                        Label("无账号、无 API、无网络请求", systemImage: "wifi.slash")
                        Label("健康内容仅作科普参考", systemImage: "cross.case")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .padding()
            }
            .navigationTitle("经期记录")
            .sheet(isPresented: $isLoggingPresented) {
                LoggingView()
            }
        }
    }

    private var quickPeriodBinding: Binding<Bool> {
        Binding(
            get: {
                openPeriod() != nil
            },
            set: { isOn in
                if isOn {
                    startTodayIfNeeded()
                } else {
                    endOpenPeriodToday()
                }
            }
        )
    }

    private func openPeriod() -> PeriodRecord? {
        periods.first { $0.endDate == nil }
    }

    private func startTodayIfNeeded(calendar: Calendar = .current) {
        guard openPeriod() == nil else { return }
        let today = calendar.startOfDay(for: Date())
        modelContext.insert(PeriodRecord(startDate: today))
    }

    private func endOpenPeriodToday(calendar: Calendar = .current) {
        let today = calendar.startOfDay(for: Date())
        guard let openRecord = periods.first(where: { $0.endDate == nil }) else { return }
        openRecord.endDate = max(openRecord.startDate, today)
        openRecord.updatedAt = Date()
    }
}

private struct StatusCard: View {
    let prediction: CyclePrediction

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("当前月经状态")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text(prediction.statusTitle)
                .font(.system(.largeTitle, design: .rounded, weight: .bold))

            Text(prediction.statusSubtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                InfoPill(title: "平均周期", value: "\(prediction.averageCycleLength) 天")
                InfoPill(title: "平均行经", value: "\(prediction.averagePeriodLength) 天")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.pink.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct InfoPill: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    DashboardView()
        .modelContainer(PreviewData.container)
}
