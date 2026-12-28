import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/core/money/money_format.dart';

void main() {
  // Masukan dalam satuan terkecil (D-05): ×100 dari nilai rupiah.
  test('satuan terkecil → rupiah dibulatkan', () {
    expect(minorToRupiah(2500000), 25000);
    expect(minorToRupiah(149), 1);
    expect(minorToRupiah(150), 2);
    expect(minorToRupiah(-150), -2);
    expect(formatRupiah(-49), 'Rp0');
  });

  group('formatRupiah', () {
    test('pemisah ribuan titik', () {
      expect(formatRupiah(0), 'Rp0');
      expect(formatRupiah(95000), 'Rp950');
      expect(formatRupiah(2500000), 'Rp25.000');
      expect(formatRupiah(850000000), 'Rp8.500.000');
      expect(formatRupiah(123456789000), 'Rp1.234.567.890');
    });

    test('tanda: minus U+2212, plus opsional', () {
      expect(formatRupiah(-2500000), '\u2212Rp25.000');
      expect(formatRupiah(850000000, withPlus: true), '+Rp8.500.000');
      expect(formatRupiah(0, withPlus: true), 'Rp0');
      expect(formatRupiah(-2500000, withPlus: true), '\u2212Rp25.000');
    });
  });

  group('formatRupiahCompact', () {
    test('satuan rb, jt, M, T', () {
      expect(formatRupiahCompact(95000), 'Rp950');
      expect(formatRupiahCompact(2500000), 'Rp25rb');
      expect(formatRupiahCompact(35000000), 'Rp350rb');
      expect(formatRupiahCompact(150000000), 'Rp1,5jt');
      expect(formatRupiahCompact(200000000000), 'Rp2M');
      expect(formatRupiahCompact(120000000000000), 'Rp1,2T');
    });

    test('pembulatan 1 desimal, ,0 dihapus', () {
      expect(formatRupiahCompact(154900000), 'Rp1,5jt');
      expect(formatRupiahCompact(155000000), 'Rp1,6jt');
      expect(formatRupiahCompact(1200000), 'Rp12rb');
      expect(formatRupiahCompact(1234000), 'Rp12,3rb');
    });

    test('naik satuan bila pembulatan mencapai 1.000', () {
      expect(formatRupiahCompact(99995000), 'Rp1jt');
      expect(formatRupiahCompact(99999999900), 'Rp1M');
    });

    test('tanda', () {
      expect(formatRupiahCompact(-2500000), '\u2212Rp25rb');
      expect(formatRupiahCompact(320000000, withPlus: true), '+Rp3,2jt');
    });

    test('tanpa simbol (kotak tanggal Kalender)', () {
      expect(formatRupiahCompact(12500000, withSymbol: false), '125rb');
      expect(formatRupiahCompact(120000000, withSymbol: false), '1,2jt');
      expect(formatRupiahCompact(95000, withSymbol: false), '950');
      expect(formatRupiahCompact(-2500000, withSymbol: false), '\u221225rb');
    });
  });
}
