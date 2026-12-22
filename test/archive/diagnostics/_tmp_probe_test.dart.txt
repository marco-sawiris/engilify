import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('probe', () async {
    const p = 'assets/local_content/holy_week/day_08.json';
    try {
      final d = await rootBundle.load('$p.gz');
      final s = utf8.decode(gzip.decode(d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes)));
      final m = jsonDecode(s) as Map<String, dynamic>;
      print('GZ OK keys=${m.keys.toList()} pages=${(m['pages'] as List).length}');
      final pg = (m['pages'] as List).first as Map<String, dynamic>;
      print('page keys=${pg.keys.toList()} paras=${(pg['paragraphs'] as List).length}');
      print('para0=${pg['paragraphs'][0]}');
    } catch (e, st) {
      print('FAILED: $e');
      print(st.toString().split('\n').take(4).join('\n'));
    }
  });
}
