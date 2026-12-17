---
title: "Format: Individual Insurance Account Number (SNILS) (Russia)"
identifier: rossiya-snils
version: 0.1.1
status: accepted
---

# Format: Individual Insurance Account Number (SNILS) (Russia)

## Written format

Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check value of 00.

## Rules in brief

Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).

The rules are defined exactly, and in order, in [algorithm.md](algorithm.md).

## Normalization

`compact(value)` returns the form that is validated and stored.

The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

Precisely: every space (U+0020), full stop `.`, hyphen-minus `-` and solidus `/` is removed, wherever it appears; every other character, including other whitespace, letters of any case and non-ASCII characters, is kept in order. See [`strip_separators`](algorithm.md#strip_separators).

`compact` is total (it returns for every string and never fails) and idempotent
(`compact(compact(x)) == compact(x)`). It decides nothing: whether the value is acceptable is
decided by `validate`, which reads `compact(value)`.

| Example | Input | `compact(input)` |
|---|---|---|
| [CV-1](test-vectors.md#cv-1) | `112-233-445 95` | `11223344595` |
| [CV-2](test-vectors.md#cv-2) | `112-233-445 96` | `11223344596` |
| [CV-3](test-vectors.md#cv-3) | `112-233-445 9` | `1122334459` |
| [CV-4](test-vectors.md#cv-4) | `112-233-445 9x` | `1122334459x` |

## Example

`112-233-445 95` is valid; its compact form is `11223344595`.
