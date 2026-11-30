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
  final List<_SectionItem> items;

  const _PlaceholderScreen({required this.title, required this.intro, required this.items});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: title, color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    GlassCard(
                      child: Text(intro, style: TextStyle(color: fg, fontSize: 13, height: 1.7)),
                    ),
                    const SizedBox(height: 14),
                    ...items.map((it) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassCard(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(top: 3),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: it.status == 'متاح'
                                        ? accentNow().withValues(alpha: 0.22)
                                        : Colors.white.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(it.status,
                                      style: TextStyle(
                                          color: it.status == 'متاح' ? accentNow() : fg.withValues(alpha: 0.7),
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700)),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(it.title,
                                          style: TextStyle(color: fg, fontSize: 14.5, fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 3),
                                      Text(it.note,
                                          style: TextStyle(color: fg.withValues(alpha: 0.65), fontSize: 12, height: 1.6)),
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
      intro: 'القطمارس هو ترتيب القراءات اليومية (بولس، كاثوليكون، أعمال، إنجيل) حسب السنة القبطية. '
          'الشاشة جاهزة، لكن جدول القراءات نفسه لسه مش محمّل: مفيش مصدر حر موثّق للجدول كامل.',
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
      intro: 'الخولاجي هو كتاب التسبحة والتماجيد القبطية. الشاشة جاهزة، والنصوص واللحن الصوتي لسه مش مضافين '
          'لعدم وجود مصدر حر موثّق.',
      items: [
        _SectionItem('تسبحة نصف الليل', 'قيد الإضافة', 'النص واللحن.'),
        _SectionItem('الهوسات', 'قيد الإضافة', 'هوسات التسبحة السبعة.'),
        _SectionItem('تماجيد القديسين', 'قيد الإضافة', 'تمجيد العذراء والملائكة والقديسين.'),
        _SectionItem('ألحان الكيهك', 'قيد الإضافة', 'ألحان شهر كيهك.'),
      ],
    );
  }
}
