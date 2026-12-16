import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/agpeya/agpeya_timeline.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/agpeya_sentences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('modes', () async {
    await AgpeyaTimings.load();
    const files = {
      'agpeya-prime': '01', 'agpeya-terce': '02', 'agpeya-sext': '03',
      'agpeya-none': '04', 'agpeya-vespers': '05', 'agpeya-compline': '06',
      'agpeya-night1': '07', 'agpeya-night2': '07', 'agpeya-night3': '07',
    };
    for (final e in files.entries) {
      final secs = await AgpeyaContent.sections(e.key) ?? const [];
      final per = AgpeyaSentenceBlocks.perSection(secs);
      final url = 'https://engilify-agpeya.pages.dev/barsoum/${e.value}.opus';
      final bs = AgpeyaTimings.blockStartsFor(e.key, url);
      final tl = resolveTimeline(sections: per, blockStarts: bs, durationMs: 4000000);
      final measured = tl == null ? 0 : tl.quality.where((q) => q == BlockQuality.measured).length;
      // ignore: avoid_print
      print('${e.key}: blocks=${bs?.length} estimated=${tl?.estimated} measured=$measured banner=${tl?.estimated == true}');
    }
  });
}
