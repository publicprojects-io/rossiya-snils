// ==== rossiya-snils
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    checkDigits(s, 11)?.let { return it }
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    val sum = weightedSum(digitsOf(s), intArrayOf(9, 8, 7, 6, 5, 4, 3, 2, 1))
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    val check = when {
        sum < 100 -> sum
        sum % 101 == 100 -> 0
        else -> sum % 101
    }
    // Positions 10-11 read as a two-digit number must match; otherwise CHECKSUM.
    return if (check.toLong() == number(s.substring(9))) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksHundredAndHundredOneThresholds() {
    expect("112-233-445 95", null)
    expect("22222207800", null)
    expect("22222207900", null)
    expect("99999999093", null)
    expect("22222207801", ErrorKind.CHECKSUM)
}
