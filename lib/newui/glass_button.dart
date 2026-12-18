import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../liquid_glass.dart';
import 'tokens.dart';

/// بورت لزر الزجاج من مصدر freefrontend «2025-05-29-glass-button».
/// كل المقاسات مبنية على em زي المصدر: em = حجم خط النص.
/// الزجاج أبيض زي المصدر، ولون النص بس من بالِت التطبيق.
enum NxGloss {
  /// زي المصدر: أبيض 0.5 بمزج screen على الجسم كله.
  full,

  /// نفس اللمعة بس 0.25.
  soft,

  /// اللمعة على الحرف بس، مفيش حاجة على الجسم.
  rim,
}

enum NxGlassMode {
  /// زي المصدر بالحرف: سطح أبيض.
  full,

  /// نفس السطح بس مضروب في الخلفية (multiply): الأبيض بيختفي.
  multiply,

  /// من غير تعبئة خالص، الشكل والحافة واللمعة زي ما هما.
  bare,
}

class NxGlassPill extends StatelessWidget {
  const NxGlassPill({
    super.key,
    required this.label,
    this.em = 16,
    this.hover = false,
    this.pressed = false,
    this.labelColor = Nx.navy,
    this.mode = NxGlassMode.full,
    this.labelShadows,
    this.gloss = NxGloss.full,
    this.icon,
    this.pressTilt = true,
    this.showRim = true,
    this.showGloss = true,
    this.glossOnLabel = false,
    this.glossAlpha = 0.5,
    this.rimTopWeight = 0.0,
    this.showSoftShadow = true,
    this.blurSigma,
    this.whiteBlend = BlendMode.srcOver,
    this.insetEdge = 0.0,
    this.insetEdgeBlur = 7,
    this.press,
    this.rimAngleOverride,
    this.sheenOverride,
    this.radius,
    this.child,
  });

  /// زاوية الكونيك من غير اشتقاق من [press] (مرجع glass-button.html:
  /// -75° عادي، -125° هوفر، -75° وهو مضغوط).
  final double? rimAngleOverride;

  /// موضع وزاوية الـsheen فوق النص (المرجع: (0%,50%) -45° عادي،
  /// (25%,50%) هوفر، (50%,15%) -15° مضغوط).
  final ({double angle, double posX, double posY})? sheenOverride;

  /// radius المستطيل المستدير. فاضي = pill (نص الارتفاع) زي كل الأزرار.
  final double? radius;

  /// محتوى مخصص بدل سطر الاسم — بيستخدمه غير الزر (زي بلاطة الكتاب) عشان
  /// ياخد نفس المادة والحافة والحركة بالظبط.
  final Widget? child;

  final String label;
  final double em;
  final bool hover;
  final bool pressed;
  final Color labelColor;
  final NxGlassMode mode;
  final List<Shadow>? labelShadows;
  final NxGloss gloss;
  final IconData? icon;

  /// الضغط في المصدر بيميل الزر 25°؛ زر التطبيق بيتضغط scale 0.98 بدالها.
  final bool pressTilt;

  /// الحافة واللمعة — بيتشالوا في نسخة «من غير الخط الأبيض».
  final bool showRim;
  final bool showGloss;

  /// اللمعة على صندوق النص بس (زي `span::after` في المصدر) بدل جسم الزر
  /// كله. من غيرها شريط اللمعة بيرسم وتد أبيض على كورنر الجسم.
  final bool glossOnLabel;

  /// قوة شريط اللمعة (٠ = مقفول). المصدر ٠٫٥؛ على الجسم الأسود دي بتبان
  /// وتد أبيض، فالتطبيق بيستخدم قيمة أخف بكتير عند السكون.
  final double glossAlpha;

  /// ميل إضافي للحافة: لمعة بيضا فوق بتخفت لحد تحت (صورة ماركو: الحافة
  /// أفتح فوق وأغمق تحت). صفر = الكونيك لوحده زي المصدر.
  final double rimTopWeight;

  /// ظل الزر الخارجي. بيتقفل في زر التطبيق عشان ما يبانش هالة حول الزر.
  final bool showSoftShadow;

  /// بلور الخلفية بالـ sigma. فاضي = حساب المصدر (0.125em).
  final double? blurSigma;

  /// مزج الطبقات البيضاء (التعبئة والحافة) مع اللي ورا الزر. multiply
  /// بيخلّي الأبيض يختفي تمامًا فيبقى زجاج صافي من غير أي لبَن.
  final BlendMode whiteBlend;

  /// ضل غامق ناعم جوّه الحرف — بديل الخط الأبيض. صفر = مقفول.
  final double insetEdge;
  final double insetEdgeBlur;

  /// قيمة الضغط المتحركة من 0 لـ1 (بتجي من NxButton). فاضي = السلوك القديم.
  final double? press;

  double get border => (0.0625 * em).clamp(1.0, 4.0);

