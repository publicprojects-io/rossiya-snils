// ==== rossiya-snils
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly eleven (else Length).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    const sum = weightedSum(digitsOf(s), [9, 8, 7, 6, 5, 4, 3, 2, 1]);
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    let check: number;
    if (sum < 100) check = sum;
    else if (sum % 101 === 100) check = 0;
    else check = sum % 101;
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    return check === number(s.slice(9)) ? null : "Checksum";
}
// TESTS
test("checks hundred and hundred one thresholds", () => {
    expect(validate("112-233-445 95")).toEqual({ valid: true });
    expect(validate("22222207800")).toEqual({ valid: true });
    expect(validate("22222207900")).toEqual({ valid: true });
    expect(validate("99999999093")).toEqual({ valid: true });
    expect(validate("22222207801")).toEqual({ valid: false, error: "Checksum" });
});
