/// Format nominal rupiah (keputusan Fillian 27 Des): **format Indonesia di
/// kedua bahasa app** — `Rp25.000`, ringkas `Rp25rb` / `Rp1,5jt` (hanya grafik &
/// chip). Tanda minus memakai `−` (U+2212), bukan tanda hubung.
///
/// Masukan = **satuan terkecil** (D-05): IDR berekspoen 2 (ISO 4217), jadi
/// `2500000` = Rp25.000. Ditampilkan tanpa desimal (dibulatkan ke rupiah).
/// Mata uang lain (dompet non-IDR) menyusul bersama `Money` di Tahap 2b.
library;

/// Tanda minus tipografis.
const String minusSign = '\u2212';

/// Satuan terkecil per 1 rupiah (D-05).
const int idrMinorPerUnit = 100;

/// Satuan terkecil → rupiah bulat (setengah dibulatkan menjauhi nol).
int minorToRupiah(int minor) {
  final rupiah = (minor.abs() + idrMinorPerUnit ~/ 2) ~/ idrMinorPerUnit;
  return minor < 0 ? -rupiah : rupiah;
}

/// `Rp25.000`; negatif `−Rp25.000`; [withPlus] menambah `+` untuk positif.
String formatRupiah(int minor, {bool withPlus = false}) {
  final rupiah = minorToRupiah(minor);
  final sign = _sign(rupiah, withPlus: withPlus);
  return '${sign}Rp${_groupThousands(rupiah.abs())}';
}

/// Ringkas: `Rp950`, `Rp25rb`, `Rp1,5jt`, `Rp2M` (miliar), `Rp1,2T` (triliun).
/// Satu angka di belakang koma, `,0` dihapus.
///
/// [withSymbol] `false` = tanpa "Rp" (`125rb`, `1,2jt`) — kotak tanggal tab
/// Kalender yang sempit (keputusan Fillian 29 Des).
String formatRupiahCompact(
  int minor, {
  bool withPlus = false,
  bool withSymbol = true,
}) {
  final rupiah = minorToRupiah(minor);
  final sign = _sign(rupiah, withPlus: withPlus);
  final symbol = withSymbol ? 'Rp' : '';
  final value = rupiah.abs();
  if (value < 1000) return '$sign$symbol$value';

  const units = [(1000000000000, 'T'), (1000000000, 'M'), (1000000, 'jt')];
  var divisor = 1000;
  var suffix = 'rb';
  for (final (unit, label) in units) {
    if (value >= unit) {
      divisor = unit;
      suffix = label;
      break;
    }
  }

  // Dibulatkan ke 1 desimal dalam satuan persepuluhan agar tanpa galat double.
  var tenths = (value * 10 / divisor).round();
  // 999.950 → "1.000rb" terlihat aneh: naikkan ke satuan berikutnya.
  if (tenths >= 10000 && suffix != 'T') {
    final next = switch (suffix) {
      'rb' => (1000000, 'jt'),
      'jt' => (1000000000, 'M'),
      _ => (1000000000000, 'T'),
    };
    divisor = next.$1;
    suffix = next.$2;
    tenths = (value * 10 / divisor).round();
  }

  final whole = tenths ~/ 10;
  final decimal = tenths % 10;
  final number = decimal == 0
      ? _groupThousands(whole)
      : '${_groupThousands(whole)},$decimal';
  return '$sign$symbol$number$suffix';
}

String _sign(int amount, {required bool withPlus}) {
  if (amount < 0) return minusSign;
  if (withPlus && amount > 0) return '+';
  return '';
}

String _groupThousands(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
