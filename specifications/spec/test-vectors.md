---
title: "Test vectors: Individual Insurance Account Number (SNILS) (Russia)"
identifier: rossiya-snils
version: 0.1.1
status: accepted
---

# Test vectors: Individual Insurance Account Number (SNILS) (Russia)

Every row is a test that an implementation MUST pass ([REQ-30](requirements.md#req-30),
[REQ-31](requirements.md#req-31)). The same vectors are in
[test-vectors.json](../test-vectors.json). Each comes from the reference implementation's
documentation and tests and is checked against it. Inputs are shown in backticks;
"(empty string)" is the empty string, and `\|` stands for a vertical bar.

## Worked examples

`Expected` is `Ok` (valid) or the error kind `validate(input)` reports. `Compact form` is
`compact(input)`.

| ID | Input | Expected | Compact form |
|---|---|---|---|
| <a id="tv-1"></a>TV-1 | `112-233-445 95` | `Ok` | `11223344595` |
| <a id="tv-2"></a>TV-2 | `11223344595` | `Ok` | `11223344595` |
| <a id="tv-3"></a>TV-3 | `112-233-445 96` | `Checksum` | `11223344596` |
| <a id="tv-4"></a>TV-4 | `112-233-445 9` | `Length` | `1122334459` |
| <a id="tv-5"></a>TV-5 | `112-233-445 9x` | `Characters` | `1122334459x` |
| <a id="tv-6"></a>TV-6 | `22222207800` | `Ok` | `22222207800` |
| <a id="tv-7"></a>TV-7 | `22222207900` | `Ok` | `22222207900` |
| <a id="tv-8"></a>TV-8 | `99999999093` | `Ok` | `99999999093` |
| <a id="tv-9"></a>TV-9 | `22222207801` | `Checksum` | `22222207801` |
| <a id="tv-10"></a>TV-10 | `§12-233-445 95` | `Characters` | `§1223344595` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `112-233-445 95` | `11223344595` |
| <a id="cv-2"></a>CV-2 | `112-233-445 96` | `11223344596` |
| <a id="cv-3"></a>CV-3 | `112-233-445 9` | `1122334459` |
| <a id="cv-4"></a>CV-4 | `112-233-445 9x` | `1122334459x` |
