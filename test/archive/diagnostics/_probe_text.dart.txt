import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('probe', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 1200);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    FlutterError.onError = (d) {};
    await tester.runAsync(() async {
      for (final w in [400, 700]) {
        final d = await rootBundle.load('assets/fonts/Cairo-$w.ttf');
        await (FontLoader('Cairo')..addFont(Future.value(d))).load();
      }
      final d = await rootBundle.load('assets/fonts/Amiri-Regular.ttf');
      await (FontLoader('Amiri')..addFont(Future.value(d))).load();
      final f = File('/home/sandbox/tc/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
      await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(f.readAsBytesSync().buffer)))).load();
      await tester.pumpWidget(host(Scaffold(
        backgroundColor: const Color(0xFF14120F),
        body: Column(children: [
          const Text('بأميري ٢١ سطر طويل جدًا عشان نشوف لو فيه خط تحت السطر ولا لأ، وده كلام زيادة للتأكيد على إن السطر بيلف',
              style: TextStyle(fontFamily: 'Amiri', fontSize: 21, height: 2.0, color: Color(0xFFE9E2D6))),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(children: [
              const TextSpan(text: 'جملة عادية قبل التظليل، '),
              TextSpan(
                  text: 'والجملة اللي عليها تظليل دلوقتي',
                  style: TextStyle(background: Paint()..color = const Color(0xFFD4A95A).withValues(alpha: 0.16))),
              const TextSpan(text: ' وبعدها كلام كمان عشان نشوف السطر اللي بعده.'),
            ]),
            textDirection: TextDirection.rtl,
            style: const TextStyle(fontFamily: 'Amiri', fontSize: 21, height: 2.0, color: Color(0xFFE9E2D6)),
          ),
        ]),
      )));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pump(const Duration(milliseconds: 200));
    final ctx = tester.element(find.byType(Column));
    final dts = DefaultTextStyle.of(ctx).style;
    debugPrint('PROBE default decoration=${dts.decoration} color=${dts.decorationColor} height=${dts.height} family=${dts.fontFamily}');
    tester.takeException();
    await expectLater(find.byType(Scaffold), matchesGoldenFile('look/probe.png'));
  });
}
