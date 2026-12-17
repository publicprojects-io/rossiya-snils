# ==== rossiya-snils
def validate_compact(s)
  # Only digits (else Characters), exactly eleven (else Length).
  shape = check_digits(s, 11)
  return shape if shape

  # Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
  sum = weighted_sum(digits_of(s), [9, 8, 7, 6, 5, 4, 3, 2, 1])
  # The two-digit check: the sum itself when it fits in two digits; otherwise the sum
  # modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
  # or 101 both end up as 00 through this rule.
  check =
    if sum < 100
      sum
    elsif sum % 101 == 100
      0
    else
      sum % 101
    end
  # Positions 10-11 read as a two-digit number must match; otherwise Checksum.
  check == number(s[9..]) ? nil : :checksum
end
# TESTS
def test_checks_hundred_and_hundred_one_thresholds
  assert_kind "112-233-445 95", nil
  assert_kind "22222207800", nil
  assert_kind "22222207900", nil
  assert_kind "99999999093", nil
  assert_kind "22222207801", :checksum
end
