import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/core/money/amount_entry.dart';

CalcExpression _type(List<Object> keys) {
  var e = const CalcExpression.empty();
  for (final key in keys) {
    e = switch (key) {
      final CalcOp op => e.withOperator(op),
      '=' => e.equals(),
      '<' => e.backspace(),
      final String digits => e.appendDigits(digits),
      _ => e,
    };
  }
  return e;
}

void main() {
  test('tambah digit; nol di depan diabaikan; batas 14 digit', () {
    expect(amountAppend(0, '0'), 0);
    expect(amountAppend(0, '000'), 0);
    expect(amountAppend(25, '000'), 25000);
    expect(amountAppend(maxAmountUnits, '1'), maxAmountUnits);
    expect(amountAppend(9999999999999, '9'), maxAmountUnits);
    expect(amountBackspace(25000), 2500);
    expect(amountBackspace(0), 0);
  });

  test('tanpa operator = angka biasa', () {
    final e = _type(['2', '5', '000']);
    expect(e.evaluate(), 25000);
    expect(e.hasOperators, isFalse);
    expect(const CalcExpression.empty().isEmpty, isTrue);
  });

  test('kali & bagi dulu, lalu tambah & kurang', () {
    final e = _type([
      '25',
      '000',
      CalcOp.add,
      '12',
      '500',
      CalcOp.multiply,
      '2',
    ]);
    expect(e.evaluate(), 50000);
    expect(e.display(), '25.000 + 12.500 \u00d7 2');
    expect(
      _type(['100', CalcOp.subtract, '30', CalcOp.divide, '3']).evaluate(),
      90,
    );
  });

  test('bagi dibulatkan ke rupiah terdekat; bagi nol tidak bisa dihitung', () {
    expect(_type(['10', CalcOp.divide, '3']).evaluate(), 3);
    expect(_type(['20', CalcOp.divide, '3']).evaluate(), 7);
    expect(_type(['5', CalcOp.divide, '0']).evaluate(), isNull);
  });

  test('operator di ujung diabaikan & bisa diganti', () {
    final e = _type(['5', '000', CalcOp.add, CalcOp.multiply]);
    expect(e.ops, [CalcOp.multiply]);
    expect(e.evaluate(), 5000);
    expect(e.display(), '5.000 \u00d7');
  });

  test('= mengganti hitungan dengan hasilnya; hasil minus tetap hitungan', () {
    expect(_type(['8', CalcOp.add, '2', '=']).numbers, [10]);
    final negative = _type(['5', CalcOp.subtract, '8']);
    expect(negative.evaluate(), -3);
    expect(negative.equals(), negative);
  });

  test('hapus: digit, lalu operator, lalu angka sebelumnya', () {
    var e = _type(['12', CalcOp.add, '34']);
    e = e.backspace();
    expect(e.display(), '12 + 3');
    e = e.backspace();
    expect(e.display(), '12 +');
    e = e.backspace();
    expect(e.display(), '12');
    expect(e.hasOperators, isFalse);
  });

  test('hasil terlalu besar tidak bisa dihitung', () {
    expect(_type(['99999999', CalcOp.multiply, '99999999']).evaluate(), isNull);
  });

  test('isi awal form ubah: satu angka, bisa langsung diketik lanjut', () {
    final start = CalcExpression.ofUnits(25000);
    expect(start.evaluate(), 25000);
    expect(start.hasOperators, isFalse);
    expect(start.withOperator(CalcOp.add).appendDigits('5').evaluate(), 25005);
    expect(CalcExpression.ofUnits(-3).evaluate(), 0);
  });
}
