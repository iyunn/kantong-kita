import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/core/money/amount_entry.dart';

void main() {
  test('tambah digit; nol di depan diabaikan', () {
    expect(amountAppend(0, '0'), 0);
    expect(amountAppend(0, '000'), 0);
    expect(amountAppend(0, '5'), 5);
    expect(amountAppend(25, '000'), 25000);
    expect(amountAppend(25, '0'), 250);
  });

  test('rb ×1.000, jt ×1.000.000; kosong tetap kosong', () {
    expect(amountMultiply(25, 1000), 25000);
    expect(amountMultiply(15, 1000000), 15000000);
    expect(amountMultiply(0, 1000), 0);
  });

  test('batas 14 digit (Rp10 triliun) tidak terlampaui', () {
    const max = 99999999999999; // 14 digit
    expect(amountAppend(max, '1'), max);
    expect(amountAppend(9999999999999, '9'), max);
    expect(amountMultiply(999999999, 1000000), 999999999);
    expect(amountMultiply(9999999, 1000000), 9999999000000);
  });

  test('hapus satu digit', () {
    expect(amountBackspace(25000), 2500);
    expect(amountBackspace(7), 0);
    expect(amountBackspace(0), 0);
  });
}
