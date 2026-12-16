import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/sheets.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('background tile applies', (tester) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({'bg_v3': 'c-navy'});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    FlutterError.onError = (d) {};
    String? picked;
    await tester.runAsync(() async {
      await loadCairo();
      await AppState.init();
      await Bible.load();
      await tester.pumpWidget(host(Scaffold(
        body: SingleChildScrollView(
          child: NxBackgroundSheet(activeId: 'c-navy', onPick: (id) { picked = id; AppState.setBg(id); }),
        ),
      )));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pump(const Duration(milliseconds: 200));
    final tile = find.text('أسود سادة');
    debugPrint('PICK tile=${tile.evaluate().length} rect=${tile.evaluate().isEmpty ? "n/a" : tester.getRect(tile.first)}');
    await tester.tap(tile.first, warnIfMissed: true);
    await tester.pump(const Duration(milliseconds: 300));
    debugPrint('PICK picked=$picked bgId=${AppState.bgId.value} pref=${AppState.prefs.getString('bg_v3')}');
    final sheet = tester.widget<NxBackgroundSheet>(find.byType(NxBackgroundSheet));
    debugPrint('PICK stateful active=${(tester.state(find.byType(NxBackgroundSheet)) as dynamic).toString().substring(0, 20)} activeId=${sheet.activeId}');
  });
}
