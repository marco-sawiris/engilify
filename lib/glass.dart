import 'dart:ui';

import 'package:flutter/material.dart';

import 'app_state.dart';

const Color _midnight = Color(0xFF030711);
const Color _navy = Color(0xFF071B3B);

/// خامة زجاج انجيلفاي: بلور حقيقي + طبقة Midnight/Navy شفافة + حد رفيع + إضاءة حافة علوية.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final BorderRadius radius;
  final double sigma;
  final double opacity;
  final EdgeInsetsGeometry? padding;
  final Color? glow;
  const GlassPanel({
    super.key,
    required this.child,
    this.radius = const BorderRadius.all(Radius.circular(22)),
    this.sigma = 22,
    this.opacity = 0.58,
    this.padding,
    this.glow,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(_navy, _midnight, 0.25)!.withValues(alpha: opacity),
                _midnight.withValues(alpha: opacity + 0.12),
              ],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10), width: 0.8),
            boxShadow: [
              if (glow != null) BoxShadow(color: glow!.withValues(alpha: 0.18), blurRadius: 24, spreadRadius: -6),
            ],
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            // إضاءة حافة علوية خفيفة
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.center,
              colors: [Colors.white.withValues(alpha: 0.07), Colors.white.withValues(alpha: 0)],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// مدة حركة تحترم إعداد تقليل الحركة.
Duration motion(BuildContext c, int ms) =>
    MediaQuery.of(c).disableAnimations ? Duration.zero : Duration(milliseconds: ms);

/// ظهور متدرج (حركة دخول) لعناصر اللوحة.
class Rise extends StatelessWidget {
  final int index;
  final Widget child;
  const Rise({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 240 + index * 60),
      curve: Curves.easeOutCubic,
      builder: (_, t, c) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, (1 - t) * 14), child: c)),
      child: child,
    );
  }
}

/// حاوية سفلية بخامة الزجاج لقوائم الأدوات (بدل GlassSheet العادي).
class GlassSheetPanel extends StatelessWidget {
  final Widget child;
  const GlassSheetPanel({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      child: GlassPanel(
        radius: const BorderRadius.all(Radius.circular(28)),
        sigma: 30,
        opacity: 0.62,
        glow: primary,
        child: SafeArea(
          top: false,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(height: 8),
            Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
            child,
          ]),
        ),
      ),
    );
  }
}

/// ضغط خفيف (تصغير 0.97 خلال 120ms).
class _PressScaleState extends State<PressScale> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down && !reduce ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class PressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const PressScale({super.key, required this.child, this.onTap});
  @override
  State<PressScale> createState() => _PressScaleState();
}
