import Foundation
import XCTest
import PublicProjectsRossiyaSnils

final class RossiyaSnilsTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("112-233-445 95", nil),
        ("11223344595", nil),
        ("112-233-445 96", .checksum),
        ("112-233-445 9", .length),
        ("112-233-445 9x", .characters),
        ("22222207800", nil),
        ("22222207900", nil),
        ("99999999093", nil),
        ("22222207801", .checksum),
        ("§12-233-445 95", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(RossiyaSnils.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("112-233-445 95", nil)
        XCTAssertTrue(RossiyaSnils.isValid("112-233-445 95"))
        let id = try RossiyaSnils.parse("112-233-445 95")
        sameBytes(id.value, RossiyaSnils.compact("112-233-445 95"))
        sameBytes(id.value, "11223344595")
        sameBytes(id.description, id.value)
        XCTAssertEqual(RossiyaSnils("112-233-445 95"), id)
        XCTAssertEqual(RossiyaSnils(id.description), id)
        XCTAssertEqual(try RossiyaSnils.parse(RossiyaSnils.compact("112-233-445 95")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try RossiyaSnils.parse(RossiyaSnils.compact("112-233-445 95"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"11223344595\"]")
        XCTAssertEqual(try JSONDecoder().decode([RossiyaSnils].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([RossiyaSnils].self, from: Data("[\"§12-233-445 95\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(RossiyaSnils.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(RossiyaSnils(value) == nil, want != nil)
            do {
                let id = try RossiyaSnils.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, RossiyaSnils.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = RossiyaSnils.compact(value)
            sameBytes(RossiyaSnils.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("112-233-445 95".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = RossiyaSnils.validate(value)
                _ = RossiyaSnils.compact(value)
                _ = RossiyaSnils(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = RossiyaSnils.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = RossiyaSnils.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = RossiyaSnils.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = RossiyaSnils.validate("§12-233-445 95")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksHundredAndHundredOneThresholds() {
        expect("112-233-445 95", nil)
        expect("22222207800", nil)
        expect("22222207900", nil)
        expect("99999999093", nil)
        expect("22222207801", .checksum)
    }
}
