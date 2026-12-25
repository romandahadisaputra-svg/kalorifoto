import Foundation
import UIKit

enum VisionServiceError: LocalizedError {
    case missingAPIKey
    case invalidImage
    case networkError(String)
    case decodingError
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "API Key Gemini belum diisi. Buka tab Pengaturan untuk memasukkan API key, atau aktifkan Mode Demo untuk mencoba tanpa API key."
        case .invalidImage:
            return "Foto tidak dapat diproses. Silakan pilih atau ambil foto lain yang lebih jelas."
        case .networkError(let detail):
            return "Koneksi bermasalah: \(detail)"
        case .decodingError:
            return "Format hasil analisis AI tidak sesuai. Coba foto ulang dengan pencahayaan lebih baik."
        case .apiError(let message):
            return "Gagal menganalisis foto: \(message)"
        }
    }
}

final class GeminiVisionService {
    static let shared = GeminiVisionService()
    private init() {}

    private let endpointBase = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent"

    func analyze(imageData: Data, mode: ScanMode, useDemoMode: Bool) async throws -> EditableMealDraft {
        if useDemoMode {
            try await Task.sleep(for: .milliseconds(900))
            var demo = mode == .food ? DemoDataProvider.nasiPadangDraft : DemoDataProvider.packagedTeaDraft
            demo.imageData = compressImage(data: imageData)
            return demo
        }

        let apiKey = KeychainHelper.loadAPIKey()
        guard !apiKey.isEmpty else {
            throw VisionServiceError.missingAPIKey
        }

        guard let jpegData = compressImage(data: imageData) else {
            throw VisionServiceError.invalidImage
        }

        let base64Image = jpegData.base64EncodedString()
        let prompt = buildPrompt(for: mode)

        guard let url = URL(string: "\(endpointBase)?key=\(apiKey)") else {
            throw VisionServiceError.apiError("URL endpoint tidak valid.")
        }

        let body: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt],
                        [
                            "inline_data": [
                                "mime_type": "image/jpeg",
                                "data": base64Image
                            ]
                        ]
                    ]
                ]
            ],
            "generationConfig": [
                "temperature": 0.2,
                "responseMimeType": "application/json",
                "responseSchema": responseSchema
            ]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 35
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw VisionServiceError.networkError(error.localizedDescription)
        }

        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            let apiMessage = extractAPIErrorMessage(from: data) ?? "HTTP \(httpResponse.statusCode)"
            throw VisionServiceError.apiError(apiMessage)
        }

        guard let envelope = try? JSONDecoder().decode(GeminiEnvelope.self, from: data),
              let jsonText = envelope.candidates?.first?.content.parts.first?.text,
              let jsonData = jsonText.data(using: .utf8),
              let parsed = try? JSONDecoder().decode(NutritionAnalysisResponse.self, from: jsonData) else {
            throw VisionServiceError.decodingError
        }

        return EditableMealDraft.from(
            response: parsed,
            scanMode: mode,
            imageData: jpegData,
            isDemoResult: false
        )
    }

    private func buildPrompt(for mode: ScanMode) -> String {
        switch mode {
        case .food:
            return """
            Kamu adalah ahli gizi Indonesia yang sangat akurat. Analisis foto makanan ini.
            Identifikasi setiap komponen makanan yang terlihat secara terpisah (contoh untuk Nasi Padang: Nasi Putih, Rendang Daging Sapi, Gulai Ayam, Sayur Nangka, Daun Singkong, Sambal Ijo, Kerupuk).
            Perkirakan porsi realistis berdasarkan ukuran piring/mangkuk Indonesia, termasuk minyak/santan/kuah.
            Semua teks harus dalam Bahasa Indonesia yang ringkas dan jelas.
            Nilai detectedCategory harus salah satu dari: "Sarapan", "Makan Siang", "Makan Malam", atau "Minuman & Camilan".
            Satuan: calories (kkal), protein/carbs/fat/sugar (gram), sodium (mg).
            Tambahkan healthNote singkat (1–2 kalimat) yang praktis, dan confidenceNote yang menjelaskan asumsi estimasi porsi.
            """
        case .packagedDrink:
            return """
            Kamu adalah ahli gizi Indonesia yang sangat akurat. Analisis foto minuman atau makanan kemasan ini.
            Jika tabel "Informasi Nilai Gizi" (Nutrition Facts) terlihat jelas, prioritaskan membaca angka persis dari label (kalori/energi total, karbohidrat, gula, protein, lemak, natrium/garam) dan sesuaikan untuk 1 kemasan atau 1 takaran saji sesuai yang tertulis (sebutkan ukuran ml/g di portionDescription).
            Jika hanya bagian depan kemasan/botol/gelas yang terlihat, kenali merek/jenis produknya dan berikan estimasi nutrisi paling akurat.
            Semua teks harus dalam Bahasa Indonesia.
            Nilai detectedCategory umumnya "Minuman & Camilan" kecuali jelas merupakan menu makan utama.
            Satuan: calories (kkal), protein/carbs/fat/sugar (gram), sodium (mg).
            Di healthNote, beri catatan singkat khususnya soal kandungan gula dibanding batas harian Kemenkes RI (50 g/hari).
            """
        }
    }

    private var responseSchema: [String: Any] {
        [
            "type": "OBJECT",
            "properties": [
                "mealName": ["type": "STRING"],
                "brandName": ["type": "STRING"],
                "detectedCategory": ["type": "STRING"],
                "healthNote": ["type": "STRING"],
                "confidenceNote": ["type": "STRING"],
                "items": [
                    "type": "ARRAY",
                    "items": [
                        "type": "OBJECT",
                        "properties": [
                            "name": ["type": "STRING"],
                            "portionDescription": ["type": "STRING"],
                            "calories": ["type": "NUMBER"],
                            "protein": ["type": "NUMBER"],
                            "carbs": ["type": "NUMBER"],
                            "fat": ["type": "NUMBER"],
                            "sugar": ["type": "NUMBER"],
                            "sodium": ["type": "NUMBER"]
                        ],
                        "required": [
                            "name",
                            "portionDescription",
                            "calories",
                            "protein",
                            "carbs",
                            "fat",
                            "sugar",
                            "sodium"
                        ]
                    ]
                ]
            ],
            "required": [
                "mealName",
                "brandName",
                "detectedCategory",
                "healthNote",
                "confidenceNote",
                "items"
            ]
        ]
    }

    private func compressImage(data: Data, maxDimension: CGFloat = 1024) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let size = image.size
        let longest = max(size.width, size.height)
        let targetImage: UIImage

        if longest > maxDimension {
            let ratio = maxDimension / longest
            let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
            let renderer = UIGraphicsImageRenderer(size: newSize)
            targetImage = renderer.image { _ in
                image.draw(in: CGRect(origin: .zero, size: newSize))
            }
        } else {
            targetImage = image
        }

        return targetImage.jpegData(compressionQuality: 0.78)
    }

    private func extractAPIErrorMessage(from data: Data) -> String? {
        struct ErrorEnvelope: Decodable {
            struct APIError: Decodable {
                let message: String
            }
            let error: APIError?
        }
        return (try? JSONDecoder().decode(ErrorEnvelope.self, from: data))?.error?.message
    }
}

private struct GeminiEnvelope: Decodable {
    struct Candidate: Decodable {
        struct Content: Decodable {
            struct Part: Decodable {
                let text: String?
            }
            let parts: [Part]
        }
        let content: Content
    }
    let candidates: [Candidate]?
}
