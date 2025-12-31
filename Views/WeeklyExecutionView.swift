import SwiftUI

struct WeeklyExecutionView: View {
    @StateObject private var viewModel: WeeklyExecutionViewModel
    private let weekStartDate: Date
    private let referenceDate: Date

    init(
        viewModel: WeeklyExecutionViewModel = WeeklyExecutionViewModel(),
        weekStartDate: Date = Date(),
        referenceDate: Date = Date()
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.weekStartDate = weekStartDate
        self.referenceDate = referenceDate
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                header
                if let activeMilestone = viewModel.activeMilestone {
                    activeMilestoneCard(activeMilestone)
                }
                objectivesSection
                momentumVaultSection
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Color(red: 0.99, green: 0.99, blue: 0.97))
        .task {
            await viewModel.load(weekStartDate: weekStartDate, referenceDate: referenceDate)
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Weekly Focus")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(Color(.secondaryLabel))
                    .textCase(.uppercase)
                Text("Execution Plan")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color(.label))
            }

            Spacer()

            Button(action: {}) {
                ZStack(alignment: .topTrailing) {
                    Circle()
                        .fill(Color(.systemGray6))
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image(systemName: "bell")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(.label))
                        )

                    Circle()
                        .fill(Color.red)
                        .frame(width: 8, height: 8)
                        .overlay(Circle().stroke(Color(.systemBackground), lineWidth: 2))
                        .offset(x: 6, y: -6)
                }
            }
        }
        .padding(.top, 16)
    }

    private func activeMilestoneCard(_ milestone: ActiveMilestoneViewData) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color.yellow)
                            .frame(width: 6, height: 6)
                        Text("Active Milestone")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Color(.label))
                            .textCase(.uppercase)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.yellow.opacity(0.2))
                    .clipShape(Capsule())

                    Text(milestone.title)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(Color(.label))
                    Text("by \(milestone.targetDateLabel)")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(Color(.secondaryLabel))
                }

                Spacer()

                progressRing(percent: milestone.progressPercent, fraction: milestone.progressFraction)
            }

            Divider()

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Time Remaining")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(Color(.secondaryLabel))
                        .textCase(.uppercase)
                    Text("\(milestone.timeRemainingDays ?? 0) Days")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(.label))
                }

                Spacer()

                Button(action: {}) {
                    HStack(spacing: 6) {
                        Text("View Roadmap")
                        Image(systemName: "arrow.right")
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.05))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.yellow)
                    .clipShape(Capsule())
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 14, x: 0, y: 6)
        )
    }

    private var objectivesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Active Objectives")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(.label))
                Spacer()
                Text("\(viewModel.activeObjectives.count) in progress")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color(.secondaryLabel))
            }

            ForEach(viewModel.activeObjectives) { objective in
                ObjectiveCardView(viewData: objective)
            }
        }
    }

    private var momentumVaultSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "lock.open")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(.secondaryLabel))
                Text("Momentum Vault")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color(.secondaryLabel))
                    .textCase(.uppercase)
                Rectangle()
                    .fill(Color(.systemGray4))
                    .frame(height: 1)
            }

            ForEach(viewModel.completedObjectives) { objective in
                HStack {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(Color.green.opacity(0.2))
                            .frame(width: 32, height: 32)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(Color.green)
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(objective.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(.label))
                            Text(objective.completedLabel)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(Color(.secondaryLabel))
                        }
                    }

                    Spacer()

                    if let rewardLabel = objective.rewardLabel {
                        Text(rewardLabel)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Color.green)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green.opacity(0.12))
                            .cornerRadius(8)
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.6))
                )
            }
        }
        .padding(.top, 8)
    }

    private func progressRing(percent: Int, fraction: Double) -> some View {
        ZStack {
            Circle()
                .stroke(Color(.systemGray4), lineWidth: 4)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(Color.yellow, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(percent)%")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(Color(.label))
        }
        .frame(width: 56, height: 56)
    }
}