  @override
  Widget build(BuildContext context) {
    final b = border;
    final p = press;
    final content =
        child ??
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 1.4 * em,
            vertical: 0.875 * em,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.rtl,
            children: [
              if (icon != null) ...[
                Icon(icon, size: em * 1.15, color: labelColor),
                SizedBox(width: 0.45 * em),
              ],
              Text(
                label,
                textDirection: TextDirection.rtl,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: em,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: labelColor,
                  decoration: TextDecoration.none,
                  shadows:
                      labelShadows ??
                      [
                        Shadow(
                          color: const Color(0x1A000000),
                          blurRadius: 0.05 * em,
                          offset: Offset(0, hover ? 0.025 * em : 0.25 * em),
                        ),
                      ],
                ),
              ),
            ],
          ),
        );

    final blur =
        (blurSigma ?? (hover ? 0.01 * em : (0.125 * em).clamp(1.0, 4.0))) / 2;
    final core = Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: ClipPath(
            clipper: _PillClipper(b, radius),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _GlassSurfacePainter(
              border: b,
              em: em,
              hover: hover,
              pressed: pressed,
              mode: mode,
              whiteShadow: showRim,
              blend: whiteBlend,
              radius: radius,
            ),
          ),
        ),
        if (showRim)
          Positioned.fill(
            child: CustomPaint(
              painter: _RimPainter(
                border: b,
                topWeight: rimTopWeight,
                angle:
                    rimAngleOverride ??
                    (p != null
                        ? -75 - 50 * p
                        : (hover && !pressed ? -125 : -75)),
                blend: whiteBlend,
                radius: radius,
              ),
            ),
          ),
        if (showGloss)
          Positioned.fill(
            child: Padding(
              padding: glossOnLabel ? EdgeInsets.all(b) : EdgeInsets.zero,
              child: CustomPaint(
              painter: _GlossPainter(
                border: glossOnLabel ? 0 : b,
                angle:
                    sheenOverride?.angle ??
                    (p != null ? -45 + 30 * p : (pressed ? -15 : -45)),
                posX:
                    sheenOverride?.posX ??
                    (p != null
                        ? 0.50 * p
                        : (pressed ? 0.50 : (hover ? 0.25 : 0.0))),
                posY:
                    sheenOverride?.posY ??
                    (p != null ? 0.50 - 0.35 * p : (pressed ? 0.15 : 0.50)),
                alpha: gloss == NxGloss.full
                    ? glossAlpha
                    : (pressed && !pressTilt ? 0.45 : 0.25),
                rimOnly: gloss == NxGloss.rim,
                radius: radius,
              ),
            ),
            ),
          ),
        if (insetEdge > 0)
          Positioned.fill(
            child: CustomPaint(
              painter: _InsetEdgePainter(
                border: b,
                alpha: insetEdge,
                blur: insetEdgeBlur,
                radius: radius,
              ),
            ),
          ),
        Padding(padding: EdgeInsets.all(b), child: content),
      ],
    );

    final double tilt;
    final double scale;
    if (p != null) {
      tilt = pressTilt ? p * RefGlass.pressTiltDeg * math.pi / 180 : 0.0;
      scale = 1 - (1 - RefGlass.pressScale) * p;
    } else {
      tilt = pressed && pressTilt ? 25 * math.pi / 180 : 0.0;
      scale = pressed && !pressTilt ? 0.98 : (hover && !pressed ? 0.975 : 1.0);
    }
    return Transform(
      alignment: Alignment.center,
      // الحالة القديمة من غير perspective (زي المصدر). زر التطبيق بيستخدم
      // perspective خفيف عشان الميل ثلاثي الأبعاد فعلاً.
      transform: Matrix4.identity()
        ..setEntry(3, 2, p != null ? RefGlass.pressPerspective : 0)
        ..scaleByDouble(scale, scale, scale, 1)
        ..rotateX(tilt),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (showSoftShadow)
            Positioned.fill(
              child: CustomPaint(
                painter: _SoftShadowPainter(
                  em: em,
                  pressed: pressed,
                  radius: radius,
                ),
              ),
            ),
          core,
        ],
      ),
    );
  }
}

/// حافة بالظل: بلور جوّه الحرف من غير أي أبيض.
class _InsetEdgePainter extends CustomPainter {
  _InsetEdgePainter({
    required this.border,
    required this.alpha,
    required this.blur,
    this.radius,
  });

  final double border;
  final double alpha;
  final double blur;

  /// radius المستطيل المستدير؛ فاضي = pill (نص الارتفاع).
  final double? radius;

  @override
  void paint(Canvas canvas, Size size) {
    final pill = Rect.fromLTWH(
      border,
      border,
      size.width - 2 * border,
      size.height - 2 * border,
    );
    final rr = _rrOf(pill, radius);
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = blur * 2
        ..color = Colors.black.withValues(alpha: alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_InsetEdgePainter old) =>
      old.border != border || old.alpha != alpha || old.blur != blur;
}

class _PillClipper extends CustomClipper<Path> {
  _PillClipper(this.border, this.radius);

  final double border;
  final double? radius;

  @override
  Path getClip(Size size) => Path()
    ..addRRect(
      _rrOf(
        Rect.fromLTWH(
          border,
          border,
          size.width - 2 * border,
          size.height - 2 * border,
        ),
        radius,
      ),
    );

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

RRect _pillOf(Rect r) =>
    RRect.fromRectAndRadius(r, Radius.circular(r.height / 2));

/// نفس الحاجة بradius صريح: البلاطة بتاخد نفس مادة الزر بشكل مستطيل مستدير،
/// والزر بيفضل pill (radius = نص الارتفاع).
RRect _rrOf(Rect r, double? radius) => radius == null
    ? _pillOf(r)
    : RRect.fromRectAndRadius(r, Radius.circular(radius));

Alignment _cssAngle(double deg) {
  final t = deg * math.pi / 180;
  return Alignment(-math.sin(t), math.cos(t));
}

class _GlassSurfacePainter extends CustomPainter {
  _GlassSurfacePainter({
    required this.border,
    required this.em,
    required this.hover,
    required this.pressed,
    required this.mode,
    required this.whiteShadow,
    this.blend = BlendMode.srcOver,
    this.radius,
  });

  final double border;

  /// radius المستطيل المستدير؛ فاضي = pill (نص الارتفاع).
  final double? radius;
  final double em;
  final bool hover;
  final bool pressed;
  final NxGlassMode mode;

  /// ظل أبيض تحت الزر وقت الضغط — بيتشال لما الحافة تتشال.
  final bool whiteShadow;

  /// مزج الطبقات البيضاء مع اللي ورا الزر (multiply = الأبيض يختفي).
  final BlendMode blend;

  @override
  void paint(Canvas canvas, Size size) {
    final multiply = blend != BlendMode.srcOver;
    if (!multiply) {
      _paintBody(canvas, size);
      return;
    }
    canvas.saveLayer(
      (Offset.zero & size).inflate(4 * em),
      Paint()..blendMode = blend,
    );
    _paintBody(canvas, size);
    canvas.restore();
  }

  void _paintBody(Canvas canvas, Size size) {
    final pill = Rect.fromLTWH(
      border,
      border,
      size.width - 2 * border,
      size.height - 2 * border,
    );
    final rr = _rrOf(pill, radius);

    // الظل الخارجي بيتقفل بره الزر في الوضعين الشفافين، عشان مايبانش
    // كبقعة غامقة من جوه الزجاج.
    final outsideOnly = mode != NxGlassMode.full;
    if (outsideOnly) {
      canvas.save();
      canvas.clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect((Offset.zero & size).inflate(4 * em)),
          Path()..addRRect(rr),
        ),
      );
    }

    // 0 0.25em 0.125em -0.125em rgba(0,0,0,0.2)  (وهو اللي بيتغير مع الهوفر والضغط)
    if (pressed) {
      _outer(
        canvas,
        rr,
        0.125 * em,
        0.125 * em,
        -0.125 * em,
        const Color(0x33000000),
      );
      _outer(canvas, rr, 0.225 * em, 0.05 * em, 0, const Color(0x0D000000));
      if (whiteShadow) {
        _outer(canvas, rr, 0.25 * em, 0, 0, const Color(0xBFFFFFFF));
      }
    } else if (hover) {
      _outer(
        canvas,
        rr,
        0.15 * em,
        0.05 * em,
        -0.1 * em,
        const Color(0x40000000),
      );
    } else {
      _outer(
        canvas,
        rr,
        0.25 * em,
        0.125 * em,
        -0.125 * em,
        const Color(0x33000000),
      );
    }
    if (outsideOnly) canvas.restore();

