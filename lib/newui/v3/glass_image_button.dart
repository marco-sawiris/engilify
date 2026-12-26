import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'v3.dart';
import '../../glass_core/glass_press.dart';

class GlassImageButton extends StatelessWidget {
  final ImageProvider image;
  final VoidCallback? onPressed;
  final double size;

  /// عرض/ارتفاع الكارت لو مش مربع (ماركو ٢٤/١٢: كروت السواعي عريضة
  /// في وضع «مستطيلات»). فاضيين = مربع بضلع `size` زي الأصل.
  final double? width;
  final double? height;
  final double borderRadius;
  final double borderWidth;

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
    this.overlay,
    this.imageScale = 1.0,
    this.imageAlignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GlassPress(
        onTap: onPressed,
        radius: borderRadius,
        child: Container(
          width: width ?? size,
          height: height ?? size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: V3.onLight
                ? const <BoxShadow>[]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.38),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                      spreadRadius: -4,
                    ),
                  ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. الصورة الأساسية
                imageScale == 1.0
                    ? Image(
                        image: image,
                        fit: BoxFit.cover,
                        alignment: imageAlignment,
                      )
                    : Transform.scale(
                        scale: imageScale,
                        child: Image(
                          image: image,
                          fit: BoxFit.cover,
                          alignment: imageAlignment,
                        ),
                      ),

                // 2. طبقة اللمعة الزجاجية العلوية (Glass Sheen)
                IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: const Alignment(-1.0, -0.4),
                        end: const Alignment(0.2, 0.4),
                        colors: [
                          Colors.white.withOpacity(0.0),
                          Colors.white.withOpacity(0.22),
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
                      borderRadius: BorderRadius.circular(borderRadius),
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
                if (overlay != null) IgnorePointer(child: overlay!),

                // 4. الإطار الزجاجي المتدرج (Conic Gradient Border)
                // الحافة رفيعة (١٫٥ من الشاشة) وبتفضل موجودة وقت الضغط،
                // من غير أي نور زايد — الإحساس بييجي من اللمعة (ماركو ٢٣/١٢).
                IgnorePointer(
                  child: CustomPaint(
                    painter: _GlassBorderPainter(
                      radius: borderRadius,
                      strokeWidth: borderWidth,
                      angle: -75 * math.pi / 180,
                    ),
                  ),
                ),
              ],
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
