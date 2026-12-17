# ==== rossiya-snils
defp validate_compact(s) do
  # Only digits (else Characters), exactly eleven (else Length).
  with :ok <- check_digits(s, [11]) do
    # Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    sum = weighted_sum(digits_of(s), [9, 8, 7, 6, 5, 4, 3, 2, 1])
    # The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    # modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    # or 101 both end up as 00 through this rule.
    check =
      cond do
        sum < 100 -> sum
        rem(sum, 101) == 100 -> 0
        true -> rem(sum, 101)
      end

    # Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    if check == number(binary_part(s, 9, 2)), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks hundred and hundred one thresholds" do
  expect("112-233-445 95", :ok)
  expect("22222207800", :ok)
  expect("22222207900", :ok)
  expect("99999999093", :ok)
  expect("22222207801", :checksum)
end
