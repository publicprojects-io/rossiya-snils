# rossiya-snils-with-ruby

Validate the **Individual Insurance Account Number (SNILS)** of **Russia** — СНИЛС (Strakhovoy Nomer Individualnogo Litsevogo Scheta) (Россия (Rossiya)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`rossiya-snils`](https://github.com/publicprojects-io/rossiya-snils/tree/main/implementations/rust): same rules, same results.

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
gem install publicprojects-rossiya-snils
```

Or in a Gemfile:

```ruby
gem "publicprojects-rossiya-snils"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/rossiya_snils"`; everything lives in the module `PublicProjects::RossiyaSnils`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/rossiya_snils"

# A well-formed value passes.
PublicProjects::RossiyaSnils.validate("112-233-445 95") # => nil
PublicProjects::RossiyaSnils.valid?("112-233-445 95") # => true

# A malformed value fails with the rule it broke.
PublicProjects::RossiyaSnils.validate("§12-233-445 95") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/rossiya_snils"

typed = "112-233-445 95"
PublicProjects::RossiyaSnils.validate(typed) # => nil
PublicProjects::RossiyaSnils.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/rossiya_snils"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::RossiyaSnils.validate("§12-233-445 95")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/rossiya_snils"

number = PublicProjects::RossiyaSnils::Identifier.parse("112-233-445 95")
number.value # => "11223344595"
number.to_s # => "11223344595"
"stored #{number.value.length} characters" # => "stored 11 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/rossiya_snils"

PublicProjects::RossiyaSnils.compact("112-233-445 95") # => "11223344595"
```

### 5. Check many values at once

```ruby
require "publicprojects/rossiya_snils"

inputs = ["112-233-445 95", "§12-233-445 95", ""]
inputs.select { |value| PublicProjects::RossiyaSnils.valid?(value) } # => ["112-233-445 95"]
inputs.count { |value| PublicProjects::RossiyaSnils.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/rossiya_snils"

error =
  begin
    PublicProjects::RossiyaSnils::Identifier.parse("§12-233-445 95")
  rescue PublicProjects::RossiyaSnils::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::RossiyaSnils.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::RossiyaSnils::Identifier.try_parse("§12-233-445 95") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `112-233-445 95` | `nil` |
| `11223344595` | `nil` |
| `112-233-445 96` | `:checksum` |
| `112-233-445 9` | `:length` |
| `112-233-445 9x` | `:characters` |
| `22222207800` | `nil` |
| `22222207900` | `nil` |
| `99999999093` | `nil` |
| `22222207801` | `:checksum` |
| `§12-233-445 95` | `:characters` |

## Format

Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check value of 00.

## Validation rules

Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `112-233-445 9x` |
| `:length` | too few or too many characters once separators are removed | `112-233-445 9` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `112-233-445 96` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::RossiyaSnils.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::RossiyaSnils.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::RossiyaSnils.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::RossiyaSnils.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::RossiyaSnils::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::RossiyaSnils::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::RossiyaSnils::KINDS` | The five error kinds, in order. |

A value that is not a `String` is a programming error, not invalid data: every function raises `TypeError` for it. Input is read as UTF-8: a string in another encoding is converted, and invalid bytes never raise (they are reported as `:characters` like any other character outside the scheme). Full documentation is in the YARD comments (`yard doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the YARD documentation comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Warning-free under `ruby -w`; frozen string literals; ASCII-only character tests (explicit ranges such as `[0-9]`, never `[[:digit:]]`, which accepts other scripts), as the Rust crate's byte tests.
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
rake test               # unit tests, worked examples and the README examples
ruby -wc lib/**/*.rb     # syntax and warnings
gem build *.gemspec
```

## References

- [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))
- [Specification](spec/index.md)
- Lily Design System `rossiya-snils-input` and `rossiya-snils-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
