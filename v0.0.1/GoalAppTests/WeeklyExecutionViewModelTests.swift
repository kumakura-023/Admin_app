import XCTest
@testable import GoalApp

final class WeeklyExecutionViewModelTests: XCTestCase {
    func testOverduePromptHiddenWhenNoActiveMilestone() async {
        let repository = MilestoneRepositoryMock(activeMilestone: nil)
        let viewModel = WeeklyExecutionViewModel(
            milestoneRepository: repository,
            currentGoalProvider: CurrentGoalProviderMock(goalId: "goal-1")
        )

        await viewModel.load(
            weekStartDate: Date(timeIntervalSince1970: 1_700_000_000),
            referenceDate: Date(timeIntervalSince1970: 1_700_000_000)
        )

        XCTAssertNil(viewModel.overduePrompt)
        XCTAssertNil(viewModel.activeMilestone)
    }

    func testRespondingToOverduePromptUpdatesStatusAndClearsPrompt() async {
        let targetDate = Date(timeIntervalSince1970: 1_700_000_000)
        let referenceDate = Date(timeIntervalSince1970: 1_700_000_000 + 60 * 60 * 24 * 2)
        let milestone = Milestone(
            id: "milestone-1",
            title: "Past Due",
            targetDate: targetDate,
            metricType: "Sessions",
            targetValue: 3,
            status: .planned,
            attemptCount: 0,
            consecutiveFails: 0,
            progressPercent: 0
        )
        let repository = MilestoneRepositoryMock(activeMilestone: milestone)
        let viewModel = WeeklyExecutionViewModel(
            milestoneRepository: repository,
            currentGoalProvider: CurrentGoalProviderMock(goalId: "goal-1")
        )

        await viewModel.load(
            weekStartDate: referenceDate,
            referenceDate: referenceDate
        )

        XCTAssertNotNil(viewModel.overduePrompt)

        await viewModel.respondToOverduePrompt(
            status: .achieved,
            weekStartDate: referenceDate,
            referenceDate: referenceDate
        )

        XCTAssertEqual(repository.updatedInputs.first?.milestoneId, milestone.id)
        XCTAssertNil(viewModel.overduePrompt)
    }
}

private final class MilestoneRepositoryMock: MilestoneRepository {
    private var activeMilestone: Milestone?
    var updatedInputs: [MilestoneStatusUpdateInput] = []

    init(activeMilestone: Milestone?) {
        self.activeMilestone = activeMilestone
    }

    func fetchMilestones(goalId: String) async throws -> [Milestone] {
        []
    }

    func fetchActiveMilestone(goalId: String, referenceDate: Date) async throws -> Milestone? {
        activeMilestone
    }

    func create(input: MilestoneCreateInput) async throws -> Milestone {
        throw TestError()
    }

    func updateStatus(input: MilestoneStatusUpdateInput) async throws -> Milestone {
        updatedInputs.append(input)
        if let current = activeMilestone {
            activeMilestone = Milestone(
                id: current.id,
                title: current.title,
                targetDate: current.targetDate,
                metricType: current.metricType,
                targetValue: current.targetValue,
                status: input.status,
                attemptCount: current.attemptCount,
                consecutiveFails: current.consecutiveFails,
                progressPercent: current.progressPercent
            )
        } else {
            activeMilestone = nil
        }
        return activeMilestone ?? Milestone(
            id: input.milestoneId,
            title: "",
            targetDate: Date(),
            metricType: "",
            targetValue: 0,
            status: input.status,
            attemptCount: 0,
            consecutiveFails: 0,
            progressPercent: 0
        )
    }
}

private struct TestError: Error {}

private struct CurrentGoalProviderMock: CurrentGoalProvider {
    let goalId: String?

    func fetchCurrentGoalId() async -> String? {
        goalId
    }
}
