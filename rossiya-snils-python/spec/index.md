# Spec: Individual Insurance Account Number (SNILS) (Russia) — Python

- **Package**: `publicprojects-rossiya-snils`
- **Source**: [`src/publicprojects_rossiya_snils/__init__.py`](../src/publicprojects_rossiya_snils/__init__.py)
- **Status**: implemented
- **Twin**: the Rust crate `rossiya-snils`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `rossiya-snils` components and validator; [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))

This file is the contract for the package and the source of truth. Where the code, the
docstrings, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `compact(value: str) -> str`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; raises `TypeError` only for a value that is not a `str`.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `112-233-445 95` | `11223344595` |
| `112-233-445 96` | `11223344596` |
| `112-233-445 9` | `1122334459` |
| `112-233-445 9x` | `1122334459x` |

## Contract

### `validate(value: str) -> ErrorKind | None`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.
3. `ErrorKind.CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `None` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `None`, `Err(Error::Checksum)` ↔ `ErrorKind.CHECKSUM`, and likewise for each kind).

- `is_valid(x)` is true exactly when `validate(x)` is `None`.
- `RossiyaSnils.parse(x)` (and `RossiyaSnils(x)`) raises `IdentifierError` with `.kind is e` exactly when `validate(x)` is `e`; otherwise it holds `compact(x)`.
- `RossiyaSnils.try_parse(x)` is `None` exactly when `parse` would raise.
- `.value` and `str()` give the compact form; `==`, `hash` and ordering use it. Instances are immutable.
- A value that is not a `str` raises `TypeError` from every function.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind.CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind.LENGTH` | `the wrong number of characters` | yes |
| `ErrorKind.CHECKSUM` | `the check digit or check letter does not match` | yes |
| `ErrorKind.DATE` | `an embedded date that is not a real calendar date` | no |
| `ErrorKind.STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `112-233-445 95` | `None` |
| `11223344595` | `None` |
| `112-233-445 96` | `ErrorKind.CHECKSUM` |
| `112-233-445 9` | `ErrorKind.LENGTH` |
| `112-233-445 9x` | `ErrorKind.CHARACTERS` |
| `22222207800` | `None` |
| `22222207900` | `None` |
| `99999999093` | `None` |
| `22222207801` | `ErrorKind.CHECKSUM` |
| `§12-233-445 95` | `ErrorKind.CHARACTERS` |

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
2. the code in `src/publicprojects_rossiya_snils/__init__.py`, and the Rust twin's;
3. the docstrings and the README;
4. the tests, including the worked examples table above.

## References

- [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))
- Lily Design System `rossiya-snils-input` and `rossiya-snils-view` component documentation.
