# KaloriFoto — Aplikasi iOS Native (SwiftUI)

Aplikasi iOS native untuk melacak kalori dan nutrisi harian dari foto makanan Indonesia (seperti **Nasi Padang**, soto, bubur ayam) maupun **minuman kemasan** (membaca label *Informasi Nilai Gizi*), lengkap dengan **jurnal makan harian**, **pemantau gula & air minum**, serta **grafik riwayat 7 hari**.

## Fitur Utama
- **Scan Foto Makanan (`Makanan`)**: Memecah satu piring (contoh: Nasi Padang) menjadi komponen terpisah (nasi, rendang, gulai, sayur nangka, sambal ijo) lengkap dengan kalori, protein, karbohidrat, lemak, gula, dan natrium.
- **Scan Label Minuman Kemasan (`Minuman Kemasan`)**: Membaca foto botol/kotak atau tabel *Informasi Nilai Gizi* dan membandingkan asupan gula terhadap batas harian Kemenkes RI (50 g/hari).
- **Mode Demo + AI Gemini Vision Asli**: Langsung bisa diuji memakai contoh data Indonesia, lalu tinggal masukkan API key Gemini di tab **Pengaturan** (disimpan aman di **iOS Keychain**) untuk menganalisis foto asli.
- **Jurnal Lokal (SwiftData)**: Simpan otomatis di perangkat, ubah pengali porsi (`0.5×` – `2×`), tambah/hapus komponen manual, catat air minum, dan ekspor riwayat ke **CSV**.
- **Grafik Riwayat (Swift Charts)**: Tren kalori & gula 7 hari terakhir dibandingkan target harian.

## Struktur Proyek
```
KaloriFoto/
├── project.yml                         # Spesifikasi XcodeGen
├── .github/workflows/ios-build.yml     # CI build macOS otomatis
└── KaloriFoto/
    ├── KaloriFotoApp.swift             # Entry point SwiftData
    ├── Info.plist                      # Izin kamera & galeri
    ├── Models/                         # MealEntry, WaterEntry, DailyTarget, DTO AI
    ├── Services/                       # GeminiVisionService, KeychainHelper, DemoDataProvider
    ├── Theme/                          # Warna adaptif light/dark & formatter
    ├── Components/                     # CalorieRingView, MacroBarView, CameraPickerView, MealRowCard
    └── Views/                          # MainTabView, TodayView, ScanView, MealDetailView, HistoryView, SettingsView
```

## Cara Build & Pasang ke iPhone

> Karena *build* aplikasi iOS native membutuhkan **Xcode (macOS)**, Anda bisa memakai salah satu cara berikut:

### Opsi 1 — Menggunakan Mac & Xcode (Paling Mudah)
1. Instal XcodeGen di Mac:
   ```bash
   brew install xcodegen
   ```
2. Masuk ke folder `KaloriFoto`, lalu buat file `.xcodeproj`:
   ```bash
   xcodegen generate
   open KaloriFoto.xcodeproj
   ```
3. Di Xcode → pilih target **KaloriFoto** → tab **Signing & Capabilities** → pilih **Team** Apple ID Anda.
4. Hubungkan iPhone dengan kabel USB (atau Wi-Fi debugging), pilih iPhone Anda sebagai target, lalu tekan **Run (⌘R)**.

### Opsi 2 — Build Otomatis via GitHub Actions
1. Push folder ini ke repositori GitHub.
2. Buka tab **Actions** → workflow **iOS Build Check** akan otomatis menjalankan `xcodegen generate` dan `xcodebuild` di server `macos-14` untuk memverifikasi proyek berhasil dikompilasi.

## Cara Mengaktifkan Scan Foto AI Asli
1. Buka aplikasi **KaloriFoto** di iPhone.
2. Masuk ke tab **Pengaturan**.
3. Tempel **Gemini API Key** Anda (tersimpan lokal di **Keychain** iPhone).
4. Ketuk **Simpan API Key** — **Mode Demo** akan otomatis nonaktif dan kamera langsung menganalisis foto makanan/minuman Anda.

## Persyaratan Minimum
- iOS 17.0+ (iPhone)
- Xcode 15.4+ / Swift 5.9+
