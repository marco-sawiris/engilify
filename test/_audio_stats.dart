import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/tracks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('audio_stats', () async {
    await Bible.load();
    final byVoice = <String, Set<String>>{};
    for (final t in tracks) {
      byVoice.putIfAbsent(t.subtitle, () => <String>{}).add('${t.bookIndex}:${t.chapter}');
    }
    // ignore: avoid_print
    print('VOICES_BEGIN');
    for (final e in byVoice.entries) {
      // ignore: avoid_print
      print('VOICE|${e.key}|${e.value.length}');
    }
    // كتب فيها أكتر من صوت (العهد الجديد ٣٩-٦٥)
    final perBook = <int, Set<String>>{};
    for (final t in tracks) {
      final b = t.bookIndex;
      if (b == null) continue;
      perBook.putIfAbsent(b, () => <String>{}).add(t.subtitle);
    }
    final multi = perBook.entries.where((e) => e.value.length > 1).toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    for (final e in multi) {
      // ignore: avoid_print
      print('BOOK|${Bible.books[e.key].name}|${e.value.join(", ")}');
    }
    // ignore: avoid_print
    print('VOICES_END');
  });
}
