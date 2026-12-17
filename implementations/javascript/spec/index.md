# Spec: Individual Insurance Account Number (SNILS) (Russia) — JavaScript

- **Package**: `@publicprojects/rossiya-snils-with-javascript`
- **Source**: [`src/index.js`](../src/index.js)
- **Status**: implemented
- **Twin**: the Rust crate `rossiya-snils`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `rossiya-snils` components and validator; [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))

This file is the contract for the package and the source of truth. Where the code, the
JSDoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Russia (Россия (Rossiya)) |
| ISO 3166 code | `RU` |
| Identifier | Individual Insurance Account Number (SNILS) |
| Native name | СНИЛС (Strakhovoy Nomer Individualnogo Litsevogo Scheta) |
| Check digit | yes |

Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check value of 00.

Where a person finds it: Printed on the SNILS card (green laminated card or, since 2019, a digital record) issued by the Pension Fund of Russia, and required for compulsory medical insurance (ОМС) enrolment, employment, and pension records.

## Format

Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check value of 00.

## Normalization

### `compact(value: string): string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `TypeError` only for a non-string.
- Idempotent: `compact(compact(x)) === compact(x)`.

| Input | `compact` |
|---|---|
| `112-233-445 95` | `11223344595` |
| `112-233-445 96` | `11223344596` |
| `112-233-445 9` | `1122334459` |
| `112-233-445 9x` | `1122334459x` |

## Contract

### `validate(value: string): ValidationResult`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).
- The rules are tried in this order and the first broken is returned:

1. `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `"Length"`: too few or too many characters once separators are removed.
3. `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `{ valid: true }` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `{ valid: true }`, `Err(Error::K)` ↔ `{ valid: false, error: "K" }`).

- `validate` returns `{ valid: true }`, or `{ valid: false, error }` with `error` an `ErrorKind`; `validate(x)` deep-equals `validate(compact(x))`.
- `isValid(x) === validate(x).valid`.
- `RossiyaSnils.parse(x)` throws `IdentifierError` with `kind === e` exactly when `validate(x)` is `{ valid: false, error: e }`; otherwise it holds `compact(x)`. `RossiyaSnils.tryParse(x)` returns `undefined` exactly when `parse` would throw `IdentifierError`.
- `value`, `toString()` and `toJSON()` give the compact form; `equals` compares it. The constructor is private.
- `IdentifierError.message === ERROR_MESSAGES[kind]`.
- Every exported function throws `TypeError` when given a value that is not a string.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `"Characters"` | `characters that cannot appear in this identifier` | yes |
| `"Length"` | `the wrong number of characters` | yes |
| `"Checksum"` | `the check digit or check letter does not match` | yes |
| `"Date"` | `an embedded date that is not a real calendar date` | no |
| `"Structure"` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `112-233-445 95` | `{ valid: true }` |
| `11223344595` | `{ valid: true }` |
| `112-233-445 96` | `{ valid: false, error: "Checksum" }` |
| `112-233-445 9` | `{ valid: false, error: "Length" }` |
| `112-233-445 9x` | `{ valid: false, error: "Characters" }` |
| `22222207800` | `{ valid: true }` |
| `22222207900` | `{ valid: true }` |
| `99999999093` | `{ valid: true }` |
| `22222207801` | `{ valid: false, error: "Checksum" }` |
| `§12-233-445 95` | `{ valid: false, error: "Characters" }` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string makes validation fail with anything other than an error kind, including empty
  strings, multi-byte characters at any position and strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `src/index.js`, and the Rust twin's;
3. the JSDoc and the README;
4. the tests, including the worked examples table above.

## References

- [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))
- Lily Design System `rossiya-snils-input` and `rossiya-snils-view` component documentation.
