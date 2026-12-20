// صور وفيديو لزر كلود الزجاجي (بورت glass-button.html).
// 1) states: لوحة الحالات الأربعة (عادي / نازل / مضغوط / راجع).
// 2) video:  فريمات 30fps لضغطة كاملة من نفس الويدجت، وبعدها ffmpeg.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/glass_css.dart';
import 'package:engilify/newui/v3/v3.dart';
import 'final_test.dart' show host;

Future<void> loadFonts() async {
  for (final w in [400, 500, 600, 700, 800]) {
    final d = await rootBundle.load('assets/fonts/Cairo-$w.ttf');
    await (FontLoader('Cairo')..addFont(Future.value(d))).load();
  }
  try {
    final f = File(
        '/home/sandbox/tc/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    final b = f.readAsBytesSync();
    await (FontLoader('MaterialIcons')
          ..addFont(Future.value(ByteData.view(b.buffer))))
        .load();
  } catch (_) {}
}

const _bg = Color(0xFF040A17);

Widget _state(String title, double press, {double hover = 0}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              color: Color(0xFF8A93A6),
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(height: 8),
          NxGlassCss(label: 'توليد', em: 16, press: press, hover: hover),
        ],
      ),
    );

/// لوحة على صورة بحر: بلور حقيقي مقابل نفس الزجاج من غير بلور.
class _Sea extends StatelessWidget {
  const _Sea();
  @override
  Widget build(BuildContext context) {
    final bytes = File('assets/bg/bg-sea.jpg').readAsBytesSync();
    Widget btn(String label, {bool pressed = false, bool blur = true}) =>
        V3Glass(
          radius: 23,
          pressed: pressed,
          child: SizedBox(
            width: 220,
            height: V3.h(46),
            child: Center(
              child: Text(label,
                  style: V3.ui(15, FontWeight.w600, V3.ink)),
            ),
          ),
        );
    Widget plain(String label) => SizedBox(
          width: 220,
          height: V3.h(46),
          child: Center(
            child: Text(label, style: V3.ui(15, FontWeight.w600, V3.ink)),
          ),
        );
    return Material(
      type: MaterialType.transparency,
      child: Stack(fit: StackFit.expand, children: [
      Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true),
      // شبكة نقط زي الـHTML — عشان البلور يبان على تفاصيل صغيرة.
      IgnorePointer(
        child: CustomPaint(painter: _Dots()),
      ),

      Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              btn('زجاج + بلور'),
              const SizedBox(height: 22),
              btn('مضغوط + بلور', pressed: true),
              const SizedBox(height: 22),
              // نفس الزجاج من غير BackdropFilter — للمقارنة بس.
              DecoratedBox(
                decoration: V3Claude.shell(radius: 23),
                child: plain('من غير بلور'),
              ),
            ],
          ),
        ),
      ),
    ]));
  }
}

class _Dots extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.55);
    for (double y = 0; y < s.height; y += 16) {
      for (double x = 0; x < s.width; x += 16) {
        canvas.drawCircle(Offset(x, y), 1.1, p);
      }
    }
  }

  @override
  bool shouldRepaint(_Dots old) => false;
}

/// الزرار الحقيقي بتاع التطبيق: V3Pressable + V3Claude.shell — نفس اللي في
/// شاشة الإعدادات، عشان الفيديو يبيّن الزرار الفعلي مش نسخة.
class _RealChip extends StatelessWidget {
  const _RealChip();
  @override
  Widget build(BuildContext context) => ColoredBox(
        color: _bg,
        child: Material(
          type: MaterialType.transparency,
          child: Center(
          child: Directionality(
            textDirection: TextDirection.rtl,
            // Material عشان النص مايطلعش بخط الديبج الأصفر.
            child: V3Pressable(
              onTap: () {},
              builder: (pressed) => Container(
                width: 230,
                height: V3.h(46),
                alignment: Alignment.center,
                decoration: V3Claude.shell(radius: 23, pressed: pressed),
                child: Text('توليد',
                    style: V3.ui(15, FontWeight.w600, V3.ink)),
              ),
            ),
          ),
        ),
        ),
      );
}

void main() {
  final shotKey = GlobalKey();

  Future<void> boot(WidgetTester t, Widget screen) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR: ${d.exception}');
    };
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await t.pumpWidget(RepaintBoundary(key: shotKey, child: host(screen)));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    for (var i = 0; i < 14; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> save(WidgetTester t, String path, {double ratio = 2}) async {
    final boundary =
        shotKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final bytes = await t.runAsync(() async {
      final img = await boundary.toImage(pixelRatio: ratio);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      img.dispose();
      return bd!.buffer.asUint8List();
    });
    File(path).writeAsBytesSync(bytes!);
  }

  testWidgets('sea', (t) async {
    await boot(t, const _Sea());
    await save(t, '/downloads/glass_sea.png');
  });

  testWidgets('states', (t) async {
    await boot(
      t,
      ColoredBox(
        color: _bg,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _state('عادي', 0),
              _state('نازل', 0.45),
              _state('مضغوط', 1),
              _state('راجع', 0.30),
              _state('هوفر (ماوس)', 0, hover: 1),
            ],
          ),
        ),
      ),
    );
    await save(t, '/downloads/glass_states.png');
  });

  testWidgets('video', (t) async {
    await boot(t, const _RealChip());
    const dir = '/tmp/glassv';
    Directory(dir).createSync(recursive: true);
    var i = 0;
    Future<void> grab(int n) async {
      for (var k = 0; k < n; k++) {
        await t.pump(const Duration(milliseconds: 33));
        await save(t, '$dir/f${i.toString().padLeft(3, '0')}.png', ratio: 1.5);
        i++;
      }
    }

    await grab(15);
    final g = await t.startGesture(t.getCenter(find.text('توليد')));
    await grab(30);
    await g.up();
    await t.pump();
    await grab(30);
  });
}
