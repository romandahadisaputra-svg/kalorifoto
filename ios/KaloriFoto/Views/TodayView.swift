import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MealEntry.timestamp, order: .reverse) private var allMeals: [MealEntry]
    @Query(sort: \WaterEntry.timestamp, order: .reverse) private var allWater: [WaterEntry]
    @Query private var targets: [DailyTarget]

    let onTapScan: () -> Void

    private var calorieGoal: Double { targets.first?.calorieGoal ?? 2000 }
    private var proteinGoal: Double { targets.first?.proteinGoal ?? 90 }
    private var carbsGoal: Double { targets.first?.carbsGoal ?? 250 }
    private var fatGoal: Double { targets.first?.fatGoal ?? 65 }
    private var sugarLimit: Double { targets.first?.sugarLimit ?? 50 }
    private var waterGoalML: Int { targets.first?.waterGoalML ?? 2000 }

    private var todayMeals: [MealEntry] {
        allMeals.filter { Calendar.current.isDateInToday($0.timestamp) }
    }

    private var todayWaterML: Int {
        allWater
            .filter { Calendar.current.isDateInToday($0.timestamp) }
            .reduce(0) { $0 + $1.amountML }
    }

    private var totalCalories: Double { todayMeals.reduce(0) { $0 + $1.totalCalories } }
    private var totalProtein: Double { todayMeals.reduce(0) { $0 + $1.totalProtein } }
    private var totalCarbs: Double { todayMeals.reduce(0) { $0 + $1.totalCarbs } }
    private var totalFat: Double { todayMeals.reduce(0) { $0 + $1.totalFat } }
    private var totalSugar: Double { todayMeals.reduce(0) { $0 + $1.totalSugar } }

    var body: some View {
        NavigationStack {
            List {
                summarySection
                waterSection
                journalSections
            }
            .listStyle(.insetGrouped)
            .navigationTitle("KaloriFoto")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onTapScan) {
                        Label("Foto Makanan", systemImage: "camera.fill")
                            .fontWeight(.semibold)
                    }
                }
            }
            .onAppear {
                if targets.isEmpty {
                    modelContext.insert(DailyTarget())
                }
            }
        }
    }

    private var summarySection: some View {
        Section {
            VStack(spacing: 16) {
                HStack(spacing: 18) {
                    CalorieRingView(consumed: totalCalories, goal: calorieGoal)

                    VStack(alignment: .leading, spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Asupan Hari Ini")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                            Text(AppTheme.formatKcal(totalCalories))
                                .font(.title3.weight(.bold))
                                .monospacedDigit()
                            Text("Target \(AppTheme.formatKcal(calorieGoal))")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Divider()

                        MacroBarView(
                            title: "Gula (Maks Kemenkes)",
                            value: totalSugar,
                            goal: sugarLimit,
                            unit: "g",
                            color: AppTheme.sugarColor,
                            warnWhenExceeded: true
                        )
                    }
                }

                VStack(spacing: 10) {
                    MacroBarView(title: "Protein", value: totalProtein, goal: proteinGoal, unit: "g", color: AppTheme.proteinColor)
                    MacroBarView(title: "Karbohidrat", value: totalCarbs, goal: carbsGoal, unit: "g", color: AppTheme.carbsColor)
                    MacroBarView(title: "Lemak", value: totalFat, goal: fatGoal, unit: "g", color: AppTheme.fatColor)
                }

                Button(action: onTapScan) {
                    HStack(spacing: 8) {
                        Image(systemName: "camera.viewfinder")
                        Text("Foto Makanan / Minuman Kemasan")
                    }
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(AppTheme.primary, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 6)
        } header: {
            Text(Date().formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "id_ID"))))
        }
    }

    private var waterSection: some View {
        Section("Air Minum") {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(AppTheme.waterColor.opacity(0.15))
                        .frame(width: 42, height: 42)
                    Image(systemName: "drop.fill")
                        .foregroundStyle(AppTheme.waterColor)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("\(todayWaterML) / \(waterGoalML) ml")
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                    ProgressView(value: min(Double(todayWaterML) / Double(max(1, waterGoalML)), 1.0))
                        .tint(AppTheme.waterColor)
                }

                HStack(spacing: 6) {
                    Button("+250") {
                        modelContext.insert(WaterEntry(amountML: 250))
                    }
                    .buttonStyle(.bordered)
                    .tint(AppTheme.waterColor)
                    .controlSize(.small)

                    Button("+500") {
                        modelContext.insert(WaterEntry(amountML: 500))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.waterColor)
                    .controlSize(.small)
                }
            }
            .padding(.vertical, 2)
        }
    }

    @ViewBuilder
    private var journalSections: some View {
        if todayMeals.isEmpty {
            Section("Jurnal Hari Ini") {
                VStack(spacing: 12) {
                    Image(systemName: "fork.knife.circle")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    Text("Belum ada catatan hari ini")
                        .font(.headline)
                    Text("Foto makanan seperti Nasi Padang atau botol minuman kemasan untuk otomatis mencatat kalorinya.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 10) {
                        Button("Scan Sekarang", action: onTapScan)
                            .buttonStyle(.borderedProminent)
                            .tint(AppTheme.primary)
                            .controlSize(.small)

                        if allMeals.isEmpty {
                            Button("Muat Contoh") {
                                loadSampleData()
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            }
        } else {
            ForEach(MealCategory.allCases) { category in
                let meals = todayMeals.filter { $0.category == category }
                if !meals.isEmpty {
                    let subtotal = meals.reduce(0) { $0 + $1.totalCalories }
                    Section {
                        ForEach(meals) { meal in
                            NavigationLink {
                                MealDetailView(entry: meal)
                            } label: {
                                MealRowCard(entry: meal)
                            }
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                modelContext.delete(meals[index])
                            }
                        }
                    } header: {
                        HStack {
                            Label(category.rawValue, systemImage: category.symbolName)
                            Spacer()
                            Text(AppTheme.formatKcal(subtotal))
                                .monospacedDigit()
                        }
                    }
                }
            }
        }
    }

    private func loadSampleData() {
        for entry in DemoDataProvider.sampleJournalEntries() {
            modelContext.insert(entry)
        }
        modelContext.insert(WaterEntry(amountML: 500))
    }
}
