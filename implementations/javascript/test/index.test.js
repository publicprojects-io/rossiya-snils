import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, RossiyaSnils, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["112-233-445 95", { valid: true }],
    ["11223344595", { valid: true }],
    ["112-233-445 96", { valid: false, error: "Checksum" }],
    ["112-233-445 9", { valid: false, error: "Length" }],
    ["112-233-445 9x", { valid: false, error: "Characters" }],
    ["22222207800", { valid: true }],
    ["22222207900", { valid: true }],
    ["99999999093", { valid: true }],
    ["22222207801", { valid: false, error: "Checksum" }],
    ["§12-233-445 95", { valid: false, error: "Characters" }],
];

describe("@publicprojects/rossiya-snils-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("112-233-445 95"), { valid: true });
        assert.equal(isValid("112-233-445 95"), true);
        const id = RossiyaSnils.parse("112-233-445 95");
        assert.equal(id.value, compact("112-233-445 95"));
        assert.equal(id.value, "11223344595");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(RossiyaSnils.tryParse("112-233-445 95")?.equals(id), true);
        assert.equal(RossiyaSnils.parse(compact("112-233-445 95")).equals(id), true);
        assert.equal(id.equals(null), false);
        assert.equal(id.equals(undefined), false);
        assert.equal(id.equals(id.value), false);
        assert.equal(id.equals({}), false);
    });

    for (const [value, expected] of WORKED) {
        test(`worked example ${JSON.stringify(value)}`, () => {
            assert.deepEqual(validate(value), expected);
            assert.equal(isValid(value), expected.valid);
            if (expected.valid) {
                assert.equal(RossiyaSnils.parse(value).value, compact(value));
            } else {
                assert.throws(() => RossiyaSnils.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(RossiyaSnils.tryParse(value), undefined);
            }
        });
    }

    test("compact is idempotent, and validating a value or its compact form agrees", () => {
        for (const [value] of WORKED) {
            const once = compact(value);
            assert.equal(compact(once), once);
            assert.deepEqual(validate(once), validate(value));
        }
    });

    test("validation is total: no string throws", () => {
        const example = [..."112-233-445 95"];
        for (let i = 0; i < example.length; i++) {
            for (const replacement of ["é", "€", "𝟘", "\u0000", "a", "Z", "-", " "]) {
                const chars = [...example];
                chars[i] = replacement;
                assert.doesNotThrow(() => validate(chars.join("")));
                assert.doesNotThrow(() => compact(chars.join("")));
            }
        }
        for (let i = 0; i + 1 < example.length; i++) {
            for (const replacement of ["é", "ß", "Ñ", "𝟘"]) {
                const chars = [...example];
                chars.splice(i, 2, replacement);
                assert.doesNotThrow(() => validate(chars.join("")));
            }
        }
        for (let n = 0; n < 40; n++) {
            for (const c of ["0", "9", "A", "é", "€", "§"]) {
                assert.doesNotThrow(() => validate(c.repeat(n)));
            }
        }
        // A lone surrogate is a JavaScript string too.
        assert.doesNotThrow(() => validate("\ud800" + "112-233-445 95"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§12-233-445 95"), { valid: false, error: "Characters" });
        assert.throws(() => RossiyaSnils.parse("§12-233-445 95"), IdentifierError);
        try {
            RossiyaSnils.parse("§12-233-445 95");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(RossiyaSnils.tryParse("§12-233-445 95"), undefined);
        assert.equal(ERROR_MESSAGES.Checksum, "the check digit or check letter does not match");
        assert.equal(Object.isFrozen(ERROR_MESSAGES), true);
    });

    test("a value that is not a string is a programming error", () => {
        // @ts-expect-error: a number is not a string.
        assert.throws(() => validate(42), { name: "TypeError", message: /^validate:/ });
        // @ts-expect-error: a number is not a string.
        assert.throws(() => isValid(42), { name: "TypeError", message: /^isValid:/ });
        // @ts-expect-error: null is not a string.
        assert.throws(() => compact(null), { name: "TypeError", message: /^compact:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => RossiyaSnils.parse(undefined), { name: "TypeError", message: /^RossiyaSnils\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => RossiyaSnils.tryParse(undefined), { name: "TypeError", message: /^RossiyaSnils\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new RossiyaSnils(Symbol("RossiyaSnils"), "112-233-445 95"), TypeError);
    });
});

describe("@publicprojects/rossiya-snils-with-javascript: scheme-specific cases", () => {
    test("checks hundred and hundred one thresholds", () => {
        assert.deepEqual(validate("112-233-445 95"), { valid: true });
        assert.deepEqual(validate("22222207800"), { valid: true });
        assert.deepEqual(validate("22222207900"), { valid: true });
        assert.deepEqual(validate("99999999093"), { valid: true });
        assert.deepEqual(validate("22222207801"), { valid: false, error: "Checksum" });
    });
});
