import SwiftUI
import UIKit

struct MealRowCard: View {
    let entry: MealEntry

    var body: some View {
        HStack(spacing: 12) {
            thumbnailView
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(entry.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    if entry.portionMultiplier != 1.0 {
                        Text("\(AppTheme.formatNumber(entry.portionMultiplier))×")
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(AppTheme.primarySoft, in: Capsule())
                            .foregroundStyle(AppTheme.primary)
                    }
                }

                HStack(spacing: 8) {
                    Label(entry.timestamp.formatted(date: .omitted, time: .shortened), systemImage: "clock")
                    Text("•")
                    Text(entry.scanMode == .packagedDrink ? "Kemasan" : "\(entry.components.count) item")
                }
                .font(.caption2)
                .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    Text("P \(AppTheme.formatNumber(entry.totalProtein))g")
                        .foregroundStyle(AppTheme.proteinColor)
                    Text("K \(AppTheme.formatNumber(entry.totalCarbs))g")
                        .foregroundStyle(AppTheme.carbsColor)
                    Text("L \(AppTheme.formatNumber(entry.totalFat))g")
                        .foregroundStyle(AppTheme.fatColor)
                    if entry.totalSugar >= 5 {
                        Text("Gula \(AppTheme.formatNumber(entry.totalSugar))g")
                            .foregroundStyle(AppTheme.sugarColor)
                    }
                }
                .font(.caption2.weight(.medium))
                .monospacedDigit()
            }

            Spacer(minLength: 4)

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(entry.totalCalories.rounded()))")
                    .font(.headline.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                Text("kkal")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var thumbnailView: some View {
        if let data = entry.imageData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                (entry.scanMode == .packagedDrink ? AppTheme.sugarColor : AppTheme.primary)
                    .opacity(0.14)
                Image(systemName: entry.scanMode == .packagedDrink ? "waterbottle.fill" : "fork.knife")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(entry.scanMode == .packagedDrink ? AppTheme.sugarColor : AppTheme.primary)
            }
        }
    }
}
