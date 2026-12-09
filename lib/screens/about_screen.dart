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
        glow: true,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'عن التطبيق والمصادر', color: fg),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 14, appScreenGutter, 32),
                  children: [
                    GlassCard(
                      radius: 24,
                      strength: 0.62,
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 17),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Container(
                            width: 52, height: 56,
                            decoration: BoxDecoration(
                              color: cyan.withValues(alpha: 0.11),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: cyan.withValues(alpha: 0.25)),
                            ),
                            child: const Icon(Icons.auto_stories_rounded, color: cyan, size: 27),
                          ),
                          const SizedBox(width: 13),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Engilify', style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 23, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 3),
                            Text('بدل ما تسمع سبوتفاي اسمع الانجيل', style: TextStyle(color: fg.withValues(alpha: 0.68), fontFamily: 'Cairo', fontSize: 11.5)),
                          ])),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                            decoration: BoxDecoration(color: cyan.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(10), border: Border.all(color: cyan.withValues(alpha: 0.22))),
                            child: const Text('نسخة تجريبية', style: TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 9.5, fontWeight: FontWeight.w700)),
                          ),
                        ]),
                        const SizedBox(height: 15),
                        Container(height: 1, color: cyan.withValues(alpha: 0.16)),
                        const SizedBox(height: 13),
                        Text('نسخة تجريبية خاصة للعرض على القمص برسوم إسحاق لطلب الإذن والمباركة قبل أي إصدار عام.',
                          style: TextStyle(color: fg.withValues(alpha: 0.82), fontFamily: 'Cairo', fontSize: 12.5, height: 1.8)),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    _item(fg, 'نص الكتاب المقدس',
                        'ترجمة فان دايك (Smith–Van Dyck, 1865) — المصدر المرجعي: ebible.org (arb-vd) عبر مستودع bible-data. '
                        'ملفا البيانات (assets/bible.json وassets/deutero.json) مدمجان محليًا داخل التطبيق، ويُستخدمان لتوفير نص الأسفار دون اتصال بالإنترنت.'),
                    _item(fg, 'الخط',
                        'خط Cairo — مستخدم في واجهات التطبيق لتوحيد الهوية الطباعية — رخصة SIL Open Font License (OFL). ملف الرخصة موجود في assets/fonts/OFL.txt.'),
                    _item(fg, 'الخلفيات',
                        'تختلف الرخص حسب الأصل: بعض الخلفيات من Pexels، وأخرى من Wikimedia Commons برخص CC BY 2.0 أو CC BY 3.0، مع خلفيات بألوان سادة. يجب الاحتفاظ باسم المصور ورابط الأصل ونص الرخصة لكل صورة؛ راجع assets/bg/manifest.json وCREDITS.md.'),
                    _item(fg, 'الأصوات المحيطة',
                        'مصادر الأصوات المحيطة متعددة: CC0، والملك العام، وCC BY-SA 4.0، ومجموعة UCS برخصة CC0. يلزم إظهار الإسناد والالتزام بشروط CC BY-SA عند استخدام الملف المعني؛ التفاصيل في assets/ambient/manifest.json.'),
                    _item(fg, 'التسجيلات الصوتية للقراء',
                        'توجد تسجيلات محدودة مدمجة للاختبار والاستماع، منها تسجيلات للقمص برسوم إسحاق ود. عادل نصحي. لا تمثل هذه التسجيلات تغطية صوتية كاملة للأسفار، ولا يجوز إعادة توزيعها أو إدراجها في إصدار عام قبل الحصول على إذن صريح من أصحاب الحقوق والجهات المالكة للتسجيل.'),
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

  IconData _iconFor(String title) {
    if (title.contains('الكتاب')) return Icons.menu_book_rounded;
    if (title.contains('الخط')) return Icons.text_fields_rounded;
    if (title.contains('الخلفيات')) return Icons.wallpaper_rounded;
    if (title.contains('الأصوات')) return Icons.graphic_eq_rounded;
    if (title.contains('التسجيلات')) return Icons.headphones_rounded;
    if (title.contains('التزامن')) return Icons.sync_rounded;
    if (title.contains('حقوق')) return Icons.copyright_rounded;
    if (title.contains('مفتوحة')) return Icons.code_rounded;
    if (title.contains('التقنيات')) return Icons.developer_mode_rounded;
    if (title.contains('لم يكتمل')) return Icons.pending_actions_rounded;
    return Icons.info_outline_rounded;
  }

  Widget _item(Color fg, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: cyan.withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cyan.withValues(alpha: 0.22)),
                  ),
                  child: Icon(_iconFor(title), color: cyan, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800))),
              ],
            ),
            const SizedBox(height: 10),
            Text(body, style: TextStyle(color: fg.withValues(alpha: 0.85), fontFamily: 'Cairo', fontSize: 12.5, height: 1.8)),
          ],
        ),
      ),
    );
  }
}
