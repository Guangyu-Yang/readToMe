import Foundation

let ttsVoices = [
    "alloy", "ash", "ballad", "cedar", "coral", "echo",
    "fable", "marin", "nova", "onyx", "sage", "shimmer", "verse",
]

let defaultVoice = "nova"

struct TTSService {
    static func generateSpeech(
        text: String,
        voice: String = defaultVoice,
        apiKey: String = "",
        progressCallback: (@Sendable (Int, Int) -> Void)? = nil
    ) async throws -> URL {
        let resolvedKey = !apiKey.isEmpty ? apiKey : ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? ""
        guard !resolvedKey.isEmpty else {
            throw TTSError.missingAPIKey
        }
        let apiKey = resolvedKey

        let chunks = chunkText(text)
        guard !chunks.isEmpty else {
            throw TTSError.emptyText
        }

        let total = chunks.count
        var audioData = Data()

        for (index, chunk) in chunks.enumerated() {
            let chunkData = try await requestSpeech(text: chunk, voice: voice, apiKey: apiKey)
            audioData.append(chunkData)
            progressCallback?(index + 1, total)
        }

        let outputURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mp3")
        try audioData.write(to: outputURL)
        return outputURL
    }

    private static func requestSpeech(text: String, voice: String, apiKey: String) async throws -> Data {
        let url = URL(string: "https://api.openai.com/v1/audio/speech")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": "gpt-4o-mini-tts",
            "voice": voice,
            "input": text,
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw TTSError.apiError(statusCode: statusCode, message: errorBody)
        }

        return data
    }
}

enum TTSError: LocalizedError {
    case missingAPIKey
    case emptyText
    case apiError(statusCode: Int, message: String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey: return "OPENAI_API_KEY environment variable is not set"
        case .emptyText: return "No text to convert to speech"
        case .apiError(let code, let msg): return "TTS API error (\(code)): \(msg)"
        }
    }
}
