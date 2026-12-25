// مطابقة عدد كلمات الآية في النص مع عدد التوقيتات في الملف (٢٥/١٢).
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/v3.dart';
import 'package:engilify/word_timings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('word count vs timings', () async {
    final raw = jsonDecode(File('/home/sandbox/wt/nosshy-jhn8.json').readAsStringSync());
    final wt = WordTimings.fromJson(raw)!;
    await Bible.load();
    final verses = Bible.books[42].chapters[7];
    var bad = 0;
    for (var i = 0; i < verses.length; i++) {
      final n = tidyPunct(verses[i]).split(' ').length;
      final m = i < wt.length ? wt.blocks[i].length : -1;
      if (n != m) {
        bad++;
        print('verse ${i + 1}: text=$n timings=$m');
      }
    }
    print('verses=${verses.length} mismatches=$bad');
  });
}
