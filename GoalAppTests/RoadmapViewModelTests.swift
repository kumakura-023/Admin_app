import XCTest
@testable import GoalApp

final class RoadmapViewModelTests: XCTestCase {
    func testLoadSortsMilestonesByDateDescendingAndIdAscending() async {
        let goal = Goal(
            id: "goal-1",
            title: "Goal",
            description: nil,
            dueDate: Date(timeIntervalSince1970: 1_700_000_000),
            status: .active,
            category: nil,
            progressPercent: 0,
            nextMilestoneSummary: nil
        )
        let baseDate = Date(timeIntervalSince1970: 1_700_000_000)
        let laterDate = baseDate.addingTimeInterval(60 * 60 * 24)
        let milestoneB = Milestone(
            id: "b",
            title: "Second",
            targetDate: baseDate,
            metricType: "Sessions",
            targetValue: 3,
            status: .planned,
            attemptCount: 0,
            consecutiveFails: 0,
            progressPercent: 0
        )
        let milestoneA = Milestone(
            id: "a",
            title: "First",
            targetDate: baseDate,
            metricType: "Sessions",
            targetValue: 2,
            status: .planned,
            attemptCount: 0,
            consecutiveFails: 0,
            progressPercent: 0
        )
        let milestoneC = Milestone(
            id: "c",
            title: "Later",
            targetDate: laterDate,
            metricType: "Sessions",
            targetValue: 4,
            status: .planned,
            attemptCount: 0,
            consecutiveFails: 0,
            progressPercent: 0
        )

        let goalRepository = GoalRepositoryMock(goals: [goal])
        let milestoneRepository = MilestoneRepositoryMock(
            milestonesByGoalId: ["goal-1": [milestoneB, milestoneA, milestoneC]],
            activeMilestoneByGoalId: ["goal-1": milestoneC]
        )

        let viewModel = RoadmapViewModel(
            goalRepository: goalRepository,
            milestoneRepository: milestoneRepository
        )

        await viewModel.load(goalId: "goal-1", referenceDate: baseDate)

        XCTAssertEqual(viewModel.milestones.map(\.id), ["c", "a", "b"])
    }

    func testEmptyStateWhenNoMilestones() async {
        let goal = Goal(
            id: "goal-1",
            title: "Goal",
            description: nil,
            dueDate: Date(timeIntervalSince1970: 1_700_000_000),
            status: .active,
            category: nil,
            progressPercent: 0,
            nextMilestoneSummary: nil
        )

        let viewModel = RoadmapViewModel(
            goalRepository: GoalRepositoryMock(goals: [goal]),
            milestoneRepository: MilestoneRepositoryMock(milestonesByGoalId: [:], activeMilestoneByGoalId: [:])
        )

        await viewModel.load(goalId: "goal-1")

        XCTAssertTrue(viewModel.isEmpty)
        XCTAssertTrue(viewModel.milestones.isEmpty)
    }
}

private final class GoalRepositoryMock: GoalRepository {
    private let goals: [Goal]

    init(goals: [Goal]) {
        self.goals = goals
    }

    func fetchGoals() async throws -> [Goal] {
        goals
    }

    func create(input: GoalCreateInput) async throws -> Goal {
        throw TestError()
    }
}

private final class MilestoneRepositoryMock: MilestoneRepository {
    private let milestonesByGoalId: [String: [Milestone]]
    private let activeMilestoneByGoalId: [String: Milestone]

    init(milestonesByGoalId: [String: [Milestone]], activeMilestoneByGoalId: [String: Milestone]) {
        self.milestonesByGoalId = milestonesByGoalId
        self.activeMilestoneByGoalId = activeMilestoneByGoalId
    }

    func fetchMilestones(goalId: String) async throws -> [Milestone] {
        milestonesByGoalId[goalId] ?? []
    }

    func fetchActiveMilestone(goalId: String, referenceDate: Date) async throws -> Milestone? {
        activeMilestoneByGoalId[goalId]
    }

    func create(input: MilestoneCreateInput) async throws -> Milestone {
        throw TestError()
    }

    func updateStatus(input: MilestoneStatusUpdateInput) async throws -> Milestone {
        throw TestError()
    }
}

private struct TestError: Error {}
