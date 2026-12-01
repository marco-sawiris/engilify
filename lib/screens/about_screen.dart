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
                    _item(
                      fg,
                      'حقوق الملكية الفكرية والتراخيص',
                      'كل نص أو تسجيل أو صورة أو خط يحتفظ صاحبه بحقوقه، ويُستخدم داخل Engilify وفق الترخيص '
                      'أو الإذن الخاص به. ذكر المصدر لا يعني امتلاك Engilify للمحتوى ولا يمنح ترخيصًا إضافيًا. '
                      'ترخيص MIT يخص كود المشروع والملفات البرمجية المشمولة به، ولا يمنح تلقائيًا حق إعادة '
                      'نشر النصوص أو الترجمات أو التسجيلات المرفقة بالمشروع.',
                    ),
                    _item(
                      fg,
                      'مشروعات مفتوحة المصدر تمت مراجعتها',
                      'pierresaid/katameros-api — كود MIT؛ حقوق قاعدة البيانات والترجمات تُراجع بصورة مستقلة.\n'
                      'https://github.com/pierresaid/katameros-api\n\n'
                      'abanobmikaeel/coptic.io — كود MIT؛ يذكر المشروع أن بعض النصوص الطقسية مستوردة من '
                      'Tasbeha.org، لذلك لا يُفترض أن نصوصه مرخصة تلقائيًا بـ MIT.\n'
                      'https://github.com/abanobmikaeel/coptic.io\n\n'
                      'abanoubha/agpeya — كود MIT (Copyright © 2023 Abanoub Hanna)؛ ترخيص النصوص العربية '
                      'المضمنة يحتاج تحققًا مستقلًا.\n'
                      'https://github.com/abanoubha/agpeya\n\n'
                      'amir-magdy-of-wizardlabz/kiahk — كود MIT (Copyright © 2026 WizardLabz).\n'
                      'https://github.com/amir-magdy-of-wizardlabz/kiahk\n\n'
                      'jabrah234/coptic_ai — كود MIT (Copyright © 2025 jabrah234)؛ حقوق ملفات المحتوى '
                      'تُراجع بصورة مستقلة.\n'
                      'https://github.com/jabrah234/coptic_ai\n\n'
                      'randogoth/coptic-synaxarium — وصف المستودع يقول Free to use، لكن لم يُعثر على '
                      'ملف ترخيص مستقل يحدد شروط إعادة التوزيع؛ لذلك لا يُعاد نشر محتواه قبل توضيح الإذن.\n'
                      'https://github.com/randogoth/coptic-synaxarium\n\n'
                      'تنويه: المشروعات الستة المذكورة تمت مراجعتها كمصادر محتملة فقط؛ لم يتم نسخ كودها '
                      'أو نصوصها إلى هذا الإصدار من Engilify.'),
                    _item(fg, 'التقنيات',
                        'Flutter + audioplayers + shared_preferences. التطبيق مجاني، بدون إعلانات، ويعمل أوفلاين.'),
                    _item(fg, 'ما لم يكتمل بعد',
                        'نصوص الأجبية والقطمارس والخولاجي لم تُدمج في هذا الإصدار. توجد مصادر ومشروعات '
                        'مفتوحة المصدر قيد مراجعة النصوص وحقوق إعادة النشر قبل إدخال أي محتوى منها. '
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
