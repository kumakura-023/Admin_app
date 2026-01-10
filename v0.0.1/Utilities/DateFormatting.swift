import Foundation

enum CountdownScope {
    case macro
    case micro
}

func countdownTargetDate(
    scope: CountdownScope,
    goalDueDate: Date?,
    activeMilestoneTargetDate: Date?
) -> Date? {
    switch scope {
    case .macro:
        return goalDueDate
    case .micro:
        return activeMilestoneTargetDate
    }
}

func remainingDays(
    to targetDate: Date,
    from referenceDate: Date = Date(),
    calendar: Calendar = .current
) -> Int {
    let startOfReference = calendar.startOfDay(for: referenceDate)
    let startOfTarget = calendar.startOfDay(for: targetDate)
    let components = calendar.dateComponents([.day], from: startOfReference, to: startOfTarget)
    return max(0, components.day ?? 0)
}

func countdownDays(
    scope: CountdownScope,
    goalDueDate: Date?,
    activeMilestoneTargetDate: Date?,
    referenceDate: Date = Date(),
    calendar: Calendar = .current
) -> Int? {
    guard let targetDate = countdownTargetDate(
        scope: scope,
        goalDueDate: goalDueDate,
        activeMilestoneTargetDate: activeMilestoneTargetDate
    ) else {
        return nil
    }

    return remainingDays(to: targetDate, from: referenceDate, calendar: calendar)
}

func formatShortMonthDay(
    _ date: Date,
    calendar: Calendar = .current,
    locale: Locale = .current
) -> String {
    let formatter = DateFormatter()
    formatter.calendar = calendar
    formatter.locale = locale
    formatter.dateFormat = "MMM d"
    return formatter.string(from: date)
}
