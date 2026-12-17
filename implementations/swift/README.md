# rossiya-snils-with-swift

Validate the **Individual Insurance Account Number (SNILS)** of **Russia** — СНИЛС (Strakhovoy Nomer Individualnogo Litsevogo Scheta) (Россия (Rossiya)) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`rossiya-snils`](https://github.com/publicprojects-io/rossiya-snils/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check value of 00.

**Where to find it:** Printed on the SNILS card (green laminated card or, since 2019, a digital record) issued by the Pension Fund of Russia, and required for compulsory medical insurance (ОМС) enrolment, employment, and pension records.

| | |
|---|---|
| Country | Russia (Россия (Rossiya)), ISO 3166 code `RU` |
| Identifier | Individual Insurance Account Number (SNILS) |
| Native name | СНИЛС (Strakhovoy Nomer Individualnogo Litsevogo Scheta) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Swift Package Manager, in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/publicprojects-io/rossiya-snils.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsRossiyaSnils", package: "rossiya-snils-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsRossiyaSnils`; the module is named `PublicProjectsRossiyaSnils` and the type `RossiyaSnils`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsRossiyaSnils

// A well-formed value passes.
RossiyaSnils.validate("112-233-445 95") // nil
RossiyaSnils.isValid("112-233-445 95") // true

// A malformed value fails with the rule it broke.
RossiyaSnils.validate("§12-233-445 95") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsRossiyaSnils

let typed = "112-233-445 95"
if RossiyaSnils.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsRossiyaSnils

func message(_ error: ErrorKind) -> String {
    switch error {
    case .characters:
        return "This number contains characters that are not allowed."
    case .length:
        return "This number has the wrong number of characters."
    case .checksum:
        return "This number looks mistyped: its check digit does not match."
    case .date:
        return "The date of birth in this number is not a real date."
    case .structure:
        return "This number does not follow the issuing rules."
    }
}

if let error = RossiyaSnils.validate("§12-233-445 95") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsRossiyaSnils

let id = try RossiyaSnils.parse("112-233-445 95")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 11223344595
// stored 11 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsRossiyaSnils

print(RossiyaSnils.compact("112-233-445 95"))
// Prints:
// 11223344595
```

### 5. Check many values at once

```swift
import PublicProjectsRossiyaSnils

let inputs = ["112-233-445 95", "§12-233-445 95", ""]
let accepted = inputs.filter { RossiyaSnils.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsRossiyaSnils

do {
    _ = try RossiyaSnils.parse("§12-233-445 95")
} catch {
    print(error as? ErrorKind == .characters)
    print(error)
}
// Prints:
// true
// characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `112-233-445 95` | `nil` |
| `11223344595` | `nil` |
| `112-233-445 96` | `.checksum` |
| `112-233-445 9` | `.length` |
| `112-233-445 9x` | `.characters` |
| `22222207800` | `nil` |
| `22222207900` | `nil` |
| `99999999093` | `nil` |
| `22222207801` | `.checksum` |
| `§12-233-445 95` | `.characters` |

## Format

Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check value of 00.

## Validation rules

Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `112-233-445 9x` |
| `.length` | too few or too many characters once separators are removed | `112-233-445 9` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `112-233-445 96` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `RossiyaSnils.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `RossiyaSnils.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `RossiyaSnils.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `RossiyaSnils.parse(_ value: String) throws -> RossiyaSnils` | Validate and keep the value; throws the `ErrorKind`. |
| `RossiyaSnils.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `RossiyaSnils` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
| `ErrorKind` | `.characters`, `.length`, `.checksum`, `.date`, `.structure`; an `Error`, `CaseIterable` and `Sendable` enum whose `rawValue` is the Rust variant name and whose `description` is the fixed message. |

Every function is total over strings: none traps or throws anything but an `ErrorKind`. Full documentation is in the Swift doc comments (Quick Help, DocC).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Swift doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Builds with `-warnings-as-errors`; no Foundation, no dependencies.
- **Bytes, not grapheme clusters.** Rules run on the UTF-8 bytes of the string, exactly as the Rust crate's do, so canonical equivalence and grapheme clustering never change a result; equality, hashing and ordering of values compare bytes too.
- **Same as Rust.** Results match the Rust crate `rossiya-snils` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
swift build -Xswiftc -warnings-as-errors
swift test   # unit tests, worked examples and the README examples
```

## References

- [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))
- [Specification](spec/index.md)
- Lily Design System `rossiya-snils-input` and `rossiya-snils-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
