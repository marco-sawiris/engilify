import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/word_timings.dart';
import 'package:engilify/tracks.dart';

void main() {
  test('fetch from CDN', () async {
    // نصحي — يوحنا ٨
    final t = await WordTimingsStore.forChapter(
        voice: kReaderNosshyName, bookIndex: 42, chapter: 8);
    // ignore: avoid_print
    print('nosshy jhn8: ${t == null ? "NULL" : "blocks=${t.length} v3words=${t.blocks[2].length} cov=${t.coverage}"}');
    // الآية ٣ عند 16700ms → الكلمة ٦
    // ignore: avoid_print
    print('verseAt(16700)=${t?.verseAt(16700)} wordAt(2,16700)=${t?.wordAt(2, 16700)}');
    // دراما ٣ — دانيال ١ (كتاب ٢٦)
    final d = await WordTimingsStore.forChapter(
        voice: kReaderDramaName, bookIndex: 26, chapter: 1);
    // ignore: avoid_print
    print('drama dan1: ${d == null ? "NULL" : "blocks=${d.length}"}');
    // برسوم — متى ٣ (أناجيل، مشروع تاني)
    final b = await WordTimingsStore.forChapter(
        voice: kReaderBarsoumName, bookIndex: 39, chapter: 3);
    // ignore: avoid_print
    print('barsoum mat3: ${b == null ? "NULL" : "blocks=${b.length}"}');
    // قارئ مالوش توقيتات
    final n = await WordTimingsStore.forChapter(
        voice: kReaderIbrahimMarkName, bookIndex: 40, chapter: 1);
    // ignore: avoid_print
    print('ibrahim (لازم NULL): $n');
    // إصحاح مش موجود (نشيد ٩ مفيش)
    final miss = await WordTimingsStore.forChapter(
        voice: kReaderNosshyName, bookIndex: 21, chapter: 9);
    // ignore: avoid_print
    print('missing sng9 (لازم NULL): $miss');
  }, timeout: const Timeout(Duration(seconds: 90)));
}
