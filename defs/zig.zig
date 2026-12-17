// ==== rossiya-snils
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    var buf: [11]i64 = undefined;
    const sum = weightedSum(digitsOf(s, &buf), &.{ 9, 8, 7, 6, 5, 4, 3, 2, 1 });
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    const check = if (sum < 100)
        sum
    else if (@mod(sum, 101) == 100)
        0
    else
        @mod(sum, 101);
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    if (check == number(s[9..])) return null;
    return .checksum;
}
// TESTS
test "checks_hundred_and_hundred_one_thresholds" {
    try expect("112-233-445 95", null);
    try expect("22222207800", null);
    try expect("22222207900", null);
    try expect("99999999093", null);
    try expect("22222207801", .checksum);
}
