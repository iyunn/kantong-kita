import 'package:flutter/services.dart';

/// Memberi titik pemisah ribuan saat user mengetik nominal (permintaan Fillian
/// 27 Des): `2800000` → `2.800.000`. Hanya angka; nol di depan dibuang; maks.
/// 14 digit (Rp10 triliun — batas `parseRupiahInput`). Kursor tetap di posisi
/// digit yang sama, jadi mengedit di tengah angka tetap nyaman.
class RupiahInputFormatter extends TextInputFormatter {
  const RupiahInputFormatter();

  static const maxDigits = 14;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var raw = newValue.text;
    var cursor = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, raw.length).toInt()
        : raw.length;

    // Backspace tepat di titik pemisah: hapus digit di kirinya, supaya tombol
    // hapus tidak terasa "macet".
    final deletedOnlySeparator =
        raw.length < oldValue.text.length &&
        _digitsOnly(raw) == _digitsOnly(oldValue.text);
    if (deletedOnlySeparator) {
      final digitIndex = raw.substring(0, cursor).lastIndexOf(RegExp(r'\d'));
      if (digitIndex >= 0) {
        raw = raw.replaceRange(digitIndex, digitIndex + 1, '');
        cursor = digitIndex;
      }
    }

    // Jumlah digit di kanan kursor menentukan posisi kursor sesudah diformat.
    final digitsAfterCursor = _digitsOnly(raw.substring(cursor)).length;
    final digits = _digitsOnly(raw).replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (digits.length > maxDigits) return oldValue;

    final formatted = groupThousands(digits);
    var offset = formatted.length;
    var remaining = digitsAfterCursor;
    while (remaining > 0 && offset > 0) {
      offset--;
      if (formatted[offset] != '.') remaining--;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  static String _digitsOnly(String text) => text.replaceAll(RegExp(r'\D'), '');

  /// `2800000` → `2.800.000` (string digit tanpa tanda).
  static String groupThousands(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
