import SwiftUI

struct GoalCardView: View {
    let viewData: GoalCardViewData

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            progressSection
            if viewData.nextMilestoneTitle != nil || viewData.nextMilestoneDateLabel != nil {
                Divider()
                nextMilestoneSection
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.04), radius: 16, x: 0, y: 8)
        )
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.blue.opacity(0.1))
                .frame(width: 48, height: 48)
                .overlay(
                    Image(systemName: "target")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.blue)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(viewData.title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red: 0.14, green: 0.14, blue: 0.15))
                if let category = viewData.category {
                    Text(category)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(.secondaryLabel))
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("Goal Date")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Color(.secondaryLabel))
                    .textCase(.uppercase)
                Text(viewData.goalDateLabel)
                    .font(.system(size: 12, weight: .bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
            }
        }
    }

    private var progressSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .lastTextBaseline) {
                Text(viewData.daysRemaining.map(String.init) ?? "-")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.14, green: 0.14, blue: 0.15))
                Text("days remaining")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(.secondaryLabel))

                Spacer()

                Text("\(viewData.elapsedPercent)% Elapsed")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(.secondaryLabel))
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.systemGray5))
                        .frame(height: 10)
                    Capsule()
                        .fill(Color(.systemTeal))
                        .frame(width: max(geometry.size.width * viewData.progressFraction, 0), height: 10)
                }
            }
            .frame(height: 10)

            HStack {
                Text("Start")
                Spacer()
                Text("Final Goal")
            }
            .font(.system(size: 10, weight: .semibold))
            .foregroundColor(Color(.secondaryLabel))
            .textCase(.uppercase)
        }
    }

    private var nextMilestoneSection: some View {
        HStack {
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.yellow)
                    .frame(width: 8, height: 8)
                Text("Next: \(viewData.nextMilestoneTitle ?? "")")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(red: 0.14, green: 0.14, blue: 0.15))
                    .lineLimit(1)
            }

            Spacer()

            if let nextMilestoneDateLabel = viewData.nextMilestoneDateLabel {
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.system(size: 12))
                    Text(nextMilestoneDateLabel)
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(Color(.secondaryLabel))
            }
        }
    }
}
