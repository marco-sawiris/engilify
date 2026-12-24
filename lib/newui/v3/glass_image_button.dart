import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'v3.dart';

class GlassImageButton extends StatefulWidget {
  final ImageProvider image;
  final VoidCallback? onPressed;
  final double size;

  /// عرض/ارتفاع الكارت لو مش مربع (ماركو ٢٤/١٢: كروت السواعي عريضة
  /// في وضع «مستطيلات»). فاضيين = مربع بضلع `size` زي الأصل.
  final double? width;
  final double? height;
  final double borderRadius;
  final double borderWidth;

  /// شدة الدوران للداخل عند الضغط بالراديان (القيمة الافتراضية صغيرة جداً ~ 5 درجات)
  final double pressTiltAngle;

  /// طبقة فوق الصورة جوه الكارت (اسم السفر وعدد الإصحاحات) — بتتحرك مع
  /// الكارت وقت الضغط. إضافة من التطبيق، مابتغيّرش شكل الكارت لوحدها.
  final Widget? overlay;

  /// تكبير الصورة جوه الكارت (١ = زي الأصل). صور السواعي مدالية دايرية
  /// على خلفية دهبي، فالتكبير بيخلي المشهد يملأ الكارت من غير ما تبان
  /// حافة الدايرة (ماركو ٢٤/١٢: «الصور دايرية مش حلوة»).
  final double imageScale;

  /// محاذاة الصورة جوه الكارت. صور الأسفار (بانر عريض) شخصيتها على
  /// الشمال، فالتطبيق بيمرّر centerLeft — الافتراضي زي الملف.
  final Alignment imageAlignment;

  const GlassImageButton({
    super.key,
    required this.image,
    this.onPressed,
    this.size = 180,
    this.width,
    this.height,
    this.borderRadius = 38,
    this.borderWidth = 3.0,
    this.pressTiltAngle = 0.1396, // 8 درجات (ماركو ٢٣/١٢ — ١٥ كتير)
    this.overlay,
    this.imageScale = 1.0,
    this.imageAlignment = Alignment.center,
  });

  @override
  State<GlassImageButton> createState() => _GlassImageButtonState();
}

class _GlassImageButtonState extends State<GlassImageButton>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    // حساب الزوايا والحركات بناءً على الحالة
    // ٠٫٩٤ + ١٥° عشان الضغط يبان على كارت كبير (ماركو ٢٣/١٢).
    final double scale = _isPressed
        ? 0.94
        : (_isHovered ? 0.98 : 1.0);

    final double tiltX = _isPressed ? widget.pressTiltAngle : 0.0;

    // زاوية الإطار المتدرج (conic-gradient -> SweepGradient)
    final double angle1 = _isPressed
        ? -75 * math.pi / 180
        : (_isHovered ? -125 * math.pi / 180 : -75 * math.pi / 180);

    // زاوية وإزاحة اللمعة الزجاجية (glass sheen)
    final Alignment sheenBegin = _isPressed
        ? const Alignment(-0.2, -0.8)
        : (_isHovered ? const Alignment(-0.6, -0.6) : const Alignment(-1.0, -0.4));

    final Alignment sheenEnd = _isPressed
        ? const Alignment(0.8, 0.8)
        : (_isHovered ? const Alignment(0.6, 0.6) : const Alignment(0.2, 0.4));

    const duration = Duration(milliseconds: 350);
    const curve = Curves.easeOutCubic;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onPressed?.call();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: tiltX),
          duration: const Duration(milliseconds: 220),
          curve: curve,
          builder: (context, currentTilt, child) {
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0022) // منظور ثلاثي الأبعاد أوضح مع ميل ١٥°
                ..rotateX(currentTilt),
              child: child,
            );
          },
          child: AnimatedScale(
            scale: scale,
            duration: duration,
            curve: curve,
            child: AnimatedContainer(
              duration: duration,
              curve: curve,
              width: widget.width ?? widget.size,
              height: widget.height ?? widget.size,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                boxShadow: V3.onLight ? const <BoxShadow>[] : [
                  BoxShadow(
                    color: Colors.black.withOpacity(
                      _isPressed ? 0.25 : (_isHovered ? 0.32 : 0.38),
                    ),
                    blurRadius: _isPressed ? 8 : (_isHovered ? 14 : 22),
                    offset: Offset(0, _isPressed ? 3 : (_isHovered ? 6 : 10)),
                    spreadRadius: _isPressed ? -2 : -4,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // 1. الصورة الأساسية
                    widget.imageScale == 1.0
                        ? Image(
                            image: widget.image,
                            fit: BoxFit.cover,
                            alignment: widget.imageAlignment,
                          )
                        : Transform.scale(
                            scale: widget.imageScale,
                            child: Image(
                              image: widget.image,
                              fit: BoxFit.cover,
                              alignment: widget.imageAlignment,
                            ),
                          ),

                    // 2. طبقة اللمعة الزجاجية العلوية (Glass Sheen)
                    IgnorePointer(
                      child: AnimatedContainer(
                        duration: duration,
                        curve: curve,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: sheenBegin,
                            end: sheenEnd,
                            colors: [
                              Colors.white.withOpacity(0.0),
                              Colors.white.withOpacity(_isPressed
                                  ? 0.62
                                  : (_isHovered ? 0.34 : 0.22)),
                              Colors.white.withOpacity(0.0),
                            ],
                            stops: const [0.0, 0.45, 0.65],
                          ),
                        ),
                      ),
                    ),

                    // 3. تظليل داخلي خفيف لإعطاء عمق الزجاج
                    IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(widget.borderRadius),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withOpacity(0.18),
                              Colors.transparent,
                              Colors.black.withOpacity(0.22),
                            ],
                            stops: const [0.0, 0.35, 1.0],
                          ),
                        ),
                      ),
                    ),

                    // 3.5 طبقة التطبيق (اسم السفر) فوق التظليل وتحت الإطار.
                    if (widget.overlay != null)
                      IgnorePointer(child: widget.overlay!),

                    // 4. الإطار الزجاجي المتدرج (Conic Gradient Border)
                    // الحافة رفيعة (١٫٥ من الشاشة) وبتفضل موجودة وقت الضغط،
                    // من غير أي نور زايد — الإحساس بييجي من اللمعة (ماركو ٢٣/١٢).
                    IgnorePointer(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: angle1, end: angle1),
                        duration: const Duration(milliseconds: 450),
                        curve: curve,
                        builder: (context, animatedAngle, _) {
                          return CustomPaint(
                            painter: _GlassBorderPainter(
                              radius: widget.borderRadius,
                              strokeWidth: widget.borderWidth,
                              angle: animatedAngle,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassBorderPainter extends CustomPainter {
  final double radius;
  final double strokeWidth;
  final double angle;

  _GlassBorderPainter({
    required this.radius,
    required this.strokeWidth,
    required this.angle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(radius - strokeWidth / 2),
    );

    final sweepGradient = SweepGradient(
      center: Alignment.center,
      transform: GradientRotation(angle),
      colors: [
        Colors.white.withOpacity(0.75),
        Colors.white.withOpacity(0.08),
        Colors.white.withOpacity(0.65),
        Colors.white.withOpacity(0.08),
        Colors.white.withOpacity(0.75),
      ],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
    );

    final paint = Paint()
      ..shader = sweepGradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _GlassBorderPainter oldDelegate) {
    return oldDelegate.angle != angle ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}