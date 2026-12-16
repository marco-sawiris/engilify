import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/agpeya_sentences.dart';
import 'final_test.dart' show loadCairo;

final ar = RegExp(r'[\u0621-\u064A]');
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('split impact', (tester) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    FlutterError.onError = (d) {};
    await tester.runAsync(() async {
      await loadCairo();
      await AppState.init();
      await Bible.load();
      for (final id in ['agpeya-prime','agpeya-terce','agpeya-sext','agpeya-none','agpeya-vespers','agpeya-compline','agpeya-veil','agpeya-night1','agpeya-night2','agpeya-night3']) {
        final secs = await AgpeyaContent.sections(id);
        if (secs == null) continue;
        final per = AgpeyaSentenceBlocks.perSection(secs);
        final all = per.expand((e) => e).toList();
        final short = all.where((s) => ar.allMatches(s).length < 3).toList();
        debugPrint('SPLIT $id total=${all.length} short=${short.length} ${short.take(4).toList()}');
      }
    });
  });
}
