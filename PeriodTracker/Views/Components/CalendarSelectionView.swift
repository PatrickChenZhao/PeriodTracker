import SwiftUI
import UIKit

struct CalendarSelectionView: UIViewRepresentable {
    @Binding var selectedDate: Date
    let periods: [PeriodRecord]
    let logs: [DailyLog]
    let onSelectDate: (Date) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UICalendarView {
        let calendarView = UICalendarView()
        calendarView.calendar = .current
        calendarView.locale = .current
        calendarView.delegate = context.coordinator

        let selection = UICalendarSelectionSingleDate(delegate: context.coordinator)
        selection.setSelected(Calendar.current.dateComponents([.year, .month, .day], from: selectedDate), animated: false)
        calendarView.selectionBehavior = selection

        return calendarView
    }

    func updateUIView(_ uiView: UICalendarView, context: Context) {
        context.coordinator.parent = self

        if let selection = uiView.selectionBehavior as? UICalendarSelectionSingleDate {
            let components = Calendar.current.dateComponents([.year, .month, .day], from: selectedDate)
            selection.setSelected(components, animated: true)
        }

        uiView.reloadDecorations(forDateComponents: context.coordinator.decoratedDateComponents, animated: true)
    }

    final class Coordinator: NSObject, UICalendarSelectionSingleDateDelegate, UICalendarViewDelegate {
        var parent: CalendarSelectionView

        init(_ parent: CalendarSelectionView) {
            self.parent = parent
        }

        var decoratedDateComponents: [DateComponents] {
            let calendar = Calendar.current
            var dates = Set<Date>()

            for period in parent.periods {
                var current = calendar.startOfDay(for: period.startDate)
                let end = calendar.startOfDay(for: period.endDate ?? Date())

                while current <= end {
                    dates.insert(current)
                    guard let next = calendar.date(byAdding: .day, value: 1, to: current) else { break }
                    current = next
                }
            }

            for log in parent.logs {
                dates.insert(calendar.startOfDay(for: log.date))
            }

            return dates.map {
                calendar.dateComponents([.year, .month, .day], from: $0)
            }
        }

        func dateSelection(_ selection: UICalendarSelectionSingleDate, didSelectDate dateComponents: DateComponents?) {
            guard
                let dateComponents,
                let date = Calendar.current.date(from: dateComponents)
            else {
                return
            }

            parent.onSelectDate(Calendar.current.startOfDay(for: date))
        }

        func calendarView(_ calendarView: UICalendarView, decorationFor dateComponents: DateComponents) -> UICalendarView.Decoration? {
            guard let date = Calendar.current.date(from: dateComponents) else { return nil }

            let isPeriodDay = parent.periods.contains {
                $0.contains(date, calendar: .current, fallbackEnd: Date())
            }

            if isPeriodDay {
                return .default(color: .systemPink, size: .large)
            }

            let hasLog = parent.logs.contains {
                Calendar.current.isDate($0.date, inSameDayAs: date)
            }

            return hasLog ? .default(color: .systemTeal, size: .small) : nil
        }
    }
}
