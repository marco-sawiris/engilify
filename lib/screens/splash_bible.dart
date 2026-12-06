import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// تلات اتجاهات لشاشة البداية: الموبايل اللي هو إنجيل.
/// كل حاجة مرسومة بالكود (CustomPainter)، مفيش صور.

const Color _navy = Color(0xFF030711);
const Color _leather = Color(0xFF16263F);
const Color _cyan = Color(0xFF20C7E8);
const Color _blue = Color(0xFF267AFF);
const Color _gold = Color(0xFFE0B466);
const Color _ribbon = Color(0xFFB23A48);

const String _appName = 'إنجيلي فاي';
const String _tagline = 'كل ما يجمعك بالكتاب المقدس،\nفي مكان واحد';

TextPainter _text(
  String s,
  double size,
  Color color,
  double maxWidth, {
  FontWeight weight = FontWeight.w600,
  double height = 1.5,
}) {
  return TextPainter(
    text: TextSpan(
        text: s,
        style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: size,
            color: color,
            fontWeight: weight,
            height: height)),
    textDirection: TextDirection.rtl,
    textAlign: TextAlign.center,
  )..layout(maxWidth: maxWidth);
}

void _center(Canvas c, TextPainter tp, Offset at) {
  tp.paint(c, at - Offset(tp.width / 2, tp.height / 2));
}

void _backdrop(Canvas c, Size s) {
  c.drawRect(
    Rect.fromLTWH(0, 0, s.width, s.height),
    Paint()
      ..shader = ui.Gradient.linear(Offset.zero, Offset(0, s.height), [
        const Color(0xFF040A16),
        const Color(0xFF071021),
        const Color(0xFF030711),
      ], [0.0, 0.5, 1.0]),
  );
}

/// جسم الموبايل اللي هو إنجيل: غلاف جلدي، ورق مذهّب باين من الحرف، وعلامة.
void _biblePhone(
  Canvas c,
  Rect body,
  double radius, {
  required String verse,
  required String ref,
  double pageOut = 26,
  bool pagesUp = false,
  bool ribbon = true,
  Color screenTop = const Color(0xFF0B2440),
  Color screenBottom = const Color(0xFF123A5A),
  double verseScale = 0.070,
}) {
  // الورق المذهّب
  final pages = RRect.fromRectAndRadius(
    pagesUp
        ? Rect.fromLTWH(body.left + 9, body.top - pageOut, body.width + 9,
            body.height + pageOut)
        : Rect.fromLTWH(body.left + 6, body.top + 9, body.width + pageOut,
            body.height + 9),
    Radius.circular(radius),
  );
  c.drawRRect(
    pages,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(pages.left, pages.top),
        Offset(pages.right, pages.bottom),
        [const Color(0xFFF7EDD4), const Color(0xFFE2C892), const Color(0xFFB9944E)],
        [0.0, 0.55, 1.0],
      ),
  );
  c.save();
  c.clipRRect(pages);
  final line = Paint()
    ..color = const Color(0x1C5A4320)
    ..strokeWidth = 1;
  for (double y = body.top - pageOut; y < body.bottom + 20; y += 3) {
    c.drawLine(
        Offset(body.left, y), Offset(body.right + pageOut, y + pageOut), line);
  }
  c.restore();
  // حرف الورق المذهّب
  c.drawRRect(
    pages,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = _gold.withValues(alpha: 0.75),
  );

  // الغلاف
  c.drawRRect(
    RRect.fromRectAndRadius(body, Radius.circular(radius)),
    Paint()
      ..shader = ui.Gradient.linear(
        body.topLeft,
        body.bottomRight,
        [const Color(0xFF1E3252), _leather, const Color(0xFF091324)],
        [0.0, 0.42, 1.0],
      ),
  );
  c.drawRRect(
    RRect.fromRectAndRadius(body.deflate(1.4), Radius.circular(radius)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = _cyan.withValues(alpha: 0.26),
  );
  c.drawRRect(
    RRect.fromRectAndRadius(body.deflate(9), Radius.circular(radius * 0.9)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = _gold.withValues(alpha: 0.22),
  );

  // علامة الكتاب
  if (ribbon) {
    final x = body.left + body.width * 0.17;
    final path = Path()
      ..moveTo(x, body.bottom - 2)
      ..lineTo(x + body.width * 0.060, body.bottom - 2)
      ..lineTo(x + body.width * 0.060, body.bottom + body.height * 0.075)
      ..lineTo(x + body.width * 0.030, body.bottom + body.height * 0.052)
      ..lineTo(x, body.bottom + body.height * 0.075)
      ..close();
    c.drawPath(path, Paint()..color = _ribbon);
  }

  // الشاشة
  final screen = body.deflate(radius * 0.34);
  final sr = RRect.fromRectAndRadius(screen, Radius.circular(radius * 0.74));
  c.drawRRect(
    sr,
    Paint()
      ..shader = ui.Gradient.linear(
          screen.topCenter, screen.bottomCenter, [screenTop, screenBottom]),
  );
  c.save();
  c.clipRRect(sr);
  c.drawRect(
    screen,
    Paint()
      ..shader = ui.Gradient.radial(screen.center, screen.width * 0.9, [
        _cyan.withValues(alpha: 0.22),
        const Color(0x0020C7E8),
      ]),
  );
  c.drawRect(
    Rect.fromLTWH(screen.left, screen.top, screen.width * 0.55,
        screen.height * 0.5),
    Paint()
      ..shader = ui.Gradient.linear(screen.topLeft, screen.center, [
        Colors.white.withValues(alpha: 0.06),
        Colors.white.withValues(alpha: 0.0),
      ]),
  );
  if (verse.isNotEmpty) {
    final vt = _text(verse, body.width * verseScale, const Color(0xFFF5FAFF),
        screen.width * 0.82,
        height: 1.65);
    _center(c, vt, screen.center - Offset(0, screen.height * 0.07));
    final rt = _text(ref, body.width * verseScale * 0.62, _cyan,
        screen.width * 0.82,
        weight: FontWeight.w600);
    _center(c, rt, screen.center + Offset(0, screen.height * 0.20));
  }
  final barY = screen.bottom - screen.height * 0.09;
  final barW = screen.width * 0.44;
  final barRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
          center: Offset(screen.center.dx, barY), width: barW, height: 4),
      const Radius.circular(3));
  c.drawRRect(barRect, Paint()..color = Colors.white.withValues(alpha: 0.16));
  c.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromLTWH(barRect.left, barRect.top, barW * 0.42, 4),
        const Radius.circular(3)),
    Paint()..color = _cyan,
  );
  c.restore();
}

