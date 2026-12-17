// ==== rossiya-snils
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly eleven (else Length).
    E r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != E_OK) {
        return r;
    }
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    uint32_t d[11];
    digits_of(s, n, d);
    uint32_t sum = weighted_sum(d, 11, (const uint32_t[]){9, 8, 7, 6, 5, 4, 3, 2, 1}, 9);
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    uint32_t check;
    if (sum < 100) {
        check = sum;
    } else if (sum % 101 == 100) {
        check = 0;
    } else {
        check = sum % 101;
    }
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    return (uint64_t)check == number(s + 9, n - 9) ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_hundred_and_hundred_one_thresholds(void) {
    expect("112-233-445 95", E_OK);
    expect("22222207800", E_OK);
    expect("22222207900", E_OK);
    expect("99999999093", E_OK);
    expect("22222207801", E_CHECKSUM);
}
