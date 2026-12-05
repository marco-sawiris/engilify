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
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Engilify', style: TextStyle(color: fg, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('بدل ما تسمع سبوتفاي اسمع الانجيل',
                style: TextStyle(color: fg.withValues(alpha: 0.75), fontSize: 13.5)),
            const SizedBox(height: 14),
            aboutP(fg, 'تطبيق مجاني بدون إعلانات، تقرأ فيه الكتاب المقدس وتسمعه وتصلي الأجبية، بهدوء وفي أي وقت.'),
          ],
        ),
      ),
      if (includeStats) ...[
        const SizedBox(height: 12),
        listenStatsCard(fg),
      ],
      const SizedBox(height: 12),
      aboutSection(fg, 'ماذا يقدّم التطبيق', [
        'الكتاب المقدس بالعربية (ترجمة سميث فان دايك) مع الترجمة الإنجليزية KJV، تقرأ كل إصحاح وتسمعه.',
        'أصوات متعددة للقراءة: برسوم القمص إسحق، د. عادل نصحي، الكتاب المقدس الدرامي، والترجمة العربية الجديدة. لكل صوت الأسفار المتاحة له، وتختار بينها من داخل الإصحاح.',
        'تفسير القمص تادرس يعقوب ملطي والقمص أنطونيوس فكري لعدد من الأسفار.',
        'الأجبية بنصوصها وبأصوات ستة قراء، ضمن المنجلية.',
        'التحميل للاستماع بدون إنترنت: اضغط "تحميل" في أي إصحاح أو صلاة. الترجمة العربية الجديدة تُسمع أونلاين فقط.',
        'أدوات القراءة: سرعة الصوت، مؤقت النوم، وضع التركيز، حجم الخط وسُمكه، التشكيل، تلوين الآيات ونسخها ومشاركتها، البحث، والعلامات.',
      ]),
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

String ar1(double v) {
  final t = v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
  const dg = '٠١٢٣٤٥٦٧٨٩';
  return t.split('').map((c) => c == '.' ? '٫' : (int.tryParse(c) == null ? c : dg[int.parse(c)])).join();
}

/// متابعة سمع كلمة الله: أرقام حقيقية من التشغيل الفعلي بس (ListenStats).
Widget listenStatsCard(Color fg) {
  final rows = <(IconData, String, String)>[
    (Icons.headphones_rounded, 'سمعتَ اليوم', '${arNum(ListenStats.todayMinutes())} دقيقة من ${arNum(ListenStats.goalMinutes)}'),
    (Icons.event_repeat_rounded, 'أيام متوالية في السمع', arNum(ListenStats.streakDays())),
    (Icons.history_rounded, 'جملة ما سمعت', '${ar1(ListenStats.totalHours())} ساعة'),
    (Icons.flag_rounded, 'القانون اليومي', '${arNum(ListenStats.goalMinutes)} دقيقة'),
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

Widget aboutSection(Color fg, String title, List<String> items) => GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: fg, fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          for (final t in items) Padding(padding: const EdgeInsets.only(bottom: 8), child: aboutP(fg, t)),
        ],
      ),
    );
