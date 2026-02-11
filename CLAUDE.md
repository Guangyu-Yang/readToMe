# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

ReadToMe is a macOS desktop app that fetches web articles or reads PDFs, displays content with formatting and images, and reads it aloud using OpenAI TTS.

Built with native SwiftUI, SwiftSoup for web extraction, PDFKit for PDFs, and AVAudioPlayer for audio. Uses OpenAI TTS integration (`gpt-4o-mini-tts`, 13 voices, `OPENAI_API_KEY` env var required). History stored in `~/Library/Application Support/ReadToMe/history.json`.

## Build & Test Commands

```
swift build                         # Debug build
swift build -c release              # Release build
swift test                          # Run all tests (21 tests, swift-testing framework)
bash build.sh                       # Build + create .app bundle
bash build.sh --install             # Build + install to /Applications
```

## Architecture (MVVM with @Observable)

### Data Flow
1. User provides URL or PDF → content fetched/extracted → `ContentItem` created
2. HTML content displayed in WKWebView
3. Content saved to `HistoryStore` (JSON, max 100 entries, newest first)
4. Plain text sent to TTS → chunked at 4000 chars → OpenAI API calls → MP3 concatenated → playback starts
5. Audio player supports play/pause/reset with state tracking

### Source Layout (`Sources/`)
- `Models/` — pure data types: `ContentItem`, `HistoryEntry` (`Codable`, `Identifiable`, `Sendable`)
- `ViewModels/AppViewModel.swift` — `@Observable @MainActor` central orchestrator, owns AudioPlayer and HistoryStore
- `Views/` — SwiftUI views using `@Environment(AppViewModel.self)` for state binding; `ContentWebView` wraps WKWebView via NSViewRepresentable
- `Services/` — `AudioPlayer` (AVAudioPlayerDelegate), `HistoryStore` (@Observable, file I/O), `TTSService`, `WebFetcher`, `PDFReader` — all use `async/await`
- `Utils/TextChunker.swift` — splits text into TTS-sized chunks

### Key Conventions
- Web extraction uses heuristic: `<article>` → `<main>` → `[role=main]` → largest div
- TTS voice list: alloy, ash, ballad, cedar, coral, echo, fable, marin, nova, onyx, sage, shimmer, verse (default: nova)
- Swift uses SPM with no Xcode project — build entirely from command line
- Swift tests use Apple's `swift-testing` framework (`@Test`, `#expect`), not XCTest