    if (mode == NxGlassMode.bare) {
      // من غير أي تعبئة: البلور والحافة واللمعة بس.
      return;
    }

    // سطح: linear-gradient(-75deg, white .05, white .20, white .05)
    final fill = LinearGradient(
      begin: _cssAngle(-75),
      end: _cssAngle(105),
      colors: const [Color(0x0DFFFFFF), Color(0x33FFFFFF), Color(0x0DFFFFFF)],
      stops: const [0.0, 0.5, 1.0],
    ).createShader(pill);

    if (mode == NxGlassMode.multiply) {
      // كل الطبقات البيضاء بتتضرب في اللي وراها، فالأبيض بيختفي.
      canvas.save();
      canvas.clipRRect(rr);
      canvas.saveLayer(pill, Paint()..blendMode = BlendMode.multiply);
      canvas.drawRRect(rr, Paint()..shader = fill);
      _inset(
        canvas,
        rr,
        Offset(0, -0.125 * em),
        0.125 * em,
        const Color(0x80FFFFFF),
      );
      _insetGlow(canvas, rr, 0.25 * em, 0.1 * em, const Color(0x33FFFFFF));
      canvas.restore();
      canvas.restore();
      // الضل الغامق واللمعة زي المصدر.
      _inset(
        canvas,
        rr,
        Offset(0, 0.125 * em),
        0.125 * em,
        const Color(0x0D000000),
      );
      if (pressed) {
        _inset(
          canvas,
          rr,
          Offset(0, 0.25 * em),
          0.05 * em,
          const Color(0x26000000),
        );
      }
      return;
    }

    canvas.drawRRect(rr, Paint()..shader = fill);

    // inset 0 0.125em 0.125em rgba(0,0,0,0.05) — ضل جوه من فوق
    _inset(
      canvas,
      rr,
      Offset(0, 0.125 * em),
      0.125 * em,
      const Color(0x0D000000),
    );
    // inset 0 -0.125em 0.125em rgba(255,255,255,0.5) — لمعة جوه من تحت
    _inset(
      canvas,
      rr,
      Offset(0, -0.125 * em),
      0.125 * em,
      const Color(0x80FFFFFF),
    );
    // inset 0 0 0.1em 0.25em rgba(255,255,255,0.2) — هالة بيضاء جوه الحرف
    _insetGlow(canvas, rr, 0.25 * em, 0.1 * em, const Color(0x33FFFFFF));
    // inset 0 0.25em 0.05em 0 rgba(0,0,0,0.15) — ضغط بس
    if (pressed) {
      _inset(
        canvas,
        rr,
        Offset(0, 0.25 * em),
        0.05 * em,
        const Color(0x26000000),
      );
    }
  }

  void _outer(
    Canvas c,
    RRect rr,
    double dy,
    double blur,
    double spread,
    Color color,
  ) {
    final r = rr.inflate(spread).shift(Offset(0, dy));
    final p = Paint()..color = color;
    if (blur > 0) p.maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2);
    c.drawRRect(r, p);
  }

  void _inset(Canvas c, RRect rr, Offset off, double blur, Color color) {
    c.save();
    c.clipRRect(rr);
    c.translate(off.dx, off.dy);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(blur * 2, 1)
      ..color = color;
    if (blur > 0) p.maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2);
    c.drawRRect(rr, p);
    c.restore();
  }

  void _insetGlow(Canvas c, RRect rr, double spread, double blur, Color color) {
    c.save();
    c.clipRRect(rr);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = spread * 2
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2);
    c.drawRRect(rr.deflate(spread), p);
    c.restore();
  }

  @override
  bool shouldRepaint(_GlassSurfacePainter old) =>
      old.border != border ||
      old.hover != hover ||
      old.pressed != pressed ||
      old.em != em;
}

class _RimPainter extends CustomPainter {
  _RimPainter({
    required this.border,
    required this.angle,
    this.blend = BlendMode.srcOver,
    this.radius,
    this.topWeight = 0.0,
  });

  /// لمعة بيضا فوق بتخفت لتحت (٠ = مقفول).
  final double topWeight;

  final double border;

  /// radius المستطيل المستدير؛ فاضي = pill (نص الارتفاع).
  final double? radius;
  final double angle;
  final BlendMode blend;

  @override
  void paint(Canvas canvas, Size size) {
    if (blend != BlendMode.srcOver) {
      canvas.saveLayer(
        (Offset.zero & size).inflate(border * 4),
        Paint()..blendMode = blend,
      );
    }
    final pill = Rect.fromLTWH(
      border,
      border,
      size.width - 2 * border,
      size.height - 2 * border,
    );
    final ring = _rrOf(pill.inflate(border / 2), radius);
    // linear-gradient(180deg, white .5, white .5) تحت الكونيك
    canvas.drawRRect(
      ring,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = border
        ..color = const Color(0x80FFFFFF),
    );
    // conic-gradient(from --angle-1 ...)
    final start = (angle - 90) * math.pi / 180;
    final sweep = SweepGradient(
      center: Alignment.center,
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
    ).createShader(Rect.fromCircle(center: pill.center, radius: pill.width));
    canvas.drawRRect(
      ring,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = border
        ..shader = sweep,
    );
    if (topWeight > 0) {
      final top = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.55 * topWeight),
          Colors.white.withValues(alpha: 0.30 * topWeight),
          Colors.white.withValues(alpha: 0.06 * topWeight),
        ],
        stops: const [0.0, 0.45, 0.85],
      ).createShader(pill);
      canvas.drawRRect(
        ring,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = border
          ..shader = top,
      );
    }
    // box-shadow: inset 0 0 0 (border/2) rgba(255,255,255,0.5)
    canvas.drawRRect(
      _rrOf(pill, radius),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = border / 2
        ..color = const Color(0x80FFFFFF),
    );
    if (blend != BlendMode.srcOver) canvas.restore();
  }

  @override
  bool shouldRepaint(_RimPainter old) =>
      old.border != border || old.angle != angle;
}

class _GlossPainter extends CustomPainter {
  _GlossPainter({
    required this.border,
    required this.angle,
    required this.posX,
    required this.posY,
    this.alpha = 0.5,
    this.rimOnly = false,
    this.radius,
  });

  final double border;

  /// radius المستطيل المستدير؛ فاضي = pill (نص الارتفاع).
  final double? radius;
  final double angle;
  final double posX;
  final double posY;
  final double alpha;
  final bool rimOnly;

