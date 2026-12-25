import SwiftUI
import SwiftData
import Charts

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MealEntry.timestamp, order: .reverse) private var allMeals: [MealEntry]
    @Query private var targets: [DailyTarget]

    @State private var selectedDate: Date = .now
    @State private var selectedMetric: ChartMetric = .calories

    enum ChartMetric: String, CaseIterable, Identifiable {
        case calories = "Kalori"
        case sugar = "Gula"
        var id: String { rawValue }
    }

    private var calorieGoal: Double { targets.first?.calorieGoal ?? 2000 }
    private var sugarLimit: Double { targets.first?.sugarLimit ?? 50 }

    private struct DayPoint: Identifiable {
        let id = UUID()
        let date: Date
        let label: String
        let value: Double
    }

    private var last7Days: [DayPoint] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        let locale = Locale(identifier: "id_ID")

        return (0..<7).reversed().map { offset in
            let date = cal.date(byAdding: .day, value: -offset, to: today) ?? today
            let meals = allMeals.filter { cal.isDate($0.timestamp, inSameDayAs: date) }
            let total = selectedMetric == .calories
                ? meals.reduce(0) { $0 + $1.totalCalories }
                : meals.reduce(0) { $0 + $1.totalSugar }

            let fmt = DateFormatter()
            fmt.locale = locale
            fmt.dateFormat = "E"
            return DayPoint(date: date, label: fmt.string(from: date), value: total)
        }
    }

    private var mealsForSelectedDate: [MealEntry] {
        allMeals.filter { Calendar.current.isDate($0.timestamp, inSameDayAs: selectedDate) }
    }

    private var selectedDayCalories: Double {
        mealsForSelectedDate.reduce(0) { $0 + $1.totalCalories }
    }

    private var selectedDaySugar: Double {
        mealsForSelectedDate.reduce(0) { $0 + $1.totalSugar }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Tren 7 Hari Terakhir") {
                    VStack(spacing: 12) {
                        Picker("Metrik", selection: $selectedMetric) {
                            ForEach(ChartMetric.allCases) { metric in
                                Text(metric.rawValue).tag(metric)
                            }
                        }
                        .pickerStyle(.segmented)

                        Chart {
                            ForEach(last7Days) { point in
                                BarMark(
                                    x: .value("Hari", point.label),
                                    y: .value(selectedMetric.rawValue, point.value)
                                )
                                .foregroundStyle(
                                    Calendar.current.isDate(point.date, inSameDayAs: selectedDate)
                                        ? (selectedMetric == .calories ? AppTheme.primary : AppTheme.sugarColor)
                                        : (selectedMetric == .calories ? AppTheme.primary.opacity(0.45) : AppTheme.sugarColor.opacity(0.45))
                                )
                                .cornerRadius(6)
                            }

                            RuleMark(
                                y: .value(
                                    "Target",
                                    selectedMetric == .calories ? calorieGoal : sugarLimit
                                )
                            )
                            .foregroundStyle(AppTheme.warningColor)
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                            .annotation(position: .top, alignment: .trailing) {
                                Text(selectedMetric == .calories ? "Target" : "Maks 50g")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(AppTheme.warningColor)
                            }
                        }
                        .frame(height: 190)
                    }
                    .padding(.vertical, 6)
                }

                Section("Pilih Tanggal") {
                    DatePicker(
                        "Tanggal Jurnal",
                        selection: $selectedDate,
                        in: ...Date(),
                        displayedComponents: .date
                    )

                    HStack {
                        MacroPillBadge(
                            label: "Total Kalori",
                            value: AppTheme.formatKcal(selectedDayCalories),
                            color: AppTheme.primary
                        )
                        MacroPillBadge(
                            label: "Total Gula",
                            value: AppTheme.formatGrams(selectedDaySugar),
                            color: AppTheme.sugarColor
                        )
                    }
                }

                Section {
                    if mealsForSelectedDate.isEmpty {
                        Text("Tidak ada catatan makan di tanggal ini.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 12)
                    } else {
                        ForEach(mealsForSelectedDate) { entry in
                            NavigationLink {
                                MealDetailView(entry: entry)
                            } label: {
                                MealRowCard(entry: entry)
                            }
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                modelContext.delete(mealsForSelectedDate[index])
                            }
                        }
                    }
                } header: {
                    Text(selectedDate.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "id_ID"))))
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Riwayat Jurnal")
        }
    }
}
