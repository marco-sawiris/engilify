import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/tracks.dart';

/// برسوم في المزامير: ١–٥١ بـmp3 من hymns/PSA/، و٥٢–١٥١ بـopus (ماركو ١٩/١٢).
void main() {
  test('مزامير برسوم ١–٥١ mp3 و٥٢–١٥١ opus', () {
    Track? ps(int c) => tracks
        .where((t) => t.subtitle == kReaderBarsoumName && t.bookIndex == 18 && t.chapter == c)
        .fold<Track?>(null, (a, b) => a ?? b);

    final p1 = ps(1);
    expect(p1, isNotNull, reason: 'مفيش تراك لبرسوم مزمور ١');
    expect(p1!.audio, 'https://engilify-barsoum.pages.dev/hymns/PSA/PSA_001.mp3');

    final p51 = ps(51);
    expect(p51, isNotNull);
    expect(p51!.audio, 'https://engilify-barsoum.pages.dev/hymns/PSA/PSA_051.mp3');

    final p52 = ps(52);
    expect(p52, isNotNull);
    expect(p52!.audio, 'https://engilify-barsoum.pages.dev/hymns/PSA/PSA_052.opus');

    final p151 = ps(151);
    expect(p151, isNotNull);
    expect(p151!.audio, 'https://engilify-barsoum.pages.dev/hymns/PSA/PSA_151.opus');
  });

  test('مفيش تراك مكرر بنفس الـid', () {
    final ids = <String>{};
    final dup = <String>{};
    for (final t in tracks) {
      if (!ids.add(t.id)) dup.add(t.id);
    }
    expect(dup, isEmpty, reason: 'تراكات مكررة: $dup');
  });
}
