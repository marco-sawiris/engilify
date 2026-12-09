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
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    const accent = cyan;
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
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 14, appScreenGutter, 32),
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(17),
                              border: Border.all(color: accent.withValues(alpha: 0.28)),
                            ),
                            child: Icon(icon, color: accent, size: 25),
                          ),
                          const SizedBox(height: 14),
                          Text(title, style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 19, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Text(intro, style: TextStyle(color: fg.withValues(alpha: 0.78), fontFamily: 'Cairo', fontSize: 13, height: 1.8)),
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
                      padding: const EdgeInsetsDirectional.only(start: 3, end: 3, bottom: 11),
                      child: Row(children: [
                        Container(width: 3, height: 18, decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(4))),
                        const SizedBox(width: 9),
                        Expanded(child: Text('الأقسام', style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800))),
                        Text('${items.length} عناصر', style: TextStyle(color: fg.withValues(alpha: 0.48), fontFamily: 'Cairo', fontSize: 10.5)),
                      ]),
                    ),
                    for (var index = 0; index < items.length; index++)
                      Builder(builder: (context) {
                        final it = items[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassCard(
                            radius: 19,
                            strength: 0.52,
                            padding: const EdgeInsetsDirectional.fromSTEB(13, 14, 13, 14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(children: [
                                  Container(
                                    width: 34, height: 34,
                                    decoration: BoxDecoration(color: cyan.withValues(alpha: 0.10), shape: BoxShape.circle, border: Border.all(color: cyan.withValues(alpha: 0.22))),
                                    alignment: Alignment.center,
                                    child: Text('${index + 1}', style: const TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w800)),
                                  ),
                                  const SizedBox(height: 7),
                                  Container(width: 2, height: 30, decoration: BoxDecoration(color: cyan.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(3))),
                                ]),
                                const SizedBox(width: 12),
                                Container(
                                  width: 42,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: cyan.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(color: cyan.withValues(alpha: 0.18)),
                                  ),
                                  child: Icon(Icons.menu_book_rounded, color: cyan.withValues(alpha: 0.9), size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(it.title, style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 5),
                                      Text(it.note, style: TextStyle(color: fg.withValues(alpha: 0.62), fontFamily: 'Cairo', fontSize: 12, height: 1.65)),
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
  const KatamerosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PlaceholderScreen(
      title: 'القطمارس',
      icon: Icons.calendar_month_rounded,
      intro: 'القطمارس هو ترتيب القراءات اليومية (بولس، كاثوليكون، أعمال، إنجيل) حسب السنة القبطية. الشاشة جاهزة، لكن جدول القراءات نفسه لسه مش محمّل: مفيش مصدر حر موثّق للجدول كامل.',
      items: [
        _SectionItem('قراءات اليوم', 'قيد الإضافة', 'هتظهر هنا لما نضيف جدول قراءات موثّق المصدر.'),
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
      intro: 'الخولاجي هو كتاب التسبحة والتماجيد القبطية. الشاشة جاهزة، والنصوص واللحن الصوتي لسه مش مضافين لعدم وجود مصدر حر موثّق.',
      items: [
        _SectionItem('تسبحة نصف الليل', 'قيد الإضافة', 'النص واللحن.'),
        _SectionItem('الهوسات', 'قيد الإضافة', 'هوسات التسبحة السبعة.'),
        _SectionItem('تماجيد القديسين', 'قيد الإضافة', 'تمجيد العذراء والملائكة والقديسين.'),
        _SectionItem('ألحان الكيهك', 'قيد الإضافة', 'ألحان شهر كيهك.'),
      ],
    );
  }
}
