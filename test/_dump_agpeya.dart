import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/agpeya_sentences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('dump', () async {
    final entries = [
      'agpeya-prime', 'agpeya-terce', 'agpeya-sext', 'agpeya-none',
      'agpeya-vespers', 'agpeya-compline',
      'agpeya-night1', 'agpeya-night2', 'agpeya-night3',
    ];
    final out = <String, dynamic>{};
    for (final e in entries) {
      final secs = await AgpeyaContent.sections(e) ?? const [];
      final per = AgpeyaSentenceBlocks.perSection(secs);
      out[e] = {
        'titles': [for (final s in secs) s.title],
        'blocks': per,
      };
    }
    File('/tmp/agpeya_blocks_dump.json')
        .writeAsStringSync(const JsonEncoder.withIndent(' ').convert(out));
    // ignore: avoid_print
    print('dumped ${out.length} entries');
  });
}
