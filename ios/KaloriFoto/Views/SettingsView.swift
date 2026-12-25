import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var targets: [DailyTarget]
    @Query(sort: \MealEntry.timestamp, order: .reverse) private var allMeals: [MealEntry]
    @Query private var allWater: [WaterEntry]

    @AppStorage("useDemoMode") private var useDemoMode = true

    @State private var apiKeyInput = ""
    @State private var hasSavedAPIKey = false
    @State private var statusToast: String?
    @State private var showClearConfirm = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Gunakan Mode Demo (Simulasi)", isOn: $useDemoMode)

                    SecureField("Tempel Gemini API Key", text: $apiKeyInput)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    HStack {
                        Button("Simpan API Key") {
                            if KeychainHelper.saveAPIKey(apiKeyInput) {
                                hasSavedAPIKey = !apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                if hasSavedAPIKey {
                                    useDemoMode = false
                                }
                                statusToast = "API Key tersimpan aman di Keychain iPhone."
                                apiKeyInput = ""
                            }
                        }
                        .disabled(apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                        Spacer()

                        if hasSavedAPIKey {
                            Button("Hapus Key", role: .destructive) {
                                KeychainHelper.deleteAPIKey()
                                hasSavedAPIKey = false
                                useDemoMode = true
                                statusToast = "API Key dihapus. Beralih ke Mode Demo."
                            }
                        }
                    }

                    HStack {
                        Text("Status Key")
                        Spacer()
                        Label(
                            hasSavedAPIKey ? "Tersimpan" : "Belum Diisi",
                            systemImage: hasSavedAPIKey ? "checkmark.seal.fill" : "exclamationmark.circle"
                        )
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(hasSavedAPIKey ? AppTheme.primary : .secondary)
                    }

                    if let statusToast {
                        Text(statusToast)
                            .font(.caption)
                            .foregroundStyle(AppTheme.primary)
                    }
                } header: {
                    Text("Analisis AI (Gemini Vision)")
                } footer: {
                    Text("API key disimpan lokal di Keychain perangkat Anda dan dipakai langsung untuk menganalisis foto makanan serta label minuman kemasan.")
                }

                if let activeTarget = targets.first {
                    targetSection(target: activeTarget)
                }

                Section("Data & Ekspor Jurnal") {
                    ShareLink(
                        item: generateCSV(),
                        preview: SharePreview("Jurnal KaloriFoto.csv")
                    ) {
                        Label("Ekspor Jurnal ke CSV", systemImage: "square.and.arrow.up")
                    }

                    Button {
                        for entry in DemoDataProvider.sampleJournalEntries() {
                            modelContext.insert(entry)
                        }
                        statusToast = "Contoh jurnal makanan Indonesia berhasil ditambahkan."
                    } label: {
                        Label("Tambah Contoh Makanan Indonesia", systemImage: "fork.knife.circle")
                    }

                    Button(role: .destructive) {
                        showClearConfirm = true
                    } label: {
                        Label("Hapus Semua Catatan Jurnal", systemImage: "trash")
                    }
                }

                Section("Tentang") {
                    HStack {
                        Text("Aplikasi")
                        Spacer()
                        Text("KaloriFoto iOS v1.0")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Penyimpanan")
                        Spacer()
                        Text("Lokal (SwiftData + Keychain)")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Pengaturan")
            .onAppear {
                if targets.isEmpty {
                    modelContext.insert(DailyTarget())
                }
                hasSavedAPIKey = !KeychainHelper.loadAPIKey().isEmpty
            }
            .confirmationDialog(
                "Hapus seluruh riwayat makan dan air minum?",
                isPresented: $showClearConfirm,
                titleVisibility: .visible
            ) {
                Button("Hapus Semua", role: .destructive) {
                    for meal in allMeals { modelContext.delete(meal) }
                    for water in allWater { modelContext.delete(water) }
                    statusToast = "Semua catatan telah dibersihkan."
                }
                Button("Batal", role: .cancel) {}
            }
        }
    }

    private func targetSection(target: DailyTarget) -> some View {
        Section("Target Harian") {
            Stepper("Kalori: \(Int(target.calorieGoal)) kkal", value: Binding(
                get: { target.calorieGoal },
                set: { target.calorieGoal = $0 }
            ), in: 1000...4500, step: 50)

            Stepper("Protein: \(Int(target.proteinGoal)) g", value: Binding(
                get: { target.proteinGoal },
                set: { target.proteinGoal = $0 }
            ), in: 30...250, step: 5)

            Stepper("Karbohidrat: \(Int(target.carbsGoal)) g", value: Binding(
                get: { target.carbsGoal },
                set: { target.carbsGoal = $0 }
            ), in: 50...500, step: 10)

            Stepper("Lemak: \(Int(target.fatGoal)) g", value: Binding(
                get: { target.fatGoal },
                set: { target.fatGoal = $0 }
            ), in: 20...180, step: 5)

            Stepper("Batas Gula: \(Int(target.sugarLimit)) g", value: Binding(
                get: { target.sugarLimit },
                set: { target.sugarLimit = $0 }
            ), in: 15...100, step: 5)

            Stepper("Air Minum: \(target.waterGoalML) ml", value: Binding(
                get: { target.waterGoalML },
                set: { target.waterGoalML = $0 }
            ), in: 1000...5000, step: 250)
        }
    }

    private func generateCSV() -> String {
        var lines = ["Tanggal,Kategori,Nama,Mode,Porsi,Kalori (kkal),Protein (g),Karbohidrat (g),Lemak (g),Gula (g),Natrium (mg),Catatan"]
        let fmt = ISO8601DateFormatter()
        for meal in allMeals {
            let safeName = meal.name.replacingOccurrences(of: "\"", with: "\"\"")
            let safeNotes = meal.notes.replacingOccurrences(of: "\"", with: "\"\"")
            let row = [
                fmt.string(from: meal.timestamp),
                meal.category.rawValue,
                "\"\(safeName)\"",
                meal.scanMode.rawValue,
                String(format: "%.2f", meal.portionMultiplier),
                String(Int(meal.totalCalories.rounded())),
                AppTheme.formatNumber(meal.totalProtein),
                AppTheme.formatNumber(meal.totalCarbs),
                AppTheme.formatNumber(meal.totalFat),
                AppTheme.formatNumber(meal.totalSugar),
                String(Int(meal.totalSodium.rounded())),
                "\"\(safeNotes)\""
            ].joined(separator: ",")
            lines.append(row)
        }
        return lines.joined(separator: "\n")
    }
}
