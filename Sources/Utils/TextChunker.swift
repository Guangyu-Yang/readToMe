import Foundation

let defaultMaxChunkSize = 4000

func chunkText(_ text: String, maxSize: Int = defaultMaxChunkSize) -> [String] {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return [] }

    let sentences = splitSentences(text)
    var chunks: [String] = []
    var current = ""

    for rawSentence in sentences {
        let sentence = rawSentence.trimmingCharacters(in: .whitespacesAndNewlines)
        if sentence.isEmpty { continue }

        if sentence.count > maxSize {
            if !current.isEmpty {
                chunks.append(current.trimmingCharacters(in: .whitespacesAndNewlines))
                current = ""
            }
            chunks.append(contentsOf: splitAtWords(sentence, maxSize: maxSize))
        } else if current.count + sentence.count + 1 > maxSize {
            if !current.isEmpty {
                chunks.append(current.trimmingCharacters(in: .whitespacesAndNewlines))
            }
            current = sentence
        } else {
            current = current.isEmpty ? sentence : "\(current) \(sentence)"
        }
    }

    let final = current.trimmingCharacters(in: .whitespacesAndNewlines)
    if !final.isEmpty {
        chunks.append(final)
    }

    return chunks
}

private func splitSentences(_ text: String) -> [String] {
    // Split at sentence boundaries: after .!? followed by whitespace, or at double newlines
    let pattern = #"(?<=[.!?])\s+|(?<=\n)\n+"#
    guard let regex = try? NSRegularExpression(pattern: pattern) else {
        return [text]
    }
    let nsText = text as NSString
    var parts: [String] = []
    var lastEnd = 0

    let matches = regex.matches(in: text, range: NSRange(location: 0, length: nsText.length))
    for match in matches {
        let partRange = NSRange(location: lastEnd, length: match.range.location - lastEnd)
        let part = nsText.substring(with: partRange)
        if !part.isEmpty { parts.append(part) }
        lastEnd = match.range.location + match.range.length
    }

    if lastEnd < nsText.length {
        let remaining = nsText.substring(from: lastEnd)
        if !remaining.isEmpty { parts.append(remaining) }
    }

    return parts
}

private func splitAtWords(_ text: String, maxSize: Int) -> [String] {
    let words = text.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
    var chunks: [String] = []
    var current = ""

    for word in words {
        if current.count + word.count + 1 > maxSize {
            if !current.isEmpty {
                chunks.append(current.trimmingCharacters(in: .whitespacesAndNewlines))
            }
            if word.count > maxSize {
                // Force-split extremely long words
                var i = word.startIndex
                while i < word.endIndex {
                    let end = word.index(i, offsetBy: maxSize, limitedBy: word.endIndex) ?? word.endIndex
                    chunks.append(String(word[i..<end]))
                    i = end
                }
                current = ""
            } else {
                current = word
            }
        } else {
            current = current.isEmpty ? word : "\(current) \(word)"
        }
    }

    let final = current.trimmingCharacters(in: .whitespacesAndNewlines)
    if !final.isEmpty {
        chunks.append(final)
    }

    return chunks
}
