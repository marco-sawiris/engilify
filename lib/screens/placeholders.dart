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

  const _PlaceholderScreen({required this.title, required this.intro, required this.icon, required this.items});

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
                          child: GlassCard(
                            padding: EdgeInsets.zero,
                            // إضاءة بيضا نازلة من فوق على الزرار (هايلايت) جوّه
                            // الكارت بس: الإطار الأبيض وGlassCard زي ما هما.
                            child: Stack(children: [
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.white.withValues(alpha: 0.17),
                                          Colors.white.withValues(alpha: 0.05),
                                          Colors.white.withValues(alpha: 0.0),
                                        ],
                                        stops: const [0.0, 0.34, 1.0],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(15),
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
                            ]),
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
  const KatamerosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PlaceholderScreen(
      title: 'القطمارس',
      icon: Icons.calendar_month_rounded,
      intro: 'القطمارس هو ترتيب القراءات اليومية (بولس، كاثوليكون، أعمال، إنجيل) حسب السنة القبطية. الشاشة جاهزة، لكن جدول القراءات نفسه لسه مش محمّل: الجدول الكامل لسه مش متاح.',
      items: [
        _SectionItem('قراءات اليوم', 'قيد الإضافة', 'هتظهر هنا لما نضيف جدول قراءات موثّق.'),
        _SectionItem('التقويم القبطي', 'قيد الإضافة', 'حساب الشهر القبطي والمناسبات.'),
        _SectionItem('قراءات الأحد', 'قيد الإضافة', 'حسب الأسبوع من السنة القبطية.'),
      ],
    );
  }
}

class KhulagyScreen extends StatelessWidget {
  const KhulagyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PlaceholderScreen(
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