  @override
  void paint(Canvas canvas, Size size) {
    final inner = Rect.fromLTWH(
      border / 2,
      border / 2,
      size.width - border,
      size.height - border,
    );
    final rr = _rrOf(inner, radius);
    canvas.save();
    if (rimOnly) {
      final band = Path.combine(
        PathOperation.difference,
        Path()..addRRect(rr),
        Path()..addRRect(_rrOf(inner.deflate(3), radius)),
      );
      canvas.clipPath(band);
    } else {
      canvas.clipRRect(rr);
    }
    canvas.saveLayer(inner, Paint()..blendMode = BlendMode.screen);
    final w = inner.width;
    final h = inner.height;
    // background-size: 200% 200% + background-position
    final box = Rect.fromLTWH(
      inner.left - posX * w,
      inner.top - posY * h,
      2 * w,
      2 * h,
    );
    final shader = LinearGradient(
      begin: _cssAngle(angle),
      end: _cssAngle(angle + 180),
      colors: [
        const Color(0x00FFFFFF),
        Colors.white.withValues(alpha: alpha),
        Colors.white.withValues(alpha: alpha),
        const Color(0x00FFFFFF),
        const Color(0x00FFFFFF),
      ],
      stops: const [0.0, 0.40, 0.50, 0.55, 1.0],
    ).createShader(box);
    canvas.drawRect(box, Paint()..shader = shader);
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlossPainter old) =>
      old.border != border ||
      old.angle != angle ||
      old.posX != posX ||
      old.posY != posY ||
      old.alpha != alpha ||
      old.rimOnly != rimOnly;
}

/// .button-shadow: حلقة رقيقة متبلمة تحت الزر
class _SoftShadowPainter extends CustomPainter {
  _SoftShadowPainter({required this.em, required this.pressed, this.radius});

  final double em;
  final bool pressed;

  /// radius المستطيل المستدير؛ فاضي = pill (نص الارتفاع).
  final double? radius;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(
      0.125 * em,
      0.5 * em,
      size.width - 0.25 * em,
      size.height - 0.25 * em,
    );
    final rr = _rrOf(r, radius);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.125 * em
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2)
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x33000000), Color(0x1A000000)],
      ).createShader(r);
    if (pressed) {
      canvas.saveLayer(
        r.inflate(2 * em),
        Paint()..color = const Color(0xBF000000),
      );
    }
    canvas.drawRRect(rr, p);
    if (pressed) canvas.restore();
  }

  @override
  bool shouldRepaint(_SoftShadowPainter old) =>
      old.em != em || old.pressed != pressed;
}

/// لوحة المقارنة: الزر بمقاسه الحقيقي على الكحلي وعلى صورة، وضغط، وتكبير للفحص.
class NxGlassButtonPortBoard extends StatelessWidget {
  const NxGlassButtonPortBoard({super.key});

  static const _photo = 'assets/bg/ph-sea.jpg';
  static const _label = 'ابدأ القراءة';

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Nx.navyDeep,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Nx.gutter, 30, Nx.gutter, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _t('زر الزجاج من المصدر', size: 15, w: FontWeight.w800),
              const SizedBox(height: 2),
              _t(
                'بورت من style.css بتاع freefrontend — مقاس حقيقي em=16',
                size: 10,
                color: Nx.ink70,
              ),
            ],
          ),
        ),
        _panel(
          background: const ColoredBox(color: Nx.navy),
          height: 196,
          children: [
            _state(_label, 'عادي'),
            _state(_label, 'هوفر', hover: true),
          ],
        ),
        const SizedBox(height: 8),
        _panel(
          background: Image.asset(_photo, fit: BoxFit.cover),
          height: 196,
          children: [
            _state(_label, 'عادي'),
            _state(_label, 'هوفر', hover: true),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 168,
          child: Row(
            children: [
              Expanded(
                child: _panel(
                  background: const ColoredBox(color: Nx.navy),
                  height: 168,
                  children: [_state(_label, 'مضغوط على كحلي', pressed: true)],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _panel(
                  background: Image.asset(_photo, fit: BoxFit.cover),
                  height: 168,
                  children: [_state(_label, 'مضغوط على صورة', pressed: true)],
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Container(
          margin: const EdgeInsets.fromLTRB(Nx.gutter, 0, Nx.gutter, 12),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: BoxDecoration(
            color: const Color(0xFF030711).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _t(
                'السطح: تدرّج أبيض 0.05 → 0.20 → 0.05 بزاوية -75° · حواف دائرية كاملة',
                size: 9.5,
              ),
              _t('بلور الخلفية 1.875px (هوفر 0.15px) · الحافة 1px', size: 9.5),
              _t(
                'الحافة: كونيك أسود 0.5 فوق أبيض 0.5، مقصوصة على عرض الحافة، بتلف -75° ← -125°',
                size: 9.5,
              ),
              _t(
                'اللمعة: أبيض 0.5 من 40% لـ 50% بمزج screen، بتزحف 0% ← 25% ← 50%/15%',
                size: 9.5,
              ),
              _t(
                'هوفر scale 0.975 · ضغط rotateX 25° والظل ينزل · ظل ناعم منفصل تحت الزر',
                size: 9.5,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _panel({
    required Widget background,
    required double height,
    required List<Widget> children,
  }) => SizedBox(
    height: height,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(child: background),
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: children,
          ),
        ),
      ],
    ),
  );

  Widget _state(
    String label,
    String caption, {
    bool hover = false,
    bool pressed = false,
  }) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        height: 56,
        child: Center(
          child: NxGlassPill(
            label: label,
            em: 16,
            hover: hover,
            pressed: pressed,
          ),
        ),
      ),
      const SizedBox(height: 12),
      _t(caption, size: 9.5, color: Nx.ink70),
    ],
  );

  static Widget _t(
    String s, {
    double size = 11,
    FontWeight w = FontWeight.w600,
    Color color = Nx.ink,
  }) => Text(
    s,
    textAlign: TextAlign.right,
    style: TextStyle(
      fontFamily: 'Cairo',
      fontSize: size,
      height: 1.5,
      fontWeight: w,
      color: color,
      decoration: TextDecoration.none,
    ),
  );
}

/// تكبير للفحص: الحافة واللمعة والظل.
class NxGlassButtonZoomBoard extends StatelessWidget {
  const NxGlassButtonZoomBoard({super.key});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset('assets/bg/ph-sea.jpg', fit: BoxFit.cover),
      Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'تكبير 2.5× للفحص',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                decoration: TextDecoration.none,
                shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
              ),
            ),
            const SizedBox(height: 30),
            Transform.scale(
              scale: 2.5,
              child: const Center(
                child: NxGlassPill(label: 'ابدأ القراءة', em: 16),
              ),
            ),
            const SizedBox(height: 70),
            Transform.scale(
              scale: 2.5,
              child: const Center(
                child: NxGlassPill(label: 'ابدأ القراءة', em: 16, hover: true),
              ),
            ),
            const SizedBox(height: 70),
            Transform.scale(
              scale: 2.5,
              child: const Center(
                child: NxGlassPill(
                  label: 'ابدأ القراءة',
                  em: 16,
                  pressed: true,
                ),
              ),
            ),
            const Spacer(),
            Text(
              'عادي · هوفر · مضغوط',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                decoration: TextDecoration.none,
                shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// زر الزجاج المشترك: نفس .glass من مرجع liquid-glass (أبيض 0.10 + بلور 4 +
/// حافة 2px أبيض 0.20)، وحواف دائرية كاملة زي الزر الأول، ومن غير أي لون.
class NxGlassSimple extends StatelessWidget {
  const NxGlassSimple({
    super.key,
    required this.label,
    this.em = 16,
    this.pressed = false,
    this.disabled = false,
  });

  final String label;
  final double em;
  final bool pressed;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(100);
    final fill = disabled ? 0.06 : (pressed ? 0.16 : 0.10);
    final rim = Colors.white.withValues(alpha: disabled ? 0.10 : 0.20);
    final text = Colors.white.withValues(alpha: disabled ? 0.35 : 1.0);
    return Transform.scale(
      scale: pressed ? 0.98 : 1.0,
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 2, sigmaY: 2),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 1.4 * em,
              vertical: 0.875 * em,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: fill),
              borderRadius: r,
              border: Border.all(color: rim, width: 2),
            ),
            child: Text(
              label,
              textDirection: TextDirection.rtl,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: em,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: text,
                decoration: TextDecoration.none,
                shadows: const [
                  Shadow(color: Color(0x33000000), blurRadius: 6),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// لوحة الزر المشترك: كحلي وصورة، عادي/مضغوط/معطّل، بمقاسه الحقيقي.
class NxGlassBothBoard extends StatelessWidget {
  const NxGlassBothBoard({super.key});

  static const _photo = 'assets/bg/ph-sea.jpg';

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Nx.navyDeep,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Nx.gutter, 30, Nx.gutter, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _t('زر واحد يرضي المرجعين', size: 15, w: FontWeight.w800),
              const SizedBox(height: 2),
              _t(
                'أبيض 0.10 · بلور 4 · حافة 2px أبيض 0.20 · من غير أي لون · النص أبيض',
                size: 10,
                color: Nx.ink70,
              ),
            ],
          ),
        ),
        _panel(const ColoredBox(color: Nx.navy), [
          _cell('عادي'),
          _cell('مضغوط', pressed: true),
          _cell('معطّل', disabled: true),
        ]),
        const SizedBox(height: 8),
        _panel(Image.asset(_photo, fit: BoxFit.cover), [
          _cell('عادي'),
          _cell('مضغوط', pressed: true),
          _cell('معطّل', disabled: true),
        ]),
        const Spacer(),
        Container(
          margin: const EdgeInsets.fromLTRB(Nx.gutter, 0, Nx.gutter, 12),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: BoxDecoration(
            color: const Color(0xFF030711).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _t(
                'بيتبع المرجع التاني (.glass) بالحرف: تعبئة 0.10 + بلور 4 + حافة 2px بـ 0.20',
                size: 9.5,
              ),
              _t(
                'من الأول خدنا شكل الحبة (radius كامل) بس — الكونيك والحافة اللامعة واللمعة الزحف بتتشال',
                size: 9.5,
              ),
              _t(
                'مضغوط: تعبئة 0.16 + scale 0.98 · معطّل: تعبئة 0.06 وحافة 0.10 ونص 0.35',
                size: 9.5,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _panel(Widget background, List<Widget> children) => SizedBox(
    height: 330,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(child: background),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: children,
        ),
      ],
    ),
  );

  Widget _cell(String caption, {bool pressed = false, bool disabled = false}) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 60,
            child: Center(
              child: NxGlassSimple(
                label: 'ابدأ القراءة',
                em: 16,
                pressed: pressed,
                disabled: disabled,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _t(caption, size: 9.5, color: Nx.ink70),
        ],
      );

  static Widget _t(
    String s, {
    double size = 11,
    FontWeight w = FontWeight.w600,
    Color color = Nx.ink,
  }) => Text(
    s,
    textAlign: TextAlign.right,
    style: TextStyle(
      fontFamily: 'Cairo',
      fontSize: size,
      height: 1.5,
      fontWeight: w,
      color: color,
      decoration: TextDecoration.none,
    ),
  );
}

