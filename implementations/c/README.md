# rossiya-snils-with-c

Validate the **Individual Insurance Account Number (SNILS)** of **Russia** — СНИЛС (Strakhovoy Nomer Individualnogo Litsevogo Scheta) (Россия (Rossiya)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`rossiya-snils`](https://github.com/publicprojects-io/rossiya-snils/tree/main/implementations/rust): same rules, same results.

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

Copy `include/rossiya_snils.h` and `src/rossiya_snils.c` into your project, or build the static library:

```sh
make            # build/librossiya_snils.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "rossiya_snils.h"`.

## Quick start

```c
#include "rossiya_snils.h"

/* A well-formed value passes. */
rossiya_snils_validate("112-233-445 95"); /* ROSSIYA_SNILS_OK */
rossiya_snils_is_valid("112-233-445 95"); /* true */

/* A malformed value fails with the rule it broke. */
rossiya_snils_validate("§12-233-445 95"); /* ROSSIYA_SNILS_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "rossiya_snils.h"

void example_validate(void) {
    const char *typed = "112-233-445 95";
    if (rossiya_snils_validate(typed) == ROSSIYA_SNILS_OK) {
        /* Accept the value. */
    }
    assert(rossiya_snils_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "rossiya_snils.h"

static const char *message(rossiya_snils_result result) {
    switch (result) {
    case ROSSIYA_SNILS_OK:
        return "";
    case ROSSIYA_SNILS_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case ROSSIYA_SNILS_LENGTH:
        return "This number has the wrong number of characters.";
    case ROSSIYA_SNILS_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case ROSSIYA_SNILS_DATE:
        return "The date of birth in this number is not a real date.";
    case ROSSIYA_SNILS_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(rossiya_snils_validate("§12-233-445 95")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "rossiya_snils.h"

void example_parse(void) {
    rossiya_snils_value id;
    if (rossiya_snils_parse("112-233-445 95", &id) == ROSSIYA_SNILS_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "11223344595") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "rossiya_snils.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = rossiya_snils_compact("112-233-445 95", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "11223344595") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "rossiya_snils.h"

void example_many(void) {
    const char *inputs[] = {"112-233-445 95", "§12-233-445 95", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (rossiya_snils_is_valid(inputs[i])) {
            accepted++;
        } else {
            problems++;
        }
    }
    assert(accepted == 1 && problems == 2);
}
```

### 6. Describe an invalid value

```c
#include <assert.h>
#include <string.h>
#include "rossiya_snils.h"

void example_describe(void) {
    rossiya_snils_result result = rossiya_snils_validate("§12-233-445 95");
    assert(result == ROSSIYA_SNILS_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(rossiya_snils_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `112-233-445 95` | `ROSSIYA_SNILS_OK` |
| `11223344595` | `ROSSIYA_SNILS_OK` |
| `112-233-445 96` | `ROSSIYA_SNILS_CHECKSUM` |
| `112-233-445 9` | `ROSSIYA_SNILS_LENGTH` |
| `112-233-445 9x` | `ROSSIYA_SNILS_CHARACTERS` |
| `22222207800` | `ROSSIYA_SNILS_OK` |
| `22222207900` | `ROSSIYA_SNILS_OK` |
| `99999999093` | `ROSSIYA_SNILS_OK` |
| `22222207801` | `ROSSIYA_SNILS_CHECKSUM` |
| `§12-233-445 95` | `ROSSIYA_SNILS_CHARACTERS` |

## Format

Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check value of 00.

## Validation rules

Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ROSSIYA_SNILS_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `112-233-445 9x` |
| `ROSSIYA_SNILS_LENGTH` | too few or too many characters once separators are removed | `112-233-445 9` |
| `ROSSIYA_SNILS_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `112-233-445 96` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `rossiya_snils_result rossiya_snils_validate(const char *value)` | Check a value: `ROSSIYA_SNILS_OK`, or the kind of the first rule it broke. |
| `bool rossiya_snils_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t rossiya_snils_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `rossiya_snils_validate_n`, `rossiya_snils_is_valid_n`, `rossiya_snils_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `rossiya_snils_result rossiya_snils_parse(const char *value, rossiya_snils_value *out)` | Validate and keep the compact form in a `rossiya_snils_value`. |
| `const char *rossiya_snils_describe(rossiya_snils_result result)` | A short description of the rule, which never contains any part of the input. |
| `rossiya_snils_result` | `ROSSIYA_SNILS_OK` (0), `ROSSIYA_SNILS_CHARACTERS`, `ROSSIYA_SNILS_LENGTH`, `ROSSIYA_SNILS_CHECKSUM`, `ROSSIYA_SNILS_DATE`, `ROSSIYA_SNILS_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `ROSSIYA_SNILS_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `rossiya_snils_` or `ROSSIYA_SNILS_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/rossiya_snils.h`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Built with `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion`, and tested under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests, as the Rust crate's.
- **No allocation in the common case.** The compact form is built in a 256-byte stack buffer; only a compact form longer than that (far beyond any identifier) is built on the heap, so even a very long string gets exactly the Rust crate's answer.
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
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))
- [Specification](spec/index.md)
- Lily Design System `rossiya-snils-input` and `rossiya-snils-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
