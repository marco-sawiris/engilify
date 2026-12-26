import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:engilify/newui/v3/heroes_v3.dart';
import '_shots.dart' show loadFonts;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('fit audit all stories', (t) async {
    await t.runAsync(() async {
      await loadFonts();
    });
    final man = jsonDecode(
            File('assets/heroes/manifest.json').readAsStringSync())
        as Map<String, dynamic>;
    const map = {'abtal': 'abtal', 'amirat': 'heroines'};
    const widths = [300.0, 320.0, 340.0, 360.0, 380.0, 400.0, 420.0, 460.0];

    var stories = 0;
    var checks = 0;
    var singles = 0;
    var shortLast = 0;
    final bad = <String>[];

    for (final sec in map.keys) {
      final entries = (man[sec]['entries'] as List).cast<Map>();
      for (final e in entries) {
        final n = (e['number'] as num).toInt();
        final id = n.toString().padLeft(2, '0');
        final title = (e['title'] as String? ?? '').trim();
        final tf = File('assets/heroes/'
            '${map[sec] == 'abtal' ? '' : '${map[sec]}/'}text/$id.txt');
        if (!tf.existsSync()) continue;
        final all = [
          for (final l in tf.readAsLinesSync())
            if (l.trim().isNotEmpty) l.trim(),
        ];
        final sentences = <String>[
          if (all.isNotEmpty && all.first == title) ...all.skip(1) else ...all,
        ];
        final tj = File('assets/heroes/${map[sec]}/timings/$id.json');
        final timing = tj.existsSync()
            ? [
                for (final b in (jsonDecode(tj.readAsStringSync())
                        as Map<String, dynamic>)['blocks'] as List)
                  [for (final w in (b as List).skip(1)) w.toString()],
              ]
            : <List<String>>[];
        stories++;
        for (final w in widths) {
          checks++;
          final fit = HeroFit.compute(sentences, timing, w);
          final ones =
              fit.counts.expand((c) => c).where((c) => c == 1).length;
          singles += ones;
          shortLast +=
              fit.counts.where((c) => c.isNotEmpty && c.last < 3).length;
          if (ones > 0) bad.add('$sec/$id w=$w singles=$ones size=${fit.size}');
        }
      }
    }
    print('AUDIT-ALL stories=$stories checks=$checks '
        'singleWordLines=$singles shortLastLines=$shortLast '
        'size=${HeroFit.sizes.first}');
    for (final b in bad.take(20)) {
      print('BAD $b');
    }
    // عيّنة تفصيلية: حواء عند أضيق عرض
    final tf = File('assets/heroes/heroines/text/02.txt');
    final all = [for (final l in tf.readAsLinesSync()) if (l.trim().isNotEmpty) l.trim()];
    final timing = [
      for (final b in (jsonDecode(File('assets/heroes/heroines/timings/02.json')
              .readAsStringSync()) as Map<String, dynamic>)['blocks'] as List)
        [for (final w in (b as List).skip(1)) w.toString()],
    ];
    for (final w in [300.0, 360.0, 420.0]) {
      final fit = HeroFit.compute(all.skip(1).toList(), timing, w);
      print('SAMPLE w=$w size=${fit.size} '
          'lines=${fit.counts.map((c) => c.join(",")).join(" | ")}');
    }
  });
}
