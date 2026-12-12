import 'dart:math' as math;

import 'package:flutter/material.dart';

/// أيقونة بردية/مخطوطة ملفوفة — مرسومة بالكود على شكل الصورة المرجعية:
/// ورقة طولية أطرافها مستقيمة، لفة مدوّرة في الركن الشمال العلوي،
/// ولفة أفقية تحت الورقة ممتدة لليمين، وجوه الورقة ٤ سطور (أولهم متقطّع).
///
/// الإحداثيات كلها على شبكة عرض ١٠٠ (والارتفاع ١٠٧.٤) مأخوذة بالقياس من
/// الصورة المرجعية، عشان الشكل يفضل هو نفسه على أي مقاس.
class NxScrollIcon extends StatelessWidget {
  final double size;
  final Color color;

  /// سُمك الخط بوحدات البكسل. لو null: يتحسب تلقائيًا 1.9% من المقاس
  /// (نسبة المرجع) وبحد أدنى 1px عشان يفضل باين على 16px.
  final double? stroke;

  const NxScrollIcon({
    super.key,
    this.size = 16,
    this.color = Colors.white,
    this.stroke,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _ScrollPainter(color: color, stroke: stroke),
  );
}

class _ScrollPainter extends CustomPainter {
  final Color color;
  final double? stroke;
  const _ScrollPainter({required this.color, required this.stroke});

  // ---- قياسات المرجع (شبكة عرض ١٠٠) ----
  static const _w = 100.0; // عرض منطقة الرسم
  static const _h = 107.4; // ارتفاع منطقة الرسم
  static const _sheetL = 18.7;
  static const _sheetR = 88.3;
  static const _sheetT = 0.6;
  static const _sheetB = 86.4;
  static const _rollR = 9.35; // نصف قطر لفة الركن العلوي
  static const _rollCx = _sheetL - _rollR; // 9.35
  static const _rollCy = _sheetT + _rollR; // 9.95
  static const _tubeR = 10.8; // نصف قطر لفة تحت الورقة
  static const _tubeCy = 97.2;
  static const _tubeRight = 89.3; // مركز طرف اللفة اليمين

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / _h; // الارتفاع هو البُعد الأكبر
    final dx = (size.width - _w * k) / 2;
    final dy = (size.height - _h * k) / 2;
    double X(double x) => dx + x * k;
    double Y(double y) => dy + y * k;
    Offset P(double x, double y) => Offset(X(x), Y(y));

    // حلزون حقيقي: مسار واحد بيلف لجوه.
    Path spiral(double cx, double cy, double r0, double r1, double turns,
        double start) {
      final path = Path();
      const steps = 64;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final a = start + turns * 2 * math.pi * t;
        final r = r0 + (r1 - r0) * t;
        final pt = P(cx + r * math.cos(a), cy + r * math.sin(a));
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      return path;
    }

    final sw = stroke ?? math.max(1.0, size.width * 0.019);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // الورقة: حد فوق مستقيم من لفة الركن لليمين، حد يمين نازل،
    // حد شمال من تحت اللفة لحد آخر اللفة السفلية.
    canvas.drawLine(P(_rollCx, _sheetT), P(_sheetR, _sheetT), p);
    canvas.drawLine(P(_sheetR, _sheetT), P(_sheetR, _sheetB), p);
    canvas.drawLine(P(_sheetL, _rollCy), P(_sheetL, _tubeCy + _tubeR - 3), p);

    // لفة الركن العلوي + الدايرة الملفوفة جواها.
    canvas.drawCircle(P(_rollCx, _rollCy), _rollR * k, p);
    canvas.drawPath(
      spiral(_rollCx, _rollCy, 7.5, 1.9, 1.85, -math.pi / 2),
      p,
    );

    // اللفة اللي تحت: شريطين أفقيين وطرف يمين مدوّر، والشمال مقفول بحد الورقة.
    final rect = Rect.fromLTRB(
      X(_sheetL),
      Y(_tubeCy - _tubeR),
      X(_tubeRight),
      Y(_tubeCy + _tubeR),
    );
    // حد الورقة تحت: قوس خفيف نازل في النص (زي المرجع)، مش خط مستقيم.
    final bottomEdge = Path()
      ..moveTo(X(_sheetL), Y(_sheetB))
      ..quadraticBezierTo(
        X((_sheetL + _tubeRight) / 2),
        Y(_sheetB + 2.2),
        X(_tubeRight),
        Y(_sheetB),
      );
    canvas.drawPath(bottomEdge, p);
    canvas.drawLine(
      Offset(X(_sheetL + 3), Y(_tubeCy + _tubeR)),
      Offset(X(_tubeRight), Y(_tubeCy + _tubeR)),
      p,
    );
    // ركن شمال-تحت مدوّر شوية زي المرجع.
    canvas.drawArc(
      Rect.fromCircle(
        center: P(_sheetL + 3, _tubeCy + _tubeR - 3),
        radius: 3 * k,
      ),
      math.pi,
      -math.pi / 2,
      false,
      p,
    );
    canvas.drawArc(
      Rect.fromCircle(center: P(_tubeRight, _tubeCy), radius: _tubeR * k),
      -math.pi / 2,
      math.pi,
      false,
      p,
    );
    // دايرة ملفوفة جوه طرف اللفة الشمال.
    canvas.drawPath(
      spiral(_sheetL + 8.2, _tubeCy, 7.4, 1.9, 1.85, math.pi),
      p,
    );
    // (rect مستخدم للتأكيد على حدود اللفة وقت التطوير)
    assert(rect.width > 0);

    // ٤ سطور: أولهم متقطّع ٣ شرطات، والباقي متصل بأطوال مختلفة ومزاح لليمين.
    final thin = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // السطر الأول متقطّع ٣ شرطات.
    for (final seg in const [
      [25.0, 33.9],
      [44.0, 55.4],
      [61.7, 78.2],
    ]) {
      canvas.drawLine(P(seg[0], 8.5), P(seg[1], 8.5), thin);
    }
    // ٥ سطور متصلة بأطوال مختلفة ومزاحة يمين.
    canvas.drawLine(P(37.7, 27.5), P(78.2, 27.5), thin);
    canvas.drawLine(P(26.3, 37.7), P(49.1, 37.7), thin);
    canvas.drawLine(P(27.5, 47.8), P(78.2, 47.8), thin);
    canvas.drawLine(P(44.0, 59.2), P(79.4, 59.2), thin);
    canvas.drawLine(P(32.6, 68.7), P(75.7, 68.7), thin);
  }

  @override
  bool shouldRepaint(_ScrollPainter old) =>
      old.color != color || old.stroke != stroke;
}

/// أيقونة عهد الكتاب: بردية (Flaticon) للعهد القديم، وكتاب للعهد الجديد.
class NxBibleChipIcon extends StatelessWidget {
  final bool oldTestament;
  final Color color;
  final double size;
  const NxBibleChipIcon({
    super.key,
    required this.oldTestament,
    required this.color,
    this.size = 16,
  });

  @override
  Widget build(BuildContext context) {
    if (!oldTestament) {
      return Icon(Icons.menu_book_rounded, size: size - 2, color: color);
    }
    // الأيقونة الجاهزة من Flaticon، متلوّنة بـsrcIn (أسود + شفاف).
    return Image.asset(
      'assets/icons/scroll_ot.png',
      width: size,
      height: size,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      filterQuality: FilterQuality.high,
    );
  }
}
