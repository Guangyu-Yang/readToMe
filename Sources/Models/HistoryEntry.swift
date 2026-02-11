import Foundation

struct HistoryEntry: Codable, Identifiable, Sendable {
    let id: String
    let title: String
    let source: String
    let contentType: String
    let date: String
    let plainText: String
    let htmlContent: String

    static func fromContent(title: String, source: String, contentType: String, plainText: String, htmlContent: String) -> HistoryEntry {
        HistoryEntry(
            id: UUID().uuidString,
            title: title,
            source: source,
            contentType: contentType,
            date: ISO8601DateFormatter().string(from: Date()),
            plainText: plainText,
            htmlContent: htmlContent
        )
    }
}
