import XCTest
@testable import GoalApp

final class MilestoneCreationViewModelTests: XCTestCase {
    func testSaveRejectsMissingTargetDate() async {
        let repository = MilestoneRepositoryMock()
        let viewModel = MilestoneCreationViewModel(
            goalId: "goal-1",
            milestoneRepository: repository
        )

        viewModel.selectMode(.manual)
        viewModel.drafts = [
            MilestoneDraft(title: "Draft", targetDate: nil)
        ]

        let success = await viewModel.saveMilestones()

        XCTAssertFalse(success)
        XCTAssertEqual(repository.createdInputs.count, 0)
        XCTAssertNotNil(viewModel.errorMessage)
    }

    func testCanDismissFalseWhenNoExistingMilestones() async {
        let repository = MilestoneRepositoryMock()
        let viewModel = MilestoneCreationViewModel(
            goalId: "goal-1",
            milestoneRepository: repository
        )

        await viewModel.load()

        XCTAssertFalse(viewModel.canDismiss)

        viewModel.drafts = [
            MilestoneDraft(
                title: "Draft",
                targetDate: Date(timeIntervalSince1970: 1_700_000_000)
            )
        ]
        let success = await viewModel.saveMilestones()

        XCTAssertTrue(success)
        XCTAssertTrue(viewModel.canDismiss)
    }
}

private final class MilestoneRepositoryMock: MilestoneRepository {
    var createdInputs: [MilestoneCreateInput] = []
    var milestones: [Milestone] = []

    func fetchMilestones(goalId: String) async throws -> [Milestone] {
        milestones
    }

    func fetchActiveMilestone(goalId: String, referenceDate: Date) async throws -> Milestone? {
        nil
    }

    func create(input: MilestoneCreateInput) async throws -> Milestone {
        createdInputs.append(input)
        return Milestone(
            id: UUID().uuidString,
            title: input.title,
            targetDate: input.targetDate,
            metricType: input.metricType,
            targetValue: input.targetValue,
            status: input.status,
            attemptCount: 0,
            consecutiveFails: 0,
            progressPercent: 0
        )
    }

    func updateStatus(input: MilestoneStatusUpdateInput) async throws -> Milestone {
        throw TestError()
    }
}

private struct TestError: Error {}
