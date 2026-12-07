import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets.dart';

class _SectionItem {
  final String title;
  final String status;
  final String note;
  const _SectionItem(this.title, this.status, this.note);
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;
  final String intro;
  final IconData icon;
  final List<_SectionItem> items;

  final SectionCardStyle sectionStyle;

  const _PlaceholderScreen({required this.title, required this.intro, required this.icon, required this.items, this.sectionStyle = SectionCardStyle.frosted});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final accent = accentNow();
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        glow: true,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: title, color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: accent.withValues(alpha: 0.28)),
                            ),
                            child: Icon(icon, color: accent, size: 25),
                          ),
                          const SizedBox(height: 14),
                          Text(title, style: TextStyle(color: fg, fontSize: 18, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Text(intro, style: TextStyle(color: fg.withValues(alpha: 0.78), fontSize: 13, height: 1.8)),
                          const SizedBox(height: 12),
                          Row(children: [
                            Icon(Icons.info_outline_rounded, color: accent, size: 15),
                            const SizedBox(width: 6),
                            Text('محتوى قيد التجهيز', style: TextStyle(color: accent, fontSize: 11.5, fontWeight: FontWeight.w700)),
                          ]),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
                      child: Text('الأقسام', style: TextStyle(color: fg.withValues(alpha: 0.9), fontSize: 14, fontWeight: FontWeight.w800)),
                    ),
                    ...items.map((it) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _SectionCard(
                            style: sectionStyle,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.055),
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                                  ),
                                  child: Icon(Icons.menu_book_rounded, color: accent, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(it.title, style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 5),
                                      Text(it.note, style: TextStyle(color: fg.withValues(alpha: 0.62), fontSize: 12, height: 1.65)),
                                      const SizedBox(height: 9),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: accent.withValues(alpha: 0.11),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(color: accent.withValues(alpha: 0.2)),
                                        ),
                                        child: Text(it.status, style: TextStyle(color: accent.withValues(alpha: 0.95), fontSize: 10.5, fontWeight: FontWeight.w700)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KatamerosScreen extends StatelessWidget {
  final SectionCardStyle sectionStyle;
  const KatamerosScreen({super.key, this.sectionStyle = SectionCardStyle.frosted});

  @override
  Widget build(BuildContext context) {
    return _PlaceholderScreen(
      sectionStyle: sectionStyle,
      title: 'القطمارس',
      icon: Icons.calendar_month_rounded,
      intro: 'القطمارس هو ترتيب القراءات اليومية (بولس، كاثوليكون، أعمال، إنجيل) حسب السنة القبطية. الشاشة جاهزة، لكن جدول القراءات نفسه لسه مش محمّل: الجدول الكامل لسه مش متاح.',
      items: const [
        _SectionItem('قراءات اليوم', 'قيد الإضافة', 'هتظهر هنا لما نضيف جدول قراءات موثّق.'),
        _SectionItem('التقويم القبطي', 'قيد الإضافة', 'حساب الشهر القبطي والمناسبات.'),
        _SectionItem('قراءات الأحد', 'قيد الإضافة', 'حسب الأسبوع من السنة القبطية.'),
      ],
    );
  }
}

class KhulagyScreen extends StatelessWidget {
  final SectionCardStyle sectionStyle;
  const KhulagyScreen({super.key, this.sectionStyle = SectionCardStyle.frosted});

  @override
  Widget build(BuildContext context) {
    return _PlaceholderScreen(
      sectionStyle: sectionStyle,
      title: 'الخولاجي',
      icon: Icons.auto_awesome_rounded,
      intro: 'الخولاجي هو كتاب التسبحة والتماجيد القبطية. الشاشة جاهزة، والنصوص واللحن الصوتي لسه مش مضافين لحد ما يتوثقوا.',
      items: [
        _SectionItem('تسبحة نصف الليل', 'قيد الإضافة', 'النص واللحن.'),
        _SectionItem('الهوسات', 'قيد الإضافة', 'هوسات التسبحة السبعة.'),
        _SectionItem('تماجيد القديسين', 'قيد الإضافة', 'تمجيد العذراء والملائكة والقديسين.'),
        _SectionItem('ألحان الكيهك', 'قيد الإضافة', 'ألحان شهر كيهك.'),
      ],
    );
  }
}

/// شكل كارت القسم: الزجاجي الحالي بإطار أبيض، أو إضاءة من فوق من غير إطار.
enum SectionCardStyle {
  /// الحالي: GlassCard بإطار أبيض ولمعة.
  frosted,

  /// إضاءة بيضا نازلة من فوق والكارت بيخلص على لون الخلفية نفسه، من غير إطار.
  whiteFade,

  /// نفس الإضاءة بس بلون اللبن (نفس درجة فروستد الكارت العلوي) ومن غير إطار.
  milkFade,

  /// إضاءة من فوق بس: مفيش إطار ولا ظل ولا تعبئة، والقاع والجوانب بيدوبوا في
  /// الخلفية من غير أي حد ظاهر.
  topGlow,

  /// زجاج غامق حقيقي: بلور للخلفية + تعبئة كحلي أفتح من الخلفية + لمعة بيضا من
  /// فوق + إطار رفيع جدًا ١٢٪.
  darkGlass,
}

class _SectionCard extends StatelessWidget {
  final SectionCardStyle style;
  final Widget child;
  const _SectionCard({required this.style, required this.child});

  @override
  Widget build(BuildContext context) {
    if (style == SectionCardStyle.frosted) {
      return GlassCard(padding: const EdgeInsets.all(15), child: child);
    }
    if (style == SectionCardStyle.darkGlass) {
      final rd = BorderRadius.circular(28);
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: rd,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF02060E).withValues(alpha: 0.45),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: rd,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: rd,
                // أفتح من الخلفية عشان السطح يبان، وغامق عشان النص يقرأ.
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF0E1A2D).withValues(alpha: 0.80),
                    const Color(0xFF070E1A).withValues(alpha: 0.88),
                  ],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 0.9),
              ),
              child: Stack(children: [
                // لمعة بيضا نازلة من فوق وبتدوب في نص الكارت.
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: rd,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.white.withValues(alpha: 0.14), Colors.white.withValues(alpha: 0.0)],
                          stops: const [0.0, 0.45],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(padding: const EdgeInsets.all(15), child: child),
              ]),
            ),
          ),
        ),
      );
    }
    if (style == SectionCardStyle.topGlow) {
      // مفيش أي سطح: إضاءة بيضا من فوق بتخفت لحد ما تخلص قبل آخر الكارت،
      // ومخففة على الجوانب كمان، فمفيش حد سفلي ولا جانبي ولا ظل.
      return Stack(children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Colors.transparent, Colors.white, Colors.white, Colors.transparent],
                stops: [0.0, 0.24, 0.76, 1.0],
              ).createShader(rect),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.17),
                      Colors.white.withValues(alpha: 0.10),
                      Colors.white.withValues(alpha: 0.03),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.22, 0.52, 0.90],
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(padding: const EdgeInsets.all(15), child: child),
      ]);
    }
    final r = BorderRadius.circular(28);
    final milky = style == SectionCardStyle.milkFade;
    // اللبن = نفس درجة فروستد الكارت العلوي: أبيض مايل للأزرق فوق تمويه الخلفية.
    final light = milky ? const Color(0xFFCFE0F2) : Colors.white;
    Widget inner = Stack(children: [
      Positioned.fill(
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  light.withValues(alpha: milky ? 0.20 : 0.24),
                  light.withValues(alpha: milky ? 0.07 : 0.08),
                  light.withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
        ),
      ),
      Padding(padding: const EdgeInsets.all(15), child: child),
    ]);
    if (milky) {
      inner = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: inner,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF06152B).withValues(alpha: 0.38),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: r, child: inner),
    );
  }
}
