defmodule PublicProjects.RossiyaSnils do
  @moduledoc ~S"""
  Validates the Individual Insurance Account Number (SNILS) of Russia (СНИЛС (Strakhovoy Nomer
  Individualnogo Litsevogo Scheta)).

  Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the
  last two form a Modulus-101 check value computed as a weighted sum of the first nine digits
  (each multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a
  check value of 00.

  Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under
  100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.RossiyaSnils.validate("112-233-445 95")
      :ok
      iex> PublicProjects.RossiyaSnils.validate("§12-233-445 95")
      {:error, :characters}
      iex> PublicProjects.RossiyaSnils.compact("112-233-445 95")
      "11223344595"

  This module is the Elixir twin of the Rust crate `rossiya-snils`: same rules, same error kinds,
  same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Individual Insurance Account Number (SNILS) (Russia) that has passed `validate/1`, held in its
  compact form. Make one with `parse/1` or `parse!/1`; two spellings of one identifier give equal
  structs.
  """
  @type t :: %__MODULE__{value: String.t()}

  @typedoc """
  Why an identifier failed validation: which rule it broke. The kinds are the same in every
  identifier package of this family, and match the Rust crates' `Error` variants:

  * `:characters`: Characters that cannot appear in this identifier. For this identifier: a
    character outside the identifier's alphabet, such as a letter where only digits belong, a
    lower-case letter, or a symbol.
  * `:length`: The wrong number of characters. For this identifier: too few or too many characters
    once separators are removed.
  * `:checksum`: The check digit or check letter does not match. For this identifier: the check
    digit or check letter does not match the rest of the number, which usually means a typing
    mistake.
  * `:date`: An embedded date of birth that is not a real calendar date. Never reported by this
    identifier; it exists so that every identifier package has the same error kinds.
  * `:structure`: Another structural rule of the scheme (an unassigned prefix, a reserved block,
    an impossible serial). Never reported by this identifier; it exists so that every identifier
    package has the same error kinds.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.RossiyaSnils.parse!/1` when a value fails validation. The `:kind`
    field is the rule broken; the message is `PublicProjects.RossiyaSnils.describe(kind)` and
    never contains any part of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.RossiyaSnils.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}), do: PublicProjects.RossiyaSnils.describe(kind)
  end

  @doc ~S"""
  Validates a Individual Insurance Account Number (SNILS) (Russia). The value is first reduced to
  its compact form; the rules then run in order and the first one broken is returned as `{:error,
  kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is not proof
  that the identifier was issued.

  ## Examples

      iex> PublicProjects.RossiyaSnils.validate("112-233-445 95")
      :ok
      iex> PublicProjects.RossiyaSnils.validate("§12-233-445 95")
      {:error, :characters}
  """
  @spec validate(String.t()) :: :ok | {:error, kind()}
  def validate(value) when is_binary(value) do
    # Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(compact_unchecked(value))
  end

  @doc ~S"""
  Returns `true` when `validate/1` accepts the identifier.

  ## Examples

      iex> PublicProjects.RossiyaSnils.valid?("112-233-445 95")
      true
      iex> PublicProjects.RossiyaSnils.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier with its separators (space, dot,
  dash, slash) removed; nothing else is touched. It never fails: validation, not normalization,
  decides whether a value is acceptable. Applying it twice gives the same result as applying it
  once.

  ## Examples

      iex> PublicProjects.RossiyaSnils.compact("112-233-445 95")
      "11223344595"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.RossiyaSnils.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.RossiyaSnils` struct.

  ## Examples

      iex> PublicProjects.RossiyaSnils.parse("112-233-445 95")
      {:ok, %PublicProjects.RossiyaSnils{value: "11223344595"}}
      iex> PublicProjects.RossiyaSnils.parse("§12-233-445 95")
      {:error, :characters}
  """
  @spec parse(String.t()) :: {:ok, t()} | {:error, kind()}
  def parse(value) when is_binary(value) do
    case validate(value) do
      :ok -> {:ok, %__MODULE__{value: compact_unchecked(value)}}
      {:error, kind} -> {:error, kind}
    end
  end

  @doc ~S"""
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.RossiyaSnils.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.RossiyaSnils.parse!("112-233-445 95"))
      "11223344595"
      iex> PublicProjects.RossiyaSnils.parse!("§12-233-445 95")
      ** (PublicProjects.RossiyaSnils.Error) characters that cannot appear in this identifier
  """
  @spec parse!(String.t()) :: t()
  def parse!(value) when is_binary(value) do
    case parse(value) do
      {:ok, id} -> id
      {:error, kind} -> raise Error, kind: kind
    end
  end

  defimpl String.Chars do
    def to_string(%{value: value}), do: value
  end

  # -------------------------------------------------------------------------------------------
  # The validator. It receives the compact form and applies the scheme's rules in order,
  # returning the first rule broken as {:error, kind}, or :ok when every rule passes. It
  # returns exactly what the Rust crate's validator returns for the same input.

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

  # Removes separators; see compact/1.
  defp compact_unchecked(value) do
    strip_separators(value)
  end

  # -------------------------------------------------------------------------------------------
  # Private helpers. Each identifier package carries its own copy of the helpers it uses, so
  # the packages share no code and have no dependencies.

  # The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
  # The separators are ASCII, so working on bytes leaves every multi-byte character intact.
  defp strip_separators(value) do
    for <<b <- value>>, b not in [?\s, ?., ?-, ?/], into: "", do: <<b>>
  end

  # True when `s` is non-empty and every byte is an ASCII digit.
  defp is_digits(s) do
    s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9))
  end

  # Every byte a digit (else :characters), and one of the allowed lengths (else :length).
  defp check_digits(s, lengths) do
    cond do
      not is_digits(s) -> {:error, :characters}
      byte_size(s) not in lengths -> {:error, :length}
      true -> :ok
    end
  end

  # The value of each byte of an all-digit string, as a list.
  defp digits_of(s) do
    for <<b <- s>>, do: rem(b + 208, 256)
  end

  # The decimal value of an all-digit string; long input saturates at 2^64 - 1, as Rust's u64.
  defp number(s) do
    for <<b <- s>>, reduce: 0 do
      n -> min(n * 10 + rem(b + 208, 256), 18_446_744_073_709_551_615)
    end
  end

  # The sum of each digit times its weight, over as many digits as there are weights.
  defp weighted_sum(digits, weights) do
    digits |> Enum.zip(weights) |> Enum.map(fn {d, w} -> d * w end) |> Enum.sum()
  end
end
