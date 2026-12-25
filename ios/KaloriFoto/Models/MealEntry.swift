import Foundation
import SwiftData

enum MealCategory: String, Codable, CaseIterable, Identifiable {
    case breakfast = "Sarapan"
    case lunch = "Makan Siang"
    case dinner = "Makan Malam"
    case snack = "Minuman & Camilan"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.stars.fill"
        case .snack: return "cup.and.saucer.fill"
        }
    }

    static func suggested(for date: Date = .now) -> MealCategory {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 5..<11: return .breakfast
        case 11..<15: return .lunch
        case 18..<22: return .dinner
        default: return .snack
        }
    }
}

enum ScanMode: String, Codable, CaseIterable, Identifiable {
    case food = "Makanan"
    case packagedDrink = "Minuman Kemasan"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .food: return "fork.knife"
        case .packagedDrink: return "waterbottle.fill"
        }
    }

    var shortHint: String {
        switch self {
        case .food:
            return "Foto piring makanan seperti Nasi Padang, soto, atau menu warteg"
        case .packagedDrink:
            return "Foto kemasan atau tabel Informasi Nilai Gizi pada botol/kotak minuman"
        }
    }
}

struct MealComponent: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var portionDescription: String
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var sugar: Double
    var sodium: Double // mg
}

@Model
final class MealEntry {
    var id: UUID
    var name: String
    var brandName: String
    var categoryRaw: String
    var scanModeRaw: String
    var timestamp: Date
    var notes: String
    var portionMultiplier: Double
    var healthNote: String
    var confidenceNote: String
    @Attribute(.externalStorage) var imageData: Data?
    var componentsData: Data

    init(
        id: UUID = UUID(),
        name: String,
        brandName: String = "",
        category: MealCategory = .lunch,
        scanMode: ScanMode = .food,
        timestamp: Date = .now,
        notes: String = "",
        portionMultiplier: Double = 1.0,
        healthNote: String = "",
        confidenceNote: String = "",
        imageData: Data? = nil,
        components: [MealComponent] = []
    ) {
        self.id = id
        self.name = name
        self.brandName = brandName
        self.categoryRaw = category.rawValue
        self.scanModeRaw = scanMode.rawValue
        self.timestamp = timestamp
        self.notes = notes
        self.portionMultiplier = max(0.1, portionMultiplier)
        self.healthNote = healthNote
        self.confidenceNote = confidenceNote
        self.imageData = imageData
        self.componentsData = (try? JSONEncoder().encode(components)) ?? Data()
    }

    var category: MealCategory {
        get { MealCategory(rawValue: categoryRaw) ?? .lunch }
        set { categoryRaw = newValue.rawValue }
    }

    var scanMode: ScanMode {
        get { ScanMode(rawValue: scanModeRaw) ?? .food }
        set { scanModeRaw = newValue.rawValue }
    }

    var components: [MealComponent] {
        get {
            guard !componentsData.isEmpty else { return [] }
            return (try? JSONDecoder().decode([MealComponent].self, from: componentsData)) ?? []
        }
        set {
            componentsData = (try? JSONEncoder().encode(newValue)) ?? Data()
        }
    }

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
}

@Model
final class WaterEntry {
    var id: UUID
    var amountML: Int
    var timestamp: Date

    init(id: UUID = UUID(), amountML: Int = 250, timestamp: Date = .now) {
        self.id = id
        self.amountML = amountML
        self.timestamp = timestamp
    }
}

@Model
final class DailyTarget {
    var id: UUID
    var calorieGoal: Double
    var proteinGoal: Double
    var carbsGoal: Double
    var fatGoal: Double
    var sugarLimit: Double
    var waterGoalML: Int

    init(
        id: UUID = UUID(),
        calorieGoal: Double = 2000,
        proteinGoal: Double = 90,
        carbsGoal: Double = 250,
        fatGoal: Double = 65,
        sugarLimit: Double = 50, // Kemenkes RI max recommended added sugar 50g/day
        waterGoalML: Int = 2000
    ) {
        self.id = id
        self.calorieGoal = calorieGoal
        self.proteinGoal = proteinGoal
        self.carbsGoal = carbsGoal
        self.fatGoal = fatGoal
        self.sugarLimit = sugarLimit
        self.waterGoalML = waterGoalML
    }
}
