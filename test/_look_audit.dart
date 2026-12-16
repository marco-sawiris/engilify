import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/newui/hub.dart';
import 'package:engilify/newui/settings_screen.dart';
import 'package:engilify/screens/module_screen.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> boot(WidgetTester tester, Widget screen, String name) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({'fontScale': 1.0});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    FlutterError.onError = (d) {};
    await tester.runAsync(() async {
      await loadCairo();
      await AppState.init();
      await Bible.load();
      await tester.pumpWidget(host(screen));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('look/$name.png'));
  }

  testWidgets('home', (t) => boot(t, const NxHubScreen(), 'look-home'));
  testWidgets('settings', (t) => boot(t, const SettingsNxScreen(), 'look-settings'));
  testWidgets('agpeya', (t) async {
    final mod = ContentRegistry.byId('agpeya');
    final e = mod.entries.firstWhere((x) => x.id == 'agpeya-sext');
    await boot(t, EntryScreen(entry: e), 'look-agpeya');
  });
}
