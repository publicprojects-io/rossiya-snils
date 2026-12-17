// ==== rossiya-snils
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
	sum := weightedSum(digitsOf(s), []int{9, 8, 7, 6, 5, 4, 3, 2, 1})
	// The two-digit check: the sum itself when it fits in two digits; otherwise the sum
	// modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
	// or 101 both end up as 00 through this rule.
	var check int
	switch {
	case sum < 100:
		check = sum
	case sum%101 == 100:
		check = 0
	default:
		check = sum % 101
	}
	// Positions 10-11 read as a two-digit number must match; otherwise Checksum.
	if check == int(number(s[9:])) {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksHundredAndHundredOneThresholds(t *testing.T) {
	expect(t, "112-233-445 95", none)
	expect(t, "22222207800", none)
	expect(t, "22222207900", none)
	expect(t, "99999999093", none)
	expect(t, "22222207801", Checksum)
}