/// زجاج من غير تعبئة خالص: بلور بس، واختياري حافة 1px خفيفة جدًا.
class NxGlassBare extends StatelessWidget {
  const NxGlassBare({
    super.key,
    required this.label,
    this.em = 16,
    this.rim = false,
    this.pressed = false,
    this.disabled = false,
  });

  final String label;
  final double em;
  final bool rim;
  final bool pressed;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(100);
    final rimColor = Colors.white.withValues(
      alpha: disabled ? 0.06 : (pressed && rim ? 0.16 : 0.10),
    );
    return Transform.scale(
      scale: pressed ? 0.98 : 1.0,
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 2, sigmaY: 2),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 1.4 * em,
              vertical: 0.875 * em,
            ),
            decoration: BoxDecoration(
              borderRadius: r,
              border: rim ? Border.all(color: rimColor, width: 1) : null,
            ),
            child: Text(
              label,
              textDirection: TextDirection.rtl,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: em,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: disabled ? 0.35 : 1.0),
                decoration: TextDecoration.none,
                shadows: const [
                  Shadow(color: Color(0x66000000), blurRadius: 8),
                  Shadow(color: Color(0x4D000000), blurRadius: 2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// لوحة الزجاج من غير تعبئة: نسختين × تلات حالات × كحلي وصورة.
class NxGlassBareBoard extends StatelessWidget {
  const NxGlassBareBoard({super.key});

  static const _photo = 'assets/bg/ph-sea.jpg';

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Nx.navyDeep,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Nx.gutter, 28, Nx.gutter, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _t('زجاج من غير أبيض', size: 15, w: FontWeight.w800),
              const SizedBox(height: 2),
              _t(
                'بلور 4px بس · النص أبيض بظل ناعم · نفس المقاس ونفس الحالات',
                size: 10,
                color: Nx.ink70,
              ),
            ],
          ),
        ),
        _panel(const ColoredBox(color: Nx.navy)),
        const SizedBox(height: 8),
        _panel(Image.asset(_photo, fit: BoxFit.cover)),
        const Spacer(),
        Container(
          margin: const EdgeInsets.fromLTRB(Nx.gutter, 0, Nx.gutter, 12),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: BoxDecoration(
            color: const Color(0xFF030711).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _t('١: بلور بس — من غير تعبئة ومن غير حافة خالص', size: 9.5),
              _t(
                '٢: بلور + حافة 1px أبيض 0.10 (مضغوط 0.16 · معطّل 0.06)',
                size: 9.5,
              ),
              _t(
                'مضغوط في الاتنين: scale 0.98 · معطّل: النص أبيض 0.35',
                size: 9.5,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _panel(Widget background) => SizedBox(
    height: 330,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(child: background),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _row('١ — بلور بس', rim: false),
            const SizedBox(height: 26),
            _row('٢ — بلور + حافة 1px أبيض 0.10', rim: true),
          ],
        ),
      ],
    ),
  );

  Widget _row(String caption, {required bool rim}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(
          right: Nx.gutter,
          left: Nx.gutter,
          bottom: 8,
        ),
        child: _t(caption, size: 9.5, color: Nx.ink70),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _cell('عادي', rim: rim),
          _cell('مضغوط', rim: rim, pressed: true),
          _cell('معطّل', rim: rim, disabled: true),
        ],
      ),
    ],
  );

  Widget _cell(
    String caption, {
    required bool rim,
    bool pressed = false,
    bool disabled = false,
  }) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        height: 52,
        child: Center(
          child: NxGlassBare(
            label: 'ابدأ القراءة',
            em: 16,
            rim: rim,
            pressed: pressed,
            disabled: disabled,
          ),
        ),
      ),
      const SizedBox(height: 8),
      _t(caption, size: 9, color: Nx.ink70),
    ],
  );

  static Widget _t(
    String s, {
    double size = 11,
    FontWeight w = FontWeight.w600,
    Color color = Nx.ink,
  }) => Text(
    s,
    textAlign: TextAlign.right,
    style: TextStyle(
      fontFamily: 'Cairo',
      fontSize: size,
      height: 1.5,
      fontWeight: w,
      color: color,
      decoration: TextDecoration.none,
    ),
  );
}

