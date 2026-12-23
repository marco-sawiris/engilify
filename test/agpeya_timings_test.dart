// توقيتات الأجبية المقاسة: الملف بيتحمّل، والاختيار بيفرق بين التسجيلات،
// ومفيش قايمة بترجع بطول مختلف عن عدد فقرات الساعة.
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/agpeya_sentences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('التوقيتات بتحمّل من الـasset وبترجع القايمة الصح لكل تسجيل', () async {
    await AgpeyaTimings.load();

    final plain = AgpeyaTimings.startsFor('agpeya-prime');
    expect(plain, isNotNull);
    expect(plain!.length, 472);

    final barsoum = AgpeyaTimings.blockStartsFor(
        'agpeya-prime', 'https://example.com/agpeya/barsoum/01.opus');
    expect(barsoum, isNotNull);
    expect(barsoum!.length, 472);

    final other = AgpeyaTimings.blockStartsFor(
        'agpeya-prime', 'https://example.com/agpeya/nobody/99.opus');
    expect(other, isNull);

    expect(AgpeyaTimings.hasAudioMap('agpeya-prime'), isTrue);

    for (var i = 1; i < barsoum.length; i++) {
      if (barsoum[i] < 0 || barsoum[i - 1] < 0) continue;
      expect(barsoum[i], greaterThanOrEqualTo(barsoum[i - 1]));
    }
  });

  test('مفتاح التسجيل من الرابط', () {
    expect(AgpeyaTimings.audioKeyOf('https://x.y/agpeya/barsoum/01.opus'),
        'barsoum/01.opus');
    expect(AgpeyaTimings.audioKeyOf('barsoum/01.opus'), 'barsoum/01.opus');
    expect(AgpeyaTimings.audioKeyOf(''), isNull);
  });

  test('طول كل قايمة = عدد فقرات الساعة زي ما الشاشة بتحسبها', () async {
    await AgpeyaTimings.load();
    const ids = <String>[
      'agpeya-prime', 'agpeya-terce', 'agpeya-sext', 'agpeya-none',
      'agpeya-vespers', 'agpeya-compline',
      'agpeya-night1', 'agpeya-night2', 'agpeya-night3',
    ];
    for (final id in ids) {
      final secs = await AgpeyaContent.sections(id) ?? const [];
      final count = AgpeyaSentenceBlocks.of(secs).length;
      final plain = AgpeyaTimings.startsFor(id);
      expect(plain, isNotNull, reason: id);
      expect(plain!.length, count, reason: 'paragraph count for ' + id);
      for (final key in AgpeyaTimings.audioKeysFor(id)) {
        final arr = AgpeyaTimings.blockStartsFor(id, 'https://x/' + key);
        expect(arr, isNotNull, reason: id + '/' + key);
        expect(arr!.length, count, reason: id + '/' + key);
      }
    }
  });
}
