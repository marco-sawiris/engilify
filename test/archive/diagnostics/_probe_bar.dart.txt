import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/newui/hub.dart' show NxHubScreen;
import 'final_test.dart' show host, loadCairo;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'lastBook': 'متى', 'lastChapter': 12});
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });
  testWidgets('rects', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(const NxHubScreen(section: 0)));
    await tester.pump(const Duration(milliseconds: 400));
    final bar = tester.getRect(find.byKey(const ValueKey('hubbar')));
    final pill = tester.getRect(find.byKey(const ValueKey('hubpill')));
    debugPrint('BAR=$bar');
    debugPrint('PILL=$pill');
    debugPrint('BAR.right=${bar.right} PILL.right=${pill.right} BAR.bottom=${bar.bottom} PILL.bottom=${pill.bottom}');
  });
}
