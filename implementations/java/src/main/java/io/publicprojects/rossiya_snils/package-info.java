/**
 * Validate the Individual Insurance Account Number (SNILS) of Russia (СНИЛС (Strakhovoy Nomer Individualnogo Litsevogo Scheta)).
 *
 * <p>Eleven digits, displayed as NNN-NNN-NNN CC. The first nine digits are an account number; the last
 * two form a Modulus-101 check value computed as a weighted sum of the first nine digits (each
 * multiplied by its position from 9 down to 1), with sums of 100 or 101 both mapping to a check
 * value of 00.
 *
 * <p>Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself under
 * 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code rossiya-snils}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.rossiya_snils;
