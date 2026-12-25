import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct ScanView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("useDemoMode") private var useDemoMode = true

    let onSaved: () -> Void

    @State private var scanMode: ScanMode = .food
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var capturedImageData: Data?
    @State private var showCamera = false
    @State private var isAnalyzing = false
    @State private var errorMessage: String?
    @State private var pendingDraft: EditableMealDraft?
    @State private var showManualEntry = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    statusBanner

                    Picker("Mode Scan", selection: $scanMode) {
                        ForEach(ScanMode.allCases) { mode in
                            Label(mode.rawValue, systemImage: mode.symbolName).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    previewCard

                    VStack(spacing: 12) {
                        Button {
                            showCamera = true
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "camera.fill")
                                Text("Ambil Foto Sekarang")
                            }
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(AppTheme.primary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .foregroundStyle(.white)
                        }
                        .disabled(isAnalyzing)

                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            HStack(spacing: 10) {
                                Image(systemName: "photo.on.rectangle.angled")
                                Text("Pilih dari Galeri Foto")
                            }
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(AppTheme.cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .foregroundStyle(.primary)
                        }
                        .disabled(isAnalyzing)
                    }

                    if capturedImageData != nil {
                        Button {
                            Task { await analyzeCurrentImage() }
                        } label: {
                            HStack(spacing: 8) {
                                if isAnalyzing {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Image(systemName: "sparkles")
                                }
                                Text(isAnalyzing ? "Menganalisis Nutrisi..." : "Analisis Foto Ini")
                            }
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(AppTheme.proteinColor, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .foregroundStyle(.white)
                        }
                        .disabled(isAnalyzing)
                    }

                    if let errorMessage {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(AppTheme.warningColor)
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundStyle(.primary)
                            Spacer()
                        }
                        .padding(12)
                        .background(AppTheme.warningColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    quickDemoSection

                    Button {
                        showManualEntry = true
                    } label: {
                        Label("Catat Manual Tanpa Foto", systemImage: "square.and.pencil")
                            .font(.subheadline.weight(.medium))
                    }
                    .padding(.top, 4)
                }
                .padding()
            }
            .background(AppTheme.pageBackground)
            .navigationTitle("Scan Foto")
            .fullScreenCover(isPresented: $showCamera) {
                CameraPickerView(sourceType: .camera) { data in
                    capturedImageData = data
                    errorMessage = nil
                    Task { await analyzeCurrentImage() }
                }
                .ignoresSafeArea()
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self) {
                        capturedImageData = data
                        errorMessage = nil
                        await analyzeCurrentImage()
                    }
                }
            }
            .sheet(item: $pendingDraft) { draft in
                DraftReviewSheet(draft: draft) { entry in
                    modelContext.insert(entry)
                    capturedImageData = nil
                    pendingDraft = nil
                    onSaved()
                }
            }
            .sheet(isPresented: $showManualEntry) {
                ManualMealSheet { entry in
                    modelContext.insert(entry)
                    showManualEntry = false
                    onSaved()
                }
            }
        }
    }

    private var statusBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: useDemoMode ? "sparkles.rectangle.stack.fill" : "checkmark.shield.fill")
                .foregroundStyle(useDemoMode ? AppTheme.carbsColor : AppTheme.primary)
            VStack(alignment: .leading, spacing: 1) {
                Text(useDemoMode ? "Mode Demo Aktif" : "AI Gemini Vision Aktif")
                    .font(.caption.weight(.bold))
                Text(useDemoMode
                     ? "Hasil scan memakai data simulasi. Isi API key di Pengaturan untuk analisis foto asli."
                     : "Foto akan dianalisis menggunakan Gemini Vision dengan API key Anda.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(12)
        .background(AppTheme.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var previewCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(AppTheme.cardBackground)
                .frame(height: 250)

            if let data = capturedImageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 250)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay {
                        if isAnalyzing {
                            ZStack {
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .fill(.black.opacity(0.45))
                                VStack(spacing: 12) {
                                    ProgressView()
                                        .scaleEffect(1.3)
                                        .tint(.white)
                                    Text(scanMode == .food ? "Mengenali menu & porsi..." : "Membaca label Informasi Nilai Gizi...")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.white)
                                }
                            }
                        }
                    }
            } else {
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(AppTheme.primarySoft)
                            .frame(width: 72, height: 72)
                        Image(systemName: scanMode.symbolName)
                            .font(.system(size: 30, weight: .semibold))
                            .foregroundStyle(AppTheme.primary)
                    }
                    Text(scanMode == .food ? "Arahkan kamera ke makanan" : "Arahkan kamera ke label minuman")
                        .font(.headline)
                    Text(scanMode.shortHint)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: capturedImageData == nil ? [7, 5] : []))
                .foregroundStyle(capturedImageData == nil ? AppTheme.primary.opacity(0.35) : .clear)
        )
    }

    private var quickDemoSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Coba Contoh Cepat")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                Button {
                    pendingDraft = DemoDataProvider.nasiPadangDraft
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Image(systemName: "fork.knife")
                            .foregroundStyle(AppTheme.primary)
                        Text("Nasi Padang")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                        Text("770 kkal • 6 lauk")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(AppTheme.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    pendingDraft = DemoDataProvider.packagedTeaDraft
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Image(systemName: "waterbottle.fill")
                            .foregroundStyle(AppTheme.sugarColor)
                        Text("Teh Botol")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                        Text("90 kkal • 22g gula")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(AppTheme.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func analyzeCurrentImage() async {
        guard let data = capturedImageData else { return }
        isAnalyzing = true
        errorMessage = nil
        defer { isAnalyzing = false }

        do {
            let result = try await GeminiVisionService.shared.analyze(
                imageData: data,
                mode: scanMode,
                useDemoMode: useDemoMode
            )
            pendingDraft = result
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct DraftReviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State var draft: EditableMealDraft
    @State private var showAddComponent = false
    let onSave: (MealEntry) -> Void

    private let multipliers: [Double] = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]

    var body: some View {
        NavigationStack {
            Form {
                if draft.isDemoResult {
                    Section {
                        Label("Hasil ini menggunakan Mode Demo. Anda tetap bisa mengubah porsi dan menyimpannya ke jurnal.", systemImage: "info.circle.fill")
                            .font(.caption)
                            .foregroundStyle(AppTheme.carbsColor)
                    }
                }

                if let data = draft.imageData, let uiImage = UIImage(data: data) {
                    Section {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: 190)
                            .clipped()
                            .listRowInsets(EdgeInsets())
                    }
                }

                Section("Hasil Estimasi Nutrisi") {
                    TextField("Nama makanan / minuman", text: $draft.mealName)
                        .font(.headline)

                    HStack(spacing: 8) {
                        MacroPillBadge(label: "Kalori", value: "\(Int(draft.totalCalories.rounded()))", color: AppTheme.primary)
                        MacroPillBadge(label: "Protein", value: AppTheme.formatGrams(draft.totalProtein), color: AppTheme.proteinColor)
                        MacroPillBadge(label: "Karbo", value: AppTheme.formatGrams(draft.totalCarbs), color: AppTheme.carbsColor)
                        MacroPillBadge(label: "Lemak", value: AppTheme.formatGrams(draft.totalFat), color: AppTheme.fatColor)
                    }

                    HStack {
                        Label("Gula Total", systemImage: "cube.fill")
                            .font(.caption)
                            .foregroundStyle(AppTheme.sugarColor)
                        Spacer()
                        Text(AppTheme.formatGrams(draft.totalSugar))
                            .font(.caption.weight(.bold))
                            .monospacedDigit()
                            .foregroundStyle(draft.totalSugar >= 20 ? AppTheme.warningColor : .primary)
                    }
                }

                Section("Sesuaikan Porsi & Waktu") {
                    Picker("Kategori", selection: $draft.category) {
                        ForEach(MealCategory.allCases) { cat in
                            Label(cat.rawValue, systemImage: cat.symbolName).tag(cat)
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(multipliers, id: \.self) { m in
                                Button("\(AppTheme.formatNumber(m))×") {
                                    draft.portionMultiplier = m
                                }
                                .buttonStyle(.bordered)
                                .tint(draft.portionMultiplier == m ? AppTheme.primary : .secondary)
                                .controlSize(.small)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }

                Section("Rincian Komponen (\(draft.components.count))") {
                    ForEach(draft.components) { item in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name)
                                    .font(.subheadline.weight(.medium))
                                Text(item.portionDescription)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(Int((item.calories * draft.portionMultiplier).rounded())) kkal")
                                .font(.subheadline.weight(.semibold))
                                .monospacedDigit()
                        }
                    }
                    .onDelete { offsets in
                        draft.components.remove(atOffsets: offsets)
                    }

                    Button {
                        showAddComponent = true
                    } label: {
                        Label("Tambah Komponen", systemImage: "plus.circle.fill")
                    }
                }

                if !draft.healthNote.isEmpty {
                    Section("Catatan Gizi") {
                        Text(draft.healthNote)
                            .font(.caption)
                        if !draft.confidenceNote.isEmpty {
                            Text(draft.confidenceNote)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("Catatan Jurnal (Opsional)") {
                    TextField("Tulis catatan pribadi...", text: $draft.notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Periksa & Simpan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        onSave(draft.toMealEntry())
                    }
                    .fontWeight(.bold)
                    .disabled(draft.components.isEmpty)
                }
            }
            .sheet(isPresented: $showAddComponent) {
                AddComponentSheet { item in
                    draft.components.append(item)
                }
            }
        }
    }
}

struct ManualMealSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (MealEntry) -> Void

    @State private var name = ""
    @State private var category: MealCategory = MealCategory.suggested()
    @State private var scanMode: ScanMode = .food
    @State private var calories = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var fat = ""
    @State private var sugar = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Informasi") {
                    TextField("Nama makanan / minuman", text: $name)
                    Picker("Jenis", selection: $scanMode) {
                        ForEach(ScanMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    Picker("Kategori", selection: $category) {
                        ForEach(MealCategory.allCases) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                }

                Section("Estimasi Nutrisi") {
                    field("Kalori (kkal)", text: $calories)
                    field("Protein (g)", text: $protein)
                    field("Karbohidrat (g)", text: $carbs)
                    field("Lemak (g)", text: $fat)
                    field("Gula (g)", text: $sugar)
                }

                Section("Catatan") {
                    TextField("Opsional...", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Catat Manual")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        let comp = MealComponent(
                            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            portionDescription: "1 porsi",
                            calories: parseDouble(calories),
                            protein: parseDouble(protein),
                            carbs: parseDouble(carbs),
                            fat: parseDouble(fat),
                            sugar: parseDouble(sugar),
                            sodium: 0
                        )
                        let entry = MealEntry(
                            name: comp.name,
                            category: category,
                            scanMode: scanMode,
                            notes: notes,
                            confidenceNote: "Input manual",
                            components: [comp]
                        )
                        onSave(entry)
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func field(_ title: String, text: Binding<String>) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
        }
    }

    private func parseDouble(_ value: String) -> Double {
        Double(value.replacingOccurrences(of: ",", with: ".")) ?? 0
    }
}
