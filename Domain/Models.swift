import Foundation

struct Goal: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let description: String?
    let dueDate: Date
    let status: GoalStatus
    let category: String?
    let progressPercent: Double?
    let nextMilestoneSummary: MilestoneSummary?
}

struct MilestoneSummary: Codable, Equatable {
    let title: String
    let targetDate: Date
}

struct Milestone: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let targetDate: Date
    let metricType: String
    let targetValue: Double
    let status: MilestoneStatus
    let attemptCount: Int
    let consecutiveFails: Int
    let progressPercent: Double?
}

struct WeeklyObjective: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let metricType: String
    let targetValue: Double
    let doneValue: Double
    let status: WeeklyObjectiveStatus
    let cadence: WeeklyObjectiveCadence?
}

struct DailyTrace: Identifiable, Codable, Equatable {
    let id: String
    let date: Date
    let mood: Mood?
    let noteOneLine: String?
}

struct WeeklyReflection: Identifiable, Codable, Equatable {
    let id: String
    let weekStartDate: Date
    let weeklyPlanId: String?
    let bodyMarkdown: String?
}

struct CoachMessage: Identifiable, Codable, Equatable {
    let id: String
    let role: CoachMessageRole
    let body: String
    let timestamp: Date
    let messageType: CoachMessageType?
}

enum GoalStatus: String, Codable, CaseIterable {
    case active = "Active"
    case archived = "Archived"
    case completed = "Completed"
}

enum MilestoneStatus: String, Codable, CaseIterable {
    case planned = "Planned"
    case achieved = "Achieved"
    case failed = "Failed"
    case skipped = "Skipped"
}

enum WeeklyObjectiveStatus: String, Codable, CaseIterable {
    case inProgress = "InProgress"
    case achieved = "Achieved"
    case carried = "Carried"
}

enum WeeklyObjectiveCadence: String, Codable, CaseIterable {
    case daily = "Daily"
    case weekly = "Weekly"
}

enum Mood: String, Codable, CaseIterable {
    case sunny = "Sunny"
    case partlyCloudy = "PartlyCloudy"
    case cloudy = "Cloudy"
    case rainy = "Rainy"
    case storm = "Storm"
}

enum CoachMessageRole: String, Codable, CaseIterable {
    case ai = "AI"
    case user = "User"
}

enum CoachMessageType: String, Codable, CaseIterable {
    case summary = "Summary"
    case prompt = "Prompt"
    case reply = "Reply"
}
