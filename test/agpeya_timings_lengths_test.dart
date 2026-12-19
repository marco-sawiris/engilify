import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/agpeya_sentences.dart';

/// توقيتات الأجبية مرتبطة بالبلوكات بالترتيب: أي ساعة طول قايمتها لازم يساوي
/// عدد البلوكات المعروضة بالظبط. لو الطول اختلف، الشاشة بترمي الجدول بصمت
/// وترجع لتقدير بالتناسب — وده اللي حصل في نصف الليل ٢ و٣ قبل كده.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const hours = [
    'agpeya-prime',
    'agpeya-terce',
    'agpeya-sext',
    'agpeya-none',
    'agpeya-vespers',
    'agpeya-compline',
    'agpeya-night1',
    'agpeya-night2',
    'agpeya-night3',
  ];

  test('كل قايمة أجبية = عدد بلوكات الساعة', () async {
    final raw = jsonDecode(
        await rootBundle.loadString('assets/agpeya_timings.json')) as Map<String, dynamic>;
    final bad = <String>[];
    for (final id in hours) {
      final secs = await AgpeyaContent.sections(id);
      expect(secs, isNotNull, reason: 'مفيش نص للساعة $id');
      final blocks = AgpeyaSentenceBlocks.of(secs!).length;
      final list = raw[id];
      expect(list, isA<List>(), reason: 'مفيش قايمة $id في agpeya_timings.json');
      final n = (list as List).length;
      if (n != blocks) bad.add('$id: قايمة $n / بلوكات $blocks');
      final byAudio = raw['${id}__by_audio'];
      if (byAudio is Map) {
        for (final e in byAudio.entries) {
          final m = (e.value as List).length;
          if (m != blocks) bad.add('$id (${e.key}): قايمة $m / بلوكات $blocks');
        }
      }
    }
    expect(bad, isEmpty, reason: 'ساعات طولها مش مطابق:\n${bad.join('\n')}');
  });

  test('مفيش قيمة سالبة غير -1', () async {
    final raw = jsonDecode(
        await rootBundle.loadString('assets/agpeya_timings.json')) as Map<String, dynamic>;
    for (final e in raw.entries) {
      final lists = <List>[
        if (e.value is List) e.value as List,
        if (e.value is Map)
          for (final v in (e.value as Map).values) v as List,
      ];
      for (final l in lists) {
        for (final v in l) {
          expect(v, isA<int>(), reason: '${e.key}: قيمة مش رقم');
          expect((v as int) < 0 && v != -1, isFalse,
              reason: '${e.key}: قيمة سالبة غريبة $v');
        }
      }
    }
  });
}
