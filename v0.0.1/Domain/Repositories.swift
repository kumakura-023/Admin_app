import Foundation

protocol GoalRepository {
    func fetchGoals() async throws -> [Goal]
}

protocol MilestoneRepository {
    func fetchMilestones(goalId: String) async throws -> [Milestone]
    func fetchActiveMilestone(referenceDate: Date) async throws -> Milestone?
}

protocol WeeklyObjectiveRepository {
    func fetchWeeklyObjectives(weekStartDate: Date) async throws -> [WeeklyObjective]
}

protocol DailyTraceRepository {
    func fetchDailyTraces(weekStartDate: Date) async throws -> [DailyTrace]
    func saveDailyTrace(_ trace: DailyTrace) async throws
}

protocol WeeklyReflectionRepository {
    func fetchWeeklyReflection(weekStartDate: Date) async throws -> WeeklyReflection?
    func saveWeeklyReflection(_ reflection: WeeklyReflection) async throws
}

protocol CoachRepository {
    func fetchCoachMessages(weekStartDate: Date) async throws -> [CoachMessage]
    func fetchQuickResponses(weekStartDate: Date) async throws -> [String]
}
