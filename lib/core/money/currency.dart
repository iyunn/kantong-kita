import 'package:material_ui/material_ui.dart';

/// Mata uang (D-05). v1 hanya IDR (PRD Q4); daftar ini satu-satunya tempat
/// menambah mata uang lain nanti.
@immutable
class Currency {
  const Currency._(this.code, this.exponent, this.symbol);

  /// Rupiah: eksponen 2 menurut ISO 4217 (ditampilkan tanpa desimal).
  static const idr = Currency._('IDR', 2, 'Rp');

  static const List<Currency> supported = [idr];

  /// Kode ISO 4217 tiga huruf, mis. `IDR`.
  final String code;

  /// Jumlah digit satuan terkecil (IDR: 2 → 1 rupiah = 100).
  final int exponent;

  final String symbol;

  /// Satuan terkecil per 1 satuan utama.
  int get minorPerUnit {
    var value = 1;
    for (var i = 0; i < exponent; i++) {
      value *= 10;
    }
    return value;
  }

  /// `null` bila kode belum didukung.
  static Currency? byCode(String code) {
    final upper = code.toUpperCase();
    for (final currency in supported) {
      if (currency.code == upper) return currency;
    }
    return null;
  }

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}
