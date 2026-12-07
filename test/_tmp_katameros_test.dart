import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/screens/placeholders.dart';
import 'package:engilify/widgets.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    VideoBackdrop.showDiagnostics = false;
    await loadCairo();
    await AppState.init();
  });

  testWidgets('katameros section card options', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    Future<void> shot(SectionCardStyle st, String name) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(KatamerosScreen(sectionStyle: st)));
        await Future<void>.delayed(const Duration(milliseconds: 1400));
      });
      await tester.pump(const Duration(milliseconds: 300));
      tester.takeException();
      await expectLater(
          find.byType(MaterialApp), matchesGoldenFile('katameros/$name.png'));
    }

    Future<void> shot2(Widget screen, String name) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(screen));
        await Future<void>.delayed(const Duration(milliseconds: 1400));
      });
      await tester.pump(const Duration(milliseconds: 300));
      tester.takeException();
      await expectLater(
          find.byType(MaterialApp), matchesGoldenFile('katameros/$name.png'));
    }

    await shot(SectionCardStyle.whiteFade, 'a-white-fade');
    await shot(SectionCardStyle.milkFade, 'b-milk-fade');
    await shot(SectionCardStyle.topGlow, 'c-top-glow');
    await shot(SectionCardStyle.darkGlass, 'd-katameros-dark-glass');
    await shot2(const KhulagyScreen(sectionStyle: SectionCardStyle.darkGlass), 'd-khulagi-dark-glass');
    await shot(SectionCardStyle.darkGlass, 'f-katameros-normal');
    await shot2(const KatamerosScreen(sectionStyle: SectionCardStyle.darkGlass, selectedSection: 2), 'f-katameros-selected');
    AppState.baseBgId = 'ph-sea';
    await shot2(const KatamerosScreen(sectionStyle: SectionCardStyle.darkGlass), 'g-normal-blue');
    await shot2(const KatamerosScreen(sectionStyle: SectionCardStyle.darkGlass, selectedSection: 2), 'g-selected-blue');
    AppState.baseBgId = 'v-blue';
  });

  testWidgets('pressing a section card turns on the selected look', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(const KatamerosScreen(sectionStyle: SectionCardStyle.darkGlass)));
    await tester.pump(const Duration(milliseconds: 400));
    final before = tester.widgetList(find.byType(ImageFiltered)).length;
    final g = await tester.startGesture(tester.getCenter(find.text('قراءات اليوم')));
    await tester.pump(const Duration(milliseconds: 150));
    final during = tester.widgetList(find.byType(ImageFiltered)).length;
    await g.up();
    await tester.pump();
    final after = tester.widgetList(find.byType(ImageFiltered)).length;
    // eslint-disable-next-line avoid_print
    print('halo layers before=$before during=$during after=$after');
    expect(during, before + 1);
    expect(after, before);
  });
}
