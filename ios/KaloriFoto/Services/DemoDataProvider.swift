import Foundation

enum DemoDataProvider {
    static let nasiPadangDraft = EditableMealDraft(
        mealName: "Nasi Padang Komplit",
        brandName: "Rumah Makan Padang",
        category: .lunch,
        scanMode: .food,
        healthNote: "Tinggi protein & kalori. Porsi santan dan natrium cukup tinggi — imbangi dengan air putih dan kurangi kuah berlebih bila sedang menjaga defisit kalori.",
        confidenceNote: "Mode Demo • Estimasi porsi standar piring makan Indonesia",
        imageData: nil,
        components: [
            MealComponent(name: "Nasi Putih", portionDescription: "1 piring (±150 g)", calories: 195, protein: 4, carbs: 43, fat: 0.4, sugar: 0.1, sodium: 5),
            MealComponent(name: "Rendang Daging Sapi", portionDescription: "1 potong sedang (±75 g)", calories: 195, protein: 16, carbs: 4, fat: 13, sugar: 1, sodium: 320),
            MealComponent(name: "Gulai Ayam + Kuah", portionDescription: "1 potong kecil + 2 sdm kuah", calories: 225, protein: 18, carbs: 5, fat: 15, sugar: 1.5, sodium: 410),
            MealComponent(name: "Sayur Nangka (Cubadak)", portionDescription: "1 centong (±80 g)", calories: 85, protein: 2, carbs: 8, fat: 5, sugar: 2, sodium: 240),
            MealComponent(name: "Daun Singkong Rebus", portionDescription: "1 porsi (±50 g)", calories: 35, protein: 3, carbs: 5, fat: 0.5, sugar: 0.5, sodium: 40),
            MealComponent(name: "Sambal Ijo", portionDescription: "1 sdm (±20 g)", calories: 35, protein: 0.5, carbs: 2, fat: 3, sugar: 0.5, sodium: 130)
        ],
        isDemoResult: true
    )

    static let packagedTeaDraft = EditableMealDraft(
        mealName: "Teh Melati Kemasan Botol",
        brandName: "Scan Label Kemasan (Demo)",
        category: .snack,
        scanMode: .packagedDrink,
        healthNote: "Gula mencapai sekitar 44% dari batas harian Kemenkes RI (50 g/hari). Pertimbangkan varian tawar atau less sugar.",
        confidenceNote: "Mode Demo • Simulasi pembacaan tabel Informasi Nilai Gizi 350 ml",
        imageData: nil,
        components: [
            MealComponent(name: "Minuman Teh Melati (1 botol)", portionDescription: "1 sajian (350 ml)", calories: 90, protein: 0, carbs: 22, fat: 0, sugar: 22, sodium: 15)
        ],
        isDemoResult: true
    )

    static let esKopiSusuDraft = EditableMealDraft(
        mealName: "Es Kopi Susu Gula Aren",
        brandName: "Kedai Kopi Lokal (Demo)",
        category: .snack,
        scanMode: .packagedDrink,
        healthNote: "Mengandung susu kental manis & sirup gula aren. Cukup tinggi gula tambahan (±24 g) untuk 1 gelas.",
        confidenceNote: "Mode Demo • Estimasi gelas ukuran reguler (250–300 ml)",
        imageData: nil,
        components: [
            MealComponent(name: "Espresso + Susu Segar", portionDescription: "±180 ml", calories: 110, protein: 5, carbs: 8, fat: 6, sugar: 7, sodium: 80),
            MealComponent(name: "Sirup Gula Aren", portionDescription: "±2 sdm (25 ml)", calories: 75, protein: 0, carbs: 19, fat: 0, sugar: 17, sodium: 10)
        ],
        isDemoResult: true
    )

    static let buburAyamDraft = EditableMealDraft(
        mealName: "Bubur Ayam Komplit",
        brandName: "Kaki Lima (Demo)",
        category: .breakfast,
        scanMode: .food,
        healthNote: "Sarapan ringan & mudah dicerna, namun rendah serat. Tambahkan telur rebus untuk ekstra protein.",
        confidenceNote: "Mode Demo • Estimasi 1 mangkuk sedang",
        imageData: nil,
        components: [
            MealComponent(name: "Bubur Nasi", portionDescription: "1 mangkuk (±250 g)", calories: 185, protein: 4, carbs: 39, fat: 0.5, sugar: 0.3, sodium: 300),
            MealComponent(name: "Ayam Suwir + Cakwe + Kacang", portionDescription: "±60 g", calories: 155, protein: 12, carbs: 10, fat: 7.5, sugar: 0.5, sodium: 380),
            MealComponent(name: "Kerupuk & Kecap Manis", portionDescription: "1 genggam + 1 sdt", calories: 55, protein: 0.5, carbs: 8, fat: 2.2, sugar: 2, sodium: 140)
        ],
        isDemoResult: true
    )

