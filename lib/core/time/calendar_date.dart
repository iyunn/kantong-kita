import 'package:material_ui/material_ui.dart';

/// Tanggal kalender tanpa jam & zona (kolom `occurred_on` — D-16).
/// Transaksi 23.30 WIB tetap masuk tanggal yang benar walau zona berubah.
@immutable
class CalendarDate implements Comparable<CalendarDate> {
  /// Melempar [ArgumentError] untuk tanggal yang tidak ada (mis. 31 Februari).
  factory CalendarDate(int year, int month, int day) {
    final normalized = DateTime.utc(year, month, day);
    if (normalized.year != year ||
        normalized.month != month ||
        normalized.day != day) {
      throw ArgumentError('Tanggal tidak valid: $year-$month-$day');
    }
    return CalendarDate._(year, month, day);
  }

  const CalendarDate._(this.year, this.month, this.day);

  /// Tanggal **lokal** dari [dateTime] (UTC diubah ke waktu lokal dulu).
  factory CalendarDate.fromDateTime(DateTime dateTime) {
    final local = dateTime.isUtc ? dateTime.toLocal() : dateTime;
    return CalendarDate._(local.year, local.month, local.day);
  }

  /// Hari ini menurut jam HP. [now] untuk test.
  factory CalendarDate.today([DateTime? now]) =>
      CalendarDate.fromDateTime(now ?? DateTime.now());

  /// Dari format database `YYYY-MM-DD`.
  factory CalendarDate.parse(String iso) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso);
    if (match == null) {
      throw FormatException('Bukan tanggal YYYY-MM-DD', iso);
    }
    return CalendarDate(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  final int year;
  final int month;
  final int day;

  DateTime get _utc => DateTime.utc(year, month, day);

  /// Hitung di UTC agar pergantian jam musim panas tidak menggeser tanggal.
  CalendarDate addDays(int days) {
    final shifted = _utc.add(Duration(days: days));
    return CalendarDate._(shifted.year, shifted.month, shifted.day);
  }

  CalendarDate get firstOfMonth => CalendarDate._(year, month, 1);

  CalendarDate get lastOfMonth {
    final last = DateTime.utc(year, month + 1, 0);
    return CalendarDate._(last.year, last.month, last.day);
  }

  /// Senin = 1 … Minggu = 7.
  int get weekday => _utc.weekday;

  bool isBefore(CalendarDate other) => compareTo(other) < 0;
  bool isAfter(CalendarDate other) => compareTo(other) > 0;

  /// `YYYY-MM-DD` untuk kolom `date` di database.
  String toIso() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(CalendarDate other) =>
      _utc.millisecondsSinceEpoch.compareTo(other._utc.millisecondsSinceEpoch);

  @override
  bool operator ==(Object other) =>
      other is CalendarDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso();
}

/// Rentang satu bulan kalender (inklusif) untuk laporan & anggaran.
typedef MonthRange = ({CalendarDate first, CalendarDate last});

MonthRange monthRange(int year, int month) {
  final first = CalendarDate(year, month, 1);
  return (first: first, last: first.lastOfMonth);
}

/// Waktu sebuah transaksi (D-16): `at` = UTC (urutan), `on` = tanggal lokal
/// user saat itu (laporan & anggaran).
typedef OccurredTime = ({DateTime at, CalendarDate on});

OccurredTime occurredNow([DateTime? now]) {
  final local = now ?? DateTime.now();
  return (at: local.toUtc(), on: CalendarDate.fromDateTime(local));
}
