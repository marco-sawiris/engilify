import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/tokens.dart';
import 'package:engilify/newui/widgets.dart';
import 'package:engilify/screens/nx_port_button.dart';
import 'final_test.dart' show loadCairo, host;

const _ot = 46;
const _nt = 27;

Widget _card({required Widget child}) => NxGlassCard(
      radius: Nx.rCard,
      padding: const EdgeInsets.all(16),
      child: child,
    );

Widget _head({String? sub}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.menu_book_rounded, size: 17, color: Nx.cyan),
            const SizedBox(width: 8),
            const Text('الكتاب المقدس', style: Nx.label),
            const Spacer(),
            Text('${_ot + _nt} سفر', style: Nx.uiSmall.copyWith(fontSize: 10.5)),
          ],
        ),
        if (sub != null) ...[
          const SizedBox(height: 4),
          Text(sub, style: Nx.uiSmall.copyWith(fontSize: 10.5)),
        ],
      ],
    );

Widget _testCard(String name, int n, {bool active = false}) => Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: active
            ? const Color(0xFF123A6B)
            : Colors.white.withValues(alpha: 0.03),
        border: Border.all(
          color: active ? Nx.cyan : Nx.hair,
          width: active ? 1.2 : 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(active ? Icons.menu_book_rounded : Icons.auto_stories_rounded,
              size: 18, color: active ? Nx.cyan : Nx.ink70),
          const SizedBox(height: 8),
          Text(name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Nx.ui.copyWith(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text('$n سفر', style: Nx.uiSmall.copyWith(fontSize: 10.5)),
        ],
      ),
    );

// ١ — كتاب واحد، عهدان، المختار أوضح
Widget v1() => _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _head(sub: 'أسفار العهد القديم والعهد الجديد'),
          const Spacer(),
          Row(
            children: [
              Expanded(child: _testCard('العهد القديم', _ot)),
              const SizedBox(width: 10),
              Expanded(child: _testCard('العهد الجديد', _nt, active: true)),
            ],
          ),
        ],
      ),
    );

// ٢ — مدخلان مستقلان، من غير حالة اختيار
Widget v2() => _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _head(),
          const Spacer(),
          Row(
            children: [
              Expanded(child: _entry('العهد القديم', _ot, Icons.auto_stories_rounded)),
              const SizedBox(width: 10),
              Expanded(child: _entry('العهد الجديد', _nt, Icons.menu_book_rounded)),
            ],
          ),
        ],
      ),
    );

Widget _entry(String name, int n, IconData icon) => Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withValues(alpha: 0.03),
        border: Border.all(color: Nx.hair),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Nx.cyan),
          const SizedBox(height: 8),
          Text(name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Nx.ui.copyWith(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text('$n سفر · استعرض الأسفار',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Nx.uiSmall.copyWith(fontSize: 10)),
        ],
      ),
    );

// ٣ — بوابة واحدة
Widget v3() => _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Nx.cyan.withValues(alpha: 0.14),
                  border: Border.all(color: Nx.cyan.withValues(alpha: 0.5)),
                ),
                child: const Icon(Icons.menu_book_rounded, size: 24, color: Nx.cyan),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('الكتاب المقدس', style: Nx.label),
                    const SizedBox(height: 3),
                    Text('أسفار العهد القديم والعهد الجديد',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Nx.uiSmall.copyWith(fontSize: 10.5)),
                  ],
                ),
              ),
              Text('${_ot + _nt} سفر', style: Nx.uiSmall.copyWith(fontSize: 10.5)),
            ],
          ),
          const Spacer(),
          SizedBox(
            height: 44,
            width: double.infinity,
            child: Material(
              color: Nx.cyan,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {},
                child: Center(
                  child: Text('استعرض الكتاب المقدس',
                      style: Nx.ui.copyWith(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Nx.navyDeep)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('العهد القديم ($_ot)',
                  style: Nx.uiSmall.copyWith(fontSize: 10.5, color: Nx.cyan)),
              const SizedBox(width: 14),
              Container(width: 1, height: 10, color: Nx.hair),
              const SizedBox(width: 14),
              Text('العهد الجديد ($_nt)',
                  style: Nx.uiSmall.copyWith(fontSize: 10.5, color: Nx.cyan)),
            ],
          ),
        ],
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    for (final e in {
      'Amiri': ['Amiri-Regular.ttf', 'Amiri-Bold.ttf'],
      'Almarai': ['Almarai-Regular.ttf', 'Almarai-Bold.ttf'],
      'Alexandria': ['Alexandria-300.ttf', 'Alexandria-400.ttf'],
      'ReadexPro': ['ReadexPro-200.ttf', 'ReadexPro-400.ttf'],
    }.entries) {
      final loader = FontLoader(e.key);
      for (final f in e.value) {
        loader.addFont(rootBundle.load('assets/fonts/$f'));
      }
      await loader.load();
    }
    await AppState.init();
    await Bible.load();
  });

  testWidgets('bible card variants', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') || x.contains('UnimplementedError') || x.contains('Unable to load asset') || x.contains('Timer is still pending')) return;
      debugPrint('FLERR bc: $x');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    Future<void> shot(Widget card, String n) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(Scaffold(
          backgroundColor: Nx.navyDeep,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Nx.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 215, child: card),
                ],
              ),
            ),
          ),
        )));
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await tester.pump(const Duration(milliseconds: 200));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/bcard-$n.png'));
    }

    await shot(v1(), 'v1');
    await shot(v2(), 'v2');
    await shot(v3(), 'v3');
  });
}
