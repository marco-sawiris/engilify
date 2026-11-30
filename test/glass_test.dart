import 'dart:ui';
import 'package:engilify/widgets.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/tracks.dart';
import 'package:engilify/screens/home_screen.dart';
import 'package:engilify/screens/setup_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'package:engilify/screens/about_screen.dart';
import 'package:engilify/screens/search_screen.dart';
import 'package:engilify/screens/bookmarks_screen.dart';
import 'package:engilify/screens/placeholders.dart';
import 'package:engilify/screens/mangalia_screen.dart';
import 'package:engilify/screens/plan_screen.dart';
import 'package:engilify/screens/progress_screen.dart';
import 'package:engilify/reading_plan.dart';
import 'package:engilify/verse_card.dart';

Future<void> loadCairo() async {
  for (final w in [400, 500, 600, 700, 800]) {
    final data = await rootBundle.load('assets/fonts/Cairo-$w.ttf');
    final loader = FontLoader('Cairo')..addFont(Future.value(data));
    await loader.load();
  }
  try {
    final icons = File('/home/sandbox/toolchain/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
        .readAsBytesSync();
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(icons.buffer)))).load();
  } catch (_) {}
}

Widget host(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: deepNavy,
        colorScheme: const ColorScheme.dark(primary: gold),
        textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Cairo'),
      ),
      builder: (context, c) => Directionality(
        textDirection: TextDirection.rtl,
        child: c ?? const SizedBox(),
      ),
      home: KeyedSubtree(key: UniqueKey(), child: child),
    );

Future<void> shoot(WidgetTester tester, String bg, Widget screen, String name) async {
  AppState.bgId.value = bg;
  await tester.pumpWidget(const SizedBox());
  await tester.runAsync(() async {
    await tester.pumpWidget(host(screen));
    await Future<void>.delayed(const Duration(milliseconds: 1200));
  });
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
  tester.takeException();
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('final/$name.png'));
}


class OldGlass extends StatelessWidget {
  final Widget child; final double radius;
  const OldGlass({super.key, required this.child, this.radius = 28});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: primary.withValues(alpha: 0.24), width: 1.1),
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF071B3B).withValues(alpha: 0.62), const Color(0xFF071B3B).withValues(alpha: 0.82)]),
              boxShadow: [BoxShadow(color: const Color(0xFF030711).withValues(alpha: 0.85), blurRadius: 20, offset: const Offset(0, 4))],
            ),
            child: child,
          ),
        ),
      );
}

Widget demo(bool old) {
  Widget G({required Widget child, double radius = 28}) => old ? OldGlass(radius: radius, child: child) : GlassCard(radius: radius, child: child);
  return Material(
      color: Colors.transparent,
      child: Stack(fit: StackFit.expand, children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF05010F), Color(0xFF0A2A8F), Color(0xFF16A4FF), Color(0xFF7A3CF0)],
            ),
          ),
        ),
        Positioned(top: 160, left: 40, child: Container(width: 230, height: 230, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFF8A2B)))),
        Positioned(top: 420, right: 30, child: Container(width: 260, height: 260, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF29E5C3)))),
        Positioned(top: 760, left: 60, child: Container(width: 240, height: 240, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFF4FA0)))),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(children: [
              const SizedBox(height: 40),
              G(child: const SizedBox(width: double.infinity, height: 90, child: Center(child: Text('الكتاب المقدس', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800))))),
              const SizedBox(height: 18),
              G(child: const SizedBox(width: double.infinity, height: 90, child: Center(child: Text('المنجلية', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800))))),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(child: G(radius: 22, child: const SizedBox(height: 60, child: Center(child: Text('بحث'))))),
                const SizedBox(width: 12),
                Expanded(child: G(radius: 22, child: const SizedBox(height: 60, child: Center(child: Text('العلامات'))))),
              ]),
              const SizedBox(height: 18),
              GlassButton(label: 'اسمع الآن', icon: Icons.play_arrow, onTap: () {}),
            ]),
          ),
        ),
      ]),
    );
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });
  testWidgets('glass', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await shoot(tester, 'v-fire', demo(true), 'glass-before');
    await shoot(tester, 'v-fire', demo(false), 'glass-after');
  });
}
