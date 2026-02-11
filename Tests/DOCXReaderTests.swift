import Foundation
import Testing
@testable import ReadToMe

@Suite("DOCXReader Tests")
struct DOCXReaderTests {
    @Test func invalidFilePath() {
        #expect(throws: DOCXReaderError.self) {
            _ = try DOCXReader.readDOCX(filePath: "/nonexistent/path/file.docx")
        }
    }

    @Test func nonDOCXData() throws {
        let tempDir = FileManager.default.temporaryDirectory
        let fakePath = tempDir.appendingPathComponent("fake.docx")
        try Data("not a docx file".utf8).write(to: fakePath)
        defer { try? FileManager.default.removeItem(at: fakePath) }

        #expect(throws: DOCXReaderError.self) {
            _ = try DOCXReader.readDOCX(filePath: fakePath.path)
        }
    }
}
