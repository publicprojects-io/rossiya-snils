# ==== rossiya-snils
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    total = _weighted_sum(_digits_of(s), [9, 8, 7, 6, 5, 4, 3, 2, 1])
    # The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    # modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    # or 101 both end up as 00 through this rule.
    if total < 100:
        check = total
    elif total % 101 == 100:
        check = 0
    else:
        check = total % 101
    # Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    return None if check == _number(s[9:]) else ErrorKind.CHECKSUM
# TESTS
def test_checks_hundred_and_hundred_one_thresholds() -> None:
    expect("112-233-445 95", None)
    expect("22222207800", None)
    expect("22222207900", None)
    expect("99999999093", None)
    expect("22222207801", ErrorKind.CHECKSUM)