void _halo(Canvas c, Size s, Offset at, double r, Color color, double alpha) {
  c.drawRect(
    Rect.fromLTWH(0, 0, s.width, s.height),
    Paint()
      ..shader = ui.Gradient.radial(
          at, r, [color.withValues(alpha: alpha), color.withValues(alpha: 0)]),
  );
}

// ---------------------------------------------------------------- A: واقف
class _PainterA extends CustomPainter {
  const _PainterA();
  @override
  void paint(Canvas c, Size s) {
    _backdrop(c, s);
    final body = Rect.fromCenter(
      center: Offset(s.width * 0.5, s.height * 0.442),
      width: s.width * 0.415,
      height: s.height * 0.395,
    );
    _halo(c, s, body.center, s.width * 0.60, _cyan, 0.16);
    _biblePhone(c, body, s.width * 0.052,
        verse: 'سِرَاجٌ لِرِجْلِي كَلَامُكَ\nوَنُورٌ لِسَبِيلِي.',
        ref: 'مزمور ١١٩: ١٠٥');
    final sh = Offset(body.center.dx, body.bottom + s.height * 0.030);
    c.drawRect(
      Rect.fromCenter(
          center: sh, width: body.width * 1.8, height: s.height * 0.10),
      Paint()
        ..shader = ui.Gradient.radial(sh, body.width * 0.85, [
          Colors.black.withValues(alpha: 0.50),
          Colors.black.withValues(alpha: 0),
        ]),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// --------------------------------------------- B: مايل والورق مفتوح من حرفه
class _PainterB extends CustomPainter {
  const _PainterB();
  @override
  void paint(Canvas c, Size s) {
    _backdrop(c, s);
    final body = Rect.fromCenter(
      center: Offset(s.width * 0.53, s.height * 0.432),
      width: s.width * 0.400,
      height: s.height * 0.380,
    );
    _halo(c, s, Offset(s.width * 0.30, s.height * 0.40), s.width * 0.62, _gold,
        0.13);
    _halo(c, s, Offset(s.width * 0.74, s.height * 0.52), s.width * 0.45, _cyan,
        0.10);

    c.save();
    c.translate(body.center.dx, body.center.dy);
    c.rotate(-0.16);
    c.translate(-body.center.dx, -body.center.dy);

    // حواف ورق إضافية تحت الشمال، زي كتاب مفتوح شوية
    for (int i = 3; i >= 1; i--) {
      final off = i * 9.0;
      final sheet = RRect.fromRectAndRadius(
        Rect.fromLTWH(body.left - off, body.top + 12 + off * 0.6,
            body.width + 20, body.height + 8),
        Radius.circular(s.width * 0.048),
      );
      c.drawRRect(
        sheet,
        Paint()
          ..color = Color.lerp(const Color(0xFFF7EDD4), const Color(0xFFB9944E),
              i / 4.5)!,
      );
      c.drawRRect(
        sheet,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0x2A5A4320),
      );
    }

    _biblePhone(c, body, s.width * 0.050,
        verse: 'فِي ٱلْبَدْءِ كَانَ ٱلْكَلِمَةُ،\nوَٱلْكَلِمَةُ كَانَ عِنْدَ ٱللَّهِ،\nوَكَانَ ٱلْكَلِمَةُ ٱللَّهَ.',
        ref: 'يوحنا ١: ١');
    c.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// --------------------------------------------- C: نايم وشعاع نور طالع منه
class _PainterC extends CustomPainter {
  const _PainterC();
  @override
  void paint(Canvas c, Size s) {
    _backdrop(c, s);
    final body = Rect.fromCenter(
      center: Offset(s.width * 0.5, s.height * 0.572),
      width: s.width * 0.760,
      height: s.height * 0.150,
    );
    final screen = body.deflate(body.height * 0.10);

    // شعاع ناعم طالع من الشاشة
    final beam = Path()
      ..moveTo(screen.left + screen.width * 0.10, screen.top)
      ..lineTo(screen.right - screen.width * 0.10, screen.top)
      ..lineTo(s.width * 0.98, s.height * 0.17)
      ..lineTo(s.width * 0.02, s.height * 0.17)
      ..close();
    c.drawPath(
      beam,
      Paint()
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 34)
        ..shader = ui.Gradient.linear(
          Offset(0, screen.top),
          Offset(0, s.height * 0.17),
          [
            _cyan.withValues(alpha: 0.46),
            _blue.withValues(alpha: 0.20),
            _blue.withValues(alpha: 0.0),
          ],
          [0.0, 0.5, 1.0],
        ),
    );

    final vt = _text(
        'تَعَالَوْا إِلَيَّ يا جَمِيعَ ٱلْمُتْعَبِينَ\nوَٱلثَّقِيلِي ٱلْأَحْمَالِ،\nوَأَنَا أُرِيحُكُمْ.',
        s.width * 0.058,
        const Color(0xFFF6FBFF),
        s.width * 0.66,
        height: 1.7);
    _center(c, vt, Offset(s.width * 0.5, s.height * 0.300));
    final rt = _text('إنجيل متى ١١: ٢٨', s.width * 0.028, _cyan, s.width * 0.6);
    _center(c, rt, Offset(s.width * 0.5, s.height * 0.408));

    c.save();
    c.translate(body.center.dx, body.center.dy);
    c.rotate(-0.05);
    c.translate(-body.center.dx, -body.center.dy);
    _biblePhone(c, body, s.height * 0.042,
        verse: '', ref: '', verseScale: 0.0, pageOut: 20, pagesUp: true,
        ribbon: false);
    c.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// --------------------------------------------------------------- الواجهة
class _SplashShell extends StatelessWidget {
  const _SplashShell({required this.painter, required this.accent});
  final CustomPainter painter;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _navy,
      body: LayoutBuilder(builder: (context, c) {
        final h = c.maxHeight;
        final w = c.maxWidth;
        return Stack(fit: StackFit.expand, children: [
          RepaintBoundary(
              child: CustomPaint(painter: painter, size: Size(w, h))),
          Positioned(
            top: h * 0.700,
            left: 0,
            right: 0,
            child: Text(_appName,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                    fontFamily: 'Cairo',
                    color: Colors.white,
                    fontSize: w * 0.078,
                    fontWeight: FontWeight.w800,
                    height: 1.1)),
          ),
          Positioned(
            top: h * 0.775,
            left: 0,
            right: 0,
            child: Text(_tagline,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                    fontFamily: 'Cairo',
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: w * 0.034,
                    fontWeight: FontWeight.w300,
                    height: 1.6)),
          ),
          Positioned(
            top: h * 0.918,
            left: w * 0.19,
            right: w * 0.19,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: 0.42,
                minHeight: 4,
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}

/// أ — الموبايل واقف في النص، الورق باين من حرفه اليمين.
class SplashBibleA extends StatelessWidget {
  const SplashBibleA({super.key});
  @override
  Widget build(BuildContext context) =>
      const _SplashShell(painter: _PainterA(), accent: _cyan);
}

/// ب — الموبايل مايل والورق مفتوح زي كتاب.
class SplashBibleB extends StatelessWidget {
  const SplashBibleB({super.key});
  @override
  Widget build(BuildContext context) =>
      const _SplashShell(painter: _PainterB(), accent: _blue);
}

/// ج — الموبايل نايم تحت وشعاع نور طالع من شاشته.
class SplashBibleC extends StatelessWidget {
  const SplashBibleC({super.key});
  @override
  Widget build(BuildContext context) =>
      const _SplashShell(painter: _PainterC(), accent: _cyan);
}
