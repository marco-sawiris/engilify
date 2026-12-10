import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import 'ambient.dart';
import 'tokens.dart';
import 'widgets.dart';

/// مادة الزجاج المشتركة، مأخوذة من أكواد المراجع (مش تخمين):
/// - كارت (codepen GgRagRY): backdrop-filter blur 12px، تعبئة linear-gradient
///   من white 0.20 لـ white 0.05، hairline 1px أبيض على الحرف العلوي/اليسار
///   و1px ملوّن على الحرف المقابل، وظل rgba(0,0,0,0.10) 0 4px 6px.
/// - زرار (freefrontend 2025-05-29): تعبئة linear-gradient(-75deg، white 0.05 → 0.20 → 0.05)،
///   inset 0 2 2 black 0.05، inset 0 -2 2 white 0.5، 0 4 2 -2 black 0.2،
///   inset 0 0 1.6 4 white 0.2، وbackdrop-filter blur 4px.
class NxGlass {
  static const double cardBlur = 12;
  static const double buttonBlur = 4;
  static const double cardRadius = 20;
  static const double buttonRadius = 999;

  static BoxDecoration card({double radius = cardRadius, double tint = 0.0}) => BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.20),
            Colors.white.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.42), width: 1),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.10),
              blurRadius: 6,
              offset: const Offset(0, 4)),
          BoxShadow(
              color: Colors.white.withValues(alpha: 0.30),
              blurRadius: 2,
              offset: const Offset(0, -1)),
        ],
      );

  static BoxDecoration button({double radius = buttonRadius, Color? accent}) => BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: const Alignment(0.7, -1),
          end: const Alignment(-0.7, 1),
          colors: [
            Colors.white.withValues(alpha: 0.05),
            Colors.white.withValues(alpha: 0.20),
            Colors.white.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 1),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.20),
              blurRadius: 2,
              offset: const Offset(0, 4)),
          BoxShadow(
              color: Colors.white.withValues(alpha: 0.35),
              blurRadius: 2,
              offset: const Offset(0, -2)),
        ],
      );
}

/// كل عناصر المرحلة 0 على خلفية فيها تفاصيل، عشان البلور يبان.
class NxGlassDemo extends StatelessWidget {
  const NxGlassDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Nx.navyDeep,
      body: Stack(children: [
        Positioned.fill(child: Image.asset('assets/bg/ph-sea.jpg', fit: BoxFit.cover)),
        Positioned.fill(child: ColoredBox(color: Nx.navy.withValues(alpha: 0.25))),
        SafeArea(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Nx.gutter, 16, Nx.gutter, 24),
              children: [
                _glassSurface(
                  radius: NxGlass.cardRadius,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        const Icon(Icons.auto_stories_rounded, color: Nx.cyan, size: 22),
                        const SizedBox(width: 10),
                        const Text('كارت زجاجي',
                            style: TextStyle(
                                color: Nx.ink,
                                fontFamily: 'Cairo',
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                decoration: TextDecoration.none)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                              color: Nx.cyan.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(9)),
                          child: const Text('بلور 12',
                              style: TextStyle(
                                  color: Nx.cyan,
                                  fontFamily: 'Cairo',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.none)),
                        ),
                      ]),
                      const SizedBox(height: 10),
                      Text('المادة دي هي الأساس: تعبئة بيضاء 0.20 لـ 0.05، حد 1px، وظل خفيف.',
                          style: TextStyle(
                              color: Nx.ink.withValues(alpha: 0.85),
                              fontFamily: 'Cairo',
                              fontSize: 12.5,
                              height: 1.7,
                              decoration: TextDecoration.none)),
                    ]),
                  ),
                ),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: _button('زرار زجاج', Icons.play_arrow_rounded)),
                  const SizedBox(width: 10),
                  Expanded(child: _iconChip(Icons.bookmark_border)),
                  const SizedBox(width: 10),
                  Expanded(child: _iconChip(Icons.share_outlined)),
                ]),
                const SizedBox(height: 14),
                _glassSurface(
                  radius: 22,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(children: [
                      SizedBox(
                        height: 150,
                        width: double.infinity,
                        child: Image.asset('assets/bg/photo-mist-mountains.jpg', fit: BoxFit.cover),
                      ),
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                          decoration: NxGlass.button(radius: 14),
                          child: const Text('صورة داخل إطار زجاجي',
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                  color: Nx.ink,
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.none)),
                        ),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 14),
                _glassSurface(
                  radius: 24,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Column(children: [
                      Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(2))),
                      const SizedBox(height: 14),
                      Row(children: [
                        SizedBox(
                          width: 34,
                          height: 34,
                          child: CircularProgressIndicator(
                              strokeWidth: 3,
                              value: 0.72,
                              color: Nx.cyan,
                              backgroundColor: Colors.white.withValues(alpha: 0.18)),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('شيت زجاجي + لودر',
                              style: TextStyle(
                                  color: Nx.ink,
                                  fontFamily: 'Cairo',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  decoration: TextDecoration.none)),
                        ),
                      ]),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ]),
    );
  }

  Widget _glassSurface({required double radius, required Widget child}) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: NxGlass.cardBlur, sigmaY: NxGlass.cardBlur),
          child: Container(decoration: NxGlass.card(radius: radius), child: child),
        ),
      );

  Widget _button(String label, IconData icon) => ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: NxGlass.buttonBlur, sigmaY: NxGlass.buttonBlur),
          child: Container(
            height: Nx.btn,
            decoration: NxGlass.button(radius: 24),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 18, color: Nx.cyan),
              const SizedBox(width: 7),
              Text(label,
                  style: const TextStyle(
                      color: Nx.ink,
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.none)),
            ]),
          ),
        ),
      );

  Widget _iconChip(IconData icon) => ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: NxGlass.buttonBlur, sigmaY: NxGlass.buttonBlur),
          child: Container(
            height: Nx.btn,
            decoration: NxGlass.button(radius: 24),
            child: Icon(icon, size: 19, color: Nx.ink),
          ),
        ),
      );
}

