import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/content/local_content.dart';
import 'package:engilify/content/agpeya_content.dart';

void main() {
  test('inventory', () async {
    for (final m in ContentRegistry.modules) {
      var empty = 0, total = 0;
      final examples = <String>[];
      final zeroText = <String>[];
      for (final e in m.entries) {
        List<dynamic>? s;
        try {
          s = LocalContent.has(m.id)
              ? await LocalContent.sections(m.id, e.id)
              : await AgpeyaContent.sections(e.id);
        } catch (_) {
          s = null;
        }
        total++;
        if (s == null || s.isEmpty) {
          empty++;
          if (examples.length < 6) examples.add(e.id);
        }
      }
      print('MODULE ${m.id} | ${m.title} | entries=$total | emptyEntries=$empty | ${examples.join(",")}');
      print('ZERO $zeroText');
    }
  });
}
