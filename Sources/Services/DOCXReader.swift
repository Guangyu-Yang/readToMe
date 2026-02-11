import Foundation
import AppKit

struct DOCXReader {
    static func readDOCX(filePath: String) throws -> ContentItem {
        let url = URL(fileURLWithPath: filePath)
        guard let data = try? Data(contentsOf: url) else {
            throw DOCXReaderError.cannotOpen(filePath)
        }

        let attrString: NSAttributedString
        do {
            var docAttributes: NSDictionary?
            attrString = try NSAttributedString(
                data: data,
                options: [.documentType: NSAttributedString.DocumentType.officeOpenXML],
                documentAttributes: &docAttributes
            )
        } catch {
            throw DOCXReaderError.cannotOpen(filePath)
        }

        let plainText = attrString.string

        // Convert to HTML for display
        let htmlContent: String
        if let htmlData = try? attrString.data(
            from: NSRange(location: 0, length: attrString.length),
            documentAttributes: [.documentType: NSAttributedString.DocumentType.html]
        ), let htmlString = String(data: htmlData, encoding: .utf8) {
            htmlContent = htmlString
        } else {
            htmlContent = wrapPlainTextAsHTML(plainText)
        }

        let title = extractTitle(plainText: plainText)

        return ContentItem(
            title: title,
            plainText: plainText,
            htmlContent: htmlContent,
            source: filePath,
            contentType: "docx"
        )
    }

    private static func extractTitle(plainText: String) -> String {
        let firstLine = plainText.trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: "\n").first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !firstLine.isEmpty && firstLine.count < 200 {
            return firstLine
        }
        return "Untitled Document"
    }

    private static func wrapPlainTextAsHTML(_ text: String) -> String {
        let escaped = text
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
        return "<pre>\(escaped)</pre>"
    }
}

enum DOCXReaderError: LocalizedError {
    case cannotOpen(String)

    var errorDescription: String? {
        switch self {
        case .cannotOpen(let path): return "Cannot open DOCX: \(path)"
        }
    }
}
