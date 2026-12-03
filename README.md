# Individual Insurance Account Number (SNILS) (Russia)

Validate the **Individual Insurance Account Number (SNILS)** of **Russia** — СНИЛС (Strakhovoy Nomer Individualnogo Litsevogo Scheta) (Россия (Rossiya)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Russia (Россия (Rossiya)), ISO 3166 code `RU` |
| Identifier | Individual Insurance Account Number (SNILS) |
| Native name | СНИЛС (Strakhovoy Nomer Individualnogo Litsevogo Scheta) |
| Example | `112-233-445 95` (compact form `11223344595`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check value of 00.

**Where to find it:** Printed on the SNILS card (green laminated card or, since 2019, a digital record) issued by the Pension Fund of Russia, and required for compulsory medical insurance (ОМС) enrolment, employment, and pension records.

## Format and validation rules

**Format:** Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check value of 00.

**Rules:** Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/rossiya-snils-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/rossiya-snils-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/rossiya-snils-with-specifications/test-vectors.json)
- [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`rossiya-snils-c`](rossiya-snils-c/) | [README](rossiya-snils-c/README.md) | [spec](rossiya-snils-c/spec/index.md) |
| C++ | [`rossiya-snils-cpp`](rossiya-snils-cpp/) | [README](rossiya-snils-cpp/README.md) | [spec](rossiya-snils-cpp/spec/index.md) |
| C# | [`rossiya-snils-csharp`](rossiya-snils-csharp/) | [README](rossiya-snils-csharp/README.md) | [spec](rossiya-snils-csharp/spec/index.md) |
| Elixir | [`rossiya-snils-elixir`](rossiya-snils-elixir/) | [README](rossiya-snils-elixir/README.md) | [spec](rossiya-snils-elixir/spec/index.md) |
| Go | [`rossiya-snils-go`](rossiya-snils-go/) | [README](rossiya-snils-go/README.md) | [spec](rossiya-snils-go/spec/index.md) |
| Java | [`rossiya-snils-java`](rossiya-snils-java/) | [README](rossiya-snils-java/README.md) | [spec](rossiya-snils-java/spec/index.md) |
| JavaScript | [`rossiya-snils-javascript`](rossiya-snils-javascript/) | [README](rossiya-snils-javascript/README.md) | [spec](rossiya-snils-javascript/spec/index.md) |
| Kotlin | [`rossiya-snils-kotlin`](rossiya-snils-kotlin/) | [README](rossiya-snils-kotlin/README.md) | [spec](rossiya-snils-kotlin/spec/index.md) |
| PHP | [`rossiya-snils-php`](rossiya-snils-php/) | [README](rossiya-snils-php/README.md) | [spec](rossiya-snils-php/spec/index.md) |
| Python | [`rossiya-snils-python`](rossiya-snils-python/) | [README](rossiya-snils-python/README.md) | [spec](rossiya-snils-python/spec/index.md) |
| Ruby | [`rossiya-snils-ruby`](rossiya-snils-ruby/) | [README](rossiya-snils-ruby/README.md) | [spec](rossiya-snils-ruby/spec/index.md) |
| Rust | [`rossiya-snils-rust`](rossiya-snils-rust/) | [README](rossiya-snils-rust/README.md) | [spec](rossiya-snils-rust/spec/index.md) |
| Swift | [`rossiya-snils-swift`](rossiya-snils-swift/) | [README](rossiya-snils-swift/README.md) | [spec](rossiya-snils-swift/spec/index.md) |
| TypeScript | [`rossiya-snils-typescript`](rossiya-snils-typescript/) | [README](rossiya-snils-typescript/README.md) | [spec](rossiya-snils-typescript/spec/index.md) |
| Zig | [`rossiya-snils-zig`](rossiya-snils-zig/) | [README](rossiya-snils-zig/README.md) | [spec](rossiya-snils-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
