import 'package:kantong_kita/core/money/money_format.dart';

/// Batas nominal yang diterima: Rp10 triliun. Di bawah batas aman bilangan
/// bulat JavaScript (Flutter Web) dalam satuan terkecil.
const int maxInputRupiah = 10000000000000;

const _suffixes = <String, int>{
  'rb': 1000,
  'ribu': 1000,
  'k': 1000,
  'jt': 1000000,
  'juta': 1000000,
  'm': 1000000000,
  'miliar': 1000000000,
};

final _pattern = RegExp(r'^(\d{1,3}(?:\.\d{3})+|\d+)(?:,(\d+))?\s*([a-z]*)$');

/// Membaca nominal ketikan user (format Indonesia) → satuan terkecil (D-05),
/// atau `null` bila tidak valid. Contoh: `25000`, `25.000`, `Rp25.000`,
/// `25rb`, `1,5jt`, `2 juta`, `12.500,50`. Negatif, nol, & lebih dari
/// [maxInputRupiah] ditolak (tanda transaksi ditentukan jenisnya, bukan ketikan).
int? parseRupiahInput(String input) {
  var text = input.trim().toLowerCase().replaceAll(' ', '');
  if (text.startsWith('rp')) text = text.substring(2);
  final match = _pattern.firstMatch(text);
  if (match == null) return null;

  final whole = int.parse(match.group(1)!.replaceAll('.', ''));
  final fraction = match.group(2) ?? '';
  final suffix = match.group(3)!;

  final multiplier = suffix.isEmpty ? 1 : _suffixes[suffix];
  if (multiplier == null) return null;

  // Tanpa satuan: desimal = sen (maks. 2 digit). Dengan satuan: desimal
  // dari satuan itu (1,5jt) dan hasilnya harus rupiah bulat.
  final minorPerRupiahUnit = multiplier * idrMinorPerUnit;
  if (fraction.length > 9) return null;
  var scale = 1;
  for (var i = 0; i < fraction.length; i++) {
    scale *= 10;
  }
  final fractionValue = fraction.isEmpty ? 0 : int.parse(fraction);
  if ((fractionValue * minorPerRupiahUnit) % scale != 0) return null;

  final minor =
      whole * minorPerRupiahUnit + fractionValue * minorPerRupiahUnit ~/ scale;
  if (suffix.isNotEmpty && minor % idrMinorPerUnit != 0) return null;
  if (minor <= 0 || minor > maxInputRupiah * idrMinorPerUnit) return null;
  return minor;
}
