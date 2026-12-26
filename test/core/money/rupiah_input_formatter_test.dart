import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/core/money/rupiah_input_formatter.dart';

TextEditingValue _type(String text, {int? cursor}) => TextEditingValue(
  text: text,
  selection: TextSelection.collapsed(offset: cursor ?? text.length),
);

TextEditingValue _format(String newText, {String old = '', int? cursor}) =>
    const RupiahInputFormatter().formatEditUpdate(
      _type(old),
      _type(newText, cursor: cursor),
    );

void main() {
  test('titik setiap 3 digit saat mengetik', () {
    expect(_format('2').text, '2');
    expect(_format('2800').text, '2.800');
    expect(_format('2800000').text, '2.800.000');
    expect(_format('2.800.0001', old: '2.800.000').text, '28.000.001');
  });

  test('hanya angka; nol di depan dibuang; kosong tetap kosong', () {
    expect(_format('12ab3').text, '123');
    expect(_format('007500').text, '7.500');
    expect(_format('0').text, '0');
    expect(_format('').text, '');
  });

  test('kursor di akhir saat mengetik di akhir', () {
    final value = _format('2800000');
    expect(value.selection.extentOffset, value.text.length);
  });

  test('kursor tetap di digit yang sama saat mengedit di tengah', () {
    // "2.8|00" lalu ketik 5 → "2.85|00" → diformat "28.5|00"
    final value = _format('2.8500', old: '2.800', cursor: 4);
    expect(value.text, '28.500');
    expect(value.selection.extentOffset, 4);
  });

  test('backspace di titik pemisah menghapus digit di kirinya', () {
    // "2.|800" + backspace → teks "2800", kursor 1 → digit "2" ikut terhapus
    final value = _format('2800', old: '2.800', cursor: 1);
    expect(value.text, '800');
    expect(value.selection.extentOffset, 0);

    // "12.|345" + backspace → "1.345"
    final middle = _format('12345', old: '12.345', cursor: 2);
    expect(middle.text, '1.345');
    expect(middle.selection.extentOffset, 2); // "1.|345"
  });

  test('lebih dari 14 digit ditolak (tetap nilai lama)', () {
    const old = '10.000.000.000.000';
    expect(_format('${old}0', old: old).text, old);
  });
}
