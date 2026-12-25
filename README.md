# KaloriFoto — Tracker Kalori & Jurnal Makan Indonesia

Aplikasi pelacak kalori dan nutrisi dari **foto makanan Indonesia** (seperti *Nasi Padang*, soto, bubur ayam) maupun **label minuman kemasan** (*Informasi Nilai Gizi*), lengkap dengan **jurnal makan harian**, **pemantau gula (batas Kemenkes RI 50 g/hari)**, **pelacak air minum**, dan **grafik riwayat 7 hari**.

## Pasang Langsung di iPhone (Tanpa Mac / Laptop)
1. Buka **[https://romandahadisaputra-svg.github.io/kalorifoto/](https://romandahadisaputra-svg.github.io/kalorifoto/)** di **Safari** iPhone.
2. Ketuk tombol **Bagikan (Share)** → pilih **Tambah ke Layar Utama (*Add to Home Screen*)** → ketuk **Tambah**.
3. Buka ikon **KaloriFoto** dari Layar Utama — berjalan layar penuh seperti aplikasi native.
4. *(Opsional)* Untuk mengaktifkan scan foto asli dengan AI, masuk ke tab **Pengaturan** → tempel **Gemini API Key** Anda (disimpan lokal di perangkat Anda, tidak dikirim ke server lain selain Google Gemini).

## Struktur Repositori
- **Root (`/`)** — Versi **PWA** siap pasang di iPhone (`index.html`, `manifest.webmanifest`, `sw.js`, `icons/`).
- **[`ios/`](./ios/)** — Source code **iOS Native SwiftUI + SwiftData + Swift Charts** lengkap dengan `project.yml` (XcodeGen) dan ikon 1024×1024.
- **`.github/workflows/ios-build.yml`** — Workflow **GitHub Actions (`macos-14`)** untuk memverifikasi kompilasi proyek SwiftUI secara otomatis.

## Privasi
Tidak ada API key yang disimpan di repositori ini. Semua catatan makan, foto thumbnail, air minum, dan API key disimpan lokal di perangkat Anda.
