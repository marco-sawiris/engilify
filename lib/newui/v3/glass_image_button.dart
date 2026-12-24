import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../glass_core/glass_core.dart';

class GlassImageButton extends StatefulWidget {
  final ImageProvider image;
  final VoidCallback? onPressed;
  final double size;
  final double borderRadius;
  final double borderWidth;

  /// شدة الدوران للداخل عند الضغط بالراديان (٨ درجات من GlassTokens).
  final double pressTiltAngle;

  /// طبقة فوق الصورة جوه الكارت (اسم السفر وعدد الإصحاحات) — بتتحرك مع
  /// الكارت وقت الضغط. إضافة من التطبيق، مابتغيّرش شكل الكارت لوحدها.
  final Widget? overlay;

  /// محاذاة الصورة جوه الكارت. صور الأسفار (بانر عريض) شخصيتها على
  /// الشمال، فالتطبيق بيمرّر centerLeft — الافتراضي زي الملف.
  final Alignment imageAlignment;

  const GlassImageButton({
    super.key,
    required this.image,
    this.onPressed,
    this.size = 180,
    this.borderRadius = GlassTokens.imageCardRadius,
    this.borderWidth = 3.0,
    this.pressTiltAngle = GlassTokens.pressTiltDeg * math.pi / 180,
    this.overlay,
    this.imageAlignment = Alignment.center,
  });

  @override
  State<GlassImageButton> createState() => _GlassImageButtonState();
}

class _GlassImageButtonState extends State<GlassImageButton>
    with TickerProviderStateMixin, GlassInteractionState<GlassImageButton> {
  @override
  void dispose() {
    disposeInteraction();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) =>
          fine = event.kind == PointerDeviceKind.mouse,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setHover(true),
        onExit: (_) => setHover(false),
        child: GestureDetector(
          onTapDown: (_) => setPressed(true),
          onTapUp: (_) {
            setPressed(false);
            widget.onPressed?.call();
          },
          onTapCancel: () => setPressed(false),
          child: AnimatedBuilder(
            animation: Listenable.merge([hover, press]),
            builder: (context, child) {
              final h = hover.value;
              final p = press.value;
              final scale = (1 - (1 - GlassTokens.hoverScale) * h) *
                  (1 - (1 - GlassTokens.pressScale) * p);
              final tiltX = widget.pressTiltAngle * p;

              // نفس معادلة الحافة واللمعة في GlassSurface/Button:
              // الهوفر للماوس، وحركة اللمس حسب إعداد GlassTokens.
              final angle = GlassTokens.rimAngle(p, h, fine) * math.pi / 180;
              final sheenBegin = Alignment.lerp(
                const Alignment(-1.0, -0.4),
                const Alignment(-0.6, -0.6),
                h * (1 - p),
              )!;
              final activeSheenBegin = Alignment.lerp(
                sheenBegin,
                const Alignment(-0.2, -0.8),
                p,
              )!;
              final sheenEnd = Alignment.lerp(
                const Alignment(0.2, 0.4),
                const Alignment(0.6, 0.6),
                h * (1 - p),
              )!;
              final activeSheenEnd = Alignment.lerp(
                sheenEnd,
                const Alignment(0.8, 0.8),
                p,
              )!;
              final sheenOpacity = 0.22 + (0.34 - 0.22) * h;
              final activeSheenOpacity =
                  sheenOpacity + (0.62 - sheenOpacity) * p;

              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, GlassTokens.perspective)
                  ..rotateX(tiltX)
                  ..scaleByDouble(scale, scale, scale, 1),
                child: AnimatedContainer(
                  duration: GlassTokens.time,
                  curve: GlassTokens.ease,
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(
                          0.38 + (0.32 - 0.38) * h + (0.25 - (0.32 + (0.38 - 0.32) * h)) * p,
                        ),
                        blurRadius: 22 + (14 - 22) * h + (8 - (14 + (22 - 14) * h)) * p,
                        offset: Offset(
                          0,
                          10 + (6 - 10) * h + (3 - (6 + (10 - 6) * h)) * p,
                        ),
                        spreadRadius: -4 + (-4 + 4) * h + (-2 - (-4 + (-4 + 4) * h)) * p,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image(
                          image: widget.image,
                          fit: BoxFit.cover,
                          alignment: widget.imageAlignment,
                        ),
                        IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: activeSheenBegin,
                                end: activeSheenEnd,
                                colors: [
                                  Colors.white.withOpacity(0.0),
                                  Colors.white.withOpacity(activeSheenOpacity),
                                  Colors.white.withOpacity(0.0),
                                ],
                                stops: const [0.0, 0.45, 0.65],
                              ),
                            ),
                          ),
                        ),
                        IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(widget.borderRadius),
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
                        if (widget.overlay != null)
                          IgnorePointer(child: widget.overlay!),
                        IgnorePointer(
                          child: CustomPaint(
                            painter: _GlassBorderPainter(
                              radius: widget.borderRadius,
                              strokeWidth: widget.borderWidth,
                              angle: angle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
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