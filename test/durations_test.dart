import 'dart:convert';
import 'dart:io';

import 'package:engilify/app_state.dart';
import 'package:engilify/tracks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final table = (json.decode(File('assets/durations.json').readAsStringSync())
          as Map<String, dynamic>)
      .map((k, v) => MapEntry(k, (v as num).toInt()));

  test('durations.json كامل والقيم منطقية', () {
    expect(table.length, greaterThan(3800));
    for (final e in table.entries) {
      expect(e.value, greaterThanOrEqualTo(10), reason: e.key);
      expect(e.value, lessThanOrEqualTo(4 * 3600), reason: e.key);
    }
  });

  test('كل تراك مستضاف له مدة في الجدول', () {
    final hosted = tracks.where((t) =>
        t.audio.startsWith('https://') &&
        (t.audio.contains('pages.dev') || t.audio.contains('ebible.org')));
    expect(hosted.length, greaterThan(2600));
    final missing = <String>[
      for (final t in hosted)
        if ((table[t.id] ?? 0) <= 0) '${t.id} -> ${t.audio}'
    ];
    expect(missing, isEmpty, reason: missing.take(10).join('\n'));
  });

  test('المدة البديلة: المشغّل صفر -> الجدول، والمشغّل معروف -> المشغّل', () {
    AppState.durations = table;
    expect(AppState.durationFor('nosshy-MRK-1'), table['nosshy-MRK-1']);
    expect(AppState.effectiveMs(0, 'nosshy-MRK-1'),
        table['nosshy-MRK-1']! * 1000);
    // المشغّل عارف المدة: مناخدش الجدول
    expect(AppState.effectiveMs(123456, 'nosshy-MRK-1'), 123456);
    // تراك مش في الجدول ولا مدة من المشغّل
    expect(AppState.effectiveMs(0, 'مفيش-تراك-بالاسم-ده'), 0);
    expect(AppState.effectiveMs(0, null), 0);
  });
}
