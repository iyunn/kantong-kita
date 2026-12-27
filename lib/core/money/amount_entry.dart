import 'package:material_ui/material_ui.dart' show immutable;

/// Logika ketikan [AmountPad] — nominal dalam **rupiah utuh** (bukan sen).
/// Batas 14 digit sama dengan `RupiahInputFormatter` (Rp10 triliun).
const int maxAmountDigits = 14;

/// Nilai terbesar yang bisa diketik / dihitung.
const int maxAmountUnits = 99999999999999;

/// Tambah digit di belakang (`25` + `0` = `250`). Melebihi batas → tidak
/// berubah. Nol di depan diabaikan.
int amountAppend(int units, String digits) {
  final next = '$units$digits'.replaceFirst(RegExp('^0+(?=.)'), '');
  if (next.length > maxAmountDigits) return units;
  return int.parse(next);
}

/// Hapus satu digit terakhir.
int amountBackspace(int units) => units ~/ 10;

/// Operator mode kalkulator (revisi Fillian 27 Des).
enum CalcOp {
  add('+'),
  subtract('\u2212'),
  multiply('\u00d7'),
  divide('\u00f7');

  const CalcOp(this.symbol);

  final String symbol;
}

/// Ketikan nominal, bisa berupa hitungan (`25.000 + 12.500 × 2`). Tanpa
/// operator = satu angka biasa. Kali & bagi dihitung dulu; bagi dibulatkan
/// ke rupiah terdekat. Tidak berubah (immutable) — setiap tombol menghasilkan
/// ekspresi baru.
@immutable
class CalcExpression {
  const CalcExpression._(this.numbers, this.ops);

  const CalcExpression.empty() : this._(const [0], const []);

  /// Satu angka (rupiah utuh, tidak minus) — isi awal form ubah (2d-2a-2).
  factory CalcExpression.ofUnits(int units) =>
      CalcExpression._([units < 0 ? 0 : units], const []);

  /// Angka-angka, rupiah utuh. `numbers.length == ops.length` berarti sedang
  /// menunggu angka sesudah operator terakhir.
  final List<int> numbers;
  final List<CalcOp> ops;

  bool get _awaitingNumber => numbers.length == ops.length;

  /// Ada operator (tampilkan baris hitungan).
  bool get hasOperators => ops.isNotEmpty;

  bool get isEmpty => ops.isEmpty && numbers.single == 0;

  CalcExpression appendDigits(String digits) {
    if (_awaitingNumber) {
      return CalcExpression._([...numbers, amountAppend(0, digits)], ops);
    }
    return CalcExpression._([
      ...numbers.sublist(0, numbers.length - 1),
      amountAppend(numbers.last, digits),
    ], ops);
  }

  CalcExpression withOperator(CalcOp op) {
    if (_awaitingNumber) {
      // Ganti operator terakhir.
      return CalcExpression._(numbers, [...ops.sublist(0, ops.length - 1), op]);
    }
    return CalcExpression._(numbers, [...ops, op]);
  }

  CalcExpression backspace() {
    if (_awaitingNumber) {
      return CalcExpression._(numbers, ops.sublist(0, ops.length - 1));
    }
    final last = numbers.last;
    // Angka sesudah operator tinggal satu digit → hapus angkanya, operator
    // tetap (`12 + 3` → `12 +`).
    if (last < 10 && ops.isNotEmpty) {
      return CalcExpression._(numbers.sublist(0, numbers.length - 1), ops);
    }
    return CalcExpression._([
      ...numbers.sublist(0, numbers.length - 1),
      amountBackspace(last),
    ], ops);
  }

  /// Hasil hitungan; `null` bila tidak bisa dihitung (bagi nol, terlalu besar).
  /// Operator di ujung diabaikan. Bisa minus (mis. `5.000 − 8.000`).
  int? evaluate() {
    final usedOps = _awaitingNumber ? ops.sublist(0, ops.length - 1) : ops;
    // Kali & bagi dulu, sisanya tambah & kurang.
    final terms = <int>[numbers.first];
    final addOps = <CalcOp>[];
    for (var i = 0; i < usedOps.length; i++) {
      final op = usedOps[i];
      final value = numbers[i + 1];
      switch (op) {
        case CalcOp.multiply:
          terms.last = terms.last * value;
        case CalcOp.divide:
          if (value == 0) return null;
          terms.last = _roundDiv(terms.last, value);
        case CalcOp.add || CalcOp.subtract:
          terms.add(value);
          addOps.add(op);
      }
      if (terms.last.abs() > maxAmountUnits) return null;
    }
    var result = terms.first;
    for (var i = 0; i < addOps.length; i++) {
      result = addOps[i] == CalcOp.add
          ? result + terms[i + 1]
          : result - terms[i + 1];
    }
    return result.abs() > maxAmountUnits ? null : result;
  }

  /// `=`: ganti hitungan dengan hasilnya (hanya bila hasil valid & tidak minus).
  CalcExpression equals() {
    final result = evaluate();
    if (result == null || result < 0) return this;
    return CalcExpression._([result], const []);
  }

  /// Teks hitungan, mis. `25.000 + 12.500 ×` — angka dengan titik ribuan.
  String display() {
    final buffer = StringBuffer();
    for (var i = 0; i < numbers.length; i++) {
      if (i > 0) buffer.write(' ');
      buffer.write(_thousands(numbers[i]));
      if (i < ops.length) buffer.write(' ${ops[i].symbol}');
    }
    return buffer.toString();
  }

  static int _roundDiv(int a, int b) {
    final negative = (a < 0) != (b < 0);
    final q = (a.abs() * 2 + b.abs()) ~/ (b.abs() * 2);
    return negative ? -q : q;
  }

  static String _thousands(int value) {
    final digits = '$value';
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
      out.write(digits[i]);
    }
    return out.toString();
  }

  @override
  bool operator ==(Object other) =>
      other is CalcExpression &&
      _sameList(other.numbers, numbers) &&
      _sameList(other.ops, ops);

  @override
  int get hashCode => Object.hash(Object.hashAll(numbers), Object.hashAll(ops));

  static bool _sameList<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
