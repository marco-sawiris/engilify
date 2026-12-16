import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/agpeya/agpeya_timeline.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/agpeya_sentences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('edge cases', () async {
    await AgpeyaTimings.load();
    Future<void> check(String label, String entry, String url, int durMs) async {
      final secs = await AgpeyaContent.sections(entry) ?? const [];
      final per = AgpeyaSentenceBlocks.perSection(secs);
      final bs = url.isEmpty ? null : AgpeyaTimings.blockStartsFor(entry, url);
      final tl = resolveTimeline(sections: per, blockStarts: bs, durationMs: durMs);
      final measured = tl == null ? -1 : tl.quality.where((q) => q == BlockQuality.measured).length;
      // ignore: avoid_print
      print('$label: blocks=${bs?.length} tl=${tl == null ? "null" : "ok"} '
          'estimated=${tl?.estimated} measured=$measured '
          'firstTimed=${tl?.firstTimed} banner=${tl?.estimated == true}');
    }

    // ١) قارئ تاني (بولس ملاك) على السادسة: الجدول لبرسوم بس
    await check('sext + boles/04', 'agpeya-sext', 'https://engilify-agpeya.pages.dev/boles/04.opus', 2766700);
    // ٢) عادل ماهر: ملف واحد «الأجبية» و«الغروب والنوم»
    await check('sext + adelmaher/01', 'agpeya-sext', 'https://engilify-agpeya.pages.dev/adelmaher/01.opus', 3000000);
    // ٣) ساعة مالهاش تسجيل خالص: رابط فاضي ومدة صفر
    await check('sext + no url', 'agpeya-sext', '', 0);
    // ٤) نصف الليل٢ بملف برسوم ٠٧ (مش متقاس)
    await check('night2 + barsoum/07', 'agpeya-night2', 'https://engilify-agpeya.pages.dev/barsoum/07.opus', 4451000);
    // ٥) ساعة متقاسة لكن المدة لسه مش معروفة (قبل ما الصوت يحمّل)
    await check('sext + barsoum/03 dur=0', 'agpeya-sext', 'https://engilify-agpeya.pages.dev/barsoum/03.opus', 0);
    // ٦) نفس الساعة بمدة أقل من آخر مرساة (ملف مقصوص)
    await check('sext + barsoum/03 dur=60000', 'agpeya-sext', 'https://engilify-agpeya.pages.dev/barsoum/03.opus', 60000);
  });
}
