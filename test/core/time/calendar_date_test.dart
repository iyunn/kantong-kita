import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';

void main() {
  test('tanggal tidak ada ditolak', () {
    expect(() => CalendarDate(2026, 2, 29), throwsArgumentError);
    expect(CalendarDate(2028, 2, 29).day, 29);
  });

  test('ISO bolak-balik', () {
    final date = CalendarDate.parse('2026-12-27');
    expect(date, CalendarDate(2026, 12, 27));
    expect(date.toIso(), '2026-12-27');
    expect(() => CalendarDate.parse('27-12-2026'), throwsFormatException);
    expect(() => CalendarDate.parse('2026-13-01'), throwsArgumentError);
  });

  test('tanggal lokal dari waktu lokal (23.30 tetap tanggal yang sama)', () {
    final lateNight = DateTime(2026, 12, 27, 23, 30);
    expect(CalendarDate.fromDateTime(lateNight), CalendarDate(2026, 12, 27));
    expect(
      CalendarDate.fromDateTime(lateNight.toUtc()),
      CalendarDate(2026, 12, 27),
    );
  });

  test('tambah hari melewati bulan & tahun', () {
    expect(CalendarDate(2026, 12, 31).addDays(1), CalendarDate(2027, 1, 1));
    expect(CalendarDate(2026, 3, 1).addDays(-1), CalendarDate(2026, 2, 28));
    expect(CalendarDate(2026, 12, 27).addDays(0), CalendarDate(2026, 12, 27));
  });

  test('awal & akhir bulan, kabisat', () {
    expect(CalendarDate(2026, 2, 10).lastOfMonth, CalendarDate(2026, 2, 28));
    expect(CalendarDate(2028, 2, 10).lastOfMonth, CalendarDate(2028, 2, 29));
    expect(CalendarDate(2026, 12, 27).firstOfMonth, CalendarDate(2026, 12, 1));
    final range = monthRange(2026, 4);
    expect(range.first, CalendarDate(2026, 4, 1));
    expect(range.last, CalendarDate(2026, 4, 30));
  });

  test('urutan & hari', () {
    final a = CalendarDate(2026, 12, 27);
    final b = CalendarDate(2027, 1, 1);
    expect(a.isBefore(b), isTrue);
    expect(b.isAfter(a), isTrue);
    expect([b, a]..sort(), [a, b]);
    expect(a.weekday, DateTime.sunday);
  });

  test('occurredNow: UTC untuk urutan, tanggal lokal untuk laporan', () {
    final now = DateTime(2026, 12, 27, 23, 30);
    final occurred = occurredNow(now);
    expect(occurred.at.isUtc, isTrue);
    expect(occurred.at, now.toUtc());
    expect(occurred.on, CalendarDate(2026, 12, 27));
  });
}
