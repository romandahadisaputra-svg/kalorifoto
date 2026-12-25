import SwiftUI

struct CalorieRingView: View {
    let consumed: Double
    let goal: Double

    private var safeGoal: Double { max(1, goal) }
    private var progress: Double { min(consumed / safeGoal, 1.0) }
    private var remaining: Double { goal - consumed }
    private var isOver: Bool { remaining < 0 }

    var body: some View {
        ZStack {
            Circle()
                .stroke(
                    (isOver ? AppTheme.warningColor : AppTheme.primary).opacity(0.16),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    isOver ? AppTheme.warningColor : AppTheme.primary,
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.55, dampingFraction: 0.8), value: progress)

            VStack(spacing: 2) {
                Text(isOver ? "Melebihi" : "Tersisa")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)

                Text("\(Int(abs(remaining).rounded()))")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(isOver ? AppTheme.warningColor : .primary)

                Text("kkal")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 140, height: 140)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isOver ? "Melebihi target \(Int(abs(remaining))) kilokalori" : "Tersisa \(Int(remaining)) kilokalori")
    }
}
