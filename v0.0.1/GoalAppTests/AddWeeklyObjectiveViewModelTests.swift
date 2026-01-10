import XCTest
@testable import GoalApp

final class AddWeeklyObjectiveViewModelTests: XCTestCase {
    func testIsValidRequiresTitleAndPositiveTarget() {
        let viewModel = AddWeeklyObjectiveViewModel(
            milestoneId: "milestone-1",
            weeklyObjectiveRepository: WeeklyObjectiveRepositoryMock()
        )

        viewModel.title = ""
        viewModel.targetValueText = "3"
        XCTAssertFalse(viewModel.isValid)

        viewModel.title = "Read"
        viewModel.targetValueText = "0"
        XCTAssertFalse(viewModel.isValid)

        viewModel.targetValueText = "2"
        XCTAssertTrue(viewModel.isValid)
    }

    func testSaveSuccessCreatesObjectiveOnce() async {
        let repository = WeeklyObjectiveRepositoryMock()
        let viewModel = AddWeeklyObjectiveViewModel(
            milestoneId: "milestone-1",
            weeklyObjectiveRepository: repository
        )

        viewModel.title = "Run"
        viewModel.metricType = "km"
        viewModel.targetValueText = "5"
        viewModel.cadence = .daily

        let didSave = await viewModel.save()

        XCTAssertTrue(didSave)
        XCTAssertEqual(repository.createdInputs.count, 1)
        XCTAssertNil(viewModel.errorMessage)
    }

    func testSaveFailurePreservesInputsAndReturnsFalse() async {
        let repository = WeeklyObjectiveRepositoryMock()
        repository.createError = TestError()

        let viewModel = AddWeeklyObjectiveViewModel(
            milestoneId: "milestone-1",
            weeklyObjectiveRepository: repository
        )
        viewModel.title = "Hydrate"
        viewModel.metricType = "cups"
        viewModel.targetValueText = "8"

        let didSave = await viewModel.save()

        XCTAssertFalse(didSave)
        XCTAssertEqual(viewModel.title, "Hydrate")
        XCTAssertEqual(viewModel.metricType, "cups")
        XCTAssertEqual(viewModel.targetValueText, "8")
        XCTAssertNotNil(viewModel.errorMessage)
    }

    func testSaveWithInvalidInputsDoesNotCallRepository() async {
        let repository = WeeklyObjectiveRepositoryMock()
        let viewModel = AddWeeklyObjectiveViewModel(
            milestoneId: "milestone-1",
            weeklyObjectiveRepository: repository
        )

        viewModel.title = ""
        viewModel.targetValueText = "3"

        let didSave = await viewModel.save()

        XCTAssertFalse(didSave)
        XCTAssertEqual(repository.createdInputs.count, 0)
    }
}

private final class WeeklyObjectiveRepositoryMock: WeeklyObjectiveRepository {
    var createdInputs: [WeeklyObjectiveCreateInput] = []
    var createError: Error?

    func fetchWeeklyObjectives(weekStartDate: Date) async throws -> [WeeklyObjective] {
        []
    }

    func fetchWeeklyObjectives(milestoneId: String) async throws -> [WeeklyObjective] {
        []
    }

    func create(input: WeeklyObjectiveCreateInput) async throws -> WeeklyObjective {
        createdInputs.append(input)
        if let createError {
            throw createError
        }
        return WeeklyObjective(
            id: UUID().uuidString,
            milestoneId: input.milestoneId,
            title: input.title,
            metricType: input.metricType,
            targetValue: Double(input.targetValue),
            doneValue: 0,
            status: .inProgress,
            cadence: input.cadence
        )
    }
}

private struct TestError: Error {}
