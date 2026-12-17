package io.publicprojects.rossiya_snils

/**
 * A Individual Insurance Account Number (SNILS) (Russia) that has passed validate, held in its
 * compact form; its companion object holds the functions that validate one.
 *
 * Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last
 * two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each
 * multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check
 * value of 00.
 *
 * Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under
 * 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `rossiya-snils`: same rules, same error kinds,
 * same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * RossiyaSnils.validate("112-233-445 95") // null
 * RossiyaSnils.parse("112-233-445 95").value // "11223344595"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class RossiyaSnils private constructor(val value: String) : Comparable<RossiyaSnils> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is RossiyaSnils && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: RossiyaSnils): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Individual Insurance Account Number (SNILS) (Russia). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
         * - [ErrorKind.CHECKSUM]: the check digit or check letter does not match the rest of the
         *   number, which usually means a typing mistake.
         *
         * @param value the identifier as typed or stored, with or without separators
         * @return null when every rule passes, otherwise the first rule broken. A passing value is
         *     well formed; it is not proof that the identifier was issued.
         */
        @JvmStatic
        fun validate(value: String): ErrorKind? =
            // Separators are removed first, then the identifier's own rules run on what remains.
            validateCompact(compactUnchecked(value))

        /**
         * True when [validate] accepts the identifier.
         *
         * @param value the identifier as typed or stored
         */
        @JvmStatic
        fun isValid(value: String): Boolean = validate(value) == null

        /**
         * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
         * touched.
         *
         * [validate] calls this first, and [RossiyaSnils] stores its result. It never fails on a
         * string: validation, not normalization, decides whether a value is acceptable. Applying it
         * twice gives the same result as applying it once.
         *
         * @param value the identifier as typed or stored
         * @return the compact form
         */
        @JvmStatic
        fun compact(value: String): String = compactUnchecked(value)

        /**
         * Validates the identifier and keeps its [compact] form.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier
         * @throws IdentifierException naming the first rule broken
         */
        @JvmStatic
        fun parse(value: String): RossiyaSnils {
            validate(value)?.let { throw IdentifierException(it) }
            return RossiyaSnils(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): RossiyaSnils? = if (isValid(value)) RossiyaSnils(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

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

        /** Separators removed; see [compact]. */
        private fun compactUnchecked(value: String): String = stripSeparators(value)
    }
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies beyond the Kotlin standard library.

/** The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched. */
private fun stripSeparators(value: String): String =
    value.filter { it != ' ' && it != '.' && it != '-' && it != '/' }

/** True when [s] is non-empty and every character is an ASCII digit. */
private fun isDigits(s: String): Boolean = s.isNotEmpty() && s.all { it in '0'..'9' }

/**
 * Every character a digit (else [ErrorKind.CHARACTERS]), and one of the allowed [lengths] (else
 * [ErrorKind.LENGTH]); null when both hold.
 */
private fun checkDigits(s: String, vararg lengths: Int): ErrorKind? = when {
    !isDigits(s) -> ErrorKind.CHARACTERS
    s.length in lengths -> null
    else -> ErrorKind.LENGTH
}

/** The value of each character of an all-digit string. */
private fun digitsOf(s: String): IntArray = IntArray(s.length) { s[it] - '0' }

/** The decimal value of an all-digit string; a value too large for a Long saturates. */
private fun number(s: String): Long {
    var n = 0L
    for (c in s) {
        val d = (c.code - '0'.code) and 0xFFFF
        n = if (n > (Long.MAX_VALUE - d) / 10) Long.MAX_VALUE else n * 10 + d
    }
    return n
}

/** The sum of each digit times its weight, over as many digits as both lists have. */
private fun weightedSum(digits: IntArray, weights: IntArray): Int {
    var sum = 0
    for (i in 0 until minOf(digits.size, weights.size)) {
        sum += digits[i] * weights[i]
    }
    return sum
}
