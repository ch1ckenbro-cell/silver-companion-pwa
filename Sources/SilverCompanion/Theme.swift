import SwiftUI

enum AppTheme {
    static let background = Color(red: 0.97, green: 0.95, blue: 0.92)
    static let card = Color.white
    static let ink = Color(red: 0.10, green: 0.15, blue: 0.18)
    static let softInk = Color(red: 0.37, green: 0.42, blue: 0.45)
    static let accent = Color(red: 0.13, green: 0.48, blue: 0.35)
    static let accentSoft = Color(red: 0.89, green: 0.95, blue: 0.91)
    static let gold = Color(red: 0.73, green: 0.58, blue: 0.18)
    static let alarm = Color(red: 0.77, green: 0.24, blue: 0.20)
    static let alarmSoft = Color(red: 0.99, green: 0.92, blue: 0.90)
    static let goldSoft = Color(red: 0.99, green: 0.96, blue: 0.86)
    static let divider = Color.black.opacity(0.06)
}

private struct CardModifier: ViewModifier {
    var padding: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(AppTheme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(AppTheme.divider, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.04), radius: 16, y: 8)
    }
}

extension View {
    func appCard(padding: CGFloat = 18) -> some View {
        modifier(CardModifier(padding: padding))
    }
}

extension RequestStatus {
    var tint: Color {
        switch self {
        case .received:
            return AppTheme.ink
        case .scheduled:
            return AppTheme.accent
        case .onTheWay:
            return AppTheme.alarm
        case .finished:
            return AppTheme.softInk
        }
    }

    var background: Color {
        switch self {
        case .received:
            return AppTheme.goldSoft
        case .scheduled:
            return AppTheme.accentSoft
        case .onTheWay:
            return AppTheme.alarmSoft
        case .finished:
            return Color.black.opacity(0.05)
        }
    }
}

extension ActivityKind {
    var iconName: String {
        switch self {
        case .health:
            return "pills.fill"
        case .services:
            return "bag.fill"
        case .family:
            return "person.2.fill"
        case .safety:
            return "shield.fill"
        case .support:
            return "headphones"
        }
    }
}

enum DateText {
    static let day: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日"
        return formatter
    }()

    static let dayTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日 HH:mm"
        return formatter
    }()

    static let fullDay: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日"
        return formatter
    }()
}

extension Date {
    var appDayText: String {
        DateText.day.string(from: self)
    }

    var appDayTimeText: String {
        DateText.dayTime.string(from: self)
    }

    var appFullDayText: String {
        DateText.fullDay.string(from: self)
    }
}

extension ReminderTime {
    var displayText: String {
        String(format: "%02d:%02d", hour, minute)
    }

    var sortValue: Int {
        (hour * 60) + minute
    }
}

extension MedicationReminder {
    var takenToday: Bool {
        guard let lastTakenAt else { return false }
        return Calendar.current.isDateInToday(lastTakenAt)
    }
}
