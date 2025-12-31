import SwiftUI

struct ObjectiveCardView: View {
    let viewData: ObjectiveViewData

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color(.systemGray5))
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image(systemName: "flag")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(.label))
                        )

                    VStack(alignment: .leading, spacing: 4) {
                        Text(viewData.title)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(.label))
                        Text(viewData.subtitle)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(.secondaryLabel))
                    }
                }

                Spacer()

                Text(viewData.progressText)
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(.label))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.systemGray5))
                        .frame(height: 10)
                    Capsule()
                        .fill(Color.yellow)
                        .frame(width: max(geometry.size.width * viewData.progressFraction, 0), height: 10)
                }
            }
            .frame(height: 10)

            HStack {
                statusChip
                Spacer()
                Button(action: {}) {
                    Text("Log Activity")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(.secondaryLabel))
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
        )
    }

    private var statusChip: some View {
        let (text, color) = statusTone(for: viewData.status)

        return HStack(spacing: 4) {
            Image(systemName: color == .red ? "exclamationmark.triangle" : "trending.up")
                .font(.system(size: 12, weight: .semibold))
            Text(text)
                .font(.system(size: 11, weight: .semibold))
        }
        .foregroundColor(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.12))
        .cornerRadius(8)
    }

    private func statusTone(for status: WeeklyObjectiveStatus) -> (String, Color) {
        switch status {
        case .inProgress:
            return ("On track", Color(.secondaryLabel))
        case .carried:
            return ("Needs carry", .red)
        case .achieved:
            return ("Complete", .green)
        }
    }
}
