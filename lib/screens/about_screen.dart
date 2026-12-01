import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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
                        'النص العربي الكامل متاح على موقع الأنبا تكلا هيمانوت. اختر السفر لفتح صفحة النص والإصحاحات على الموقع. '
                        'النسخة المعروضة بالمصدر موصوفة بأنها الترجمة اليسوعية القديمة الصادرة سنة 1877. '
                        'هذه النسخة تفتح النص عبر الإنترنت؛ لم يتم نسخ النصوص إلى ملفات التطبيق دون إذن إعادة النشر.',
                    ),
                    _sourceLinks(fg),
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
                        'نصوص الأجبية والقطمارس والخولاجي لم تُدمج بعد. الأسفار القانونية الثانية متاحة حاليًا من روابط المصدر عبر الإنترنت، '
                            'ولم تُضمَّن نصوصها محليًا داخل التطبيق.'),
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

  Widget _sourceLinks(Color fg) {
    const sources = <Map<String, String>>[
      {'name': 'سفر طوبيا', 'url': 'https://st-takla.org/pub_Deuterocanon/Deuterocanon-Apocrypha_El-Asfar_El-Kanoneya_El-Tanya__1-Tobit_.html'},
      {'name': 'سفر يهوديت', 'url': 'https://st-takla.org/pub_Deuterocanon/Deuterocanon-Apocrypha_El-Asfar_El-Kanoneya_El-Tanya__2-Judith_.html'},
      {'name': 'تتمة سفر أستير', 'url': 'https://st-takla.org/pub_Deuterocanon/Deuterocanon-Apocrypha_El-Asfar_El-Kanoneya_El-Tanya__3-Esther_.html'},
      {'name': 'سفر الحكمة', 'url': 'https://st-takla.org/pub_Deuterocanon/Deuterocanon-Apocrypha_El-Asfar_El-Kanoneya_El-Tanya__4-Wisdon-of-Solomon_.html'},
      {'name': 'سفر يشوع بن سيراخ', 'url': 'https://st-takla.org/pub_Deuterocanon/Deuterocanon-Apocrypha_El-Asfar_El-Kanoneya_El-Tanya__5-Wisdon-of-Joshua-Son-of-Sirach_.html'},
      {'name': 'سفر باروخ', 'url': 'https://st-takla.org/pub_Deuterocanon/Deuterocanon-Apocrypha_El-Asfar_El-Kanoneya_El-Tanya__6-Baruch_.html'},
      {'name': 'تتمة سفر دانيال', 'url': 'https://st-takla.org/pub_Deuterocanon/Deuterocanon-Apocrypha_El-Asfar_El-Kanoneya_El-Tanya__7-Daniel_.html'},
      {'name': 'سفر المكابيين الأول', 'url': 'https://st-takla.org/pub_Deuterocanon/Deuterocanon-Apocrypha_El-Asfar_El-Kanoneya_El-Tanya__8-First-of-Maccabees_.html'},
      {'name': 'سفر المكابيين الثاني', 'url': 'https://st-takla.org/pub_Deuterocanon/Deuterocanon-Apocrypha_El-Asfar_El-Kanoneya_El-Tanya__9-Second-of-Maccabees_.html'},
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('افتح النص الكامل لكل سفر',
                style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            ...sources.map((source) => ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(source['name']!, textAlign: TextAlign.right,
                  style: TextStyle(color: fg, fontSize: 13)),
              trailing: Icon(Icons.open_in_new, color: accentNow(), size: 18),
              onTap: () async {
                final uri = Uri.parse(source['url']!);
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
            )),
            const Divider(),
            TextButton.icon(
              onPressed: () async {
                final uri = Uri.parse('https://st-takla.org/pub_Deuterocanon/Deuterocanon-Apocrypha_El-Asfar_El-Kanoneya_El-Tanya__0-index_.html');
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
              icon: const Icon(Icons.language),
              label: const Text('صفحة مجموعة الأسفار على موقع الأنبا تكلا'),
            ),
          ],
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