/// لوحة المقارنة: نفس زر ag92 بالظبط، بس (١) أبيض مضروب في الخلفية
/// و(٢) من غير تعبئة خالص. نفس المقاس ونفس الحالات.
class NxGlassMultiplyBoard extends StatelessWidget {
  const NxGlassMultiplyBoard({super.key});

  static const _photo = 'assets/bg/ph-sea.jpg';
  static const _label = 'ابدأ القراءة';
  static const _shadow = [
    Shadow(color: Color(0x73000000), blurRadius: 9),
    Shadow(color: Color(0x4D000000), blurRadius: 2),
  ];

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Nx.navyDeep,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Nx.gutter, 28, Nx.gutter, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _t('نفس الشكل، من غير أبيض', size: 15, w: FontWeight.w800),
              _t(
                'زر ag92 بالمللي: نفس الحجم ونفس الحالات ونفس الحركة',
                size: 10,
                color: Nx.ink70,
              ),
            ],
          ),
        ),
        _panel(const ColoredBox(color: Nx.navy)),
        const SizedBox(height: 8),
        _panel(Image.asset(_photo, fit: BoxFit.cover)),
        const Spacer(),
        Container(
          margin: const EdgeInsets.fromLTRB(Nx.gutter, 0, Nx.gutter, 12),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: BoxDecoration(
            color: const Color(0xFF030711).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _t(
                '١ multiply: نفس طبقات الأبيض بس مضروبة في الخلفية (BlendMode.multiply)',
                size: 9.5,
              ),
              _t(
                '٢ من غير تعبئة: البلور والحافة الكونيك واللمعة بس',
                size: 9.5,
              ),
              _t(
                'الحالات: عادي · مضغوط (rotateX 25°) · معطّل (النص أبيض 0.35)',
                size: 9.5,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _panel(Widget background) => SizedBox(
    height: 330,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(child: background),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _row('١ — multiply', NxGlassMode.multiply),
            const SizedBox(height: 24),
            _row('٢ — من غير تعبئة', NxGlassMode.bare),
          ],
        ),
      ],
    ),
  );

  Widget _row(String caption, NxGlassMode mode) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(
          right: Nx.gutter,
          left: Nx.gutter,
          bottom: 8,
        ),
        child: _t(caption, size: 9.5, color: Nx.ink70),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _cell('عادي', mode),
          _cell('مضغوط', mode, pressed: true),
          _cell('معطّل', mode, disabled: true),
        ],
      ),
    ],
  );

  Widget _cell(
    String caption,
    NxGlassMode mode, {
    bool pressed = false,
    bool disabled = false,
  }) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        height: 52,
        child: Center(
          child: NxGlassPill(
            label: _label,
            em: 16,
            mode: mode,
            pressed: pressed,
            labelColor: Colors.white.withValues(alpha: disabled ? 0.35 : 1.0),
            labelShadows: _shadow,
          ),
        ),
      ),
      const SizedBox(height: 8),
      _t(caption, size: 9, color: Nx.ink70),
    ],
  );

  static Widget _t(
    String s, {
    double size = 11,
    FontWeight w = FontWeight.w600,
    Color color = Nx.ink,
  }) => Text(
    s,
    textAlign: TextAlign.right,
    style: TextStyle(
      fontFamily: 'Cairo',
      fontSize: size,
      height: 1.5,
      fontWeight: w,
      color: color,
      decoration: TextDecoration.none,
    ),
  );
}

/// لوحة اللمعة: 0.25 على الجسم، أو على الحرف بس — نفس الزر الشفاف.
class NxGlassGlossBoard extends StatelessWidget {
  const NxGlassGlossBoard({super.key});

  static const _photo = 'assets/bg/ph-sea.jpg';
  static const _label = 'ابدأ القراءة';
  static const _shadow = [
    Shadow(color: Color(0x73000000), blurRadius: 9),
    Shadow(color: Color(0x4D000000), blurRadius: 2),
  ];

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Nx.navyDeep,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Nx.gutter, 28, Nx.gutter, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _t('اللمعة من غير أي سطح أبيض', size: 15, w: FontWeight.w800),
              _t(
                'نفس الزر الشفاف: عادي + مضغوط في كل نسخة',
                size: 10,
                color: Nx.ink70,
              ),
            ],
          ),
        ),
        _panel(const ColoredBox(color: Nx.navy)),
        const SizedBox(height: 8),
        _panel(Image.asset(_photo, fit: BoxFit.cover)),
        const Spacer(),
        Container(
          margin: const EdgeInsets.fromLTRB(Nx.gutter, 0, Nx.gutter, 12),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: BoxDecoration(
            color: const Color(0xFF030711).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _t(
                '١ لمعة 0.25 على الجسم · ٢ لمعة على الحرف بس (3px من الحرف)',
                size: 9.5,
              ),
              _t(
                'الاتنين بنفس البلور ونفس الحافة الكونيك ونفس ميل الضغط',
                size: 9.5,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _panel(Widget background) => SizedBox(
    height: 330,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(child: background),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _row('١ — لمعة 0.25', NxGloss.soft),
            const SizedBox(height: 24),
            _row('٢ — لمعة على الحرف بس', NxGloss.rim),
          ],
        ),
      ],
    ),
  );

  Widget _row(String caption, NxGloss gloss) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(
          right: Nx.gutter,
          left: Nx.gutter,
          bottom: 8,
        ),
        child: _t(caption, size: 9.5, color: Nx.ink70),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [_cell('عادي', gloss), _cell('مضغوط', gloss, pressed: true)],
      ),
    ],
  );

  Widget _cell(String caption, NxGloss gloss, {bool pressed = false}) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        height: 52,
        child: Center(
          child: NxGlassPill(
            label: _label,
            em: 16,
            mode: NxGlassMode.bare,
            gloss: gloss,
            pressed: pressed,
            labelColor: Colors.white,
            labelShadows: _shadow,
          ),
        ),
      ),
      const SizedBox(height: 8),
      _t(caption, size: 9, color: Nx.ink70),
    ],
  );

  static Widget _t(
    String s, {
    double size = 11,
    FontWeight w = FontWeight.w600,
    Color color = Nx.ink,
  }) => Text(
    s,
    textAlign: TextAlign.right,
    style: TextStyle(
      fontFamily: 'Cairo',
      fontSize: size,
      height: 1.5,
      fontWeight: w,
      color: color,
      decoration: TextDecoration.none,
    ),
  );
}

