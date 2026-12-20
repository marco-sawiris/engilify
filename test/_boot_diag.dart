import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/main.dart';

/// تشخيص الشاشة البيضة: بنشغّل جذر التطبيق الحقيقي (EngilifyApp → _Boot)
/// بنفس ترتيب الإقلاع، ونطبع أي استثناء بيحصل — مش بنسكته زي رندرات الشاشات.
void main() {
  testWidgets('boot the real app root', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final ch in const [
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global',
      'flutter.io/videoPlayer',
      'plugins.flutter.io/path_provider',
    ]) {
      m.setMockMethodCallHandler(MethodChannel(ch), (c) async => null);
    }
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);

    final errors = <String>[];
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      errors.add('${d.exceptionAsString()} @@ ${d.stack.toString().split("\n").take(10).join(" | ")}');
    };
    addTearDown(() => FlutterError.onError = prev);

    await t.pumpWidget(const EngilifyApp());
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 400));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await t.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 400));
    }

    // ignore: avoid_print
    print('BOOT_ERRORS=${errors.length}');
    for (final e in errors.take(6)) {
      // ignore: avoid_print
      print('BOOT_ERROR: ${e.split('\n').take(3).join(' / ')}');
    }
    // ignore: avoid_print
    print('TAKE_EXCEPTION=${t.takeException()}');
    final home = find.text('إنجليفاي').evaluate().isNotEmpty;
    // ignore: avoid_print
    print('HOME_TEXT_FOUND=$home');
  });
}
