## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 11, else report `Length`. This is `check_digits(s, [11])`.
2. **Check.** `sum = weighted_sum(digits_of(s), [9, 8, 7, 6, 5, 4, 3, 2, 1])` over the first
   nine digits. The expected check is `sum` when `sum < 100`; otherwise 0 when
   `sum mod 101 == 100`; otherwise `sum mod 101`. It must equal `number(s[9..11])`, else
   report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [11])                                      # Characters, Length
    sum = weighted_sum(digits_of(s), [9, 8, 7, 6, 5, 4, 3, 2, 1])
    if sum < 100:
        check = sum
    else if sum mod 101 == 100:
        check = 0
    else:
        check = sum mod 101
    if check != number(s[9..]):
        report Checksum                                        # Checksum
    accept
```

## Notes

- Sums of exactly 100 and 101 both give 00. The largest possible sum is 405.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
