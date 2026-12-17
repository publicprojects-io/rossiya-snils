# Spec: Individual Insurance Account Number (SNILS) (Russia) — C

- **Package**: `rossiya-snils-with-c`
- **Source**: [`src/rossiya_snils.c`](../src/rossiya_snils.c)
- **Status**: implemented
- **Twin**: the Rust crate `rossiya-snils`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `rossiya-snils` components and validator; [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `size_t rossiya_snils_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `112-233-445 95` | `11223344595` |
| `112-233-445 96` | `11223344596` |
| `112-233-445 9` | `1122334459` |
| `112-233-445 9x` | `1122334459x` |

## Contract

### `rossiya_snils_result rossiya_snils_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).
- The rules are tried in this order and the first broken is returned:

1. `ROSSIYA_SNILS_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ROSSIYA_SNILS_LENGTH`: too few or too many characters once separators are removed.
3. `ROSSIYA_SNILS_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `ROSSIYA_SNILS_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `ROSSIYA_SNILS_OK`, `Err(Error::K)` ↔ `ROSSIYA_SNILS_K`).

- `rossiya_snils_validate` returns `ROSSIYA_SNILS_OK` (zero) or exactly one of the five error kinds; `NULL` gives `ROSSIYA_SNILS_CHARACTERS`.
- `rossiya_snils_is_valid(x)` is true exactly when `rossiya_snils_validate(x)` is `ROSSIYA_SNILS_OK`.
- `rossiya_snils_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `rossiya_snils_parse(x, &v)` returns what `rossiya_snils_validate(x)` returns; on `ROSSIYA_SNILS_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `rossiya_snils_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ROSSIYA_SNILS_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ROSSIYA_SNILS_LENGTH` | `the wrong number of characters` | yes |
| `ROSSIYA_SNILS_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `ROSSIYA_SNILS_DATE` | `an embedded date that is not a real calendar date` | no |
| `ROSSIYA_SNILS_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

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
2. the code in `src/rossiya_snils.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))
- Lily Design System `rossiya-snils-input` and `rossiya-snils-view` component documentation.
