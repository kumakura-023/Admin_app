import XCTest
@testable import GoalApp

final class AddGoalViewModelTests: XCTestCase {
    func testIsValidRequiresTitleAndDueDate() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let viewModel = AddGoalViewModel(
            goalRepository: GoalRepositoryMock(),
            currentDateProvider: { now }
        )

        viewModel.title = ""
        viewModel.dueDate = now
        XCTAssertFalse(viewModel.isValid)

        viewModel.title = "Launch"
        viewModel.dueDate = nil
        XCTAssertFalse(viewModel.isValid)

        viewModel.dueDate = now
        XCTAssertTrue(viewModel.isValid)
    }

    func testIsValidRejectsPastDueDates() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now)!

        let viewModel = AddGoalViewModel(
            goalRepository: GoalRepositoryMock(),
            currentDateProvider: { now }
        )

        viewModel.title = "Build"
        viewModel.dueDate = yesterday
        XCTAssertFalse(viewModel.isValid)

        viewModel.dueDate = now
        XCTAssertTrue(viewModel.isValid)
    }

    func testSaveSuccessReturnsGoal() async {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let calendar = Calendar.current
        let futureDate = calendar.date(byAdding: .day, value: 5, to: now)!
        let repository = GoalRepositoryMock()
        let viewModel = AddGoalViewModel(
            goalRepository: repository,
            currentDateProvider: { now }
        )

        viewModel.title = "Ship"
        viewModel.dueDate = futureDate
        viewModel.description = "Milestone"
        viewModel.category = "Work"

        let createdGoal = await viewModel.save()

        XCTAssertNotNil(createdGoal)
        XCTAssertEqual(repository.createdInputs.count, 1)
        XCTAssertNil(viewModel.errorMessage)
    }

    func testSaveFailurePreservesInputsAndSetsError() async {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let calendar = Calendar.current
        let futureDate = calendar.date(byAdding: .day, value: 10, to: now)!
        let repository = GoalRepositoryMock()
        repository.createError = TestError()

        let viewModel = AddGoalViewModel(
            goalRepository: repository,
            currentDateProvider: { now }
        )
        viewModel.title = "Study"
        viewModel.dueDate = futureDate
        viewModel.description = "Two hours"
        viewModel.category = "Learning"

        let createdGoal = await viewModel.save()

        XCTAssertNil(createdGoal)
        XCTAssertEqual(viewModel.title, "Study")
        XCTAssertEqual(viewModel.description, "Two hours")
        XCTAssertEqual(viewModel.category, "Learning")
        XCTAssertNotNil(viewModel.errorMessage)
    }

    func testSaveWithInvalidInputsDoesNotCallRepository() async {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let repository = GoalRepositoryMock()
        let viewModel = AddGoalViewModel(
            goalRepository: repository,
            currentDateProvider: { now }
        )

        viewModel.title = ""
        viewModel.dueDate = now

        let createdGoal = await viewModel.save()

        XCTAssertNil(createdGoal)
        XCTAssertEqual(repository.createdInputs.count, 0)
    }
}

private final class GoalRepositoryMock: GoalRepository {
    var createdInputs: [GoalCreateInput] = []
    var createError: Error?

    func fetchGoals() async throws -> [Goal] {
        []
    }

    func create(input: GoalCreateInput) async throws -> Goal {
        createdInputs.append(input)
        if let createError {
            throw createError
        }
        return Goal(
            id: UUID().uuidString,
            title: input.title,
            description: input.description,
            dueDate: input.dueDate,
            status: .active,
            category: input.category,
            progressPercent: 0,
            nextMilestoneSummary: nil
        )
    }
}

private struct TestError: Error {}
