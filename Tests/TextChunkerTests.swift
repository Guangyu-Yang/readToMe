import Testing
@testable import ReadToMe

@Suite("TextChunker Tests")
struct TextChunkerTests {
    @Test func emptyText() {
        #expect(chunkText("") == [])
        #expect(chunkText("   ") == [])
    }

    @Test func shortText() {
        let chunks = chunkText("Hello world.")
        #expect(chunks == ["Hello world."])
    }

    @Test func textWithinLimit() {
        let text = "First sentence. Second sentence. Third sentence."
        let chunks = chunkText(text, maxSize: 100)
        #expect(chunks.count == 1)
        #expect(chunks[0].contains("First"))
        #expect(chunks[0].contains("Third"))
    }

    @Test func splitsAtSentenceBoundary() {
        let s1 = String(repeating: "A", count: 30) + "."
        let s2 = String(repeating: "B", count: 30) + "."
        let text = "\(s1) \(s2)"
        let chunks = chunkText(text, maxSize: 40)
        #expect(chunks.count == 2)
        #expect(chunks[0].hasPrefix("A"))
        #expect(chunks[1].hasPrefix("B"))
    }

    @Test func splitsAtParagraphBoundary() {
        let text = "First paragraph.\n\nSecond paragraph."
        let chunks = chunkText(text, maxSize: 25)
        #expect(chunks.count == 2)
    }

    @Test func oversizedSentenceSplitsAtWords() {
        let words = Array(repeating: "word", count: 100)
        let text = words.joined(separator: " ") + "."
        let chunks = chunkText(text, maxSize: 50)
        #expect(chunks.allSatisfy { $0.count <= 50 })
        let reassembled = chunks.joined(separator: " ")
        let wordCount = reassembled.components(separatedBy: "word").count - 1
        #expect(wordCount == 100)
    }

    @Test func veryLongWord() {
        let text = String(repeating: "A", count: 100)
        let chunks = chunkText(text, maxSize: 30)
        #expect(chunks.allSatisfy { $0.count <= 30 })
        #expect(chunks.joined() == text)
    }

    @Test func multipleSentenceEndings() {
        let text = "Hello! How are you? I am fine."
        let chunks = chunkText(text, maxSize: 20)
        #expect(chunks.count >= 2)
    }

    @Test func preservesAllContent() {
        let text = "The quick brown fox. Jumps over the lazy dog. End."
        let chunks = chunkText(text, maxSize: 30)
        let reassembled = chunks.joined(separator: " ")
        #expect(reassembled.contains("quick"))
        #expect(reassembled.contains("lazy"))
        #expect(reassembled.contains("End"))
    }
}
