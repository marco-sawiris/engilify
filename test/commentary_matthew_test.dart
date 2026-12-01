import 'package:flutter_test/flutter_test.dart';

import 'package:engilify/commentary.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Matthew is wired and Mark stays wired', () {
    expect(Commentary.has(Commentary.matthewIndex), true);
    expect(Commentary.has(Commentary.markIndex), true);
    // صفنيا ملهاش تفسير عند المصدرين، فبتفضل مخفية.
    expect(Commentary.has(35), false);
  });

  test('a stored Matthew chapter yields sections with paragraphs', () async {
    final sections = await Commentary.chapter(Commentary.matthewIndex, 1);
    // الملف محلي؛ لو مش موجود الاختبار بيتخطى بدل ما يدّعي محتوى.
    if (sections.isEmpty) {
      markTestSkipped('local Matthew commentary file not present in this environment');
      return;
    }
    // متى بقى فيه المفسرين الاتنين: ملطي الأول وبعده فكري.
    expect(sections.any((s) => s.a == 'm'), true);
    expect(sections.any((s) => s.a == 'f'), true);
    expect(sections.any((s) => s.p.isNotEmpty), true);
    expect(sections.any((s) => (s.t ?? '').isNotEmpty || s.v > 0), true);
    expect(sections.expand((s) => s.p).join(' ').length, greaterThan(500));
  });

  test('an uncovered book returns nothing instead of inventing text', () async {
    expect(await Commentary.chapter(35, 1), isEmpty);
  });
}
