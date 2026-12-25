import Foundation

struct NutritionAnalysisResponse: Codable {
    let mealName: String
    let brandName: String
    let detectedCategory: String
    let healthNote: String
    let confidenceNote: String
    let items: [AnalyzedItem]

    struct AnalyzedItem: Codable {
        let name: String
        let portionDescription: String
        let calories: Double
        let protein: Double
        let carbs: Double
        let fat: Double
        let sugar: Double
        let sodium: Double
    }
}

struct EditableMealDraft: Identifiable {
    let id = UUID()
    var mealName: String
    var brandName: String
    var category: MealCategory
    var scanMode: ScanMode
    var portionMultiplier: Double = 1.0
    var notes: String = ""
    var healthNote: String
    var confidenceNote: String
    var imageData: Data?
    var components: [MealComponent]
    var isDemoResult: Bool = false

    var totalCalories: Double {
        components.reduce(0) { $0 + $1.calories } * portionMultiplier
    }

    var totalProtein: Double {
        components.reduce(0) { $0 + $1.protein } * portionMultiplier
    }

    var totalCarbs: Double {
        components.reduce(0) { $0 + $1.carbs } * portionMultiplier
    }

    var totalFat: Double {
        components.reduce(0) { $0 + $1.fat } * portionMultiplier
    }

    var totalSugar: Double {
        components.reduce(0) { $0 + $1.sugar } * portionMultiplier
    }

    var totalSodium: Double {
        components.reduce(0) { $0 + $1.sodium } * portionMultiplier
    }

    static func from(
        response: NutritionAnalysisResponse,
        scanMode: ScanMode,
        imageData: Data?,
        isDemoResult: Bool = false
    ) -> EditableMealDraft {
        let mappedCategory: MealCategory
        switch response.detectedCategory.lowercased() {
        case "sarapan", "breakfast": mappedCategory = .breakfast
        case "makan siang", "lunch": mappedCategory = .lunch
        case "makan malam", "dinner": mappedCategory = .dinner
        case "minuman & camilan", "minuman", "camilan", "snack", "drink": mappedCategory = .snack
        default: mappedCategory = scanMode == .packagedDrink ? .snack : MealCategory.suggested()
        }

        let components = response.items.map { item in
            MealComponent(
                name: item.name,
                portionDescription: item.portionDescription,
                calories: max(0, item.calories),
                protein: max(0, item.protein),
                carbs: max(0, item.carbs),
                fat: max(0, item.fat),
                sugar: max(0, item.sugar),
                sodium: max(0, item.sodium)
            )
        }

        return EditableMealDraft(
            mealName: response.mealName,
            brandName: response.brandName,
            category: mappedCategory,
            scanMode: scanMode,
            healthNote: response.healthNote,
            confidenceNote: response.confidenceNote,
            imageData: imageData,
            components: components,
            isDemoResult: isDemoResult
        )
    }

    func toMealEntry(timestamp: Date = .now) -> MealEntry {
        MealEntry(
            name: mealName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? "Makanan Tanpa Nama"
                : mealName.trimmingCharacters(in: .whitespacesAndNewlines),
            brandName: brandName,
            category: category,
            scanMode: scanMode,
            timestamp: timestamp,
            notes: notes,
            portionMultiplier: portionMultiplier,
            healthNote: healthNote,
            confidenceNote: confidenceNote,
            imageData: imageData,
            components: components
        )
    }
}
