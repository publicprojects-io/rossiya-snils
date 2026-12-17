// ==== rossiya-snils
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly eleven (else Length).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    const long long sum = weighted_sum(digits_of(s), {9, 8, 7, 6, 5, 4, 3, 2, 1});
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    long long check = 0;
    if (sum < 100) {
        check = sum;
    } else if (sum % 101 == 100) {
        check = 0;
    } else {
        check = sum % 101;
    }
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    if (check == number(s.substr(9))) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_hundred_and_hundred_one_thresholds() {
    expect("112-233-445 95", std::nullopt);
    expect("22222207800", std::nullopt);
    expect("22222207900", std::nullopt);
    expect("99999999093", std::nullopt);
    expect("22222207801", error_kind::checksum);
}
