import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '_shots.dart' show loadFonts;

const _cyan = Color(0xFF35D6E8);

Paint _sp(Size s) => Paint()
  ..color = _cyan
  ..style = PaintingStyle.stroke
  ..strokeWidth = (s.height * 0.075).clamp(1.2, 1.8)
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = StrokeCap.round;

void _capeWings(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final p = _sp(s);
  c.drawPath(
      Path()
        ..moveTo(w * 0.34, h * 0.60)
        ..quadraticBezierTo(w * 0.06, h * 0.70, w * 0.02, h * 0.97)
        ..lineTo(w * 0.24, h * 0.86),
      p);
  c.drawPath(
      Path()
        ..moveTo(w * 0.66, h * 0.60)
        ..quadraticBezierTo(w * 0.94, h * 0.70, w * 0.98, h * 0.97)
        ..lineTo(w * 0.76, h * 0.86),
      p);
}

void _body(Canvas c, Size s) {
  final w = s.width, h = s.height;
  c.drawPath(
      Path()
        ..moveTo(w * 0.28, h * 0.97)
        ..quadraticBezierTo(w * 0.5, h * 0.60, w * 0.72, h * 0.97),
      _sp(s));
}

void _dominoMask(Canvas c, Offset head, double r) {
  c.drawPath(
      Path()
        ..moveTo(head.dx - r * 1.25, head.dy - r * 0.15)
        ..lineTo(head.dx + r * 1.25, head.dy - r * 0.15)
        ..quadraticBezierTo(head.dx + r * 1.15, head.dy + r * 0.75,
            head.dx + r * 0.30, head.dy + r * 0.60)
        ..quadraticBezierTo(head.dx, head.dy + r * 0.35, head.dx - r * 0.30,
            head.dy + r * 0.60)
        ..quadraticBezierTo(head.dx - r * 1.15, head.dy + r * 0.75,
            head.dx - r * 1.25, head.dy - r * 0.15)
        ..close(),
      _sp(Size(r * 4, r * 4)));
}

void _bandMask(Canvas c, Size s, Offset head, double r) {
  c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(head.dx, head.dy + r * 0.08),
              width: r * 2.45,
              height: r * 0.95),
          Radius.circular(r * 0.48)),
      _sp(s));
}

void _star(Canvas c, Offset ctr, double rad, Color col) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final a = -math.pi / 2 + i * math.pi / 5;
    final rr = i.isEven ? rad : rad * 0.45;
    final pt = Offset(ctr.dx + rr * math.cos(a), ctr.dy + rr * math.sin(a));
    i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
  }
  path.close();
  c.drawPath(path, Paint()..color = col);
}

/// أيقونة ولد بطل: 1 قناع دومينو + برنص، 2 برنص طاير على جنب، 3 قناع عريض + نجمة.
void paintBoy(Canvas c, Size s, int v) {
  final w = s.width, h = s.height;
  final p = _sp(s);
  switch (v) {
    case 1:
      _capeWings(c, s);
      _body(c, s);
      final head = Offset(w * 0.5, h * 0.31);
      final r = h * 0.185;
      c.drawCircle(head, r, p);
      _dominoMask(c, head, r);
    case 2:
      final head = Offset(w * 0.42, h * 0.30);
      final r = h * 0.17;
      c.drawPath(
          Path()
            ..moveTo(w * 0.50, h * 0.55)
            ..quadraticBezierTo(w * 0.86, h * 0.50, w * 0.98, h * 0.74)
            ..quadraticBezierTo(w * 0.80, h * 0.96, w * 0.58, h * 0.80)
            ..close(),
          p);
      c.drawPath(
          Path()
            ..moveTo(w * 0.26, h * 0.97)
            ..quadraticBezierTo(w * 0.36, h * 0.60, w * 0.52, h * 0.97),
          p);
      c.drawCircle(head, r, p);
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset(head.dx, head.dy + r * 0.08),
                  width: r * 2.4,
                  height: r * 0.92),
              Radius.circular(r * 0.46)),
          p);
    default:
      _capeWings(c, s);
      _body(c, s);
      final head = Offset(w * 0.5, h * 0.31);
      final r = h * 0.185;
      c.drawCircle(head, r, p);
      _bandMask(c, s, head, r);
      _star(c, Offset(w * 0.5, h * 0.82), h * 0.11, _cyan);
  }
}