/// مقارنة شفافية التعبئة: نفس المادة (بلور 12، بدون تشبّع، حد 1px 0.42، ظل 0.10)
/// والفرق في alpha التعبئة بس.
class NxGlassAlphaTriptych extends StatelessWidget {
  const NxGlassAlphaTriptych({super.key});

  /// (رقم، alpha الأعلى، alpha الأسفل). المرجع «قبل» كان 0.20 → 0.05.
  static const variants = <(String, double, double)>[
    ('1', 0.16, 0.04),
    ('2', 0.12, 0.03),
    ('3', 0.07, 0.02),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Nx.navyDeep,
      body: Row(children: [
        for (var i = 0; i < variants.length; i++) ...[
          if (i > 0) Container(width: 1, color: Colors.white24),
          Expanded(child: _panel(variants[i])),
        ],
      ]),
    );
  }

  Widget _panel((String, double, double) v) {
    Widget surface(double radius, Widget child) => ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: Nx.glassBlur, sigmaY: Nx.glassBlur),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: v.$2),
                    Colors.white.withValues(alpha: v.$3),
                  ],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.42), width: 1),
                boxShadow: [
                  BoxShadow(
                      color: const Color(0xFF000000).withValues(alpha: 0.10),
                      blurRadius: 6,
                      offset: const Offset(0, 4)),
                ],
              ),
              child: child,
            ),
          ),
        );

    final card = Padding(
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('كارت',
            style: TextStyle(
                color: Nx.ink,
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w800,
                decoration: TextDecoration.none)),
        const SizedBox(height: 6),
        Text('تعبئة ${v.$2.toStringAsFixed(2)} → ${v.$3.toStringAsFixed(2)}',
            style: TextStyle(
                color: Nx.ink.withValues(alpha: 0.88),
                fontFamily: 'Cairo',
                fontSize: 10.5,
                height: 1.6,
                decoration: TextDecoration.none)),
      ]),
    );
    final sheet = Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(children: [
        Container(
            width: 30,
            height: 3,
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 10),
        Row(children: [
          const Icon(Icons.auto_stories_rounded, color: Nx.cyan, size: 16),
          const SizedBox(width: 7),
          const Expanded(
            child: Text('شيت',
                style: TextStyle(
                    color: Nx.ink,
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.none)),
          ),
        ]),
      ]),
    );

    return Stack(fit: StackFit.expand, children: [
      Image.asset('assets/bg/ph-bokeh.jpg', fit: BoxFit.cover),
      Directionality(
        textDirection: TextDirection.rtl,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          surface(20, card),
          const SizedBox(height: 12),
          surface(22, sheet),
          const SizedBox(height: 10),
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: Nx.navy.withValues(alpha: 0.55),
                shape: BoxShape.circle,
                border: Border.all(color: Nx.cyan.withValues(alpha: 0.6))),
            child: Text(v.$1,
                style: const TextStyle(
                    color: Nx.ink,
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.none)),
          ),
        ]),
      ),
    ]);
  }
}

/// مادة الزجاج الجديدة (وصفة البحث) على خلفية فيها نور ونَصّ — نفس خلفية ag31.
class NxGlassRecipe extends StatelessWidget {
  const NxGlassRecipe({super.key, this.ambient = true});
  final bool ambient;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Nx.navyDeep,
      body: Stack(children: [
        Positioned.fill(child: Image.asset('assets/bg/ph-bokeh.jpg', fit: BoxFit.cover)),
        Positioned.fill(child: ColoredBox(color: Nx.navy.withValues(alpha: 0.30))),
        if (ambient) const Positioned.fill(child: NxAmbient()),
        SafeArea(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: NxGlassCard(
                  radius: 22,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      const Icon(Icons.auto_stories_rounded, color: Nx.cyan, size: 22),
                      const SizedBox(width: 10),
                      const Text('كارت زجاج',
                          style: TextStyle(
                              color: Nx.ink,
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              decoration: TextDecoration.none)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                            color: Nx.cyan.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(9)),
                        child: const Text('بلور 20',
                            style: TextStyle(
                                color: Nx.cyan,
                                fontFamily: 'Cairo',
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.none)),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Text(
                        'بلور 20 وتشبّع 1.35 من غير تغمييق، وتعبئة أخف عشان الخلفية '
                        'تعدي، مع rim أبيض من فوق وأزرق من تحت.',
                        style: TextStyle(
                            color: Nx.ink.withValues(alpha: 0.85),
                            fontFamily: 'Cairo',
                            fontSize: 12.5,
                            height: 1.75,
                            decoration: TextDecoration.none)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
