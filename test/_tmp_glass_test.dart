import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/home_dir_e.dart';
import 'package:engilify/screens/mangalia_screen.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/psalmody_screen.dart';
import 'package:engilify/screens/plan_screen.dart';
import 'package:engilify/screens/library_screen.dart';
import 'package:engilify/screens/progress_screen.dart';
import 'package:engilify/widgets.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    VideoBackdrop.showDiagnostics = false;
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('glass survey', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    Future<void> shot(String name, Widget screen) async {
      AppState.bgId.value = 'v-fire';
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(screen));
        await Future<void>.delayed(const Duration(milliseconds: 1400));
      });
      await tester.pump(const Duration(milliseconds: 300));
      final err = tester.takeException();
      if (err != null) debugPrint('SCREEN FAIL $name: $err');
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('glass/$name.png'));
    }

    await shot('01-home', const HomeDirE());
    await shot('02-mangalia', const MangaliaScreen());
    await shot('03-agpeya', const AgpeyaScreen());
    await shot('04-psalmody', PsalmodyScreen(module: ContentRegistry.byId('psalmody')));
    await shot('05-plan', const PlanScreen());
    await shot('06-library', const LibraryScreen());
    await shot('07-progress', const ProgressScreen());
  });
}
