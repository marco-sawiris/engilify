import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/tracks.dart';
import 'package:engilify/word_timings.dart';

List<List<String>> _psalmChapters() {
  final raw = json.decode(
      utf8.decode(gzip.decode(File('assets/bible.json.gz').readAsBytesSync())))
      as Map<String, dynamic>;
  final books = raw['books'] as List;
  final psa = books[18] as Map<String, dynamic>;
  return (psa['c'] as List)
      .map((c) => (c as List).cast<String>())
      .toList();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('توقيتات مزامير إبراهيم عياد: blocks بعدد كلمات كل آية وزمن تصاعدي', () {
    final raw = json.decode(utf8.decode(gzip.decode(
            File('assets/timings/ibrahim-psalms.json.gz').readAsBytesSync())))
        as Map<String, dynamic>;
    expect(raw.length, 73);
    final chapters = _psalmChapters();
    var checked = 0;
    var covSum = 0.0;
    for (final t in tracks.where((x) =>
        x.subtitle == kReaderIbrahimMarkName && x.bookIndex == 18)) {
      final key = 'PSA${t.chapter}';
      final j = raw[key] as Map<String, dynamic>?;
      expect(j, isNotNull, reason: 'مزمور $key مش في التوقيتات');
      final blocks = (j!['blocks'] as List).cast<List>();
      final verses = chapters[(t.chapter ?? 0) - 1];
      expect(blocks.length, verses.length, reason: '$key عدد الآيات');
      for (var v = 0; v < verses.length; v++) {
        final words = verses[v].split(' ').length;
        expect(blocks[v].length, words, reason: '$key آية ${v + 1} عدد الكلمات');
        var prev = -1;
        for (final ms in blocks[v].cast<int>()) {
          if (ms < 0) continue; // -1 = الكلمة دي مش متوقّتة
          expect(ms >= prev, isTrue, reason: '$key آية ${v + 1} الترتيب');
          prev = ms;
        }
      }
      final starts = (j['block_starts'] as List).cast<int>();
      expect(starts.length, verses.length);
      for (var i = 1; i < starts.length; i++) {
        expect(starts[i] >= starts[i - 1], isTrue, reason: '$key بدايات الآيات');
      }
      covSum += ((j['stats'] as Map)['coverage'] as num).toDouble();
      checked++;
    }
    expect(checked, 73);
    expect(covSum / checked, greaterThan(0.6));
  });

  test('القارئ بيرجّع التوقيتات من الملف المدمج', () async {
    final wt = await WordTimingsStore.forChapter(
        voice: kReaderIbrahimMarkName, bookIndex: 18, chapter: 1);
    expect(wt, isNotNull);
    expect(wt!.length, greaterThan(1));
    expect(wt.starts.first, greaterThan(1000));
    expect(wt.wordAt(0, 3000), isNotNull);
    expect(await WordTimingsStore.forChapter(
            voice: kReaderIbrahimMarkName, bookIndex: 18, chapter: 7),
        isNull); // مزمور ٧ مش مرفوع
  });
}
