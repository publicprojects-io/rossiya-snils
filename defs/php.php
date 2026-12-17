// ==== rossiya-snils
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly eleven (else Length).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    $sum = self::weightedSum(self::digitsOf($s), [9, 8, 7, 6, 5, 4, 3, 2, 1]);
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    if ($sum < 100) {
        $check = $sum;
    } elseif ($sum % 101 === 100) {
        $check = 0;
    } else {
        $check = $sum % 101;
    }
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    return $check === self::number(substr($s, 9)) ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksHundredAndHundredOneThresholds(): void
{
    $this->expect('112-233-445 95', null);
    $this->expect('22222207800', null);
    $this->expect('22222207900', null);
    $this->expect('99999999093', null);
    $this->expect('22222207801', ErrorKind::Checksum);
}
