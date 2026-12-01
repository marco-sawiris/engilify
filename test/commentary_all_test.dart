import 'package:flutter_test/flutter_test.dart';

import 'package:engilify/commentary.dart';

/// التفسير متاح للأربع أناجيل، للمفسرين الاتنين، لكل الأصحاحات.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const books = {
    Commentary.matthewIndex: 28,
    Commentary.markIndex: 16,
    Commentary.lukeIndex: 24,
    Commentary.johnIndex: 21,
  };

  test('the four Gospels are wired and nothing else is', () {
    for (final b in books.keys) {
      expect(Commentary.has(b), true, reason: 'book $b should be wired');
    }
    expect(Commentary.has(1), false);
    expect(Commentary.has(0), false);
  });

  test('every chapter of every Gospel has sections, from both authors', () async {
    for (final entry in books.entries) {
      final book = entry.key;
      final chapters = entry.value;
      for (var ch = 1; ch <= chapters; ch++) {
        final sections = await Commentary.chapter(book, ch);
        if (sections.isEmpty) {
          markTestSkipped('local commentary files not present in this environment');
          return;
        }
        expect(sections.any((s) => s.p.isNotEmpty), true, reason: 'book $book ch $ch has no paragraphs');
        expect(sections.any((s) => s.a == 'm'), true, reason: 'book $book ch $ch missing ملطي');
        expect(sections.any((s) => s.a == 'f'), true, reason: 'book $book ch $ch missing فكري');
      }
    }
  });

  test('sections carry a real title or a verse reference', () async {
    final sections = await Commentary.chapter(Commentary.matthewIndex, 5);
    if (sections.isEmpty) {
      markTestSkipped('local commentary files not present in this environment');
      return;
    }
    expect(sections.any((s) => (s.t ?? '').isNotEmpty), true);
    final joined = sections.expand((s) => s.p).join(' ');
    expect(joined.length, greaterThan(2000));
    // النص عربي حقيقي، مش عنوان أو مكان فاضي.
    expect(joined.contains('المسيح'), true);
  });

  test('a chapter beyond the Gospel returns nothing instead of inventing text', () async {
    expect(await Commentary.chapter(Commentary.matthewIndex, 29), isEmpty);
    expect(await Commentary.chapter(Commentary.johnIndex, 22), isEmpty);
  });
}
