import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app_state.dart';

/// بورت حرفي لزر الزجاج في `glass-button.html` (مرجع ماركو، ١٩ ديسمبر).
///
/// كل المقاسات هنا بالـ em زي الـCSS: em = حجم خط النص.
/// الطبقات زي المصدر بالترتيب:
///   1) .button-shadow  = حلقة رقيقة متبلمة تحت الزر (بتتحرك وتبهت مع الحالة)
///   2) button          = خلفية linear-gradient(-75deg, .05/.20/.05) + بلور خلفي
///                        + ظلال inset (فوق غامق، تحت أبيض، حلقة بيضاء جوّه)
///   3) button::after   = حافة conic (أقواس سودا 0.5) فوق قاعدة بيضا 0.5،
///                        سمكها border-width، والزاوية بتتغيّر مع الحالة
///   4) span::after     = لمعة بيضا 0.5 بمزج screen، مقاسها 200% وبتتحرك
///   5) المحتوى
/// والحالة كلها: hover = scale(0.975)، active = rotate3d(1,0,0,25deg) بميل
/// ثلاثي الأبعاد + ظل متشدّد، والحركة 400ms cubic-bezier(0.25,1,0.5,1).
class NxGlassCss extends StatelessWidget {
  const NxGlassCss({
    super.key,
    this.label,
    this.icon,
    this.child,
    this.em = 16,
    this.radius,
    this.ink = Colors.white,
    this.press = 0,
    this.hover = 0,
    this.enabled = true,
  });

  final String? label;
  final IconData? icon;

  /// محتوى مخصص (بلاطة/كارت). لو موجود، الاسم والأيقونة بيتجاهلوا.
  final Widget? child;
  final double em;

  /// radius مستطيل مستدير؛ فاضي = pill.
  final double? radius;
  final Color ink;

  /// 0..1 — الضغط (بيحرّك الميل والظل والحافة واللمعة).
  final double press;

