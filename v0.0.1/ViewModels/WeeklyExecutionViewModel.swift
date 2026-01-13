import Foundation
import SwiftUI

struct ActiveMilestoneViewData: Equatable {
    let title: String
    let targetDateLabel: String
    let progressPercent: Int
    let progressFraction: Double
    let timeRemainingDays: Int?
}

struct ObjectiveViewData: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let progressText: String
    let progressFraction: Double
    let status: WeeklyObjectiveStatus
}

struct CompletedObjectiveViewData: Identifiable, Equatable {
    let id: String
    let title: String
    let completedLabel: String
    let rewardLabel: String?
}

@MainActor
final class WeeklyExecutionViewModel: ObservableObject {
    @Published private(set) var activeMilestone: ActiveMilestoneViewData?
    @Published private(set) var activeObjectives: [ObjectiveViewData] = []
    @Published private(set) var completedObjectives: [CompletedObjectiveViewData] = []

    private let milestoneRepository: MilestoneRepository?
    private let weeklyObjectiveRepository: WeeklyObjectiveRepository?

    init(
        milestoneRepository: MilestoneRepository? = nil,
        weeklyObjectiveRepository: WeeklyObjectiveRepository? = nil
    ) {
        self.milestoneRepository = milestoneRepository
        self.weeklyObjectiveRepository = weeklyObjectiveRepository
    }

    func load(weekStartDate: Date, referenceDate: Date = Date()) async {
        guard let milestoneRepository, let weeklyObjectiveRepository else {
            return
        }

        async let milestoneModel = milestoneRepository.fetchActiveMilestone(referenceDate: referenceDate)
        async let objectiveModels = weeklyObjectiveRepository.fetchWeeklyObjectives(weekStartDate: weekStartDate)

        if let milestone = try? await milestoneModel {
            activeMilestone = mapMilestone(milestone, referenceDate: referenceDate)
        }

        let objectives = (try? await objectiveModels) ?? []
        let active = objectives.filter { $0.status != .achieved }
        let completed = objectives.filter { $0.status == .achieved }

        activeObjectives = active.map(mapObjective)
        completedObjectives = completed.map(mapCompletedObjective)
    }

    private func mapMilestone(_ milestone: Milestone, referenceDate: Date) -> ActiveMilestoneViewData {
        let progressPercent = Int(milestone.progressPercent ?? 0)
        let progressFraction = min(max((milestone.progressPercent ?? 0) / 100, 0), 1)
        let remainingDays = countdownDays(
            scope: .micro,
            goalDueDate: nil,
            activeMilestoneTargetDate: milestone.targetDate,
            referenceDate: referenceDate
        )

        return ActiveMilestoneViewData(
            title: milestone.title,
            targetDateLabel: formatShortMonthDay(milestone.targetDate),
            progressPercent: progressPercent,
            progressFraction: progressFraction,
            timeRemainingDays: remainingDays
        )
    }

    private func mapObjective(_ objective: WeeklyObjective) -> ObjectiveViewData {
        let progressText = "\(Int(objective.doneValue))/\(Int(objective.targetValue))"
        let progressFraction = progressFraction(current: objective.doneValue, target: objective.targetValue)

        return ObjectiveViewData(
            id: objective.id,
            title: objective.title,
            subtitle: objectiveSubtitle(for: objective),
            progressText: progressText,
            progressFraction: progressFraction,
            status: objective.status
        )
    }

    private func mapCompletedObjective(_ objective: WeeklyObjective) -> CompletedObjectiveViewData {
        return CompletedObjectiveViewData(
            id: objective.id,
            title: objective.title,
            completedLabel: "Completed",
            rewardLabel: nil
        )
    }

    private func objectiveSubtitle(for objective: WeeklyObjective) -> String {
        if let cadence = objective.cadence {
            return cadence == .daily ? "Daily" : "Weekly"
        }

        return objective.metricType
    }
}
