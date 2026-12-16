import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/agpeya_sentences.dart';
import 'package:engilify/agpeya/agpeya_timeline.dart';
import 'package:engilify/hosted_audio.dart';
import 'final_test.dart' show loadCairo;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('timeline resolves for sext', (tester) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    FlutterError.onError = (d) {};
    await tester.runAsync(() async {
      await loadCairo();
      await AppState.init();
      await Bible.load();
      await AgpeyaTimings.load();
      final secs = (await AgpeyaContent.sections('agpeya-sext'))!;
      final per = AgpeyaSentenceBlocks.perSection(secs);
      final n = per.fold<int>(0, (a, b) => a + b.length);
      debugPrint('TL sections=${secs.length} blocks=$n');
      // نفس اللي الشاشة بتحسبه مع تسجيل barsoum/03
      const url = 'https://engilify-agpeya.pages.dev/barsoum/03.opus';
      final ss = agpeyaMeasuredStarts(url);
      final bs = AgpeyaTimings.blockStartsFor('agpeya-sext', url);
      debugPrint('TL measuredSections=${ss?.length} measuredBlocks=${bs?.length}');
      final tl = resolveTimeline(sections: per, sectionStarts: ss, blockStarts: bs, durationMs: 2766000);
      if (tl == null) {
        debugPrint('TL null');
        return;
      }
      var missing = 0, meas = 0, interp = 0;
      for (final q in tl.quality) {
        if (q == BlockQuality.missing) missing++;
        if (q == BlockQuality.measured) meas++;
        if (q == BlockQuality.interpolated) interp++;
      }
      var colorable = 0;
      for (var i = 0; i < tl.starts.length; i++) {
        if (tl.colorBlock(i)) colorable++;
      }
      debugPrint('TL colorable=$colorable of ${tl.starts.length}');
      debugPrint('TL starts=${tl.starts.length} firstTimed=${tl.firstTimed} estimated=${tl.estimated} measured=$meas interpolated=$interp missing=$missing');
      debugPrint('TL tail10=${tl.starts.sublist(tl.starts.length - 10)}');
      // آخر قسم: هل بقى ليه توقيت؟
      final offs = AgpeyaSentenceBlocks.of(secs).sectionOffsets;
      for (final i in [offs.length - 3, offs.length - 2, offs.length - 1]) {
        debugPrint('TL sec$i ${secs[i].title} start=${tl.starts[offs[i]]}');
      }
    });
  });
}
