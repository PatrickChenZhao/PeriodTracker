import SwiftData
import SwiftUI

struct LoggingView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PeriodRecord.startDate, order: .reverse) private var periods: [PeriodRecord]
    @Query(sort: \DailyLog.date, order: .reverse) private var logs: [DailyLog]

    @State private var selectedDate = Date()
    @State private var pendingStartDate: Date?
    @State private var dischargeColor: DischargeColor = .none
    @State private var mood: Mood = .none
    @State private var selectedPainAreas: Set<PainArea> = []
    @State private var note = ""
    @State private var selectedArticle: KnowledgeArticle?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    CalendarSelectionView(
                        selectedDate: $selectedDate,
                        periods: periods,
                        logs: logs,
                        onSelectDate: handleCalendarSelection
                    )
                    .frame(height: 360)

                    rangePrompt
                    logEditor
                }
                .padding()
            }
            .navigationTitle("日历与状态编辑")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveDailyLog()
                    }
                }
            }
            .onAppear {
                loadDailyLog(for: selectedDate)
            }
            .onChange(of: selectedDate) { _, newValue in
                loadDailyLog(for: newValue)
            }
            .sheet(item: $selectedArticle) { article in
                KnowledgeArticleDetailView(article: article)
            }
        }
    }

    private var rangePrompt: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("经期区间")
                .font(.headline)

            if let pendingStartDate {
                Text("开始日期：\(pendingStartDate.formatted(date: .abbreviated, time: .omitted))。再点一次结束日期即可保存区间。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text("点击日历中的开始日期，再点击结束日期，系统会自动生成经期区间。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Button {
                pendingStartDate = selectedDate
            } label: {
                Label("把所选日期设为开始日期", systemImage: "flag")
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .background(.pink.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
    }

    private var logEditor: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("状态记录")
                .font(.headline)

            Text(selectedDate.formatted(date: .complete, time: .omitted))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 10) {
                Text("白带颜色")
                    .font(.subheadline.weight(.semibold))

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 84), spacing: 8)], spacing: 8) {
                    ForEach(DischargeColor.allCases) { color in
                        Button {
                            dischargeColor = color
                            selectedArticle = KnowledgeBase.article(for: color)
                        } label: {
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(color.tint)
                                    .overlay {
                                        Circle()
                                            .stroke(.secondary.opacity(0.35), lineWidth: 1)
                                    }
                                    .frame(width: 14, height: 14)
                                Text(color.title)
                                    .font(.caption)
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(dischargeColor == color ? .pink : .secondary)
                    }
                }
            }

            Picker("当日心情", selection: $mood) {
                ForEach(Mood.allCases) { mood in
                    Text("\(mood.emoji) \(mood.title)").tag(mood)
                }
            }
            .pickerStyle(.segmented)

            VStack(alignment: .leading, spacing: 10) {
                Text("疼痛部位")
                    .font(.subheadline.weight(.semibold))

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 8)], spacing: 8) {
                    ForEach(PainArea.allCases) { area in
                        Toggle(area.title, isOn: painBinding(for: area))
                            .toggleStyle(.button)
                            .tint(.pink)
                    }
                }
            }

            TextField("备注", text: $note, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(2...5)
        }
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }

    private func painBinding(for area: PainArea) -> Binding<Bool> {
        Binding(
            get: { selectedPainAreas.contains(area) },
            set: { isSelected in
                if isSelected {
                    selectedPainAreas.insert(area)
                } else {
                    selectedPainAreas.remove(area)
                }
            }
        )
    }

    private func handleCalendarSelection(_ date: Date) {
        selectedDate = date

        guard let startDate = pendingStartDate else {
            pendingStartDate = date
            return
        }

        savePeriodRange(from: startDate, to: date)
        pendingStartDate = nil
    }

    private func savePeriodRange(from firstDate: Date, to secondDate: Date, calendar: Calendar = .current) {
        let start = min(calendar.startOfDay(for: firstDate), calendar.startOfDay(for: secondDate))
        let end = max(calendar.startOfDay(for: firstDate), calendar.startOfDay(for: secondDate))

        if let existing = periods.first(where: { $0.contains(start, calendar: calendar, fallbackEnd: end) || $0.contains(end, calendar: calendar, fallbackEnd: end) }) {
            existing.startDate = start
            existing.endDate = end
            existing.updatedAt = Date()
        } else {
            modelContext.insert(PeriodRecord(startDate: start, endDate: end))
        }
    }

    private func loadDailyLog(for date: Date, calendar: Calendar = .current) {
        let day = calendar.startOfDay(for: date)
        guard let log = logs.first(where: { calendar.isDate($0.date, inSameDayAs: day) }) else {
            dischargeColor = .none
            mood = .none
            selectedPainAreas = []
            note = ""
            return
        }

        dischargeColor = log.dischargeColor
        mood = log.mood
        selectedPainAreas = Set(log.painAreas)
        note = log.note
    }

    private func saveDailyLog(calendar: Calendar = .current) {
        let day = calendar.startOfDay(for: selectedDate)

        if let existing = logs.first(where: { calendar.isDate($0.date, inSameDayAs: day) }) {
            existing.dischargeColor = dischargeColor
            existing.mood = mood
            existing.painAreas = Array(selectedPainAreas)
            existing.note = note
            existing.updatedAt = Date()
        } else {
            modelContext.insert(DailyLog(
                date: day,
                dischargeColor: dischargeColor,
                mood: mood,
                painAreas: Array(selectedPainAreas),
                note: note
            ))
        }
    }
}

#Preview {
    LoggingView()
        .modelContainer(PreviewData.container)
}
