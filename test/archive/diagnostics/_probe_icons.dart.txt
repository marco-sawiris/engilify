import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/newui/v3/v3.dart';
import '_shots.dart' show loadFonts;

/// لوحة مقارنة: نفس البار العلوي ٣ مرات بمقاسات أيقونات مختلفة
/// (ماركو ٢٠/١٢: «صغر تاني») — اسم التطبيق ٢١ وشريحة اليوم ١٣ في التلاتة.
class _Rule extends StatelessWidget {
  const _Rule();
  @override
  Widget build(BuildContext context) =>
      Container(height: 1, color: const Color(0x33FFFFFF));
}

class _Board extends StatelessWidget {
  final Uint8List? hero;
  const _Board(this.hero);

  static const _datePill = 'الثاني الأحد من كيهك — 20 ديسمبر';

  Widget _pill() => V3GlassBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x05FFFFFF), Color(0x14FFFFFF), Color(0x05FFFFFF)],
            stops: [0.0, 0.5, 1.0],
          ),
          border: Border.all(color: const Color(0x57FFFFFF), width: 0.7),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.calendar_month_rounded, size: 14, color: V3.cyan),
          const SizedBox(width: 6),
          Text(_datePill,
              style: V3.ui(13, FontWeight.w600, V3.ink).copyWith(fontSize: 13)),
        ]),
      );

  Widget _variant(double s, String tag) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$tag · أيقونات ${s.toInt()}',
              style: V3.ui(12, FontWeight.w700, V3.cyan)
                  .copyWith(fontSize: 12, letterSpacing: 0)),
          const SizedBox(height: 6),
          SizedBox(
            height: 46,
            child: Row(children: [
              V3Cross(size: s),
              const SizedBox(width: 10),
              Text(kAppName,
                  style: V3.ui(26, FontWeight.w800, V3.ink, h: 1.5)
                      .copyWith(fontSize: 21)),
              const Spacer(),
              Icon(Icons.notifications_none_rounded, size: s, color: V3.ink2),
              const SizedBox(width: 14),
              V3IconBtn(Icons.search_rounded,
                  iconSize: s, box: s + 22, raw: true),
            ]),
          ),
          const SizedBox(height: 8),
          Align(
              alignment: AlignmentDirectional.centerStart, child: _pill()),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(children: [
        Positioned.fill(
          child: hero == null
              ? const ColoredBox(color: Color(0xFF0A1B33))
              : ShaderMask(
                  blendMode: BlendMode.multiply,
                  shaderCallback: (r) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF4A5878), Color(0xFF0C2340)],
                  ).createShader(r),
                  child: Image.memory(hero!,
                      fit: BoxFit.cover, alignment: Alignment.topCenter),
                ),
        ),
        Positioned.fill(child: Container(color: const Color(0x4D071B3B))),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _variant(18, 'أ'),
                const _Rule(),
                _variant(16, 'ب'),
                const _Rule(),
                _variant(14, 'ج'),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

void main() {
  testWidgets('ic1 icon sizes', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 1230);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) {};
    Uint8List? hero;
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      final b = await rootBundle.load('assets/home/hero_home.jpg');
      hero = b.buffer.asUint8List();
    });
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(backgroundColor: const Color(0xFF071B3B), body: _Board(hero)),
      ),
    ));
    await t.pump(const Duration(milliseconds: 200));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.pump(const Duration(milliseconds: 200));
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/ic1-icons.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
  });
}