    static func sampleJournalEntries() -> [MealEntry] {
        let cal = Calendar.current
        let now = Date()

        func time(daysAgo: Int, hour: Int, minute: Int) -> Date {
            let base = cal.date(byAdding: .day, value: -daysAgo, to: now) ?? now
            return cal.date(bySettingHour: hour, minute: minute, second: 0, of: base) ?? base
        }

        return [
            buburAyamDraft.toMealEntry(timestamp: time(daysAgo: 0, hour: 7, minute: 30)),
            nasiPadangDraft.toMealEntry(timestamp: time(daysAgo: 0, hour: 12, minute: 45)),
            packagedTeaDraft.toMealEntry(timestamp: time(daysAgo: 0, hour: 15, minute: 15)),

            MealEntry(
                name: "Nasi Goreng Kampung + Telur",
                category: .dinner,
                scanMode: .food,
                timestamp: time(daysAgo: 1, hour: 19, minute: 30),
                healthNote: "Karbohidrat dan lemak cukup tinggi dari minyak gorengan.",
                confidenceNote: "Data contoh",
                components: [
                    MealComponent(name: "Nasi Goreng Kampung", portionDescription: "1 piring", calories: 480, protein: 12, carbs: 62, fat: 20, sugar: 3, sodium: 890),
                    MealComponent(name: "Telur Mata Sapi", portionDescription: "1 butir", calories: 95, protein: 6.5, carbs: 0.5, fat: 7.5, sugar: 0.2, sodium: 95)
                ]
            ),
            esKopiSusuDraft.toMealEntry(timestamp: time(daysAgo: 1, hour: 14, minute: 10)),
            MealEntry(
                name: "Soto Ayam + Nasi",
                category: .lunch,
                scanMode: .food,
                timestamp: time(daysAgo: 1, hour: 12, minute: 20),
                healthNote: "Kuah hangat kaya rempah dan relatif seimbang.",
                confidenceNote: "Data contoh",
                components: [
                    MealComponent(name: "Soto Ayam Lamongan", portionDescription: "1 mangkuk", calories: 310, protein: 22, carbs: 24, fat: 14, sugar: 1, sodium: 820),
                    MealComponent(name: "Nasi Putih", portionDescription: "1/2 piring (±100 g)", calories: 130, protein: 2.5, carbs: 28, fat: 0.3, sugar: 0.1, sodium: 3)
                ]
            ),
            MealEntry(
                name: "Gado-Gado + Lontong",
                category: .lunch,
                scanMode: .food,
                timestamp: time(daysAgo: 2, hour: 13, minute: 0),
                healthNote: "Tinggi serat dan lemak sehat dari bumbu kacang.",
                confidenceNote: "Data contoh",
                components: [
                    MealComponent(name: "Sayuran Rebus + Tahu Tempe", portionDescription: "1 porsi", calories: 210, protein: 13, carbs: 18, fat: 9, sugar: 2, sodium: 220),
                    MealComponent(name: "Lontong & Bumbu Kacang", portionDescription: "1 porsi", calories: 330, protein: 9, carbs: 38, fat: 16, sugar: 7, sodium: 450)
                ]
            ),
            MealEntry(
                name: "Ayam Bakar + Nasi + Lalapan",
                category: .dinner,
                scanMode: .food,
                timestamp: time(daysAgo: 2, hour: 19, minute: 15),
                healthNote: "Sumber protein bagus dengan lemak lebih rendah dari gorengan.",
                confidenceNote: "Data contoh",
                components: [
                    MealComponent(name: "Ayam Bakar Dada/Paha", portionDescription: "1 potong", calories: 270, protein: 29, carbs: 8, fat: 13, sugar: 5, sodium: 480),
                    MealComponent(name: "Nasi Putih + Lalapan", portionDescription: "1 porsi", calories: 210, protein: 4.5, carbs: 46, fat: 0.5, sugar: 1, sodium: 25)
                ]
            )
        ]
    }
}
