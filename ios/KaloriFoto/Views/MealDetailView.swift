import SwiftUI
import SwiftData
import UIKit

struct MealDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var entry: MealEntry

    @State private var showDeleteConfirm = false
    @State private var editedComponents: [MealComponent] = []
    @State private var showAddComponentSheet = false

    private let multipliers: [Double] = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]

    var body: some View {
        Form {
            if let data = entry.imageData, let uiImage = UIImage(data: data) {
                Section {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 220)
                        .clipped()
                        .listRowInsets(EdgeInsets())
                }
            }

            Section("Ringkasan Nutrisi") {
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.name)
                                .font(.headline)
                            if !entry.brandName.isEmpty {
                                Text(entry.brandName)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("\(Int(entry.totalCalories.rounded()))")
                                .font(.title2.weight(.bold))
                                .monospacedDigit()
                            Text("kkal")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }

                    HStack(spacing: 8) {
                        MacroPillBadge(label: "Protein", value: AppTheme.formatGrams(entry.totalProtein), color: AppTheme.proteinColor)
                        MacroPillBadge(label: "Karbo", value: AppTheme.formatGrams(entry.totalCarbs), color: AppTheme.carbsColor)
                        MacroPillBadge(label: "Lemak", value: AppTheme.formatGrams(entry.totalFat), color: AppTheme.fatColor)
                        MacroPillBadge(label: "Gula", value: AppTheme.formatGrams(entry.totalSugar), color: AppTheme.sugarColor)
                    }

                    if entry.totalSodium > 0 {
                        HStack {
                            Label("Natrium (Garam)", systemImage: "drop.triangle.fill")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(Int(entry.totalSodium.rounded())) mg")
                                .font(.caption.weight(.semibold))
                                .monospacedDigit()
                        }
                    }
                }
                .padding(.vertical, 4)
            }

            Section("Detail Jurnal") {
                TextField("Nama makanan / minuman", text: $entry.name)

                Picker("Kategori", selection: Binding(
                    get: { entry.category },
                    set: { entry.category = $0 }
                )) {
                    ForEach(MealCategory.allCases) { cat in
                        Label(cat.rawValue, systemImage: cat.symbolName).tag(cat)
                    }
                }

                DatePicker("Waktu Makan", selection: $entry.timestamp)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Pengali Porsi")
                        Spacer()
                        Text("\(AppTheme.formatNumber(entry.portionMultiplier))×")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(AppTheme.primary)
                            .monospacedDigit()
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(multipliers, id: \.self) { m in
                                Button("\(AppTheme.formatNumber(m))×") {
                                    entry.portionMultiplier = m
                                }
                                .buttonStyle(.bordered)
                                .tint(entry.portionMultiplier == m ? AppTheme.primary : .secondary)
                                .controlSize(.small)
                            }
                        }
                    }
                }
            }

            Section {
                ForEach(editedComponents) { item in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)
                                .font(.subheadline.weight(.medium))
                            Text(item.portionDescription)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text("P \(AppTheme.formatNumber(item.protein * entry.portionMultiplier))g • K \(AppTheme.formatNumber(item.carbs * entry.portionMultiplier))g • L \(AppTheme.formatNumber(item.fat * entry.portionMultiplier))g • Gula \(AppTheme.formatNumber(item.sugar * entry.portionMultiplier))g")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                        Spacer()
                        Text("\(Int((item.calories * entry.portionMultiplier).rounded())) kkal")
                            .font(.subheadline.weight(.semibold))
                            .monospacedDigit()
                    }
                }
                .onDelete { offsets in
                    editedComponents.remove(atOffsets: offsets)
                    entry.components = editedComponents
                }

                Button {
                    showAddComponentSheet = true
                } label: {
                    Label("Tambah Komponen Manual", systemImage: "plus.circle.fill")
                }
            } header: {
                Text("Rincian Komponen")
            }

            if !entry.healthNote.isEmpty || !entry.confidenceNote.isEmpty {
                Section("Catatan Gizi") {
                    if !entry.healthNote.isEmpty {
                        Label(entry.healthNote, systemImage: "heart.text.square.fill")
                            .font(.caption)
                            .foregroundStyle(.primary)
                    }
                    if !entry.confidenceNote.isEmpty {
                        Label(entry.confidenceNote, systemImage: "sparkles")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Catatan Pribadi") {
                TextField("Contoh: habis olahraga, porsi setengah nasi...", text: $entry.notes, axis: .vertical)
                    .lineLimit(3...6)
            }

            Section {
                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Label("Hapus dari Jurnal", systemImage: "trash")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
        }
        .navigationTitle("Detail Makan")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            editedComponents = entry.components
        }
        .sheet(isPresented: $showAddComponentSheet) {
            AddComponentSheet { newItem in
                editedComponents.append(newItem)
                entry.components = editedComponents
            }
        }
        .confirmationDialog("Hapus catatan makan ini?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Hapus", role: .destructive) {
                modelContext.delete(entry)
                dismiss()
            }
            Button("Batal", role: .cancel) {}
        }
    }
}

struct AddComponentSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onAdd: (MealComponent) -> Void

    @State private var name = ""
    @State private var portion = "1 porsi"
    @State private var calories = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var fat = ""
    @State private var sugar = ""
    @State private var sodium = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Info Komponen") {
                    TextField("Nama (contoh: Kerupuk Putih)", text: $name)
                    TextField("Porsi (contoh: 2 buah / 30 g)", text: $portion)
                }
                Section("Nutrisi") {
                    numericField("Kalori (kkal)", text: $calories)
                    numericField("Protein (g)", text: $protein)
                    numericField("Karbohidrat (g)", text: $carbs)
                    numericField("Lemak (g)", text: $fat)
                    numericField("Gula (g)", text: $sugar)
                    numericField("Natrium (mg)", text: $sodium)
                }
            }
            .navigationTitle("Tambah Komponen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        let item = MealComponent(
                            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            portionDescription: portion.isEmpty ? "1 porsi" : portion,
                            calories: Double(calories.replacingOccurrences(of: ",", with: ".")) ?? 0,
                            protein: Double(protein.replacingOccurrences(of: ",", with: ".")) ?? 0,
                            carbs: Double(carbs.replacingOccurrences(of: ",", with: ".")) ?? 0,
                            fat: Double(fat.replacingOccurrences(of: ",", with: ".")) ?? 0,
                            sugar: Double(sugar.replacingOccurrences(of: ",", with: ".")) ?? 0,
                            sodium: Double(sodium.replacingOccurrences(of: ",", with: ".")) ?? 0
                        )
                        onAdd(item)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func numericField(_ label: String, text: Binding<String>) -> some View {
        HStack {
            Text(label)
            Spacer()
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
        }
    }
}
