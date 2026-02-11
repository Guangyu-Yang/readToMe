import Foundation

private let maxEntries = 100

@Observable
class HistoryStore {
    private(set) var entries: [HistoryEntry] = []
    private let path: URL

    init(path: URL? = nil) {
        if let path = path {
            self.path = path
        } else {
            guard let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
                fatalError("Could not locate Application Support directory")
            }
            self.path = appSupport.appendingPathComponent("ReadToMe/history.json")
        }
        load()
    }

    func addEntry(_ entry: HistoryEntry) {
        entries.insert(entry, at: 0)
        if entries.count > maxEntries {
            entries = Array(entries.prefix(maxEntries))
        }
        save()
    }

    func getEntryById(_ entryId: String) -> HistoryEntry? {
        entries.first { $0.id == entryId }
    }

    func clear() {
        entries.removeAll()
        save()
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: path.path) else {
            entries = []
            return
        }
        do {
            let data = try Data(contentsOf: path)
            entries = try JSONDecoder().decode([HistoryEntry].self, from: data)
        } catch {
            entries = []
        }
    }

    private func save() {
        let dir = path.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            let data = try encoder.encode(entries)
            try data.write(to: path)
        } catch {
            // Silently fail on save errors
        }
    }
}
