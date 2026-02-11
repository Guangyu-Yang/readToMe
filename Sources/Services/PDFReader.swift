import Foundation
import PDFKit

struct PDFReader {
    static func readPDF(filePath: String) throws -> ContentItem {
        let url = URL(fileURLWithPath: filePath)
        guard let document = PDFDocument(url: url) else {
            throw PDFReaderError.cannotOpen(filePath)
        }

        var plainParts: [String] = []
        var htmlParts: [String] = []

        for i in 0..<document.pageCount {
            guard let page = document.page(at: i) else { continue }

            let pageText = page.string ?? ""
            plainParts.append(pageText)

            // Try to get attributed string and convert to HTML
            if let attrString = page.attributedString {
                let htmlData = try? attrString.data(
                    from: NSRange(location: 0, length: attrString.length),
                    documentAttributes: [.documentType: NSAttributedString.DocumentType.html]
                )
                if let htmlData = htmlData, let htmlString = String(data: htmlData, encoding: .utf8) {
                    htmlParts.append(htmlString)
                } else {
                    htmlParts.append(wrapPlainTextAsHTML(pageText))
                }
            } else {
                htmlParts.append(wrapPlainTextAsHTML(pageText))
            }
        }

        let plainText = plainParts.joined(separator: "\n\n")
        let htmlContent = htmlParts.joined(separator: "\n<hr>\n")

        let title = extractTitle(document: document, plainText: plainText)

        return ContentItem(
            title: title,
            plainText: plainText,
            htmlContent: htmlContent,
            source: filePath,
            contentType: "pdf"
        )
    }

    private static func extractTitle(document: PDFDocument, plainText: String) -> String {
        // Try PDF metadata title
        if let attrs = document.documentAttributes,
           let title = attrs[PDFDocumentAttribute.titleAttribute] as? String,
           !title.isEmpty {
            return title
        }
        // Try first line if <200 chars
        let firstLine = plainText.trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: "\n").first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !firstLine.isEmpty && firstLine.count < 200 {
            return firstLine
        }
        return "Untitled PDF"
    }

    private static func wrapPlainTextAsHTML(_ text: String) -> String {
        let escaped = text
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
        return "<pre>\(escaped)</pre>"
    }
}

enum PDFReaderError: LocalizedError {
    case cannotOpen(String)

    var errorDescription: String? {
        switch self {
        case .cannotOpen(let path): return "Cannot open PDF: \(path)"
        }
    }
}
