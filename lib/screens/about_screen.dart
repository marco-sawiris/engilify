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
                        'ترجمة فان دايك (Smith–Van Dyck, 1865) — المصدر المرجعي: ebible.org (arb-vd) عبر مستودع bible-data. '
                        'الأسفار الستة والستون والأسفار القانونية الثانية مدمجة في التطبيق وتعمل أوفلاين.'),
                    _item(fg, 'نصوص الصلوات والألحان والتفسير',
                        'نصوص الأجبية والخولاجي (القداسات الثلاثة ورفع بخور عشية وباكر والقسمات) والإبصلمودية '
                        'السنوية، وتفسير الأناجيل الأربعة للقمص تادرس يعقوب ملطي والقمص أنطونيوس فكري — كلها من '
                        'موقع الأنبا تكلا هيمانوت (St-Takla.org)، ومضافة إلى التطبيق على مسؤولية مالك التطبيق '
                        'الشخصية بعد مراجعة قانونية. الحقوق تبقى لأصحابها، وذكر المصدر هنا هو الإسناد المطلوب.'),
                    _item(fg, 'الخط',
                        'خط Cairo — رخصة SIL Open Font License (OFL). ملف الرخصة موجود في assets/fonts/OFL.txt.'),
                    _item(fg, 'الخلفيات',
                        'تختلف الرخص حسب الأصل: بعض الخلفيات من Pexels، وأخرى من Wikimedia Commons برخص CC BY 2.0 أو CC BY 3.0، مع خلفيات بألوان سادة. يجب الاحتفاظ باسم المصور ورابط الأصل ونص الرخصة لكل صورة؛ راجع assets/bg/manifest.json وCREDITS.md.'),
                    _item(fg, 'الأصوات المحيطة',
                        'مصادر الأصوات المحيطة متعددة: CC0، والملك العام، وCC BY-SA 4.0، ومجموعة UCS برخصة CC0. يلزم إظهار الإسناد والالتزام بشروط CC BY-SA عند استخدام الملف المعني؛ التفاصيل في assets/ambient/manifest.json.'),
                    _item(fg, 'التسجيلات الصوتية للقراء',
                        'مسارات تسجيلات القمص برسوم إسحاق ود. عادل نصحي مذكورة في الكود لأغراض الاختبار، لكن ملفات الصوت نفسها غير موجودة في المستودع الحالي. لا يجوز إدراجها في إصدار عام أو إعادة توزيعها قبل الحصول على إذن صريح من أصحاب الحقوق والجهات المالكة للتسجيل.'),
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
                        'لسه ناقص: القطمارس والسنكسار لسنة كاملة، مقدمات الأسفار، الكتاب المقدس بالإنجليزي، '
                        'السجدة واللقان والقنديل، الألحان الكيهكية، خدمات نصف الليل منفصلة، وتفسير باقي الأسفار. '
                        'الصوت: تسجيلات القراء محتاجة إذن صريح قبل أي إصدار عام، والقراءات الصوتية لباقي الأسفار '
                        'هتتنزّل عند الطلب لما الإذن يتوفر.'),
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
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: accentNow().withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: accentNow().withValues(alpha: 0.22)),
                  ),
                  child: Icon(Icons.info_outline_rounded, color: accentNow(), size: 17),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: TextStyle(color: accentNow(), fontSize: 13, fontWeight: FontWeight.w800))),
              ],
            ),
            const SizedBox(height: 10),
            Text(body, style: TextStyle(color: fg.withValues(alpha: 0.85), fontSize: 12.5, height: 1.8)),
          ],
        ),
      ),
    );
  }
}
