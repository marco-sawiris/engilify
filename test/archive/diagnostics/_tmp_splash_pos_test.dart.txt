import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/screens/splash_screen.dart';
import 'final_test.dart' show loadCairo, host;

const _blue = Color(0xFF267AFF);

/// نسخة مطابقة للسبلاش القديمة بالحرف — للمقارنة في مكان النص.
class OldSplash extends StatelessWidget {
  final double progress;
  const OldSplash({super.key, this.progress = 0});
  @override
  Widget build(BuildContext context) {
    final v = progress.clamp(0.0, 1.0);
    final pct = (v * 100).round();
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        LayoutBuilder(builder: (context, c) => Stack(children: [
              Positioned(
                top: c.maxHeight * 0.12,
                left: 0,
                right: 0,
                child: Stack(children: [
                  Image.asset('assets/img/splash.png', fit: BoxFit.fitWidth, alignment: Alignment.topCenter, filterQuality: FilterQuality.high),
                  Positioned(
                    top: 0, left: 0, right: 0, height: c.maxHeight * 0.1,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black, Color(0x00000000)]),
                      ),
                    ),
                  ),
                ]),
              ),
            ])),
        SafeArea(
          child: Column(children: [
            const Spacer(flex: 23),
            const Text('إنجيلى فاى', style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: 0)),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text('كل ما يجمعك بالكتاب المقدس،\nفي مكان واحد',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 16, fontWeight: FontWeight.w300, height: 1.5)),
            ),
            const Spacer(flex: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Column(children: [
                Text('\u2066$pct%\u2069', textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(value: v, minHeight: 4, backgroundColor: const Color(0x33FFFFFF), valueColor: const AlwaysStoppedAnimation(_blue)),
                ),
              ]),
            ),
            const SizedBox(height: 48),
          ]),
        ),
      ]),
    );
  }
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
  });

  testWidgets('splash position compare', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Future<void> shot(Widget w, String n) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(w));
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      await tester.pump(const Duration(milliseconds: 250));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('splashpos/$n.png'));
    }

    await shot(const OldSplash(progress: 0.42), 'old');
    await shot(const SplashScreen(progress: 0.42), 'new');
  });
}
