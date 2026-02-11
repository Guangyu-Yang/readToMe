import Foundation
import Testing
@testable import ReadToMe

@Suite("HistoryEntry Tests")
struct HistoryEntryTests {
    @Test func fromContent() {
        let entry = HistoryEntry.fromContent(
            title: "Test",
            source: "http://example.com",
            contentType: "web",
            plainText: "Hello",
            htmlContent: "<p>Hello</p>"
        )
        #expect(entry.title == "Test")
        #expect(entry.source == "http://example.com")
        #expect(entry.contentType == "web")
        #expect(entry.plainText == "Hello")
        #expect(entry.htmlContent == "<p>Hello</p>")
        #expect(!entry.id.isEmpty)
        #expect(!entry.date.isEmpty)
    }
}

@Suite("HistoryStore Tests")
struct HistoryStoreTests {
    private func makeTempPath() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("history.json")
    }

    @Test func addAndGet() {
        let store = HistoryStore(path: makeTempPath())
        let entry = HistoryEntry.fromContent(title: "T1", source: "s1", contentType: "web", plainText: "text", htmlContent: "<p>html</p>")
        store.addEntry(entry)
        #expect(store.entries.count == 1)
        #expect(store.entries[0].title == "T1")
    }

    @Test func getById() {
        let store = HistoryStore(path: makeTempPath())
        let entry = HistoryEntry.fromContent(title: "T1", source: "s1", contentType: "web", plainText: "text", htmlContent: "<p>html</p>")
        store.addEntry(entry)
        let found = store.getEntryById(entry.id)
        #expect(found != nil)
        #expect(found?.title == "T1")
    }

    @Test func getByIdNotFound() {
        let store = HistoryStore(path: makeTempPath())
        #expect(store.getEntryById("nonexistent") == nil)
    }

    @Test func persistence() {
        let path = makeTempPath()
        let store1 = HistoryStore(path: path)
        let entry = HistoryEntry.fromContent(title: "T1", source: "s1", contentType: "web", plainText: "text", htmlContent: "<p>html</p>")
        store1.addEntry(entry)

        let store2 = HistoryStore(path: path)
        #expect(store2.entries.count == 1)
        #expect(store2.entries[0].title == "T1")
    }

    @Test func clear() {
        let path = makeTempPath()
        let store = HistoryStore(path: path)
        let entry = HistoryEntry.fromContent(title: "T1", source: "s1", contentType: "web", plainText: "text", htmlContent: "<p>html</p>")
        store.addEntry(entry)
        store.clear()
        #expect(store.entries.isEmpty)

        let data = try! Data(contentsOf: path)
        let decoded = try! JSONDecoder().decode([HistoryEntry].self, from: data)
        #expect(decoded.isEmpty)
    }

    @Test func maxEntries() {
        let store = HistoryStore(path: makeTempPath())
        for i in 0..<105 {
            let entry = HistoryEntry.fromContent(title: "T\(i)", source: "s\(i)", contentType: "web", plainText: "t", htmlContent: "<p>h</p>")
            store.addEntry(entry)
        }
        #expect(store.entries.count == 100)
        #expect(store.entries[0].title == "T104")
    }

    @Test func newestFirst() {
        let store = HistoryStore(path: makeTempPath())
        store.addEntry(HistoryEntry.fromContent(title: "First", source: "s1", contentType: "web", plainText: "t", htmlContent: "<p>h</p>"))
        store.addEntry(HistoryEntry.fromContent(title: "Second", source: "s2", contentType: "web", plainText: "t", htmlContent: "<p>h</p>"))
        #expect(store.entries[0].title == "Second")
        #expect(store.entries[1].title == "First")
    }

    @Test func corruptedFile() {
        let path = makeTempPath()
        let dir = path.deletingLastPathComponent()
        try! FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try! "not valid json{{{".write(to: path, atomically: true, encoding: .utf8)

        let store = HistoryStore(path: path)
        #expect(store.entries.isEmpty)
    }

    @Test func missingFile() {
        let store = HistoryStore(path: makeTempPath())
        #expect(store.entries.isEmpty)
    }
}
