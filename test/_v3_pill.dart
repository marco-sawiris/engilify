import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/glass_button.dart';
import 'package:engilify/newui/v3/v3.dart';
import 'final_test.dart' show host;
import '_v3_phone.dart' show loadFonts;

const Color kBg = Color(0xFF0B0C0E);
const List<String> kPills = ['التكوين ١', 'يوحنا ١', 'لوقا ١'];

Widget rowOf(Widget Function(String) build, {double gap = 10}) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      textDirection: TextDirection.rtl,
      children: [
        for (var i = 0; i < kPills.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          build(kPills[i]),
        ],
      ],
    );

Widget srcRow(NxGlassMode mode, {double em = 13, bool gloss = true}) => rowOf(
      (t) => NxGlassPill(
        label: t,
        em: em,
        mode: mode,
        gloss: gloss ? NxGloss.full : NxGloss.full,
        showGloss: gloss,
        labelColor: Colors.white,
      ),
    );

Widget v3Row() => rowOf((t) => V3SelectChip(t, onTap: () {}));

Widget angleDiag() => Container(
      color: kBg,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final a in [-75.0, 15.0, 105.0, 195.0]) ...[
            caption('rim angle $a'),
            rowOf((t) => NxGlassPill(
                  label: t,
                  em: 13,
                  mode: NxGlassMode.multiply,
                  showGloss: false,
                  rimAngleOverride: a,
                  labelColor: Colors.white,
                )),
          ],
        ],
      ),
    );

Widget caption(String s) => Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 18),
      child: Text(s,
          textDirection: TextDirection.ltr,
          style: const TextStyle(
              fontFamily: 'Cairo', fontSize: 10, color: Color(0xFF6E7681))),
    );

Widget compare() => Container(
      color: kBg,
      padding: const EdgeInsets.fromLTRB(14, 30, 14, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          caption('A  NxGlassPill  mode: multiply'),
          srcRow(NxGlassMode.multiply),
          caption('B  NxGlassPill  multiply, gloss off'),
          srcRow(NxGlassMode.multiply, gloss: false),
          caption('B2  NxGlassPill  mode: full'),
          srcRow(NxGlassMode.full),
          caption('C  v3  V3ClaudeButton (ported, real widget)'),
          v3Row(),
          caption('D  v3  V3SelectChip (dense chip, after port)'),
          rowOf((t) => V3SelectChip(t, onTap: () {})),
        ],
      ),
    );

Widget finalRow() => Container(
      color: kBg,
      padding: const EdgeInsets.fromLTRB(14, 34, 14, 34),
      child: rowOf((t) => V3ClaudeButton(t, em: 16, onTap: () {}), gap: 20),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shot(WidgetTester tester, Widget screen, String name,
      {double h = 200}) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = Size(1080, h * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prevOnError);
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR: ${d.exception}');
    };
    await tester.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await tester.pumpWidget(host(Material(color: kBg, child: Center(child: screen))));
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 250));
    tester.takeException();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('v3/$name.png'));
  }

  testWidgets('pill_angles', (t) => shot(t, angleDiag(), 'pill_angles', h: 420));

  testWidgets('pill_compare', (t) => shot(t, compare(), 'pill_compare', h: 620));
  testWidgets('pill_row', (t) => shot(t, finalRow(), 'pill_row', h: 140));
}
