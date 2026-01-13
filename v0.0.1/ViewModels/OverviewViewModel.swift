import Foundation
import SwiftUI

struct WeeklyFocusViewData: Equatable {
    let momentumLabel: String
    let title: String
    let remainingTaskCount: Int
}

struct GoalCardViewData: Identifiable, Equatable {
    let id: String
    let title: String
    let category: String?
    let goalDateLabel: String
    let daysRemaining: Int?
    let elapsedPercent: Int
    let progressFraction: Double
    let nextMilestoneTitle: String?
    let nextMilestoneDateLabel: String?
}

@MainActor
final class OverviewViewModel: ObservableObject {
    @Published private(set) var weeklyFocus: WeeklyFocusViewData?
    @Published private(set) var goals: [GoalCardViewData] = []
    @Published private(set) var headerDate: Date = Date()

    private let goalRepository: GoalRepository?
    private let weeklyObjectiveRepository: WeeklyObjectiveRepository?

    init(
        goalRepository: GoalRepository? = nil,
        weeklyObjectiveRepository: WeeklyObjectiveRepository? = nil
    ) {
        self.goalRepository = goalRepository
        self.weeklyObjectiveRepository = weeklyObjectiveRepository
    }

    func load(weekStartDate: Date, referenceDate: Date = Date()) async {
        headerDate = referenceDate

        guard let goalRepository, let weeklyObjectiveRepository else {
            return
        }

        async let goalModels = goalRepository.fetchGoals()
        async let objectiveModels = weeklyObjectiveRepository.fetchWeeklyObjectives(weekStartDate: weekStartDate)

        let goals = (try? await goalModels) ?? []
        let objectives = (try? await objectiveModels) ?? []

        weeklyFocus = mapWeeklyFocus(from: objectives)
        self.goals = goals.map { mapGoal($0, referenceDate: referenceDate) }
    }

    private func mapWeeklyFocus(from objectives: [WeeklyObjective]) -> WeeklyFocusViewData? {
        guard let focusObjective = objectives.first else {
            return nil
        }

        let remainingTasks = objectives.filter { $0.status != .achieved }.count
        return WeeklyFocusViewData(
            momentumLabel: "High Momentum",
            title: focusObjective.title,
            remainingTaskCount: remainingTasks
        )
    }

    private func mapGoal(_ goal: Goal, referenceDate: Date) -> GoalCardViewData {
        let remainingDays = countdownDays(
            scope: .macro,
            goalDueDate: goal.dueDate,
            activeMilestoneTargetDate: nil,
            referenceDate: referenceDate
        )

        let elapsedPercent = Int(goal.progressPercent ?? 0)
        let progressFraction = min(max((goal.progressPercent ?? 0) / 100, 0), 1)
        let nextMilestoneTitle = goal.nextMilestoneSummary?.title
        let nextMilestoneDateLabel = goal.nextMilestoneSummary.map { formatShortMonthDay($0.targetDate) }

        return GoalCardViewData(
            id: goal.id,
            title: goal.title,
            category: goal.category,
            goalDateLabel: formatGoalDate(goal.dueDate),
            daysRemaining: remainingDays,
            elapsedPercent: elapsedPercent,
            progressFraction: progressFraction,
            nextMilestoneTitle: nextMilestoneTitle,
            nextMilestoneDateLabel: nextMilestoneDateLabel
        )
    }

    private func formatGoalDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        return formatter.string(from: date)
    }
}
