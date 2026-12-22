import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/widgets.dart';
import 'package:engilify/newui/widgets.dart' show NxGlassIconButton;
import 'final_test.dart' show loadCairo, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('topbar render', (tester) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    FlutterError.onError = (d) {};
    await tester.runAsync(() async {
      await loadCairo();
      await AppState.init();
      await Bible.load();
      await tester.pumpWidget(host(Scaffold(
        backgroundColor: const Color(0xFF071B3B),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: TopBar(title: 'التكوين 1', color: Colors.white, actions: [
              NxGlassIconButton(icon: const Text('EN', style: TextStyle(color: Color(0xFF20C7E8), fontSize: 15, fontWeight: FontWeight.w800)), onPressed: () {}),
              NxGlassIconButton(icon: const Icon(Icons.bookmark_border, color: Color(0xFF20C7E8), size: 22), onPressed: () {}),
              NxGlassIconButton(icon: const Icon(Icons.apps_rounded, color: Colors.white, size: 22), onPressed: () {}),
              NxGlassIconButton(icon: const Icon(Icons.text_fields, color: Colors.white, size: 22), onPressed: () {}),
              NxGlassIconButton(icon: const Icon(Icons.tune, color: Colors.white, size: 22), onPressed: () {}),
            ]),
          ),
        ),
      )));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();
    await expectLater(find.byType(Scaffold), matchesGoldenFile('full/z48-topbar.png'));
  });
}
