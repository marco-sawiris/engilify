import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/agpeya_sentences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('block counts', () async {
    SharedPreferences.setMockInitialValues({});
    await AppState.init();
    for (final id in ['agpeya-prime','agpeya-terce','agpeya-sext','agpeya-none','agpeya-vespers','agpeya-compline','agpeya-night1','agpeya-night2','agpeya-night3']) {
      final secs = await AgpeyaContent.sections(id) ?? const [];
      final b = AgpeyaSentenceBlocks.of(secs);
      // ignore: avoid_print
      print('BLOCKS $id: sections=${secs.length} blocks=${b.length} offsets=${b.sectionOffsets.length}');
    }
  });
}
