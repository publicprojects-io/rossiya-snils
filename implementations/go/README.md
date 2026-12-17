# rossiya-snils-with-go

Validate the **Individual Insurance Account Number (SNILS)** of **Russia** — СНИЛС (Strakhovoy Nomer Individualnogo Litsevogo Scheta) (Россия (Rossiya)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`rossiya-snils`](https://github.com/publicprojects-io/rossiya-snils/tree/main/implementations/rust): same rules, same results.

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

```sh
go get github.com/publicprojects-io/rossiya-snils/implementations/go
```

The module needs Go 1.22 or later. Import it as `rossiya_snils "github.com/publicprojects-io/rossiya-snils/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
rossiya_snils.Validate("112-233-445 95") // nil
rossiya_snils.IsValid("112-233-445 95") // true

// A malformed value fails with the rule it broke.
errors.Is(rossiya_snils.Validate("§12-233-445 95"), rossiya_snils.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	rossiya_snils "github.com/publicprojects-io/rossiya-snils/implementations/go"
)

func main() {
	typed := "112-233-445 95"
	if err := rossiya_snils.Validate(typed); err == nil {
		// Accept the value.
		fmt.Println("accepted")
	}
	// Output:
	// accepted
}
```

### 2. Tell the user what is wrong

```go
package main

import (
	"errors"
	"fmt"

	rossiya_snils "github.com/publicprojects-io/rossiya-snils/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, rossiya_snils.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, rossiya_snils.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, rossiya_snils.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, rossiya_snils.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, rossiya_snils.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(rossiya_snils.Validate("§12-233-445 95")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	rossiya_snils "github.com/publicprojects-io/rossiya-snils/implementations/go"
)

func main() {
	id, err := rossiya_snils.Parse("112-233-445 95")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 11223344595
	// stored 11 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	rossiya_snils "github.com/publicprojects-io/rossiya-snils/implementations/go"
)

func main() {
	fmt.Println(rossiya_snils.Compact("112-233-445 95"))
	// Output:
	// 11223344595
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	rossiya_snils "github.com/publicprojects-io/rossiya-snils/implementations/go"
)

func main() {
	inputs := []string{"112-233-445 95", "§12-233-445 95", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if rossiya_snils.IsValid(value) {
			accepted = append(accepted, value)
		} else {
			problems++
		}
	}
	fmt.Println(len(accepted), problems)
	// Output:
	// 1 2
}
```

### 6. Catch an invalid value

```go
package main

import (
	"errors"
	"fmt"

	rossiya_snils "github.com/publicprojects-io/rossiya-snils/implementations/go"
)

func main() {
	_, err := rossiya_snils.Parse("§12-233-445 95")
	var kind rossiya_snils.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == rossiya_snils.Characters)
	fmt.Println(err)
	// Output:
	// true true
	// characters that cannot appear in this identifier
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `112-233-445 95` | `nil` |
| `11223344595` | `nil` |
| `112-233-445 96` | `rossiya_snils.Checksum` |
| `112-233-445 9` | `rossiya_snils.Length` |
| `112-233-445 9x` | `rossiya_snils.Characters` |
| `22222207800` | `nil` |
| `22222207900` | `nil` |
| `99999999093` | `nil` |
| `22222207801` | `rossiya_snils.Checksum` |
| `§12-233-445 95` | `rossiya_snils.Characters` |

## Format

Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check value of 00.

## Validation rules

Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `112-233-445 9x` |
| `Length` | too few or too many characters once separators are removed | `112-233-445 9` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `112-233-445 96` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `RossiyaSnils` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
| `ErrorKind` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; implements `error`, so `errors.Is` and `errors.As` work. |

Every exported function is total over strings: none panics. Full documentation is in the Go doc comments (`go doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Go doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `go vet` clean; byte-level ASCII tests, as the Rust crate's.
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
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))
- [Specification](spec/index.md)
- Lily Design System `rossiya-snils-input` and `rossiya-snils-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
