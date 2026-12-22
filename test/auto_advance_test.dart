import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/tracks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('nextTrackFor: كل إصحاح متسجل بينتقل للي بعده بنفس القارئ أو بقارئ متاح', () async {
    await Bible.load();
    var ok = 0, last = 0, bad = 0;
    for (final t in tracks) {
      final b = t.bookIndex ?? Bible.indexOfBook(t.bookName ?? '');
      final c = t.chapter;
      if (b < 0 || c == null) continue;
      final book = Bible.books[b];
      final nt = nextTrackFor(b, c, t.subtitle);
      if (c >= book.chapterCount) {
        // آخر إصحاح: الشاشة بتوقف (الحارس في _go/_onChapterComplete).
        last++;
        continue;
      }
      if (nt == null) {
        bad++;
        print('ADV-BAD ${book.name} $c (${t.subtitle})');
        continue;
      }
      expect(nt.chapter, c + 1, reason: '${book.name} $c');
      expect(nt.bookIndex == b || nt.bookName == book.name, isTrue);
      ok++;
    }
    print('ADV ok=$ok last=$last bad=$bad');
    expect(bad, 0);
  });
}
