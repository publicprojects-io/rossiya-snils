// ==== rossiya-snils
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    var sum = WeightedSum(DigitsOf(s), [9, 8, 7, 6, 5, 4, 3, 2, 1]);
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    var check = sum < 100 ? sum : sum % 101 == 100 ? 0 : sum % 101;
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    return check == Number(s[9..]) ? null : E.Checksum;
}
// TESTS
/// <summary>Checks hundred and hundred one thresholds.</summary>
[Fact]
public void ChecksHundredAndHundredOneThresholds()
{
    Assert.Null(Id.Validate("112-233-445 95"));
    Assert.Null(Id.Validate("22222207800"));
    Assert.Null(Id.Validate("22222207900"));
    Assert.Null(Id.Validate("99999999093"));
    Assert.Equal(E.Checksum, Id.Validate("22222207801"));
}