  /// 0..1 — هوفر الماوس (scale 0.975 + حافة -125°).
  final double hover;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final e = em;
    final bw = (0.0625 * e).clamp(1.0, 4.0);
    final t = press.clamp(0.0, 1.0);
    final h = hover.clamp(0.0, 1.0);
    final scale = 1 - 0.025 * h * (1 - t);
    final content = child ?? _defaultContent(e);

    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0012)
        ..scaleByDouble(scale, scale, 1, 1)
        ..rotateX(25 * math.pi / 180 * t),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1) الظل: بيتسع 2em حوالين الزر عشان البلور يطلع بره.
          Positioned(
            left: -e,
            top: -e,
            right: -e,
            bottom: -e,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _ShadowPainter(
                  em: e,
                  radius: radius,
                  press: t,
                  hover: h,
                ),
              ),
            ),
          ),
          // 2) الجسم: بلور خلفي + التدرّج + ظلال inset، مقصوص على الشكل.
          Positioned.fill(
            child: ClipRRect(
              borderRadius: _br(radius),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: (h > 0.5 ? 0.01 : 0.125) * e / 2,
                  sigmaY: (h > 0.5 ? 0.01 : 0.125) * e / 2,
                ),
                child: CustomPaint(painter: _BodyPainter(em: e, radius: radius)),
              ),
            ),
          ),
          // 3) الحافة: conic + قاعدة بيضا، سمك bw، نصها بره الحد زي الـmask.
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _BorderPainter(
                  em: e,
                  radius: radius,
                  // -75 عادي/ضغط، -125 هوفر (زي media hover:none بتثبّت -75).
                  angle: -75 - 50 * (h > 0.5 ? (1 - t) : 0),
                ),
              ),
            ),
          ),
          // 4) المحتوى — العنصر غير الموضّع اللي بيحدد مقاس الزر.
          Padding(padding: EdgeInsets.all(bw), child: content),
          // 5) اللمعة فوق المحتوى (screen).
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SheenPainter(
                  em: e,
                  radius: radius,
                  // span::after: -45° عادي، -15° ضغط.
                  angle: -45 + 30 * t,
                  posX: math.max(h > 0.5 ? 0.25 : 0.0, 0.50 * t),
                  posY: 0.50 - 0.35 * t,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultContent(double e) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 1.5 * e, vertical: 0.875 * e),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.rtl,
      children: [
        if (icon != null) ...[
          Icon(icon, size: e * 1.15, color: ink),
          SizedBox(width: 0.45 * e),
        ],
        Text(
          label ?? '',
          textDirection: TextDirection.rtl,
          maxLines: 1,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: e,
            height: 1.25,
            fontWeight: FontWeight.w500,
            color: ink,
            decoration: TextDecoration.none,
            shadows: [
              Shadow(
                color: const Color(0x1A000000),
                blurRadius: 0.5,
                offset: Offset(0, 0.25 * e),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

BorderRadius _br(double? radius) =>
    BorderRadius.circular(radius ?? 999);

RRect _rr(Rect r, double? radius) {
  final rad = math.min(radius ?? 999.0, math.min(r.width, r.height) / 2);
  return RRect.fromRectAndRadius(r, Radius.circular(math.max(0, rad)));
}

/// اتجاه تدرّج CSS: 0° = فوق، وبيلف مع عقارب الساعة.
Offset _cssDir(double deg) {
  final a = deg * math.pi / 180;
  return Offset(math.sin(a), -math.cos(a));
}

LinearGradient _cssLinear(
  double deg,
  List<Color> colors, [
  List<double>? stops,
]) {
  final v = _cssDir(deg);
  return LinearGradient(
    begin: Alignment(-v.dx, -v.dy),
    end: Alignment(v.dx, v.dy),
    colors: colors,
    stops: stops,
  );
}

/// 1) ظل الزر (بيترسم ورا كل حاجة). [body] هو مستطيل الزر جوه مستطيل اتوسّع 2em.
void paintCssShadow(
  Canvas canvas,
  Rect body,
  double em,
  double press,
  double hover,
) {
  if (body.width <= 0 || body.height <= 0) return;
  // الثيم الفاتح: مفيش ظل أسود تحت الزر (ماركو ٢٤/١٢).
  if (AppState.bgById(AppState.bgId.value).light) return;
  // 0 0.25em 0.125em -0.125em rgba(0,0,0,.2)
  final drop = _rr(body.deflate(0.125 * em), null);
  canvas.drawRRect(
    drop.shift(Offset(0, 0.25 * em)),
    Paint()
      ..color = const Color(0x33000000)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.125 * em),
  );
  final top = body.top + (1.5 * em) * (1 - 0.92 * hover * (1 - press));
  final ring = Rect.fromLTWH(
    body.left + 0.125 * em,
    top,
    math.max(0, body.width - 0.25 * em),
    math.max(0, body.height - 0.25 * em),
  );
  if (ring.width <= 0 || ring.height <= 0) return;
  final blur = (hover > 0.5 ? 0.0625 : 0.125) * em;
  final alpha = 1.0 - 0.25 * press;
  canvas.drawRRect(
    _rr(ring.deflate(0.0625 * em), null),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.125 * em
      ..shader = _cssLinear(180, [
        const Color(0xFF000000).withValues(alpha: 0.2 * alpha),
        const Color(0xFF000000).withValues(alpha: 0.1 * alpha),
      ]).createShader(ring)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, math.max(2, blur)),
  );
}

/// 2) جسم الزر: تدرّج -75° + ظلال inset.
void paintCssBody(Canvas canvas, Rect rect, RRect rr, double em) {
  canvas.save();
  canvas.clipRRect(rr);
  canvas.drawRect(
    rect,
    Paint()
      ..shader = _cssLinear(-75, [
        Colors.white.withValues(alpha: 0.02),
        Colors.white.withValues(alpha: 0.08),
        Colors.white.withValues(alpha: 0.02),
      ]).createShader(rect),
  );
  final band = 0.25 * em;
  final top = Rect.fromLTWH(rect.left, rect.top, rect.width, band);
  canvas.drawRect(
    top,
    Paint()
      ..shader = _cssLinear(180, [
        const Color(0xFF000000).withValues(alpha: 0.05),
        const Color(0x00000000),
      ]).createShader(top),
  );
  final bottom =
      Rect.fromLTWH(rect.left, rect.bottom - band, rect.width, band);
  canvas.drawRect(
    bottom,
    Paint()
      ..shader = _cssLinear(0, [
        Colors.white.withValues(alpha: 0.35),
        const Color(0x00FFFFFF),
      ]).createShader(bottom),
  );
  final inset = 0.25 * em;
  final inner = RRect.fromRectAndRadius(
    Rect.fromLTWH(rect.left + inset, rect.top + inset,
        rect.width - 2 * inset, rect.height - 2 * inset),
    Radius.circular(math.max(0, rr.tlRadiusY - inset)),
  );
  if (inner.width > 0 && inner.height > 0) {
    canvas.drawRRect(
      inner.deflate(0.125 * em),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.25 * em
        ..color = Colors.white.withValues(alpha: 0.14)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.1 * em),
    );
  }
  canvas.restore();
}

/// 3) الحافة: قاعدة بيضا 0.5 + قوس conic أسود 0.5، سمكها border-width.
void paintCssBorder(Canvas canvas, Rect rect, RRect rr, double em, double angle) {
  final bw = (0.05 * em).clamp(1.0, 2.5);
  final ring = rr.deflate(bw / 2);
  if (ring.width <= 0 || ring.height <= 0) return;
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = bw;
  canvas.drawRRect(ring, stroke..color = Colors.white.withValues(alpha: 0.32));
  final start = (angle - 90) * math.pi / 180;
  final conic = SweepGradient(
    startAngle: start,
    endAngle: start + 2 * math.pi,
    colors: const [
      Color(0x80000000),
      Color(0x00000000),
      Color(0x00000000),
      Color(0x80000000),
      Color(0x00000000),
      Color(0x00000000),
      Color(0x80000000),
    ],
    stops: const [0.0, 0.05, 0.40, 0.50, 0.60, 0.95, 1.0],
  );
  canvas.drawRRect(ring, stroke..shader = conic.createShader(rect));
  canvas.drawRRect(
    rr.deflate(bw),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = bw / 2
      ..color = Colors.white.withValues(alpha: 0.35),
  );
}

/// 4) اللمعة: تدرّج أبيض 0.5 بمقاس 200%، بيمزج screen، وبيتحرك بالحالة.
void paintCssSheen(
  Canvas canvas,
  Rect rect,
  RRect rr,
  double em,
  double angle,
  double posX,
  double posY, {
  double alpha = 0.5,
}) {
  final bw = (0.0625 * em).clamp(1.0, 4.0);
  final inner = rect.deflate(bw / 2);
  if (inner.width <= 0 || inner.height <= 0) return;
  final img = Rect.fromLTWH(
    inner.left - posX * inner.width,
    inner.top - posY * inner.height,
    inner.width * 2,
    inner.height * 2,
  );
  canvas.saveLayer(inner, Paint()..blendMode = BlendMode.screen);
  canvas.clipRRect(RRect.fromRectAndRadius(inner,
      Radius.circular(math.max(0, rr.tlRadiusY - bw / 2))));
  canvas.drawRect(
    img,
    Paint()
      ..shader = _cssLinear(
        angle,
        [
          const Color(0x00FFFFFF),
          Colors.white.withValues(alpha: alpha),
          Colors.white.withValues(alpha: alpha),
          const Color(0x00FFFFFF),
          const Color(0x00FFFFFF),
        ],
        const [0.0, 0.40, 0.50, 0.55, 1.0],
      ).createShader(img),
  );
  canvas.restore();
}

/// .button-shadow::after — حلقة 0.125em تحت الزر، متبلمة، وبتهت وبتقرب مع الضغط.
class _ShadowPainter extends CustomPainter {
  _ShadowPainter({
    required this.em,
    required this.radius,
    required this.press,
    required this.hover,
  });

  final double em;
  final double? radius;
  final double press;
  final double hover;

  @override
  void paint(Canvas canvas, Size s) {
    final cut = 2 * em;
    paintCssShadow(
      canvas,
      Rect.fromLTWH(cut / 2, cut / 2, s.width - cut, s.height - cut),
      em,
      press,
      hover,
    );
  }

  @override
  bool shouldRepaint(_ShadowPainter old) =>
      old.press != press || old.hover != hover || old.em != em;
}

/// جسم الزر: التدرّج القطري + ظلال inset.
class _BodyPainter extends CustomPainter {
  _BodyPainter({required this.em, required this.radius});

  final double em;
  final double? radius;

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    paintCssBody(canvas, rect, _rr(rect, radius), em);
  }

  @override
  bool shouldRepaint(_BodyPainter old) => old.em != em || old.radius != radius;
}

/// button::after — حافة conic فوق قاعدة بيضا 0.5، سمكها border-width.
class _BorderPainter extends CustomPainter {
  _BorderPainter({required this.em, required this.radius, required this.angle});

  final double em;
  final double? radius;
  final double angle;

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    paintCssBorder(canvas, rect, _rr(rect, radius), em, angle);
  }

  @override
  bool shouldRepaint(_BorderPainter old) =>
      old.angle != angle || old.em != em || old.radius != radius;
}

/// span::after — لمعة بيضا 0.5، مقاسها 200%، بتمزج screen، وبتتحرك.
class _SheenPainter extends CustomPainter {
  _SheenPainter({
    required this.em,
    required this.radius,
    required this.angle,
    required this.posX,
    required this.posY,
  });

  final double em;
  final double? radius;
  final double angle;
  final double posX;
  final double posY;

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    paintCssSheen(canvas, rect, _rr(rect, radius), em, angle, posX, posY,
        alpha: 0.35);
  }

  @override
  bool shouldRepaint(_SheenPainter old) =>
      old.angle != angle ||
      old.posX != posX ||
      old.posY != posY ||
      old.em != em ||
      old.radius != radius;
}
