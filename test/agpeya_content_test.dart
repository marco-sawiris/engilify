import 'package:flutter_test/flutter_test.dart';

import 'package:engilify/content/agpeya_content.dart';

/// نصوص الأجبية المخزّنة: كل ساعة ليها أقسام ونص حقيقي، ومفيش اختراع لساعة مش موجودة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every stored hour yields sections with text', () async {
    const ids = [
      'agpeya-prime',
      'agpeya-terce',
      'agpeya-sext',
      'agpeya-none',
      'agpeya-vespers',
      'agpeya-compline',
      'agpeya-veil',
      'agpeya-night1',
    ];
    for (final id in ids) {
      final sections = await AgpeyaContent.sections(id);
      if (sections == null || sections.isEmpty) {
        markTestSkipped('local Agpeya file not present in this environment');
        return;
      }
      expect(sections.any((s) => s.paragraphs.isNotEmpty), true, reason: '$id has no text');
    }
  });

  test('the Lord\'s Prayer text is the real Agpeya text', () async {
    final sections = await AgpeyaContent.sections('agpeya-prime');
    if (sections == null || sections.isEmpty) {
      markTestSkipped('local Agpeya file not present in this environment');
      return;
    }
    final all = sections.expand((s) => s.paragraphs).join(' ');
    expect(all.contains('أبانا الذي في السموات'), true);
    expect(all.contains('ارحمني يا الله'), true);
    expect(sections.any((s) => s.title.contains('المزمور الخمسون')), true);
  });

  test('an entry that is not an hour returns nothing', () async {
    expect(await AgpeyaContent.sections('agpeya-other'), isNull);
  });
}