/// نسخة من غير الخط الأبيض: بلور + النص بس. عادي ومضغوط على صورة البحر.
class NxGlassNoRimBoard extends StatelessWidget {
  const NxGlassNoRimBoard({super.key});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset('assets/bg/ph-sea.jpg', fit: BoxFit.cover),
      Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'من غير الخط الأبيض',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                decoration: TextDecoration.none,
                shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'بلور + النص بس · نفس المقاس ونفس ضغطة 0.98',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 10,
                color: Color(0xB3FFFFFF),
                decoration: TextDecoration.none,
                shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _cell('عادي', pressed: false),
                _cell('مضغوط', pressed: true),
              ],
            ),
          ],
        ),
      ),
    ],
  );

  Widget _cell(String caption, {required bool pressed}) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NxGlassPill(
        label: 'ابدأ القراءة',
        em: 16,
        mode: NxGlassMode.bare,
        showRim: false,
        showGloss: false,
        pressTilt: false,
        pressed: pressed,
        labelColor: Colors.white,
        labelShadows: const [
          Shadow(color: Color(0x73000000), blurRadius: 9),
          Shadow(color: Color(0x4D000000), blurRadius: 2),
        ],
      ),
      const SizedBox(height: 14),
      Text(
        caption,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 10,
          color: Color(0xB3FFFFFF),
          decoration: TextDecoration.none,
          shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
        ),
      ),
    ],
  );
}

/// قوة الحافة الغامقة: 0.10 / 0.14 / 0.18 على صورة البحر.
class NxInsetEdgeBoard extends StatelessWidget {
  const NxInsetEdgeBoard({super.key});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset('assets/bg/ph-sea.jpg', fit: BoxFit.cover),
      Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'قوة الحافة الغامقة',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                decoration: TextDecoration.none,
                shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'ضل جوّه الحرف، أسود ببلور 7، من غير أي أبيض · نفس الطول ونصف القطر، النص قصير عشان التلاتة يبانوا',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 10,
                color: Color(0xB3FFFFFF),
                decoration: TextDecoration.none,
                shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
              ),
            ),
            const SizedBox(height: 34),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _cell('0.10', 0.10),
                _cell('0.14', 0.14),
                _cell('0.18', 0.18),
              ],
            ),
          ],
        ),
      ),
    ],
  );

  Widget _cell(String caption, double alpha) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NxGlassPill(
        label: 'ابدأ',
        em: 16,
        mode: NxGlassMode.bare,
        showRim: false,
        showGloss: false,
        pressTilt: false,
        insetEdge: alpha,
        labelColor: Colors.white,
        labelShadows: const [
          Shadow(color: Color(0x73000000), blurRadius: 9),
          Shadow(color: Color(0x4D000000), blurRadius: 2),
        ],
      ),
      const SizedBox(height: 14),
      Text(
        caption,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 10,
          color: Color(0xB3FFFFFF),
          decoration: TextDecoration.none,
          shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
        ),
      ),
    ],
  );
}

/// عادي ومضغوط على صورة البحر بالحافة الغامقة.
class NxInsetEdgeStatesBoard extends StatelessWidget {
  const NxInsetEdgeStatesBoard({super.key});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset('assets/bg/ph-sea.jpg', fit: BoxFit.cover),
      Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'الحافة الغامقة: عادي ومضغوط',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                decoration: TextDecoration.none,
                shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'أسود 0.12 ببلور 7 · ضغط scale 0.98 · من غير أي أبيض',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 10,
                color: Color(0xB3FFFFFF),
                decoration: TextDecoration.none,
                shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [_cell('عادي', false), _cell('مضغوط', true)],
            ),
          ],
        ),
      ),
    ],
  );

  Widget _cell(String caption, bool pressed) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NxGlassPill(
        label: 'ابدأ القراءة',
        em: 16,
        mode: NxGlassMode.bare,
        showRim: false,
        showGloss: false,
        pressTilt: false,
        pressed: pressed,
        insetEdge: 0.12,
        labelColor: Colors.white,
        labelShadows: const [
          Shadow(color: Color(0x73000000), blurRadius: 9),
          Shadow(color: Color(0x4D000000), blurRadius: 2),
        ],
      ),
      const SizedBox(height: 14),
      Text(
        caption,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 10,
          color: Color(0xB3FFFFFF),
          decoration: TextDecoration.none,
          shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
        ),
      ),
    ],
  );
}

/// أربع لوحات زي ملف المرجع: لون فاتح، لون غامق، صورة فاتحة، صورة غامقة.
/// في الفاتح بنقارن: نص أبيض (المشكلة) / نص غامق (الحل) / حافة المرجع.
class NxFourPanelBoard extends StatelessWidget {
  const NxFourPanelBoard({super.key});

  static const _label = 'ابدأ القراءة';

  /// نفس ليبل المرجع بالظبط.
  static const _refInk = Color(0xFF323232);

