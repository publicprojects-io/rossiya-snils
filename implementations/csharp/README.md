# PublicProjects.RossiyaSnils

Validate the **Individual Insurance Account Number (SNILS)** of **Russia** — СНИЛС (Strakhovoy Nomer Individualnogo Litsevogo Scheta) (Россия (Rossiya)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`rossiya-snils`](https://github.com/publicprojects-io/rossiya-snils/tree/main/implementations/rust): same rules, same results.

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
dotnet add package PublicProjects.RossiyaSnils
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
RossiyaSnils.Validate("112-233-445 95"); // null
RossiyaSnils.IsValid("112-233-445 95"); // true

// A malformed value fails with the rule it broke.
RossiyaSnils.Validate("\u00a712-233-445 95"); // RossiyaSnilsError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "112-233-445 95";
if (RossiyaSnils.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(RossiyaSnils.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(RossiyaSnilsError error) => error switch
{
        RossiyaSnilsError.Characters => "This number contains characters that are not allowed.",
        RossiyaSnilsError.Length => "This number has the wrong number of characters.",
        RossiyaSnilsError.Checksum => "This number looks mistyped: its check digit does not match.",
        RossiyaSnilsError.Date => "The date of birth in this number is not a real date.",
        RossiyaSnilsError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = RossiyaSnils.Validate("\u00a712-233-445 95");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(RossiyaSnils id) => $"stored {id.Value.Length} characters";

var id = RossiyaSnils.Parse("112-233-445 95");
Assert.Equal("11223344595", id.Value);
Assert.Equal("stored 11 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("11223344595", RossiyaSnils.Compact("112-233-445 95"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["112-233-445 95", "\u00a712-233-445 95", ""];
var accepted = inputs.Where(RossiyaSnils.IsValid).ToArray();
Assert.Equal(new[] { "112-233-445 95" }, accepted);

var problems = inputs.Select(RossiyaSnils.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<RossiyaSnilsException>(() => RossiyaSnils.Parse("\u00a712-233-445 95"));
Assert.Equal(RossiyaSnilsError.Characters, thrown.Error);
Assert.False(RossiyaSnils.TryParse("\u00a712-233-445 95", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `112-233-445 95` | `null` |
| `11223344595` | `null` |
| `112-233-445 96` | `RossiyaSnilsError.Checksum` |
| `112-233-445 9` | `RossiyaSnilsError.Length` |
| `112-233-445 9x` | `RossiyaSnilsError.Characters` |
| `22222207800` | `null` |
| `22222207900` | `null` |
| `99999999093` | `null` |
| `22222207801` | `RossiyaSnilsError.Checksum` |
| `§12-233-445 95` | `RossiyaSnilsError.Characters` |

## Format

Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check value of 00.

## Validation rules

Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `RossiyaSnilsError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `112-233-445 9x` |
| `RossiyaSnilsError.Length` | too few or too many characters once separators are removed | `112-233-445 9` |
| `RossiyaSnilsError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `112-233-445 96` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `RossiyaSnils.Validate(string) : RossiyaSnilsError?` | Check a value; on failure, name the rule it broke. |
| `RossiyaSnils.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `RossiyaSnils.Compact(string) : string` | The normalized form that is validated and stored. |
| `RossiyaSnils` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `RossiyaSnilsError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `RossiyaSnils.Describe(RossiyaSnilsError) : string` | A fixed description of each error kind. |
| `RossiyaSnilsException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

A null string is a programming error, not invalid data: `Validate`, `Compact` and `Parse` throw `ArgumentNullException`, while `IsValid` and `TryParse` return false. Full documentation is in the XML documentation comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the XML documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Nullable reference types, warnings as errors, and the recommended .NET analyzers; trimming- and AOT-compatible.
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
dotnet test     # unit tests, worked examples and the README examples
dotnet pack -c Release
```

## References

- [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))
- [Specification](spec/index.md)
- Lily Design System `rossiya-snils-input` and `rossiya-snils-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
