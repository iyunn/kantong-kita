/// Logika ketikan [AmountPad] — nominal dalam **rupiah utuh** (bukan sen).
/// Batas 14 digit sama dengan `RupiahInputFormatter` (Rp10 triliun).
const int maxAmountDigits = 14;

/// Tambah digit di belakang (`25` + `0` = `250`). Melebihi batas → tidak
/// berubah. Nol di depan diabaikan.
int amountAppend(int units, String digits) {
  final next = '$units$digits'.replaceFirst(RegExp('^0+(?=.)'), '');
  if (next.length > maxAmountDigits) return units;
  return int.parse(next);
}

/// Kalikan (tombol `rb` ×1.000, `jt` ×1.000.000). Kosong tetap kosong;
/// melebihi batas → tidak berubah.
int amountMultiply(int units, int factor) {
  if (units == 0) return 0;
  final next = units * factor;
  if ('$next'.length > maxAmountDigits) return units;
  return next;
}

/// Hapus satu digit terakhir.
int amountBackspace(int units) => units ~/ 10;