  static const _refShadows = [
    Shadow(color: Color(0x1A000000), blurRadius: 0.8, offset: Offset(0, 4)),
  ];
  static const _whiteShadows = [
    Shadow(color: Color(0x1A000000), blurRadius: 0.8, offset: Offset(0, 4)),
  ];

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: _panel(
                  const ColoredBox(color: Color(0xFFD7D7D7)),
                  AppState.bgById('c-white'),
                  'لون فاتح · D7D7D7',
                ),
              ),
              Expanded(
                child: _panel(
                  const ColoredBox(color: Color(0xFF141417)),
                  AppState.bgById('c-black'),
                  'لون غامق · 141417',
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: _panel(
                  Image.asset(
                    'assets/bg/photo-mist-mountains.jpg',
                    fit: BoxFit.cover,
                  ),
                  AppState.bgById('photo-mist-mountains'),
                  'صورة فاتحة',
                ),
              ),
              Expanded(
                child: _panel(
                  Image.asset('assets/bg/ph-sea.jpg', fit: BoxFit.cover),
                  AppState.bgById('ph-sea'),
                  'صورة غامقة',
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _panel(Widget background, BgTheme bg, String caption) {
    final light = bg.light;
    final ink = light ? _refInk : Colors.white;
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(child: background),
        Center(
          child: NxGlassPill(
            label: _label,
            em: 16,
            labelColor: ink,
            labelShadows: light ? _refShadows : _whiteShadows,
          ),
        ),
        Positioned(
          left: 6,
          right: 6,
          bottom: 8,
          child: Text(
            caption,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: (light ? Colors.black : Colors.white).withValues(
                alpha: 0.55,
              ),
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ],
    );
  }
}

/// سطح زجاجي بنفس مادة زر glass-button.html — بياخد أي محتوى.
/// الزر [NxButton] وبلاطة الكتاب في شبكة الأسفار الاتنين بيتبنوا من هنا،
/// عشان المادة والحافة والحركة تبقى واحدة (ماركو: «البلاطة تحس إنها زرار»).
class NxPressSurface extends StatefulWidget {
  const NxPressSurface({
    super.key,
    this.label,
    this.icon,
    this.child,
    this.onTap,
    this.enabled = true,
    this.em = 16,
    this.ink,
    this.selected = false,
    this.radius,
    this.mode = NxGlassMode.bare,
    this.gloss = NxGloss.rim,
    this.glossOnLabel = false,
    this.glossAlpha = 0.5,
    this.rimTopWeight = 0.0,
  });

  final String? label;
  final IconData? icon;

  /// مادة الزر: bare = شفاف بحافة ولمعة بس (الافتراضي لكل أزرار التطبيق)،
  /// full = بجسم زجاجي أبيض باين (ماركو، ١٥ ديسمبر: أزرار القرّاء).
  final NxGlassMode mode;
  final NxGloss gloss;

  /// اللمعة على صندوق النص بس (زي `span::after` في المصدر).
  final bool glossOnLabel;

  /// قوة شريط اللمعة (٠ = مقفول).
  final double glossAlpha;

  /// لمعة الحافة من فوق (٠ = مقفول).
  final double rimTopWeight;

  /// محتوى مخصص (بلاطة/كارت). لو موجود، الاسم والأيقونة بيتجاهلوا.
  final Widget? child;
  final VoidCallback? onTap;
  final bool enabled;
  final double em;
  final Color? ink;
  final bool selected;

  /// radius مستطيل مستدير؛ فاضي = pill.
  final double? radius;

  @override
  State<NxPressSurface> createState() => _NxPressSurfaceState();
}

class _NxPressSurfaceState extends State<NxPressSurface>
    with SingleTickerProviderStateMixin {
  // كنترولر واحد للضغط 0..1: الدخول سريع (استجابة فورية) والرفع أبطأ شوية
  // (حركة ناعمة). القيمة دي بتغذّي scale والـtilt والـconic والـsheen والظل.
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
    reverseDuration: const Duration(milliseconds: 280),
  );
  late final Animation<double> _curved = CurvedAnimation(
    parent: _press,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeOutCubic,
  );

  bool get _on => widget.enabled && widget.onTap != null;

  /// هوفر الماوس (لو موجود): المرجع بيحرّك الكونيك والـsheen عليه؛
  /// على التاتش مفيش هوفر فالمرجع نفسه يثبّت الكونيك على -75°.
  bool _hover = false;

  void _setHover(bool v) {
    if (_hover != v) setState(() => _hover = v);
  }

  @override
  void didUpdateWidget(covariant NxPressSurface old) {
    super.didUpdateWidget(old);
    // لو الزر اتعطّل وهو مضغوط، يرجع لحالته الأصلية.
    if (!_on && _press.value > 0) _press.reverse();
  }

  void _setPressed(bool down) {
    if (!_on) return;
    if (down) {
      _press.forward();
    } else {
      _press.reverse();
    }
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = _on;
    final color = widget.ink ?? (widget.selected ? Nx.cyan : Colors.white);
    return Semantics(
      button: true,
      label: widget.label,
      child: MouseRegion(
        onEnter: (_) => _setHover(true),
        onExit: (_) => _setHover(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: on ? (_) => _setPressed(true) : null,
          onTapUp: on ? (_) => _setPressed(false) : null,
          onTapCancel: on ? () => _setPressed(false) : null,
          onTap: on ? widget.onTap : null,
          child: AnimatedBuilder(
            animation: _curved,
            builder: (context, _) {
              final press = _curved.value;
              final down = press > 0.5;
              final hover = _hover && !down;
              return NxGlassPill(
                label: widget.label ?? '',
                icon: widget.icon,
                child: widget.child,
                radius: widget.radius,
                em: widget.em,
                // النمط الموحّد لكل أزرار التطبيق (ماركو، ١٢ ديسمبر): جسم
                // شفاف من غير أي تعبئة بيضاء في أي حالة، واللمعة على الحرف بس.
                mode: widget.mode,
                gloss: widget.gloss,
                glossOnLabel: widget.glossOnLabel,
                glossAlpha: widget.glossAlpha,
                rimTopWeight: widget.rimTopWeight,
                showRim: true,
                showSoftShadow: true,
                whiteBlend: BlendMode.srcOver,
                press: press,
                pressed: down,
                // conic: -75° عادي/مضغوط، -125° هوفر
                rimAngleOverride: hover ? -125 : -75,
                // sheen: (0,50%) -45° ← (25,50%) هوفر ← (50,15%) -15° مضغوط
                sheenOverride: (
                  angle: -45 + 30 * press,
                  posX: math.max(hover ? 0.25 : 0.0, 0.50 * press),
                  posY: 0.50 - 0.35 * press,
                ),
                labelColor: color.withValues(alpha: on ? 1.0 : 0.35),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// زر التطبيق الوحيد — نفس [NxPressSurface] بس بمقاس pill ونص.
/// أي زر في التطبيق بيتبني من هنا؛ الشاشات ما تعملش ستايل زر بنفسها.
class NxButton extends StatelessWidget {
  const NxButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.enabled = true,
    this.em = 16,
    this.ink,
    this.selected = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool enabled;
  final double em;
  final Color? ink;

  /// المختار في مجموعة أزرار: لون النص سماوي.
  final bool selected;

  @override
  Widget build(BuildContext context) => NxPressSurface(
    label: label,
    icon: icon,
    onTap: onTap,
    enabled: enabled,
    em: em,
    ink: ink,
    selected: selected,
  );
}
