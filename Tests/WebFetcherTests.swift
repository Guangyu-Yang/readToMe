import Foundation
import Testing
@testable import ReadToMe

@Suite("WebFetcher Tests")
struct WebFetcherTests {
    @Test func invalidURL() async {
        do {
            _ = try await WebFetcher.fetchArticle(url: "not a url at all!!!")
            Issue.record("Should have thrown")
        } catch {
            // Expected
        }
    }

    @Test func downloadFailure() async {
        do {
            _ = try await WebFetcher.fetchArticle(url: "https://this-domain-does-not-exist-12345.example.com")
            Issue.record("Should have thrown")
        } catch {
            // Expected
        }
    }
}
