import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/hosted_audio.dart';
import 'package:engilify/tracks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('dump', () async {
    await Bible.load();
    final bible = <Map<String, dynamic>>[];
    for (final t in tracks) {
      bible.add({
        'id': t.id,
        'title': t.title,
        'reader': t.subtitle,
        'url': t.audio,
        'book': t.bookName,
        'bi': t.bookIndex,
        'chapter': t.chapter,
      });
    }
    final agpeya = <Map<String, dynamic>>[];
    for (final reader in kAgpeyaReaderSlug.keys) {
      final slug = kAgpeyaReaderSlug[reader]!;
      for (final f in kAgpeyaFiles[slug] ?? const <(String, String)>[]) {
        agpeya.add({
          'reader': reader,
          'file': f.$1,
          'title': f.$2,
          'entry': kAgpeyaTitleToEntry[f.$2],
          'url': '$kAgpeyaBase$slug/${f.$1}.opus',
        });
      }
    }
    final mol7an = <Map<String, dynamic>>[];
    for (final b in kMol7anBooks) {
      for (final e in b.chapters.entries) {
        mol7an.add({
          'book': b.name,
          'chapter': e.key,
          'url': mol7anUrl(b, e.value),
        });
      }
    }
    final out = {
      'bible': bible,
      'agpeya': agpeya,
      'mol7an': mol7an,
      'books': [for (final b in Bible.books) {'n': b.name, 'c': b.chapterCount}],
    };
    File('/tmp/audio_index.json').writeAsStringSync(jsonEncode(out));
    print('AUDIO bible=${bible.length} agpeya=${agpeya.length} mol7an=${mol7an.length}');
  });
}
