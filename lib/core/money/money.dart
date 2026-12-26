import 'package:kantong_kita/core/money/currency.dart';
import 'package:kantong_kita/core/money/money_format.dart';
import 'package:material_ui/material_ui.dart';

/// Nominal uang: bilangan bulat satuan terkecil + mata uang (D-05). Tidak
/// pernah `double`. Operasi antar mata uang berbeda ditolak (tanpa kurs di v1).
@immutable
class Money implements Comparable<Money> {
  const Money(this.minor, [this.currency = Currency.idr]);

  /// Dari satuan utama, mis. `Money.units(25000)` = Rp25.000.
  factory Money.units(int units, [Currency currency = Currency.idr]) =>
      Money(units * currency.minorPerUnit, currency);

  static const zero = Money(0);

  /// Satuan terkecil (IDR: sen).
  final int minor;
  final Currency currency;

  bool get isZero => minor == 0;
  bool get isNegative => minor < 0;
  bool get isPositive => minor > 0;

  Money operator +(Money other) => Money(minor + _same(other).minor, currency);

  Money operator -(Money other) => Money(minor - _same(other).minor, currency);

  Money operator -() => Money(-minor, currency);

  Money abs() => Money(minor.abs(), currency);

  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;
  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;

  /// Kali bilangan bulat (mis. jumlah cicilan). Pecahan sengaja tidak ada:
  /// pembagian/persen dihitung terpisah dengan pembulatan yang disengaja.
  Money times(int factor) => Money(minor * factor, currency);

  Money _same(Money other) {
    if (other.currency != currency) {
      throw ArgumentError(
        'Mata uang berbeda: $currency dan ${other.currency}',
        'other',
      );
    }
    return other;
  }

  /// `Rp25.000` (IDR). Mata uang lain menyusul bila PRD Q4 berubah.
  String format({bool withPlus = false, bool compact = false}) {
    if (currency != Currency.idr) {
      throw UnsupportedError('Format $currency belum didukung (PRD Q4)');
    }
    return compact
        ? formatRupiahCompact(minor, withPlus: withPlus)
        : formatRupiah(minor, withPlus: withPlus);
  }

  @override
  int compareTo(Money other) => minor.compareTo(_same(other).minor);

  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() => '$minor ${currency.code}';
}
