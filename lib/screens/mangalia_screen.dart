import 'package:flutter/material.dart';

import '../app_state.dart';
import '../content/liturgy_content.dart';
import '../content/models.dart';
import '../content/registry.dart';
import '../widgets.dart';
import '../widgets/library_items.dart';
import 'coptic_screens.dart';
import 'daily_readings_screen.dart';
import 'liturgy_screen.dart';
import 'module_screen.dart';
import 'psalmody_screen.dart';

/// المنجلية: مكتبة الكنيسة. آية اليوم وقراءات اليوم فوق، وبعدهم صفوف الكتب.
class MangaliaScreen extends StatelessWidget {
  const MangaliaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final psalmody = ContentRegistry.byId('psalmody');
    final kh = ContentRegistry.byId('khulagy');
    List<ContentEntry> pick(List<String> ids) => [
          for (final id in ids)
            if (kh.entries.any((e) => e.id == id)) kh.entries.firstWhere((e) => e.id == id),
        ];

    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'المنجلية', color: fg),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 4, appScreenGutter, 24),
                  children: [
                    const _MangaliaHeader(),
                    const SizedBox(height: 14),
                    const TodaysVerseCard(),
                    const ReadingsGlossRow(),
                    const SizedBox(height: 4),
                    GlossRow(
                      icon: Icons.menu_book_rounded,
                      label: 'الخولاجي',
                      sub: 'رفع البخور · المردات · اللقانات · القنديل',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LiturgyGroupScreen(
                            title: 'الخولاجي',
                            refs: [
                              LiturgyRef.entry('رفع بخور عشية وباكر', 'الخولاجي', 'kh-vespers'),
                              LiturgyRef.entry('مردات خدمة الشماس', 'الخولاجي', 'kh-maradat'),
                              LiturgyRef.doc('لقان عيد الرسل', 'اللقانات الثلاثة', LiturgyContent.lakan, 0),
                              LiturgyRef.doc('لقان خميس العهد', 'اللقانات الثلاثة', LiturgyContent.lakan, 1),
                              LiturgyRef.doc('لقان عيد الغطاس', 'اللقانات الثلاثة', LiturgyContent.lakan, 2),
                              LiturgyRef.entry('صلاة القنديل', 'الخولاجي', 'kh-qandil'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    GlossRow(
                      icon: Icons.event_note_rounded,
                      label: 'القطمارس',
                      sub: 'قراءات كل يوم مربوطة بالتقويم',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DailyReadingsScreen())),
                    ),
                    GlossRow(
                      icon: Icons.auto_stories_rounded,
                      label: 'السنكسار',
                      sub: 'سير القديسين والشهداء حسب اليوم القبطي',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SynaxariumScreen())),
                    ),
                    GlossRow(
                      icon: Icons.music_note_rounded,
                      label: 'الإبصلمودية',
                      sub: 'التسبحة السنوية والكيهكية · ${pluralCount(psalmody.entries.length, one: 'لحن', two: 'لحنان', few: 'ألحان', many: 'لحنًا')}',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PsalmodyScreen(module: psalmody))),
                    ),
                    GlossRow(
                      icon: Icons.dark_mode_rounded,
                      label: 'دلل أسبوع الآلام',
                      sub: 'البصخة المقدسة يوم بيوم، من سبت لعازر لعيد القيامة',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DallalScreen())),
                    ),
                    GlossRow(
                      icon: Icons.water_drop_rounded,
                      label: 'صلوات أخرى',
                      sub: 'صلاة السجدة',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LiturgyDocScreen(
                            title: 'صلاة السجدة',
                            asset: LiturgyContent.sagda,
                          ),
                        ),
                      ),
                    ),
                    GlossRow(
                      icon: Icons.church_rounded,
                      label: 'صلوات القداس',
                      sub: 'الباسيلي · الغريغوري · الكيرلسي · القسمة',
                      onTap: () => _open(context, 'صلوات القداس', pick(['kh-basil', 'kh-gregory', 'kh-cyril', 'sv-kesma'])),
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

  void _open(BuildContext context, String title, List<ContentEntry> entries) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => _GroupScreen(title: title, entries: entries)));
  }
}

/// هيدر كبير للشاشة.
class _MangaliaHeader extends StatelessWidget {
  const _MangaliaHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 132,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/headers/hdr_mark.webp', fit: BoxFit.cover, alignment: const Alignment(-0.5, -0.35)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x3305010F), Color(0xE605010F)],
              ),
            ),
          ),
          Positioned(
            right: 16,
            left: 16,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('المنجلية',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, height: 1.1)),
                const SizedBox(height: 4),
                Text('مكتبة الكنيسة القبطية — الخولاجي والقطمارس والسنكسار والإبصلمودية',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 11.5, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// قايمة محتوى مجموعة (الخولاجي / صلوات أخرى / صلوات القداس).
class _GroupScreen extends StatelessWidget {
  final String title;
  final List<ContentEntry> entries;
  const _GroupScreen({required this.title, required this.entries});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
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
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                  children: [
                    for (final e in entries)
                      GlossRow(
                        icon: Icons.article_rounded,
                        label: e.title,
                        sub: e.subtitle,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EntryScreen(entry: e))),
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
}
