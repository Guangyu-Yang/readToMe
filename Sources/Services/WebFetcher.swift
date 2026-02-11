import Foundation
import SwiftSoup

struct WebFetcher {
    static func fetchArticle(url urlString: String) async throws -> ContentItem {
        guard let url = URL(string: urlString) else {
            throw WebFetcherError.invalidURL(urlString)
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw WebFetcherError.downloadFailed(urlString)
        }

        guard let html = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .ascii) else {
            throw WebFetcherError.downloadFailed(urlString)
        }

        let doc = try SwiftSoup.parse(html, urlString)
        let title = try extractTitle(doc: doc, fallbackURL: urlString)

        // Clean the document
        try removeElements(doc: doc, selectors: ["script", "style", "nav", "footer", "header", "aside", "noscript"])

        // Find the article content
        let articleElement = try findArticleContent(doc: doc)

        guard let article = articleElement else {
            throw WebFetcherError.extractionFailed(urlString)
        }

        let plainText = try article.text()
        if plainText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw WebFetcherError.extractionFailed(urlString)
        }

        // Embed images as base64
        try await embedImages(element: article, baseURL: url)

        let articleHTML = try article.html()

        // Wrap in a complete HTML document with readable CSS
        let styledHTML = wrapInHTMLDocument(title: title, bodyHTML: articleHTML)

        return ContentItem(
            title: title,
            plainText: plainText,
            htmlContent: styledHTML,
            source: urlString,
            contentType: "web"
        )
    }

    private static func extractTitle(doc: Document, fallbackURL: String) throws -> String {
        // Try og:title
        if let ogTitle = try doc.select("meta[property=og:title]").first()?.attr("content"),
           !ogTitle.isEmpty {
            return ogTitle
        }
        // Try <title>
        if let titleEl = try doc.select("title").first(),
           !(try titleEl.text()).isEmpty {
            return try titleEl.text()
        }
        // Try first <h1>
        if let h1 = try doc.select("h1").first(),
           !(try h1.text()).isEmpty {
            return try h1.text()
        }
        return fallbackURL
    }

    private static func removeElements(doc: Document, selectors: [String]) throws {
        for selector in selectors {
            try doc.select(selector).remove()
        }
    }

    private static func findArticleContent(doc: Document) throws -> Element? {
        // Try <article>
        if let article = try doc.select("article").first(), !(try article.text()).isEmpty {
            return article
        }
        // Try <main>
        if let main = try doc.select("main").first(), !(try main.text()).isEmpty {
            return main
        }
        // Try [role=main]
        if let roleMain = try doc.select("[role=main]").first(), !(try roleMain.text()).isEmpty {
            return roleMain
        }
        // Fallback: largest text-containing div
        return try findLargestTextDiv(doc: doc)
    }

    private static func findLargestTextDiv(doc: Document) throws -> Element? {
        let divs = try doc.select("div")
        var best: Element?
        var bestLength = 0
        for div in divs {
            let text = try div.text()
            if text.count > bestLength {
                bestLength = text.count
                best = div
            }
        }
        return best
    }

    private static func embedImages(element: Element, baseURL: URL) async throws {
        let imgs = try element.select("img")
        for img in imgs {
            guard let src = try? img.attr("src"), !src.isEmpty, !src.hasPrefix("data:") else { continue }

            let imageURL: URL?
            if src.hasPrefix("http://") || src.hasPrefix("https://") {
                imageURL = URL(string: src)
            } else {
                imageURL = URL(string: src, relativeTo: baseURL)
            }

            guard let resolvedURL = imageURL else { continue }

            do {
                let (imageData, imageResponse) = try await URLSession.shared.data(from: resolvedURL)
                let contentType = (imageResponse as? HTTPURLResponse)?.value(forHTTPHeaderField: "Content-Type")?.split(separator: ";").first.map(String.init) ?? "image/png"
                let base64 = imageData.base64EncodedString()
                try img.attr("src", "data:\(contentType);base64,\(base64)")
            } catch {
                // Skip images that fail to download
            }
        }
    }

    private static func wrapInHTMLDocument(title: String, bodyHTML: String) -> String {
        """
        <!DOCTYPE html>
        <html>
        <head>
        <meta charset="utf-8">
        <title>\(title)</title>
        <style>
            body {
                font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
                font-size: 16px;
                line-height: 1.6;
                color: #333;
                max-width: 800px;
                margin: 0 auto;
                padding: 20px;
                background-color: #fff;
            }
            img {
                max-width: 100%;
                height: auto;
            }
            h1, h2, h3 { color: #222; }
            a { color: #0066cc; }
            pre, code {
                background: #f5f5f5;
                padding: 2px 6px;
                border-radius: 3px;
                font-size: 14px;
            }
            pre { padding: 12px; overflow-x: auto; }
            blockquote {
                border-left: 3px solid #ccc;
                margin-left: 0;
                padding-left: 16px;
                color: #666;
            }
            @media (prefers-color-scheme: dark) {
                body { background-color: #1e1e1e; color: #e0e0e0; }
                h1, h2, h3 { color: #f0f0f0; }
                a { color: #5cacff; }
                pre, code { background: #2d2d2d; }
                blockquote { border-left-color: #555; color: #aaa; }
            }
        </style>
        </head>
        <body>
        <h1>\(title)</h1>
        \(bodyHTML)
        </body>
        </html>
        """
    }
}

enum WebFetcherError: LocalizedError {
    case invalidURL(String)
    case downloadFailed(String)
    case extractionFailed(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL(let url): return "Invalid URL: \(url)"
        case .downloadFailed(let url): return "Could not download URL: \(url)"
        case .extractionFailed(let url): return "Could not extract content from: \(url)"
        }
    }
}
