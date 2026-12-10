import 'package:flutter/material.dart';

import 'tokens.dart';
import 'widgets.dart';

/// عن التطبيق باللغة الجديدة — نفس نصوص الشاشة القديمة (about_screen.dart).
class AboutNxScreen extends StatelessWidget {
  const AboutNxScreen({super.key});

  static const _offers = [
    'الكتاب المقدس بالعربية (ترجمة سميث فان دايك) مع الترجمة الإنجليزية KJV، تقرأ كل إصحاح وتسمعه.',
    'أصوات متعددة للقراءة: برسوم القمص إسحق، د. عادل نصحي، الكتاب المقدس الدرامي، والترجمة العربية الجديدة.',
    'تفسير القمص تادرس يعقوب ملطي والقمص أنطونيوس فكري لعدد من الأسفار.',
    'الأجبية بنصوصها وبأصوات ستة قراء، ضمن المنجلية.',
    'التحميل للاستماع بدون إنترنت: اضغط «تحميل» في أي إصحاح أو صلاة.',
    'أدوات القراءة: سرعة الصوت، مؤقت النوم، وضع التركيز، حجم الخط وسُمكه، التشكيل، تلوين الآيات ونسخها ومشاركتها، البحث، والعلامات.',
  ];

  // المصادر بقت في CREDITS.md بس (قرار ماركو)، النص سايبه هنا كمرجع ومش بيتعرض.
  // ignore: unused_field
  static const _sources = [
    ('الكتاب المقدس: ترجمة سميث فان دايك، والترجمة الإنجليزية KJV — ملك عام.', ''),
    ('نصوص الخولاجي والإبصلمودية: موقع الأنبا تكلا هيمانوت.', 'st-takla.org'),
    (
      'دلل أسبوع الآلام وصلاة السجدة واللقانات: موقع الأنبا تكلا هيمانوت، وكتاب السجدة وكتاب لقان عيد الظهور للقمص يعقوب ناديان — كنيسة ماربشوي القبطية الأرثوذكسية.',
      'st-takla.org · saintbishoy.ca'
    ),
  ];

  static const _ambience = [
    'الأصوات المحيطة: أصوات الطبيعة الهادئة، مثل المطر والرياح والمياه.',
    'الصور: خلفيات هادئة لشاشة القراءة.',
    'المشاهد المرئية: مشاهد طبيعية هادئة تضفي على وقت قراءتك أجواءً من السلام والتأمل.',
  ];

  @override
  Widget build(BuildContext context) {
    return NxScaffold(
      title: 'عن التطبيق',
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 16, Nx.gutter, 24),
        children: [
          NxGlassCard(
            radius: Nx.rCardBig,
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Engilify', style: Nx.h1.copyWith(fontSize: 24)),
                    const SizedBox(height: 4),
                    Text('بدل ما تسمع سبوتفاي اسمع الانجيل', style: Nx.uiSmall.copyWith(fontSize: 11.5)),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                  decoration: BoxDecoration(
                    color: Nx.cyan.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Nx.cyan.withValues(alpha: 0.22)),
                  ),
                  child: Text('نسخة تجريبية',
                      style: Nx.uiSmall.copyWith(color: Nx.cyan, fontSize: 9.5, fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 14),
              Container(height: 1, color: Nx.hair),
              const SizedBox(height: 12),
              Text(
                'تطبيق مجاني بدون إعلانات، تقرأ فيه الكتاب المقدس وتسمعه وتصلي الأجبية، بهدوء وفي أي وقت.',
                style: Nx.ui.copyWith(fontSize: 13, height: 1.8, color: Nx.ink70),
              ),
            ]),
          ),
          const SizedBox(height: 22),
          _Block(title: 'ماذا يقدّم التطبيق', items: _offers),
          const SizedBox(height: 18),
          _Block(title: 'عِش الأجواء', items: _ambience),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  final String title;
  final List<String> items;
  final List<(String, String)> sources;
  const _Block({required this.title, this.items = const [], this.sources = const []}); // ignore: unused_element_parameter

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NxSectionLabel(title),
        const SizedBox(height: 10),
        NxGlassCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final s in sources)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 7),
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(color: Nx.cyan, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.$1, style: Nx.ui.copyWith(fontSize: 12.5, height: 1.85, color: Nx.ink70)),
                            if (s.$2.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(s.$2, style: Nx.uiSmall.copyWith(fontSize: 11, color: Nx.cyan)),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              for (final t in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 7),
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(color: Nx.cyan, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(t, style: Nx.ui.copyWith(fontSize: 12.5, height: 1.85, color: Nx.ink70))),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
