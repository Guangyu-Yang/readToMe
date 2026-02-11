import Foundation

struct ContentItem: Codable, Sendable {
    let title: String
    let plainText: String
    let htmlContent: String
    let source: String
    let contentType: String  // "web", "pdf", or "docx"
    let fetchedAt: Date

    init(title: String, plainText: String, htmlContent: String, source: String, contentType: String, fetchedAt: Date = Date()) {
        self.title = title
        self.plainText = plainText
        self.htmlContent = htmlContent
        self.source = source
        self.contentType = contentType
        self.fetchedAt = fetchedAt
    }
}
