import SwiftUI

struct OverviewView: View {
    @StateObject private var viewModel: OverviewViewModel
    private let weekStartDate: Date
    private let referenceDate: Date

    init(
        viewModel: OverviewViewModel = OverviewViewModel(),
        weekStartDate: Date = Date(),
        referenceDate: Date = Date()
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.weekStartDate = weekStartDate
        self.referenceDate = referenceDate
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                header
                if let weeklyFocus = viewModel.weeklyFocus {
                    weeklyFocusCard(weeklyFocus)
                }
                goalsSection
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Color(red: 0.95, green: 0.95, blue: 0.97))
        .task {
            await viewModel.load(weekStartDate: weekStartDate, referenceDate: referenceDate)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color(.systemGray5))
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image(systemName: "person.crop.circle")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color(.secondaryLabel))
                        )

                    VStack(alignment: .leading, spacing: 4) {
                        Text(weekdayString(from: viewModel.headerDate))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Color(.secondaryLabel))
                            .textCase(.uppercase)
                        Text(shortDateString(from: viewModel.headerDate))
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color(red: 0.14, green: 0.14, blue: 0.15))
                    }
                }

                Spacer()

                Button(action: {}) {
                    Image(systemName: "bell")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(red: 0.14, green: 0.14, blue: 0.15))
                        .padding(10)
                        .background(Color.white)
                        .clipShape(Circle())
                }
            }

            Text("Overview")
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(Color(red: 0.14, green: 0.14, blue: 0.15))
        }
        .padding(.top, 24)
    }

    private func weeklyFocusCard(_ focus: WeeklyFocusViewData) -> some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(Color(red: 0.14, green: 0.14, blue: 0.15))
                .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color.yellow)
                        Text(focus.momentumLabel.uppercased())
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(Color.yellow)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.12))
                    .clipShape(Capsule())

                    Spacer()

                    Button(action: {}) {
                        Image(systemName: "ellipsis")
                            .foregroundColor(Color.white.opacity(0.6))
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("THIS WEEK'S FOCUS")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.6))
                    Text(focus.title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                }

                HStack(spacing: 8) {
                    HStack(spacing: -8) {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 32, height: 32)
                            .overlay(
                                Image(systemName: "pencil")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color(red: 0.14, green: 0.14, blue: 0.15))
                            )
                        Circle()
                            .fill(Color.white)
                            .frame(width: 32, height: 32)
                            .overlay(
                                Image(systemName: "checkmark.circle")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color(red: 0.14, green: 0.14, blue: 0.15))
                            )
                        Circle()
                            .fill(Color.white.opacity(0.12))
                            .frame(width: 32, height: 32)
                            .overlay(
                                Text("+1")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(.white)
                            )
                    }

                    Text("\(focus.remainingTaskCount) priority tasks remaining")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.6))
                }
            }
            .padding(20)
        }
    }

    private var goalsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Long Term Goals")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red: 0.14, green: 0.14, blue: 0.15))

                Spacer()

                Button(action: {}) {
                    Text("See All")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color(.secondaryLabel))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(.systemGray6))
                        .clipShape(Capsule())
                }
            }

            ForEach(viewModel.goals) { goal in
                GoalCardView(viewData: goal)
            }
        }
    }

    private func weekdayString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }

    private func shortDateString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
}
