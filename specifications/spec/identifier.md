---
title: "Identifier: Individual Insurance Account Number (SNILS) (Russia)"
identifier: rossiya-snils
version: 0.1.0
status: accepted
---

# Identifier: Individual Insurance Account Number (SNILS) (Russia)

| | |
|---|---|
| Country | Russia |
| Country (native) | Россия (Rossiya) |
| ISO 3166 code | `RU` |
| Identifier | Individual Insurance Account Number (SNILS) |
| Native name | СНИЛС (Strakhovoy Nomer Individualnogo Litsevogo Scheta) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

## Description

Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check value of 00.

## Where it is found

Printed on the SNILS card (green laminated card or, since 2019, a digital record) issued by the Pension Fund of Russia, and required for compulsory medical insurance (ОМС) enrolment, employment, and pension records.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [SNILS (Russia)](https://en.wikipedia.org/wiki/SNILS_(Russia))
- Lily Design System `rossiya-snils-input` and `rossiya-snils-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`rossiya-snils`](https://github.com/publicprojects-io/rossiya-snils/tree/main/implementations/rust).
