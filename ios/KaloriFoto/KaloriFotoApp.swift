import SwiftUI
import SwiftData

@main
struct KaloriFotoApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try ModelContainer(
                for: MealEntry.self, WaterEntry.self, DailyTarget.self
            )
        } catch {
            fatalError("Gagal membuat database SwiftData: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .tint(AppTheme.primary)
        }
        .modelContainer(modelContainer)
    }
}
