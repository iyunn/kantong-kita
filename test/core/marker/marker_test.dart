import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/core/marker/marker.dart';

void main() {
  test('emoji: satu grafem, termasuk emoji gabungan', () {
    expect(Marker.parse('🚗'), EmojiMarker.tryCreate('🚗'));
    expect(EmojiMarker.tryCreate('👨‍👩‍👧')?.emoji, '👨‍👩‍👧');
    expect(EmojiMarker.tryCreate('🏍️')?.stored, '🏍️');
    expect(EmojiMarker.tryCreate('🚗🚕'), isNull);
    expect(EmojiMarker.tryCreate(''), isNull);
  });

  test('ikon katalog disimpan dengan awalan ph:', () {
    const marker = IconMarker('car');
    expect(marker.stored, 'ph:car');
    expect(Marker.parse('ph:car'), marker);
    expect(Marker.parse('ph:'), isNull);
  });

  test('kosong / tidak dikenali tidak membuat error', () {
    expect(Marker.parse(null), isNull);
    expect(Marker.parse('  '), isNull);
    expect(Marker.parse('teks panjang'), isNull);
  });
}
