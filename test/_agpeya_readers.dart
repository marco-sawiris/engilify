// قرّاء الأجبية الجداد (٢٥/١٢): روابط جرجس وعادل ماهر + «الستار».
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/hosted_audio.dart';
import 'package:engilify/content/registry.dart';

void main() {
  test('readers', () {
    final ids = [for (final e in ContentRegistry.byId('agpeya').entries) e.id];
    for (final r in ['عادل ماهر', 'جرجس فلتاؤس']) {
      print('== $r');
      for (final id in ids) {
        print('  ${id.padRight(16)} ${agpeyaUrlFor(r, id) ?? "—"}');
      }
    }
    final g = kAgpeyaFiles['gerges']!;
    print('gerges titles: ${[for (final f in g) f.$2]}');
    print('gerges extras (مش ساعة): ${[for (final f in g) if (!kAgpeyaTitleToEntry.containsKey(f.$2)) f.$2]}');
    print('readers for veil: ${[for (final e in kAgpeyaReaderSlug.keys) if (agpeyaUrlFor(e, 'agpeya-veil') != null) e]}');
    for (final r in ['برسوم القمص إسحق', 'عادل ماهر', 'جرجس فلتاؤس']) {
      print('night $r: ${[for (final e in ['agpeya-night1', 'agpeya-night2', 'agpeya-night3']) agpeyaUrlFor(r, e) ?? "—"]}');
    }
    print('readers for prime: ${[for (final e in kAgpeyaReaderSlug.keys) if (agpeyaUrlFor(e, 'agpeya-prime') != null) e]}');
  });
}
