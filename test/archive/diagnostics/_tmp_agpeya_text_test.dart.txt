import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/module_screen.dart';

import 'final_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  test('loaded text for every hour', () async {
    for (final e in ContentRegistry.byId('agpeya').entries) {
      final secs = await AgpeyaContent.sections(e.id);
      debugPrint('==== ${e.id} sections=${secs?.length}');
      if (secs == null) continue;
      for (var i = 0; i < secs.length; i++) {
        final first = secs[i].paragraphs.isEmpty ? '' : secs[i].paragraphs.first;
        debugPrint('  $i | ${secs[i].title} | paras=${secs[i].paragraphs.length} | ${first.substring(0, first.length > 70 ? 70 : first.length)}');
      }
    }
  });

  testWidgets('sext screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final sext = ContentRegistry.byId('agpeya').entries.firstWhere((e) => e.id == 'agpeya-sext');
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(EntryScreen(entry: sext)));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await tester.pump(const Duration(milliseconds: 300));
    final err = tester.takeException();
    if (err != null) debugPrint('SCREEN FAIL: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('agtext/sext.png'));
  });
}
