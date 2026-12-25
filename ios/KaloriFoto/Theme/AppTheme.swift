import SwiftUI

enum AppTheme {
    static let primary = Color(red: 0.08, green: 0.62, blue: 0.44)        // Segar Emerald
    static let primarySoft = Color(red: 0.08, green: 0.62, blue: 0.44).opacity(0.14)
    static let proteinColor = Color(red: 0.22, green: 0.51, blue: 0.96)   // Biru Protein
    static let carbsColor = Color(red: 0.95, green: 0.62, blue: 0.14)     // Amber Karbo
    static let fatColor = Color(red: 0.90, green: 0.36, blue: 0.32)       // Coral Lemak
    static let sugarColor = Color(red: 0.73, green: 0.33, blue: 0.83)     // Ungu Gula
    static let waterColor = Color(red: 0.12, green: 0.66, blue: 0.88)     // Biru Air
    static let warningColor = Color(red: 0.92, green: 0.42, blue: 0.12)

    static let cardBackground = Color(.secondarySystemGroupedBackground)
    static let pageBackground = Color(.systemGroupedBackground)

    static func formatKcal(_ value: Double) -> String {
        "\(Int(value.rounded())) kkal"
    }

    static func formatNumber(_ value: Double) -> String {
        if value >= 100 || value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(value.rounded()))
        }
        return String(format: "%.1f", value)
    }

    static func formatGrams(_ value: Double) -> String {
        "\(formatNumber(value)) g"
    }
}
