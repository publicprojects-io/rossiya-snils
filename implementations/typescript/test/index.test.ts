import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, RossiyaSnils, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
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

describe("@publicprojects/rossiya-snils-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("112-233-445 95")).toEqual({ valid: true });
        expect(isValid("112-233-445 95")).toBe(true);
        const id = RossiyaSnils.parse("112-233-445 95");
        expect(id.value).toBe(compact("112-233-445 95"));
        expect(id.value).toBe("11223344595");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(RossiyaSnils.tryParse("112-233-445 95")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(RossiyaSnils.parse(compact("112-233-445 95")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(RossiyaSnils.parse(value).value).toBe(compact(value));
        } else {
            expect(() => RossiyaSnils.parse(value)).toThrow(IdentifierError);
            try {
                RossiyaSnils.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(RossiyaSnils.tryParse(value)).toBeUndefined();
        }
    });

    test("compact is idempotent, and validating a value or its compact form agrees", () => {
        for (const [value] of WORKED) {
            const once = compact(value);
            expect(compact(once)).toBe(once);
            expect(validate(once)).toEqual(validate(value));
        }
    });

    test("validation is total: no string throws", () => {
        const example = [..."112-233-445 95"];
        for (let i = 0; i < example.length; i++) {
            for (const replacement of ["é", "€", "𝟘", "\u0000", "a", "Z", "-", " "]) {
                const chars = [...example];
                chars[i] = replacement;
                expect(() => validate(chars.join(""))).not.toThrow();
                expect(() => compact(chars.join(""))).not.toThrow();
            }
        }
        for (let i = 0; i + 1 < example.length; i++) {
            for (const replacement of ["é", "ß", "Ñ"]) {
                const chars = [...example];
                chars.splice(i, 2, replacement);
                expect(() => validate(chars.join(""))).not.toThrow();
            }
        }
        for (let n = 0; n < 40; n++) {
            for (const c of ["0", "9", "A", "é", "€", "§"]) {
                expect(() => validate(c.repeat(n))).not.toThrow();
            }
        }
        expect(() => validate("\ud800" + "112-233-445 95")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§12-233-445 95");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => RossiyaSnils.parse("§12-233-445 95")).toThrow(IdentifierError);
        try {
            RossiyaSnils.parse("§12-233-445 95");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(RossiyaSnils.tryParse("§12-233-445 95")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => RossiyaSnils.parse(undefined as unknown as string)).toThrow(/^RossiyaSnils\.parse:/);
        expect(() => RossiyaSnils.tryParse(undefined as unknown as string)).toThrow(/^RossiyaSnils\.tryParse:/);
    });
});

describe("@publicprojects/rossiya-snils-with-typescript: scheme-specific cases", () => {
    test("checks hundred and hundred one thresholds", () => {
        expect(validate("112-233-445 95")).toEqual({ valid: true });
        expect(validate("22222207800")).toEqual({ valid: true });
        expect(validate("22222207900")).toEqual({ valid: true });
        expect(validate("99999999093")).toEqual({ valid: true });
        expect(validate("22222207801")).toEqual({ valid: false, error: "Checksum" });
    });
});
