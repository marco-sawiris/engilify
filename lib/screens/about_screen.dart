import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets.dart';
import '../listen_stats.dart';
import '../reading_plan.dart';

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
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 8, appScreenGutter, 28),
                  children: aboutBodyChildren(fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// محتوي «عن التطبيق» من غير الهيكل: بيستخدم في شاشة عن التطبيق وفي أسفل
/// شاشة «مكتبتي». includeStats=false لما الإحصائيات معروضة في تاب لوحدها.
List<Widget> aboutBodyChildren(Color fg, {bool includeStats = true}) => [
      GlassCard(
        radius: 24,
        strength: 0.62,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 17),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            // أيقونة التطبيق الحقيقية (نفس أيقونة اللانشر) مش أيقونة كتاب.
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                'assets/icon/app_icon.png',
                width: 54,
                height: 54,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Engilify', style: TextStyle(color: fg, fontSize: 23, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text('بدل ما تسمع سبوتفاي…',
                    style: TextStyle(color: fg.withValues(alpha: 0.68), fontSize: 11.5)),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                  color: cyan.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: cyan.withValues(alpha: 0.22))),
              child: const Text('نسخة تجريبية',
                  style: TextStyle(color: cyan, fontSize: 9.5, fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 15),
          Container(height: 1, color: cyan.withValues(alpha: 0.16)),
          const SizedBox(height: 13),
          aboutP(fg, 'تطبيق مجاني بدون إعلانات، تقرأ فيه الكتاب المقدس وتسمعه وتصلي الأجبية، بهدوء وفي أي وقت.'),
        ]),
      ),
      if (includeStats) ...[
        const SizedBox(height: 12),
        listenStatsCard(fg),
      ],
      const SizedBox(height: 12),
      aboutSection(fg, 'ماذا يقدّم التطبيق', [
        'الكتاب المقدس بالعربية بترجمة سميث فان دايك، وبالإنجليزية KJV، مع قراءة وسماع كل إصحاح.',
        'أصوات قراءة متعددة: برسوم القمص إسحق، د. عادل نصحي، الكتاب المقدس الدرامي، والترجمة العربية الجديدة، مع الأسفار المتاحة لكل صوت وإمكانية الاختيار من داخل الإصحاح.',
        'تفسير القمص تادرس يعقوب ملطي والقمص أنطونيوس فكري لعدد من الأسفار.',
        'الأجبية بنصوصها وبأصوات ستة قراء، ضمن المنجلية.',
        'التحميل للاستماع دون إنترنت من خلال زر «تحميل» في أي إصحاح أو صلاة، باستثناء الترجمة العربية الجديدة المتاحة للاستماع أونلاين فقط.',
        'أدوات القراءة: سرعة الصوت، مؤقت النوم، وضع التركيز، حجم الخط وسُمكه، التشكيل، تلوين الآيات ونسخها ومشاركتها، البحث، والعلامات.',
      ], numbered: true),
      const SizedBox(height: 12),
      aboutSection(fg, 'المصادر', [
        'الكتاب المقدس: ترجمة سميث فان دايك، والترجمة الإنجليزية KJV — ملك عام.',
        'نصوص الخولاجي والإبصلمودية: موقع الأنبا تكلا هيمانوت (st-takla.org).',
        'دلل أسبوع الآلام وصلاة السجدة واللقانات: موقع الأنبا تكلا هيمانوت (st-takla.org)، وكتاب السجدة وكتاب لقان عيد الظهور للقمص يعقوب ناديان — كنيسة ماربشوي القبطية الأرثوذكسية (saintbishoy.ca).',
      ]),
      const SizedBox(height: 12),
      aboutSection(fg, 'عِش الأجواء', [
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
            aboutP(fg, 'جميع الحقوق محفوظة.'),
            aboutP(fg, 'التطبيق وتصميماته وأكوادُه ومكوناته الأصلية ومستودع المشروع محمية بحقوق الملكية الفكرية، وهي ملك حصري لمالك التطبيق ومصممه.'),
            aboutP(fg, 'لا يُسمح بالنسخ أو التعديل أو النشر أو إعادة الاستخدام دون إذن كتابي مسبق من المالك.'),
          ],
        ),
      ),
    ];

String ar1(double v) =>
    v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

/// متابعة سمع كلمة الله: أرقام حقيقية من التشغيل الفعلي بس (ListenStats).
Widget listenStatsCard(Color fg) {
  final rows = <(IconData, String, String)>[
    (Icons.headphones_rounded, 'سمعتَ اليوم', '${uiNum(ListenStats.todayMinutes())} دقيقة من ${uiNum(ListenStats.goalMinutes)}'),
    (Icons.event_repeat_rounded, 'أيام متوالية في السمع', uiNum(ListenStats.streakDays())),
    (Icons.history_rounded, 'جملة ما سمعت', '${ar1(ListenStats.totalHours())} ساعة'),
    (Icons.flag_rounded, 'القانون اليومي', '${uiNum(ListenStats.goalMinutes)} دقيقة'),
  ];
  return FlatSurface(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Padding(
        padding: EdgeInsets.only(top: 8, bottom: 4),
        child: Text('سماع كلمة الله', style: TextStyle(color: gold, fontSize: 14, fontWeight: FontWeight.w800)),
      ),
      for (var i = 0; i < rows.length; i++)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            border: i + 1 < rows.length ? Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08))) : null,
          ),
          child: Row(children: [
            Icon(rows[i].$1, color: gold.withValues(alpha: 0.85), size: 19),
            const SizedBox(width: 10),
            Expanded(child: Text(rows[i].$2, style: TextStyle(color: fg, fontSize: 14.5, fontWeight: FontWeight.w600))),
            Text(rows[i].$3, style: const TextStyle(color: gold, fontSize: 14.5, fontWeight: FontWeight.w800)),
          ]),
        ),
    ]),
  );
}

Widget aboutP(Color fg, String t) =>
    Text(t, style: TextStyle(color: fg.withValues(alpha: 0.85), fontSize: 13.5, height: 1.8));

Widget aboutSection(Color fg, String title, List<String> items, {bool numbered = false}) => GlassCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            if (title.contains('يقدّم'))
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Image.asset(
                  'assets/icon/app_icon.png',
                  width: 30,
                  height: 30,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: cyan.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cyan.withValues(alpha: 0.22)),
                ),
                child: Icon(aboutIconFor(title), color: cyan, size: 18),
              ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(title,
                  style: const TextStyle(color: cyan, fontSize: 13, fontWeight: FontWeight.w800)),
            ),
          ]),
          const SizedBox(height: 10),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: numbered
                  ? Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${i + 1}. ',
                            style: const TextStyle(
                                color: cyan, fontWeight: FontWeight.w800),
                          ),
                          TextSpan(text: items[i]),
                        ],
                      ),
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                          color: fg.withValues(alpha: 0.85),
                          fontSize: 13.5,
                          height: 1.8),
                    )
                  : aboutP(fg, items[i]),
            ),
        ],
      ),
    );

/// أيقونة كل قسم في «عن التطبيق» (نفس لغة تصميم شاشة المكتبة).
IconData aboutIconFor(String title) {
  if (title.contains('يقدّم')) return Icons.auto_stories_rounded;
  if (title.contains('المصادر')) return Icons.library_books_rounded;
  if (title.contains('الأجواء')) return Icons.graphic_eq_rounded;
  if (title.contains('سماع')) return Icons.headphones_rounded;
  return Icons.info_outline_rounded;
}
