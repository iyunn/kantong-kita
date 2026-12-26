import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/core/money/currency.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/money/money_parse.dart';

void main() {
  group('Currency', () {
    test('IDR: eksponen 2 (ISO 4217) → 100 satuan terkecil', () {
      expect(Currency.idr.exponent, 2);
      expect(Currency.idr.minorPerUnit, 100);
      expect(Currency.byCode('idr'), Currency.idr);
      expect(Currency.byCode('USD'), isNull);
    });
  });

  group('Money', () {
    test('dari satuan utama & aritmetika bulat', () {
      final a = Money.units(25000);
      expect(a.minor, 2500000);
      expect((a + Money.units(5000)).minor, 3000000);
      expect((a - Money.units(30000)).isNegative, isTrue);
      expect((-a).minor, -2500000);
      expect(a.times(3), Money.units(75000));
      expect(Money.zero.isZero, isTrue);
    });

    test('format IDR', () {
      expect(Money.units(25000).format(), 'Rp25.000');
      expect(Money.units(1500000).format(compact: true), 'Rp1,5jt');
      expect(Money.units(8500000).format(withPlus: true), '+Rp8.500.000');
    });

    test('perbandingan & kesetaraan', () {
      expect(Money.units(1) < Money.units(2), isTrue);
      expect(Money.units(2) >= Money.units(2), isTrue);
      expect(Money.units(2), const Money(200));
      expect(Money.units(2).hashCode, const Money(200).hashCode);
    });
  });

  group('parseRupiahInput', () {
    test('angka biasa & berpemisah titik', () {
      expect(parseRupiahInput('25000'), 2500000);
      expect(parseRupiahInput('25.000'), 2500000);
      expect(parseRupiahInput('Rp25.000'), 2500000);
      expect(parseRupiahInput(' rp 1.250.000 '), 125000000);
    });

    test('satuan rb / jt / juta / m', () {
      expect(parseRupiahInput('25rb'), 2500000);
      expect(parseRupiahInput('25 ribu'), 2500000);
      expect(parseRupiahInput('1,5jt'), 150000000);
      expect(parseRupiahInput('2 juta'), 200000000);
      expect(parseRupiahInput('1,25M'), 125000000000);
    });

    test('desimal koma = sen (maks. 2 digit)', () {
      expect(parseRupiahInput('12.500,50'), 1250050);
      expect(parseRupiahInput('25,5'), 2550);
      expect(parseRupiahInput('1,234'), isNull);
    });

    test('ditolak: kosong, nol, negatif, format salah, satuan asing', () {
      for (final bad in [
        '',
        '0',
        '-5000',
        '25.00',
        '1.5jt',
        'abc',
        '25 dolar',
        '1,0000001jt',
      ]) {
        expect(parseRupiahInput(bad), isNull, reason: bad);
      }
    });

    test('batas Rp10 triliun', () {
      expect(parseRupiahInput('10.000.000.000.000'), isNotNull);
      expect(parseRupiahInput('10.000.000.000.001'), isNull);
    });
  });
}
