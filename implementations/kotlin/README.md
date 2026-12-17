# rossiya-snils-with-kotlin

Validate the **Individual Insurance Account Number (SNILS)** of **Russia** — СНИЛС (Strakhovoy Nomer Individualnogo Litsevogo Scheta) (Россия (Rossiya)) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`rossiya-snils`](https://github.com/publicprojects-io/rossiya-snils/tree/main/implementations/rust): same rules, same results.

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

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:rossiya-snils-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>rossiya-snils-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.rossiya_snils`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.rossiya_snils.RossiyaSnils

// A well-formed value passes.
RossiyaSnils.validate("112-233-445 95") // null
RossiyaSnils.isValid("112-233-445 95") // true

// A malformed value fails with the rule it broke.
RossiyaSnils.validate("\u00a712-233-445 95") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.rossiya_snils.RossiyaSnils
import io.publicprojects.rossiya_snils.ErrorKind
import io.publicprojects.rossiya_snils.IdentifierException
import kotlin.test.*

val typed = "112-233-445 95"
if (RossiyaSnils.validate(typed) == null) {
    // Accept the value.
}
assertTrue(RossiyaSnils.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.rossiya_snils.RossiyaSnils
import io.publicprojects.rossiya_snils.ErrorKind
import io.publicprojects.rossiya_snils.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = RossiyaSnils.validate("\u00a712-233-445 95")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.rossiya_snils.RossiyaSnils
import io.publicprojects.rossiya_snils.ErrorKind
import io.publicprojects.rossiya_snils.IdentifierException
import kotlin.test.*

val id = RossiyaSnils.parse("112-233-445 95")
assertEquals("11223344595", id.value)
assertEquals("stored 11 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.rossiya_snils.RossiyaSnils
import io.publicprojects.rossiya_snils.ErrorKind
import io.publicprojects.rossiya_snils.IdentifierException
import kotlin.test.*

assertEquals("11223344595", RossiyaSnils.compact("112-233-445 95"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.rossiya_snils.RossiyaSnils
import io.publicprojects.rossiya_snils.ErrorKind
import io.publicprojects.rossiya_snils.IdentifierException
import kotlin.test.*

val inputs = listOf("112-233-445 95", "\u00a712-233-445 95", "")
val accepted = inputs.filter { RossiyaSnils.isValid(it) }
assertEquals(listOf("112-233-445 95"), accepted)

val problems = inputs.mapNotNull { RossiyaSnils.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.rossiya_snils.RossiyaSnils
import io.publicprojects.rossiya_snils.ErrorKind
import io.publicprojects.rossiya_snils.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { RossiyaSnils.parse("\u00a712-233-445 95") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(RossiyaSnils.parseOrNull("\u00a712-233-445 95"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `112-233-445 95` | `null` |
| `11223344595` | `null` |
| `112-233-445 96` | `ErrorKind.CHECKSUM` |
| `112-233-445 9` | `ErrorKind.LENGTH` |
| `112-233-445 9x` | `ErrorKind.CHARACTERS` |
| `22222207800` | `null` |
| `22222207900` | `null` |
| `99999999093` | `null` |
| `22222207801` | `ErrorKind.CHECKSUM` |
| `§12-233-445 95` | `ErrorKind.CHARACTERS` |

## Format

Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check value of 00.

## Validation rules

Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `112-233-445 9x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `112-233-445 9` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `112-233-445 96` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `RossiyaSnils.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `RossiyaSnils.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `RossiyaSnils.compact(value: String): String` | The normalized form that is validated and stored. |
| `RossiyaSnils` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind` names the rule. Extends `IllegalArgumentException`. |

Parameters are non-null `String`s; a Java caller passing null gets a `NullPointerException`, a programming error rather than invalid data. Full documentation is in the KDoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the KDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with all warnings as errors; `RossiyaSnils` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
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
mvn verify        # compile with all warnings (and -Wextra checks) as errors, then run the tests
```

## References

- [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))
- [Specification](spec/index.md)
- Lily Design System `rossiya-snils-input` and `rossiya-snils-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
