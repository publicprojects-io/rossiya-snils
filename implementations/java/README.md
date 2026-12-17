# rossiya-snils-with-java

Validate the **Individual Insurance Account Number (SNILS)** of **Russia** — СНИЛС (Strakhovoy Nomer Individualnogo Litsevogo Scheta) (Россия (Rossiya)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`rossiya-snils`](https://github.com/publicprojects-io/rossiya-snils/tree/main/implementations/rust): same rules, same results.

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

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>rossiya-snils-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:rossiya-snils-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.rossiya_snils` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.rossiya_snils.RossiyaSnils;

// A well-formed value passes.
RossiyaSnils.validate("112-233-445 95"); // Optional.empty
RossiyaSnils.isValid("112-233-445 95"); // true

// A malformed value fails with the rule it broke.
RossiyaSnils.validate("\u00a712-233-445 95"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.rossiya_snils.RossiyaSnils;
import io.publicprojects.rossiya_snils.ErrorKind;
import io.publicprojects.rossiya_snils.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "112-233-445 95";
if (RossiyaSnils.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(RossiyaSnils.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.rossiya_snils.RossiyaSnils;
import io.publicprojects.rossiya_snils.ErrorKind;
import io.publicprojects.rossiya_snils.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
        case CHARACTERS -> "This number contains characters that are not allowed.";
        case LENGTH -> "This number has the wrong number of characters.";
        case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
        case DATE -> "The date of birth in this number is not a real date.";
        case STRUCTURE -> "This number does not follow the issuing rules.";
};

Optional<ErrorKind> error = RossiyaSnils.validate("\u00a712-233-445 95");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.rossiya_snils.RossiyaSnils;
import io.publicprojects.rossiya_snils.ErrorKind;
import io.publicprojects.rossiya_snils.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

RossiyaSnils id = RossiyaSnils.parse("112-233-445 95");
assertEquals("11223344595", id.value());
assertEquals("stored 11 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.rossiya_snils.RossiyaSnils;
import io.publicprojects.rossiya_snils.ErrorKind;
import io.publicprojects.rossiya_snils.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("11223344595", RossiyaSnils.compact("112-233-445 95"));
```

### 5. Check many values at once

```java
import io.publicprojects.rossiya_snils.RossiyaSnils;
import io.publicprojects.rossiya_snils.ErrorKind;
import io.publicprojects.rossiya_snils.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("112-233-445 95", "\u00a712-233-445 95", "");
List<String> accepted = inputs.stream().filter(RossiyaSnils::isValid).toList();
assertEquals(List.of("112-233-445 95"), accepted);

long problems = inputs.stream().map(RossiyaSnils::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.rossiya_snils.RossiyaSnils;
import io.publicprojects.rossiya_snils.ErrorKind;
import io.publicprojects.rossiya_snils.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> RossiyaSnils.parse("\u00a712-233-445 95"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(RossiyaSnils.tryParse("\u00a712-233-445 95").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `112-233-445 95` | `Optional.empty()` |
| `11223344595` | `Optional.empty()` |
| `112-233-445 96` | `Optional.of(ErrorKind.CHECKSUM)` |
| `112-233-445 9` | `Optional.of(ErrorKind.LENGTH)` |
| `112-233-445 9x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `22222207800` | `Optional.empty()` |
| `22222207900` | `Optional.empty()` |
| `99999999093` | `Optional.empty()` |
| `22222207801` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§12-233-445 95` | `Optional.of(ErrorKind.CHARACTERS)` |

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
| `RossiyaSnils.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `RossiyaSnils.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `RossiyaSnils.compact(String) : String` | The normalized form that is validated and stored. |
| `RossiyaSnils` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description()` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind()` names the rule. Extends `IllegalArgumentException`. |

A null string is a programming error, not invalid data: every method throws `NullPointerException` for it. Full documentation is in the Javadoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Javadoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with `-Xlint:all -Werror`; the class is final and immutable.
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
mvn verify        # compile with all lint warnings as errors, then run the tests
mvn javadoc:javadoc
```

## References

- [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))
- [Specification](spec/index.md)
- Lily Design System `rossiya-snils-input` and `rossiya-snils-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
