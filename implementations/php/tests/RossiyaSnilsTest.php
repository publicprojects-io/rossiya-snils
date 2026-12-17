<?php

declare(strict_types=1);

namespace PublicProjects\RossiyaSnils\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\RossiyaSnils\ErrorKind;
use PublicProjects\RossiyaSnils\IdentifierException;
use PublicProjects\RossiyaSnils\RossiyaSnils;

final class RossiyaSnilsTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['112-233-445 95', null],
            ['11223344595', null],
            ['112-233-445 96', ErrorKind::Checksum],
            ['112-233-445 9', ErrorKind::Length],
            ['112-233-445 9x', ErrorKind::Characters],
            ['22222207800', null],
            ['22222207900', null],
            ['99999999093', null],
            ['22222207801', ErrorKind::Checksum],
            ['§12-233-445 95', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, RossiyaSnils::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('112-233-445 95', null);
        self::assertTrue(RossiyaSnils::isValid('112-233-445 95'));
        $id = RossiyaSnils::parse('112-233-445 95');
        self::assertSame(RossiyaSnils::compact('112-233-445 95'), $id->value());
        self::assertSame('11223344595', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = RossiyaSnils::tryParse('112-233-445 95');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(RossiyaSnils::parse(RossiyaSnils::compact('112-233-445 95'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"11223344595"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, RossiyaSnils::isValid($value));
        if ($expected === null) {
            self::assertSame(RossiyaSnils::compact($value), RossiyaSnils::parse($value)->value());
        } else {
            try {
                RossiyaSnils::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(RossiyaSnils::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = RossiyaSnils::compact($value);
        self::assertSame($once, RossiyaSnils::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '112-233-445 95', -1, PREG_SPLIT_NO_EMPTY);
        self::assertIsArray($chars);
        $n = count($chars);
        $values = [];
        for ($i = 0; $i < $n; $i++) {
            foreach (['é', '€', '𝟘', "\0", 'a', 'Z', '-', ' '] as $replacement) {
                $copy = $chars;
                $copy[$i] = $replacement;
                $values[] = implode('', $copy);
            }
        }
        for ($i = 0; $i + 1 < $n; $i++) {
            foreach (['é', 'ß', 'Ñ', '𝟘'] as $replacement) {
                $values[] = implode('', array_slice($chars, 0, $i)) . $replacement . implode('', array_slice($chars, $i + 2));
            }
        }
        for ($k = 0; $k < 40; $k++) {
            foreach (['0', '9', 'A', 'é', '€', '§'] as $c) {
                $values[] = str_repeat($c, $k);
            }
        }
        // Invalid UTF-8 is a PHP string too.
        $values[] = "\xff\xfe";
        foreach ($values as $value) {
            $result = RossiyaSnils::validate($value);
            self::assertSame($result === null, RossiyaSnils::isValid($value));
            $once = RossiyaSnils::compact($value);
            self::assertSame($once, RossiyaSnils::compact($once));
            self::assertSame($result, RossiyaSnils::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§12-233-445 95', ErrorKind::Characters);
        try {
            RossiyaSnils::parse('§12-233-445 95');
            self::fail('parse accepted an invalid value');
        } catch (IdentifierException $e) {
            self::assertSame(ErrorKind::Characters, $e->kind());
            self::assertSame(ErrorKind::Characters->description(), $e->getMessage());
            self::assertStringNotContainsString('§', $e->getMessage());
        }
        self::assertSame('the check digit or check letter does not match', ErrorKind::Checksum->description());
        self::assertSame(
            [ErrorKind::Characters, ErrorKind::Length, ErrorKind::Checksum, ErrorKind::Date, ErrorKind::Structure],
            ErrorKind::cases(),
        );
        foreach (ErrorKind::cases() as $kind) {
            self::assertSame($kind->name, $kind->value);
        }
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    public function testChecksHundredAndHundredOneThresholds(): void
    {
        $this->expect('112-233-445 95', null);
        $this->expect('22222207800', null);
        $this->expect('22222207900', null);
        $this->expect('99999999093', null);
        $this->expect('22222207801', ErrorKind::Checksum);
    }
}
