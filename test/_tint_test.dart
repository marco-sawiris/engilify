import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/tokens.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('tint', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    Widget ic(Color c, double s) => Image.asset('assets/icons/scroll_ot.png',
        width: s, height: s, color: c, colorBlendMode: BlendMode.srcIn,
        filterQuality: FilterQuality.high);

    await tester.pumpWidget(host(Scaffold(
      backgroundColor: Nx.navyDeep,
      body: Center(
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          ic(Nx.cyan, 16), const SizedBox(width: 20),
          ic(Nx.ink70, 16), const SizedBox(width: 40),
          ic(Nx.cyan, 64), const SizedBox(width: 30),
          ic(Nx.ink70, 64),
        ]),
      ),
    )));
    await tester.runAsync(() async {
      await precacheImage(const AssetImage('assets/icons/scroll_ot.png'),
          tester.element(find.byType(MaterialApp)));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/tint.png'));
  });
}
