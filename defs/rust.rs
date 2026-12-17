// ==== rossiya-snils
// EXAMPLE: "112-233-445 95"
/// Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself
/// under 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    let sum = weighted_sum(&digits_of(s), &[9, 8, 7, 6, 5, 4, 3, 2, 1]);
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    let check = if sum < 100 {
        sum
    } else if sum % 101 == 100 {
        0
    } else {
        sum % 101
    };
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    if u64::from(check) == number(&s[9..]) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_hundred_and_hundred_one_thresholds() {
    assert_eq!(validate("112-233-445 95"), Ok(()));
    assert_eq!(validate("22222207800"), Ok(()));
    assert_eq!(validate("22222207900"), Ok(()));
    assert_eq!(validate("99999999093"), Ok(()));
    assert_eq!(validate("22222207801"), Err(E::Checksum));
}
