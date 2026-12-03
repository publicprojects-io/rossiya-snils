/**
 * @file rossiya_snils.h
 * @brief Validate the Individual Insurance Account Number (SNILS) of Russia (СНИЛС (Strakhovoy
 *     Nomer Individualnogo Litsevogo Scheta)).
 *
 * Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last
 * two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each
 * multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check
 * value of 00.
 *
 * Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under
 * 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - ROSSIYA_SNILS_CHARACTERS: a character outside the identifier's alphabet, such as a letter where
 *   only digits belong, a lower-case letter, or a symbol.
 * - ROSSIYA_SNILS_LENGTH: too few or too many characters once separators are removed.
 * - ROSSIYA_SNILS_CHECKSUM: the check digit or check letter does not match the rest of the number,
 *   which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate rossiya-snils: same rules, same error kinds, same
 * worked examples. The contract is in spec/index.md.
 */
#ifndef ROSSIYA_SNILS_H
#define ROSSIYA_SNILS_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: ROSSIYA_SNILS_OK, or why the identifier failed (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with rossiya_snils_describe(); the description never
 * contains any part of the input, so it is safe to log.
 */
typedef enum rossiya_snils_result {
    /** Every rule passes: the value is well formed. */
    ROSSIYA_SNILS_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    ROSSIYA_SNILS_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    ROSSIYA_SNILS_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    ROSSIYA_SNILS_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    ROSSIYA_SNILS_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    ROSSIYA_SNILS_STRUCTURE = 5,
} rossiya_snils_result;

/**
 * The size of rossiya_snils_value::compact: longer than the compact form of any valid value.
 */
#define ROSSIYA_SNILS_VALUE_CAPACITY 64

/**
 * A Individual Insurance Account Number (SNILS) (Russia) that has passed rossiya_snils_validate(),
 * held in its compact form. Make one with rossiya_snils_parse(); two spellings of one identifier
 * give equal compact strings (compare them with strcmp).
 */
typedef struct rossiya_snils_value {
    /** The compact form, NUL-terminated. */
    char compact[ROSSIYA_SNILS_VALUE_CAPACITY];
} rossiya_snils_value;

/**
 * Validates a Individual Insurance Account Number (SNILS) (Russia). The value is first reduced to
 * its compact form (see rossiya_snils_compact()); the rules then run in order and the first one
 * broken is returned. A passing value is well formed; it is not proof that the identifier was
 * issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              ROSSIYA_SNILS_CHARACTERS.
 * @return ROSSIYA_SNILS_OK when every rule passes, otherwise the kind of the first rule broken.
 */
rossiya_snils_result rossiya_snils_validate(const char *value);

/**
 * True when rossiya_snils_validate() returns ROSSIYA_SNILS_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool rossiya_snils_is_valid(const char *value);

/**
 * As rossiya_snils_validate(), for a string given by its bytes and length rather than
 * NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as ROSSIYA_SNILS_CHARACTERS.
 * @param length The number of bytes.
 */
rossiya_snils_result rossiya_snils_validate_n(const char *value, size_t length);

/**
 * True when rossiya_snils_validate_n() returns ROSSIYA_SNILS_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool rossiya_snils_is_valid_n(const char *value, size_t length);

/**
 * Writes the form that is validated and stored. The identifier with its separators (space, dot,
 * dash, slash) removed; nothing else is touched. It never fails: validation, not normalization,
 * decides whether a value is acceptable. Applying it twice gives the same result as applying it
 * once.
 *
 * It behaves like snprintf: it returns the length of the whole compact form (without the NUL)
 * and, when out_size is not zero, writes as much of it as fits in out_size - 1 bytes followed by
 * a NUL. The result was cut short exactly when the return value is out_size or more; a cut may
 * fall inside a multi-byte character. Nothing is written when out_size is zero.
 *
 * @param value    A NUL-terminated string; NULL compacts to the empty string.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t rossiya_snils_compact(const char *value, char *out, size_t out_size);

/**
 * As rossiya_snils_compact(), for a string given by its bytes and length rather than
 * NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t rossiya_snils_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as rossiya_snils_validate() does and, when it is valid, keeps its compact
 * form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as ROSSIYA_SNILS_CHARACTERS).
 * @param out   Receives the compact form when the result is ROSSIYA_SNILS_OK, and the empty string
 *              otherwise; NULL is rejected as ROSSIYA_SNILS_CHARACTERS.
 * @return The same result as rossiya_snils_validate().
 */
rossiya_snils_result rossiya_snils_parse(const char *value, rossiya_snils_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for ROSSIYA_SNILS_OK). It never contains any part of the input.
 *
 * @param result A rossiya_snils_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *rossiya_snils_describe(rossiya_snils_result result);

#ifdef __cplusplus
}
#endif

#endif /* ROSSIYA_SNILS_H */
