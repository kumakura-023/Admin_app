import XCTest
@testable import GoalApp

final class InMemoryMilestoneRepositoryTests: XCTestCase {
    func testActiveMilestoneTieBreaksByIdForSameDate() async throws {
        let targetDate = Date(timeIntervalSince1970: 1_700_000_000)
        let milestoneA = Milestone(
            id: "a",
            title: "Alpha",
            targetDate: targetDate,
            metricType: "Sessions",
            targetValue: 3,
            status: .planned,
            attemptCount: 0,
            consecutiveFails: 0,
            progressPercent: 0
        )
        let milestoneB = Milestone(
            id: "b",
            title: "Beta",
            targetDate: targetDate,
            metricType: "Sessions",
            targetValue: 4,
            status: .planned,
            attemptCount: 0,
            consecutiveFails: 0,
            progressPercent: 0
        )

        let repository = InMemoryMilestoneRepository(
            milestonesByGoalId: ["goal": [milestoneB, milestoneA]]
        )

        let active = try await repository.fetchActiveMilestone(referenceDate: targetDate)

        XCTAssertEqual(active?.id, "a")
    }

    func testActiveMilestoneIsNilWhenNoPlannedMilestonesRemain() async throws {
        let targetDate = Date(timeIntervalSince1970: 1_700_000_000)
        let milestone = Milestone(
            id: "a",
            title: "Alpha",
            targetDate: targetDate,
            metricType: "Sessions",
            targetValue: 3,
            status: .achieved,
            attemptCount: 0,
            consecutiveFails: 0,
            progressPercent: 0
        )
        let skipped = Milestone(
            id: "b",
            title: "Skip",
            targetDate: targetDate,
            metricType: "Sessions",
            targetValue: 4,
            status: .skipped,
            attemptCount: 0,
            consecutiveFails: 0,
            progressPercent: 0
        )

        let repository = InMemoryMilestoneRepository(
            milestonesByGoalId: ["goal": [milestone, skipped]]
        )

        let active = try await repository.fetchActiveMilestone(referenceDate: targetDate)

        XCTAssertNil(active)
    }

    func testStatusUpdateReselectsNextActiveMilestone() async throws {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let later = now.addingTimeInterval(60 * 60 * 24 * 7)
        let earliest = Milestone(
            id: "a",
            title: "Soon",
            targetDate: now,
            metricType: "Sessions",
            targetValue: 2,
            status: .planned,
            attemptCount: 0,
            consecutiveFails: 0,
            progressPercent: 0
        )
        let next = Milestone(
            id: "b",
            title: "Later",
            targetDate: later,
            metricType: "Sessions",
            targetValue: 3,
            status: .planned,
            attemptCount: 0,
            consecutiveFails: 0,
            progressPercent: 0
        )

        let repository = InMemoryMilestoneRepository(
            milestonesByGoalId: ["goal": [next, earliest]]
        )

        _ = try await repository.updateStatus(
            input: MilestoneStatusUpdateInput(milestoneId: "a", status: .achieved)
        )
        let active = try await repository.fetchActiveMilestone(referenceDate: now)

        XCTAssertEqual(active?.id, "b")
    }
}
