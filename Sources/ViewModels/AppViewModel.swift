import Foundation
import SwiftUI
import UniformTypeIdentifiers

@Observable
@MainActor
class AppViewModel {
    let audioPlayer = AudioPlayer()
    let historyStore = HistoryStore()

    var currentContent: ContentItem?
    var statusMessage = "Ready"
    var isFetching = false
    var selectedVoice = defaultVoice
    var isHistoryVisible = false
    var isGeneratingSpeech = false
    var errorMessage = ""
    var showError = false
    var showSettings = false
    private var currentAudioURL: URL?

    @ObservationIgnored
    @AppStorage("openai_api_key") var storedAPIKey = ""

    var effectiveAPIKey: String {
        !storedAPIKey.isEmpty ? storedAPIKey : (ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? "")
    }

    var playPauseLabel: String {
        switch audioPlayer.state {
        case .playing: return "Pause"
        case .paused, .stopped: return "Play"
        }
    }

    init() {
        audioPlayer.onPlaybackFinished = { [weak self] in
            Task { @MainActor in
                self?.statusMessage = "Playback finished"
            }
        }
    }

    func fetchURL(_ urlString: String) {
        isFetching = true
        statusMessage = "Fetching web..."
        audioPlayer.reset()

        Task {
            do {
                let item = try await WebFetcher.fetchArticle(url: urlString)
                currentContent = item
                statusMessage = "Loaded: \(item.title)"
                isFetching = false

                let entry = HistoryEntry.fromContent(
                    title: item.title,
                    source: item.source,
                    contentType: item.contentType,
                    plainText: item.plainText,
                    htmlContent: item.htmlContent
                )
                historyStore.addEntry(entry)

                startTTS(text: item.plainText)
            } catch {
                isFetching = false
                statusMessage = "Fetch failed"
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }

    func openPDF(path: String) {
        isFetching = true
        statusMessage = "Reading PDF..."
        audioPlayer.reset()

        Task {
            do {
                let item = try PDFReader.readPDF(filePath: path)
                currentContent = item
                statusMessage = "Loaded: \(item.title)"
                isFetching = false

                let entry = HistoryEntry.fromContent(
                    title: item.title,
                    source: item.source,
                    contentType: item.contentType,
                    plainText: item.plainText,
                    htmlContent: item.htmlContent
                )
                historyStore.addEntry(entry)

                startTTS(text: item.plainText)
            } catch {
                isFetching = false
                statusMessage = "Read failed"
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }

    func openDOCX(path: String) {
        isFetching = true
        statusMessage = "Reading DOCX..."
        audioPlayer.reset()

        Task {
            do {
                let item = try DOCXReader.readDOCX(filePath: path)
                currentContent = item
                statusMessage = "Loaded: \(item.title)"
                isFetching = false

                let entry = HistoryEntry.fromContent(
                    title: item.title,
                    source: item.source,
                    contentType: item.contentType,
                    plainText: item.plainText,
                    htmlContent: item.htmlContent
                )
                historyStore.addEntry(entry)

                startTTS(text: item.plainText)
            } catch {
                isFetching = false
                statusMessage = "Read failed"
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }

    func startTTS(text: String) {
        statusMessage = "Generating speech..."
        isGeneratingSpeech = true

        Task {
            do {
                let audioURL = try await TTSService.generateSpeech(
                    text: text,
                    voice: selectedVoice,
                    apiKey: effectiveAPIKey,
                    progressCallback: { [weak self] current, total in
                        Task { @MainActor in
                            self?.statusMessage = "Generating speech... (\(current)/\(total))"
                        }
                    }
                )
                isGeneratingSpeech = false
                currentAudioURL = audioURL
                statusMessage = "Playing audio"
                audioPlayer.loadAndPlay(url: audioURL)
            } catch {
                isGeneratingSpeech = false
                statusMessage = "TTS failed"
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }

    func togglePlayPause() {
        if audioPlayer.state == .stopped, let url = currentAudioURL {
            audioPlayer.loadAndPlay(url: url)
            statusMessage = "Playing audio"
        } else {
            audioPlayer.togglePlayPause()
        }
    }

    func resetPlayback() {
        audioPlayer.reset()
        currentAudioURL = nil
        statusMessage = "Playback reset"
    }

    func selectHistoryEntry(_ entry: HistoryEntry) {
        currentContent = ContentItem(
            title: entry.title,
            plainText: entry.plainText,
            htmlContent: entry.htmlContent,
            source: entry.source,
            contentType: entry.contentType
        )
        statusMessage = "Loaded: \(entry.title)"
        audioPlayer.reset()
        startTTS(text: entry.plainText)
    }

    func clearHistory() {
        historyStore.clear()
        statusMessage = "History cleared"
    }

    func openFilePanel() {
        let panel = NSOpenPanel()
        var contentTypes: [UTType] = [UTType.pdf]
        if let docxType = UTType(filenameExtension: "docx") {
            contentTypes.append(docxType)
        }
        panel.allowedContentTypes = contentTypes
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        if panel.runModal() == .OK, let url = panel.url {
            switch url.pathExtension.lowercased() {
            case "pdf":
                openPDF(path: url.path)
            case "docx":
                openDOCX(path: url.path)
            default:
                errorMessage = "Unsupported file type: \(url.pathExtension)"
                showError = true
            }
        }
    }
}