/// أيقونة ملكة: 1 تاج بثلاث قمم ولولي، 2 تاج بجوهرة في النص، 3 تاج بحجاب.
void paintQueen(Canvas c, Size s, int v) {
  final w = s.width, h = s.height;
  final p = _sp(s);
  switch (v) {
    case 1:
      final path = Path()
        ..moveTo(w * 0.10, h * 0.80)
        ..lineTo(w * 0.10, h * 0.34)
        ..lineTo(w * 0.32, h * 0.56)
        ..lineTo(w * 0.50, h * 0.18)
        ..lineTo(w * 0.68, h * 0.56)
        ..lineTo(w * 0.90, h * 0.34)
        ..lineTo(w * 0.90, h * 0.80)
        ..close();
      c.drawPath(path, p);
      for (final dx in [0.10, 0.50, 0.90]) {
        c.drawCircle(Offset(w * dx, h * (dx == 0.50 ? 0.10 : 0.26)),
            w * 0.05, Paint()..color = _cyan);
      }
    case 2:
      c.drawPath(
          Path()
            ..moveTo(w * 0.08, h * 0.72)
            ..quadraticBezierTo(w * 0.50, h * 0.44, w * 0.92, h * 0.72),
          p);
      c.drawPath(
          Path()
            ..moveTo(w * 0.08, h * 0.72)
            ..lineTo(w * 0.92, h * 0.72),
          p);
      for (final dx in [0.22, 0.78]) {
        c.drawCircle(Offset(w * dx, h * 0.50), w * 0.06, p);
      }
      // جوهرة في النص.
      c.drawPath(
          Path()
            ..moveTo(w * 0.50, h * 0.16)
            ..lineTo(w * 0.64, h * 0.36)
            ..lineTo(w * 0.50, h * 0.56)
            ..lineTo(w * 0.36, h * 0.36)
            ..close(),
          p);
    default:
      final path = Path()
        ..moveTo(w * 0.14, h * 0.74)
        ..lineTo(w * 0.14, h * 0.34)
        ..lineTo(w * 0.32, h * 0.54)
        ..lineTo(w * 0.50, h * 0.20)
        ..lineTo(w * 0.68, h * 0.54)
        ..lineTo(w * 0.86, h * 0.34)
        ..lineTo(w * 0.86, h * 0.74)
        ..close();
      c.drawPath(path, p);
      c.drawCircle(Offset(w * 0.50, h * 0.12), w * 0.045, Paint()..color = _cyan);
      // حجاب نازل من جنب التاج.
      c.drawPath(
          Path()
            ..moveTo(w * 0.14, h * 0.74)
            ..quadraticBezierTo(w * 0.06, h * 0.90, w * 0.18, h * 0.99),
          p);
      c.drawPath(
          Path()
            ..moveTo(w * 0.86, h * 0.74)
            ..quadraticBezierTo(w * 0.94, h * 0.90, w * 0.82, h * 0.99),
          p);
  }
}

class _Icon extends StatelessWidget {
  final int v;
  final bool queen;
  final double h;
  const _Icon(this.v, {this.queen = false, required this.h});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: h * 1.15,
        height: h,
        child: CustomPaint(
            painter: _P(v, queen)),
      );
}

class _P extends CustomPainter {
  final int v;
  final bool queen;
  _P(this.v, this.queen);
  @override
  void paint(Canvas c, Size s) =>
      queen ? paintQueen(c, s, v) : paintBoy(c, s, v);
  @override
  bool shouldRepaint(covariant _P o) => o.v != v || o.queen != queen;
}

Widget _cell(String n, int v, bool queen) => Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
          color: const Color(0x14FFFFFF),
          borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _Icon(v, queen: queen, h: 40),
          const SizedBox(width: 12),
          _Icon(v, queen: queen, h: 24),
        ]),
        const SizedBox(height: 6),
        Text(n,
            style: const TextStyle(
                color: Colors.white, fontFamily: 'Cairo', fontSize: 15)),
      ]),
    );

Widget _section(String title, bool queen) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
                color: _cyan, fontFamily: 'Cairo', fontSize: 15)),
        const SizedBox(height: 8),
        Row(children: [
          for (var i = 1; i <= 3; i++) ...[
            Expanded(child: _cell('$i', i, queen)),
            if (i < 3) const SizedBox(width: 8),
          ],
        ]),
      ],
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('variants', (t) async {
    t.view.physicalSize = const Size(1080, 1400);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    await t.runAsync(loadFonts);

    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            color: const Color(0xFF0B1220),
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _section('ولد بطل', false),
                const SizedBox(height: 18),
                _section('الملكة', true),
              ],
            ),
          ),
        )));
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await boundary.toImage(pixelRatio: 3.0);
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    File('test/shots/icon-variants.png')
        .writeAsBytesSync(bd!.buffer.asUint8List());
    print('SHOT icon-variants ok');
  });
}
