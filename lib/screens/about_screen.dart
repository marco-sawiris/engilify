import 'package:flutter/material.dart';

import '../app_state.dart';
import '../tracks.dart';
import '../widgets.dart';

/// رقم النسخة المعروض. لازم يطابق `version:` في pubspec.yaml.
const String kAppVersion = '0.1.2+3';

/// شاشة "عن التطبيق" مختصرة. التفاصيل الكاملة للمصادر والتراخيص في CREDITS.md بالمستودع.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        glow: true,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'عن التطبيق', color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Engilify', style: TextStyle(color: fg, fontSize: 22, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          Text('بدل ما تسمع سبوتفاي اسمع الانجيل',
                              style: TextStyle(color: fg.withValues(alpha: 0.75), fontSize: 13.5)),
                          const SizedBox(height: 14),
                          _p(fg, 'تطبيق مجاني بدون إعلانات، تقرأ فيه الكتاب المقدس وتسمعه وتصلي الأجبية، بهدوء وفي أي وقت.'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _section(fg, 'ماذا يقدّم التطبيق', [
                      'الكتاب المقدس بالعربية (ترجمة سميث فان دايك) مع الترجمة الإنجليزية KJV، تقرأ كل إصحاح وتسمعه.',
                      'أصوات متعددة للقراءة: برسوم القمص إسحق، د. عادل نصحي، الكتاب المقدس الدرامي، والترجمة العربية الجديدة. لكل صوت الأسفار المتاحة له، وتختار بينها من داخل الإصحاح.',
                      'تفسير القمص تادرس يعقوب ملطي والقمص أنطونيوس فكري لعدد من الأسفار.',
                      'الأجبية بنصوصها وبأصوات ستة قراء، ضمن المنجلية.',
                      'التحميل للاستماع بدون إنترنت: اضغط "تحميل" في أي إصحاح أو صلاة. الترجمة العربية الجديدة تُسمع أونلاين فقط.',
                      'أدوات القراءة: سرعة الصوت، مؤقت النوم، وضع التركيز، حجم الخط وسُمكه، التشكيل، تلوين الآيات ونسخها ومشاركتها، البحث، والعلامات.',
                    ]),
                    const SizedBox(height: 12),
                    _section(fg, 'عِش الأجواء', [
                      'اصنع أجواءً تساعدك على قراءة كلمة الله والاستماع إليها والتأمل فيها، في لحظات من السلام والهدوء.',
                      'الأصوات المحيطة: استمتع بأصوات الطبيعة الهادئة، مثل المطر والرياح والمياه، واجعلها رفيقًا لك أثناء القراءة.',
                      'الصور: خلفيات هادئة لشاشة القراءة.',
                      'المشاهد المرئية: مشاهد طبيعية هادئة تضفي على وقت قراءتك للكتاب المقدس أجواءً من السلام والتأمل.',
                    ]),
                    const SizedBox(height: 12),
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('© 2026 Engilify — Marco Sawiris',
                              textDirection: TextDirection.ltr,
                              style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 10),
                          _p(fg, 'جميع الحقوق محفوظة.'),
                          _p(fg, 'التطبيق وتصميماته وأكوادُه ومكوناته الأصلية ومستودع المشروع محمية بحقوق الملكية الفكرية، وهي ملك حصري لمالك التطبيق ومصممه.'),
                          _p(fg, 'لا يُسمح بالنسخ أو التعديل أو النشر أو إعادة الاستخدام دون إذن كتابي مسبق من المالك.'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('الإصدار $kAppVersion', style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 12.5)),
                          const SizedBox(height: 12),
                          Text('النصوص والتسجيلات ملك أصحابها.',
                              style: TextStyle(color: fg.withValues(alpha: 0.85), fontSize: 13.5, height: 1.7)),
                          const SizedBox(height: 12),
                          Text(kOnavAttribution,
                              style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 12, height: 1.7)),
                        ],
                      ),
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

  Widget _p(Color fg, String t) =>
      Text(t, style: TextStyle(color: fg.withValues(alpha: 0.85), fontSize: 13.5, height: 1.8));

  Widget _section(Color fg, String title, List<String> items) => GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: fg, fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            for (final t in items) Padding(padding: const EdgeInsets.only(bottom: 8), child: _p(fg, t)),
          ],
        ),
      );
}
