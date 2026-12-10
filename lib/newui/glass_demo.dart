import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import 'tokens.dart';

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

/// مادة الزجاج الجديدة (بعد رفض ماركو للأولى): الخلفية لازم تبان من جوه الكارت.
/// - تعبئة: كحلي شفاف rgba(7,27,59,0.18) + طبقة أبيض 0.04 فقط (مش أبيض 0.20).
/// - بلور 26px + تشبّع 180% (ColorFilter على الـbackdrop).
/// - حد: 1px أبيض 0.16 على الحرف العلوي بس (تدرّج)، والباقي 0.06.
/// - ظل خفيف 0.18. مفيش لمعة داخلية.
class NxGlass2 {
  static const double blur = 26;
  static const double saturate = 1.8;

  static Widget surface({required double radius, required Widget child, double fillNavy = 0.18, double fillWhite = 0.04}) {
    final sat = ColorFilter.matrix(_saturation(saturate));
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: sat,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              color: Nx.navy.withValues(alpha: fillNavy),
              boxShadow: [
                BoxShadow(
                    color: const Color(0xFF000000).withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 8)),
              ],
            ),
            child: Stack(children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius),
                    color: Colors.white.withValues(alpha: fillWhite),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.06), width: 1),
                  ),
                ),
              ),
              // حد شعرة على الحرف العلوي بس، بيتلاشى على الجنبين.
              Positioned(
                top: 0,
                left: radius * 0.4,
                right: radius * 0.4,
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Colors.white.withValues(alpha: 0.02),
                      Colors.white.withValues(alpha: 0.16),
                      Colors.white.withValues(alpha: 0.02),
                    ]),
                  ),
                ),
              ),
              child,
            ]),
          ),
        ),
      ),
    );
  }

  static List<double> _saturation(double s) {
    const lr = 0.2126, lg = 0.7152, lb = 0.0722;
    final sr = (1 - s) * lr, sg = (1 - s) * lg, sb = (1 - s) * lb;
    return <double>[
      sr + s, sg, sb, 0, 0,
      sr, sg + s, sb, 0, 0,
      sr, sg, sb + s, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }
}

/// مقارنة قبل/بعد: نفس الخلفية، يسار = المادة القديمة (أبيض 0.20)، يمين = الجديدة.
class NxGlassCompare extends StatelessWidget {
  const NxGlassCompare({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Nx.navyDeep,
      body: Row(children: [
        Expanded(child: _panel(false, 'قبل')),
        Container(width: 1, color: Colors.white24),
        Expanded(child: _panel(true, 'بعد')),
      ]),
    );
  }

  Widget _panel(bool v2, String label) {
    final photo = Image.asset('assets/bg/ph-bokeh.jpg', fit: BoxFit.cover);
    Widget card = Padding(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('كارت زجاجي',
            style: TextStyle(
                color: Nx.ink,
                fontFamily: 'Cairo',
                fontSize: 15,
                fontWeight: FontWeight.w800,
                decoration: TextDecoration.none)),
        const SizedBox(height: 8),
        Text('الخلفية لازم تبان من جوه الكارت، والبلور هو اللي بيعمل الإحساس.',
            style: TextStyle(
                color: Nx.ink.withValues(alpha: 0.88),
                fontFamily: 'Cairo',
                fontSize: 11.5,
                height: 1.7,
                decoration: TextDecoration.none)),
      ]),
    );
    Widget sheet = Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
      child: Column(children: [
        Container(
            width: 34,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 12),
        Row(children: [
          const Icon(Icons.auto_stories_rounded, color: Nx.cyan, size: 18),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('شيت زجاجي',
                style: TextStyle(
                    color: Nx.ink,
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.none)),
          ),
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
                strokeWidth: 2.4,
                value: 0.7,
                color: Nx.cyan,
                backgroundColor: Colors.white.withValues(alpha: 0.15)),
          ),
        ]),
      ]),
    );
    return Stack(fit: StackFit.expand, children: [
      photo,
      Directionality(
        textDirection: TextDirection.rtl,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (v2)
            NxGlass2.surface(radius: 22, child: card)
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: LinearGradient(colors: [
                      Colors.white.withValues(alpha: 0.20),
                      Colors.white.withValues(alpha: 0.05),
                    ]),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.42)),
                  ),
                  child: card,
                ),
              ),
            ),
          const SizedBox(height: 16),
          if (v2)
            NxGlass2.surface(radius: 26, child: sheet)
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: LinearGradient(colors: [
                      Colors.white.withValues(alpha: 0.20),
                      Colors.white.withValues(alpha: 0.05),
                    ]),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.42)),
                  ),
                  child: sheet,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Text(label,
              style: TextStyle(
                  color: Nx.ink.withValues(alpha: 0.85),
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.none)),
        ]),
      ),
    ]);
  }
}

/// مادة ماركو المفضلة («قبل») زي ما هي بالظبط + بلور/تشبّع متغيّر.
/// التعبئة: أبيض gradient 0.20 → 0.05، حد 1px أبيض 0.42، ظل أسود 0.10.
/// البلور والتشبّع بس هما المتغيّرين.
class NxGlassOld {
  static Widget surface({
    required double radius,
    required double blur,
    required double saturate,
    required Widget child,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ColorFilter.matrix(NxGlass2._saturation(saturate)),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            decoration: BoxDecoration(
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
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// ثلاث نسخ جنب بعض على نفس الخلفية: (بلور، تشبّع) لكل نسخة.
class NxGlassTriptych extends StatelessWidget {
  const NxGlassTriptych({super.key});

  static const variants = <(String, double, double)>[
    ('1', 12, 1.0),
    ('2', 26, 1.8),
    ('3', 18, 1.4),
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
        Text('بلور ${v.$2.toInt()} · تشبّع ${(v.$3 * 100).toInt()}%',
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
          NxGlassOld.surface(radius: 20, blur: v.$2, saturate: v.$3, child: card),
          const SizedBox(height: 12),
          NxGlassOld.surface(radius: 22, blur: v.$2, saturate: v.$3, child: sheet),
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
