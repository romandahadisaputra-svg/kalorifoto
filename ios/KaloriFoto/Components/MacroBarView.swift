import SwiftUI

struct MacroBarView: View {
    let title: String
    let value: Double
    let goal: Double
    let unit: String
    let color: Color
    var warnWhenExceeded: Bool = false

    private var safeGoal: Double { max(1, goal) }
    private var progress: Double { min(value / safeGoal, 1.0) }
    private var activeColor: Color {
        (warnWhenExceeded && value > goal) ? AppTheme.warningColor : color
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(AppTheme.formatNumber(value))/\(AppTheme.formatNumber(goal)) \(unit)")
                    .font(.caption2.weight(.medium))
                    .monospacedDigit()
                    .foregroundStyle(warnWhenExceeded && value > goal ? AppTheme.warningColor : .primary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(activeColor.opacity(0.16))
                    Capsule()
                        .fill(activeColor)
                        .frame(width: max(0, geo.size.width * progress))
                        .animation(.easeOut(duration: 0.4), value: progress)
                }
            }
            .frame(height: 7)
        }
    }
}

struct MacroPillBadge: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
