import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/agpeya_sentences.dart';

void main() {
  test('dump-terce', () async {
    final secs = await AgpeyaContent.sections('agpeya-terce') ?? const [];
    final out = <Map<String, dynamic>>[];
    for (final s in secs) {
      out.add({
        'title': s.title,
        'repeat': s.repeat,
        'paragraphs': s.paragraphs,
        'sentences': [for (final p in s.paragraphs) agpeyaSentences(p)],
      });
    }
    File('/tmp/agp/terce_blocks.json')
        .writeAsStringSync(const JsonEncoder.withIndent(' ').convert(out));
    var n = 0;
    for (final s in out) {
      for (final p in (s['sentences'] as List)) {
        n += (p as List).length;
      }
    }
    print('SECTIONS ${out.length} SENTENCES $n');
  });
}
