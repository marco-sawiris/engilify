import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/reading_plan.dart' show arNum;
import 'package:engilify/widgets.dart';
import 'final_test.dart' show loadCairo, host;

Future<void> _loadFamily(String family, List<String> files) async {
  for (final f in files) {
    final data = await rootBundle.load(f);
    final loader = FontLoader(family)..addFont(Future.value(data));
    await loader.load();
  }
}

/// لوحة مقارنة: نفس خلية شبكة الإصحاحات الحقيقية (GlassCard + نفس المقاسات والألوان)
/// بخط مختلف أو بأرقام لاتينية.
class Panel extends StatelessWidget {
  final String label;
  final String? family;
  final bool latin;
  const Panel({super.key, required this.label, this.family, this.latin = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: cyan),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: 8,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 72,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.92,
          ),
          itemBuilder: (context, i) => GlassCard(
            padding: EdgeInsets.zero,
            radius: 16,
            strength: 0.55,
            child: Center(
              child: Text(
                latin ? '${i + 1}' : arNum(i + 1),
                style: TextStyle(
                  fontFamily: family,
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await _loadFamily('Amiri', ['assets/fonts/Amiri-Regular.ttf', 'assets/fonts/Amiri-Bold.ttf']);
    await _loadFamily('Almarai', ['assets/fonts/Almarai-Regular.ttf', 'assets/fonts/Almarai-Bold.ttf']);
    await AppState.init();
  });

  testWidgets('chapter digits options', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(
        Scaffold(
          backgroundColor: const Color(0xFF030711),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('أرقام شبكة الإصحاحات',
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                  SizedBox(height: 4),
                  Text('نفس الخلية والمقاسات واللون من شاشة الإصحاحات',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: Colors.white54)),
                  SizedBox(height: 16),
                  Panel(label: 'دلوقتي — Cairo (أرقام هندية)', family: 'Cairo'),
                  Panel(label: 'اقتراح ١ — Amiri (نفس الأرقام الهندية)', family: 'Amiri'),
                  Panel(label: 'اقتراح ١ب — Almarai (نفس الأرقام الهندية)', family: 'Almarai'),
                  Panel(label: 'اقتراح ٢ — أرقام لاتينية 1 2 3 (Cairo)', latin: true),
                ],
              ),
            ),
          ),
        ),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pump(const Duration(milliseconds: 200));
    tester.takeException();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('statenotes/chapter-digits.png'));
  });
}
