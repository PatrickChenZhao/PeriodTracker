import Foundation
import SwiftData
import SwiftUI

@Model
final class PeriodRecord {
    @Attribute(.unique) var id: UUID
    var startDate: Date
    var endDate: Date?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        startDate: Date,
        endDate: Date? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        let calendar = Calendar.current
        self.id = id
        self.startDate = calendar.startOfDay(for: startDate)
        self.endDate = endDate.map { calendar.startOfDay(for: $0) }
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    func dayCount(calendar: Calendar = .current, fallbackEnd: Date = Date()) -> Int {
        let start = calendar.startOfDay(for: startDate)
        let end = calendar.startOfDay(for: endDate ?? fallbackEnd)
        let days = calendar.dateComponents([.day], from: start, to: end).day ?? 0
        return max(1, days + 1)
    }

    func contains(_ date: Date, calendar: Calendar = .current, fallbackEnd: Date = Date()) -> Bool {
        let target = calendar.startOfDay(for: date)
        let start = calendar.startOfDay(for: startDate)
        let end = calendar.startOfDay(for: endDate ?? fallbackEnd)
        return target >= start && target <= end
    }
}

@Model
final class DailyLog {
    @Attribute(.unique) var id: UUID
    var date: Date
    var dischargeColorRaw: String
    var moodRaw: String
    var painAreasRaw: String
    var note: String
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        date: Date,
        dischargeColor: DischargeColor = .none,
        mood: Mood = .none,
        painAreas: [PainArea] = [],
        note: String = "",
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.date = Calendar.current.startOfDay(for: date)
        self.dischargeColorRaw = dischargeColor.rawValue
        self.moodRaw = mood.rawValue
        self.painAreasRaw = painAreas.map(\.rawValue).joined(separator: ",")
        self.note = note
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var dischargeColor: DischargeColor {
        get { DischargeColor(rawValue: dischargeColorRaw) ?? .none }
        set { dischargeColorRaw = newValue.rawValue }
    }

    var mood: Mood {
        get { Mood(rawValue: moodRaw) ?? .none }
        set { moodRaw = newValue.rawValue }
    }

    var painAreas: [PainArea] {
        get {
            painAreasRaw
                .split(separator: ",")
                .compactMap { PainArea(rawValue: String($0)) }
        }
        set {
            painAreasRaw = newValue.map(\.rawValue).joined(separator: ",")
        }
    }
}

enum DischargeColor: String, CaseIterable, Identifiable {
    case none
    case clear
    case white
    case yellow
    case green
    case brown
    case bloody
    case gray
    case clumpy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: "无记录"
        case .clear: "透明"
        case .white: "乳白"
        case .yellow: "黄色"
        case .green: "绿色"
        case .brown: "褐色"
        case .bloody: "血色"
        case .gray: "灰色"
        case .clumpy: "豆腐渣样"
        }
    }

    var tint: Color {
        switch self {
        case .none: .secondary
        case .clear: .cyan.opacity(0.55)
        case .white: .white
        case .yellow: .yellow
        case .green: .green
        case .brown: .brown
        case .bloody: .red
        case .gray: .gray
        case .clumpy: .mint
        }
    }

    var isUsuallyNormal: Bool {
        switch self {
        case .none, .clear, .white, .brown, .bloody:
            true
        case .yellow, .green, .gray, .clumpy:
            false
        }
    }

    var knowledgeID: String { "discharge-\(rawValue)" }
}

enum PainArea: String, CaseIterable, Identifiable {
    case lowerAbdomen
    case waist
    case chest
    case head
    case legs

    var id: String { rawValue }

    var title: String {
        switch self {
        case .lowerAbdomen: "下腹"
        case .waist: "腰部"
        case .chest: "胸部"
        case .head: "头部"
        case .legs: "腿部"
        }
    }
}

enum Mood: String, CaseIterable, Identifiable {
    case none
    case happy
    case calm
    case neutral
    case tired
    case anxious
    case sad

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: "无"
        case .happy: "开心"
        case .calm: "平静"
        case .neutral: "普通"
        case .tired: "疲惫"
        case .anxious: "焦虑"
        case .sad: "低落"
        }
    }

    var emoji: String {
        switch self {
        case .none: "—"
        case .happy: "😊"
        case .calm: "🙂"
        case .neutral: "😐"
        case .tired: "😴"
        case .anxious: "😟"
        case .sad: "😢"
        }
    }

    var isPositive: Bool {
        self == .happy || self == .calm
    }
}
