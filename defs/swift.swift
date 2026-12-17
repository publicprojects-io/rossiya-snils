// ==== rossiya-snils
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), exactly eleven (else Length).
    if let e = checkDigits(s, 11) {
        return e
    }
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    let sum = weightedSum(digitsOf(s), [9, 8, 7, 6, 5, 4, 3, 2, 1])
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    let check: Int
    if sum < 100 {
        check = sum
    } else if sum % 101 == 100 {
        check = 0
    } else {
        check = sum % 101
    }
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    return check == Int(number(s[9...])) ? nil : .checksum
}
// TESTS
func testChecksHundredAndHundredOneThresholds() {
    expect("112-233-445 95", nil)
    expect("22222207800", nil)
    expect("22222207900", nil)
    expect("99999999093", nil)
    expect("22222207801", .checksum)
}
