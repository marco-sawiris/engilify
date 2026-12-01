import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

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
              TopBar(title: 'عن التطبيق والمصادر', color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Engilify',
                              style: TextStyle(color: fg, fontSize: 20, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text('بدل ما تسمع سبوتفاي اسمع الانجيل',
                              style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 12.5)),
                          const SizedBox(height: 10),
                          Text('نسخة تجريبية خاصة للعرض على القمص برسوم إسحاق لطلب الإذن والمباركة قبل أي إصدار عام.',
                              style: TextStyle(color: fg.withValues(alpha: 0.8), fontSize: 12.5, height: 1.7)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _item(fg, 'الأسفار القانونية الثانية وتتمة دانيال',
                        'المصدر المرجعي للنصوص العربية: موقع الأنبا تكلا هيمانوت. تُنسب النصوص إليه مع رابط المصدر الأصلي. '
                        'الأسفار لم تُدمج كنصوص داخل التطبيق في هذه النسخة؛ جارٍ استكمال التحقق من شروط إعادة نشر النص الكامل داخل التطبيق.',
                    ),
                    _item(fg, 'نص الكتاب المقدس',
                        'ترجمة فان دايك (Smith–Van Dyck, 1865) — ملك عام (Public Domain). '
                        'المصدر: ebible.org (arb-vd) عبر مستودع bible-data. النص كامل: ٦٦ سفر، ١١٨٩ إصحاح، ٣١١٠٤ آية.'),
                    _item(fg, 'الخط',
                        'خط القاهرة (Cairo) — Google Fonts — رخصة OFL (SIL Open Font License).'),
                    _item(fg, 'الخلفيات',
                        'صور فوتوغرافية حقيقية من Pexels (رخصة Pexels: استخدام مجاني) وويكيميديا كومنز '
                            '(CC0 / CC BY مع ذكر المصور). ألوان سادة بدون حقوق. مفيش صور مولّدة ولا فيديو.'),
                    _item(fg, 'الأصوات المحيطة',
                        'تسجيلات حقيقية من ويكيميديا كومنز برخصة CC0 / ملك عام، مع ذكر المصدر داخل التطبيق.'),
                    _item(fg, 'التسجيلات الصوتية للقراء',
                        'تسجيلات القمص برسوم إسحاق ود. عادل نصحي معروضة هنا كعينات خاصة للعرض على القمص فقط، '
                            'مش منشورة للعامة، وهتتشال لو الإذن ما اتوافقش عليه.'),
                    _item(fg, 'التزامن مع الصوت',
                        'توقيتات الآيات مستخرجة من الصوت نفسه (تحليل ومطابقة كلمات مع نص فان دايك) — تقديرية، '
                            'وده مش توقيت رسمي من القارئ.'),
                    _item(fg, 'التقنيات',
                        'Flutter + audioplayers + shared_preferences. التطبيق مجاني، بدون إعلانات، ويعمل أوفلاين.'),
                    _item(fg, 'ما لم يكتمل بعد',
                        'نصوص الأجبية والقطمارس والخولاجي والأسفار القانونية الثانية وتتمة دانيال لم تُدمج بعد. '
                            'القراءات الصوتية لباقي الأسفار هتتنزّل عند الطلب لما الإذن يتوفر.'),
                    const SizedBox(height: 20),
                    Center(
                      child: Text('الإصدار ٠.٢',
                          style: TextStyle(color: fg.withValues(alpha: 0.45), fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(Color fg, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: accentNow(), fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text(body, style: TextStyle(color: fg.withValues(alpha: 0.85), fontSize: 12.5, height: 1.75)),
          ],
        ),
      ),
    );
  }
}
