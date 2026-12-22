import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/agpeya_player.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/agpeya_sentences.dart';
import 'package:engilify/hosted_audio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('autoadvance data', () async {
    SharedPreferences.setMockInitialValues({});
    await AppState.init();
    await AgpeyaTimings.load();
    for (final entry in ['agpeya-terce', 'agpeya-sext']) {
      final secs = (await AgpeyaContent.sections(entry)) ?? const [];
      final blocks = AgpeyaSentenceBlocks.of(secs);
      final url = agpeyaUrlFor('برسوم القمص إسحق', entry)!;
      final raw = AgpeyaTimings.blockStartsFor(entry, url);
      final measured = raw == null ? 0 : raw.where((e) => e >= 0).length;
      print('=== $entry sections=${secs.length} sentences=${blocks.sentences.length} '
          'rawLen=${raw?.length} measured=$measured');
      print('url=$url');
      final offs = blocks.sectionOffsets;
      final out = <String>[];
      for (var i = 0; i < secs.length; i++) {
        final k = i < offs.length ? offs[i] : -1;
        final t = (raw != null && k >= 0 && k < raw.length) ? raw[k] : null;
        out.add('$i:${secs[i].title}=${t}ms');
      }
      print(out.take(14).join(' | '));
      // indexIn على الأرقام المقاسة: عند الانتقال من مزمور 0 لـ1
      if (raw != null) {
        final starts = <int>[];
        for (var i = 0; i < secs.length; i++) {
          final k = i < offs.length ? offs[i] : -1;
          final t = (k >= 0 && k < raw.length) ? raw[k] : -1;
          starts.add(t);
        }
        print('section starts: ${starts.take(10).toList()}');
        if (starts.length > 1 && starts[1] > 0) {
          print('pos at section1 start=${starts[1]} -> indexIn=${AgpeyaTimings.indexIn(starts, starts[1])}');
          print('pos 30s before=${starts[1] - 30000} -> indexIn=${AgpeyaTimings.indexIn(starts, starts[1] - 30000)}');
        }
      }
    }
  });
}
