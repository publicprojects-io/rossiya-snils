package io.publicprojects.rossiya_snils

import io.publicprojects.rossiya_snils.RossiyaSnils.Companion.compact
import io.publicprojects.rossiya_snils.RossiyaSnils.Companion.isValid
import io.publicprojects.rossiya_snils.RossiyaSnils.Companion.parse
import io.publicprojects.rossiya_snils.RossiyaSnils.Companion.parseOrNull
import io.publicprojects.rossiya_snils.RossiyaSnils.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class RossiyaSnilsTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "112-233-445 95" to null,
            "11223344595" to null,
            "112-233-445 96" to ErrorKind.CHECKSUM,
            "112-233-445 9" to ErrorKind.LENGTH,
            "112-233-445 9x" to ErrorKind.CHARACTERS,
            "22222207800" to null,
            "22222207900" to null,
            "99999999093" to null,
            "22222207801" to ErrorKind.CHECKSUM,
            "\u00a712-233-445 95" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("112-233-445 95", null)
        assertTrue(isValid("112-233-445 95"))
        val id = parse("112-233-445 95")
        assertEquals(compact("112-233-445 95"), id.value)
        assertEquals("11223344595", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("112-233-445 95"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("112-233-445 95")).hashCode())
        assertEquals(0, id.compareTo(parse("112-233-445 95")))
    }

    @Test
    fun workedExamples() {
        for ((value, expected) in worked) {
            expect(value, expected)
            assertEquals(expected == null, isValid(value), value)
            if (expected == null) {
                assertEquals(compact(value), parse(value).value, value)
            } else {
                val thrown = assertFailsWith<IdentifierException>(value) { parse(value) }
                assertEquals(expected, thrown.kind, value)
                assertNull(parseOrNull(value), value)
            }
        }
    }

    @Test
    fun compactIsIdempotent() {
        for ((value, expected) in worked) {
            val once = compact(value)
            assertEquals(once, compact(once), value)
            expect(once, expected)
        }
    }

    @Test
    fun validationIsTotal() {
        val chars = "112-233-445 95".codePoints().toArray().map { String(Character.toChars(it)) }
        for (i in chars.indices) {
            for (replacement in listOf("\u00e9", "\u20ac", "\ud835\udfd8", "\u0000", "a", "Z", "-", " ")) {
                val value = chars.toMutableList().also { it[i] = replacement }.joinToString("")
                validate(value)
                compact(value)
            }
        }
        for (i in 0 until chars.size - 1) {
            for (replacement in listOf("\u00e9", "\u00df", "\u00d1", "\ud835\udfd8")) {
                val value = chars.subList(0, i).joinToString("") + replacement +
                    chars.subList(i + 2, chars.size).joinToString("")
                validate(value)
            }
        }
        for (n in 0 until 40) {
            for (c in listOf("0", "9", "A", "\u00e9", "\u20ac", "\u00a7")) {
                validate(c.repeat(n))
            }
        }
    }

    @Test
    fun errorsNameTheRuleAndNeverEchoTheInput() {
        expect("\u00a712-233-445 95", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a712-233-445 95") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertEquals(ErrorKind.CHARACTERS.description, thrown.message)
        assertFalse(assertNotNull(thrown.message).contains("\u00a7"))
        assertEquals("the check digit or check letter does not match", ErrorKind.CHECKSUM.description)
        assertEquals(
            listOf(ErrorKind.CHARACTERS, ErrorKind.LENGTH, ErrorKind.CHECKSUM, ErrorKind.DATE, ErrorKind.STRUCTURE),
            ErrorKind.entries.toList(),
        )
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    @Test
    fun checksHundredAndHundredOneThresholds() {
        expect("112-233-445 95", null)
        expect("22222207800", null)
        expect("22222207900", null)
        expect("99999999093", null)
        expect("22222207801", ErrorKind.CHECKSUM)
    }
}
