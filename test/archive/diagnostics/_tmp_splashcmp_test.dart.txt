import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/screens/splash_screen.dart';
import 'package:engilify/widgets.dart';
import 'final_test.dart' show loadCairo, host;

/// نسخة السبلاش القديمة بالحرف (من 2ffa55f^): نفس التخطيط، الصورة القديمة.
class _OldSplash extends StatelessWidget {
  final double progress;
  const _OldSplash({this.progress = 0});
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
                  Image.asset('assets/img/splash.png',
                      fit: BoxFit.fitWidth,
                      alignment: Alignment.topCenter,
                      filterQuality: FilterQuality.high),
                ]),
              ),
            ])),
        SafeArea(
          child: Column(children: [
            const Spacer(flex: 23),
            const Text('إنجىلى فاى',
                style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: 0)),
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
                Text('\u2066$pct%\u2069',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                      value: v, minHeight: 4,
                      backgroundColor: const Color(0x33FFFFFF),
                      valueColor: const AlwaysStoppedAnimation(Color(0xFF267AFF))),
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

/// مقترح (مش مطبّق على التطبيق): نفس السبلاش بس النص نازل تحت الصورة.
class _SplashProposal extends StatelessWidget {
  final double progress;
  const _SplashProposal({this.progress = 0});
  @override
  Widget build(BuildContext context) {
    final v = progress.clamp(0.0, 1.0);
    final pct = (v * 100).round();
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        Image.asset(splashImageAsset,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            filterQuality: FilterQuality.high),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x99000000), Color(0x00000000), Color(0x00000000), Color(0x4D000000)],
              stops: [0.0, 0.26, 0.72, 1.0],
            ),
          ),
        ),
        SafeArea(
          child: Column(children: [
            const Spacer(),
            const Text('إنجىلى فاى',
                style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: 0)),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text('كل ما يجمعك بالكتاب المقدس،\nفي مكان واحد',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 16, fontWeight: FontWeight.w300, height: 1.5)),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Column(children: [
                Text('\u2066$pct%\u2069',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                      value: v, minHeight: 4,
                      backgroundColor: const Color(0x33FFFFFF),
                      valueColor: const AlwaysStoppedAnimation(Color(0xFF267AFF))),
                ),
              ]),
            ),
            const SizedBox(height: 12),
          ]),
        ),
      ]),
    );
  }
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    VideoBackdrop.showDiagnostics = false;
    await loadCairo();
    await AppState.init();
  });

  Future<void> shot(WidgetTester tester, Widget w, String name) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(w));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('splashcmp/$name.png'));
  }

  testWidgets('splash old vs current', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await shot(tester, const _OldSplash(progress: 0.62), 'old');
    await shot(tester, const SplashScreen(progress: 0.62), 'current');
    await shot(tester, const _SplashProposal(progress: 0.62), 'proposal');
  });
}
