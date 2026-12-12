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
import '../newui/widgets.dart' show NxPressable, NxGlassCard;
import '../newui/tokens.dart' show Nx;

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
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 12, appScreenGutter, 24),
                  children: [
                    NxGlassCard(
                      radius: Nx.rCard,
                      strength: 0.72,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: cyan.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: cyan.withValues(alpha: 0.25)),
                            ),
                            child: const Icon(Icons.library_books_rounded, color: cyan, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('مكتبة الكنيسة',
                                    style: TextStyle(color: fg, fontSize: 18, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Text(
                                  'المنجلية هي حاملة الإنجيل في الكنيسة القبطية، وبيتُقرأ منها كتب الكنيسة على مدار السنة. هنا تجد كتب الكنيسة في مكان واحد.',
                                  style: TextStyle(color: fg.withValues(alpha: 0.70), fontSize: 12.5, height: 1.7),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const TodaysVerseCard(),
                    const SizedBox(height: 12),
                    const ReadingsGlossRow(),
                    const SizedBox(height: 16),
                    const _LibrarySectionHeading(title: 'أقسام المكتبة', detail: '٧ أقسام'),
                    const SizedBox(height: 8),
                    _LibRow(
                      no: 1,
                      icon: Icons.menu_book_rounded,
                      title: 'الخولاجي',
                      sub: 'رفع البخور · المردات · اللقانات · القنديل',
                      ready: true,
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
                    _LibRow(
                      no: 2,
                      icon: Icons.event_note_rounded,
                      title: 'القطمارس',
                      sub: 'قراءات كل يوم مربوطة بالتقويم',
                      ready: true,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const DailyReadingsScreen())),
                    ),
                    _LibRow(
                      no: 3,
                      icon: Icons.auto_stories_rounded,
                      title: 'السنكسار',
                      sub: 'سير القديسين والشهداء حسب اليوم القبطي',
                      ready: true,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const SynaxariumScreen())),
                    ),
                    _LibRow(
                      no: 4,
                      icon: Icons.music_note_rounded,
                      title: 'الإبصلمودية',
                      sub:
                          'التسبحة السنوية والكيهكية · ${pluralCount(psalmody.entries.length, one: 'لحن', two: 'لحنان', few: 'ألحان', many: 'لحنًا')}',
                      ready: true,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => PsalmodyScreen(module: psalmody))),
                    ),
                    _LibRow(
                      no: 5,
                      icon: Icons.dark_mode_rounded,
                      title: 'دلل أسبوع الآلام',
                      sub: 'البصخة المقدسة يوم بيوم، من سبت لعازر لعيد القيامة',
                      ready: true,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const DallalScreen())),
                    ),
                    _LibRow(
                      no: 6,
                      icon: Icons.water_drop_rounded,
                      title: 'صلوات أخرى',
                      sub: 'صلاة السجدة',
                      ready: true,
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
                    _LibRow(
                      no: 7,
                      icon: Icons.church_rounded,
                      title: 'صلوات القداس',
                      sub: 'الباسيلي · الغريغوري · الكيرلسي · القسمة',
                      ready: true,
                      onTap: () => _open(context,
                          'صلوات القداس', pick(['kh-basil', 'kh-gregory', 'kh-cyril', 'sv-kesma'])),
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

class _LibrarySectionHeading extends StatelessWidget {
  final String title;
  final String detail;
  const _LibrarySectionHeading({required this.title, required this.detail});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    return Row(children: [
      Container(width: 3, height: 19, decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(4))),
      const SizedBox(width: 8),
      Expanded(
          child: Text(title,
              style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w800))),
      Text(detail, style: TextStyle(color: fg.withValues(alpha: 0.48), fontSize: 11)),
    ]);
  }
}

/// صف قسم في المنجلية بنفس لغة كارت المكتبة: رقم، أيقونة، عنوان، وصف، وشيفرون.
class _LibRow extends StatelessWidget {
  final int no;
  final IconData icon;
  final String title;
  final String sub;
  final bool ready;
  final VoidCallback onTap;
  const _LibRow({
    required this.no,
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
    this.ready = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: NxPressable(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: NxGlassCard(
            radius: Nx.rCard,
            strength: 0.65,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cyan.withValues(alpha: 0.09),
                      border: Border.all(color: cyan.withValues(alpha: 0.20))),
                  alignment: Alignment.center,
                  child: Text('$no',
                      style: const TextStyle(color: cyan, fontSize: 12, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 48,
                  height: 52,
                  decoration: BoxDecoration(
                    color: cyan.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: cyan.withValues(alpha: 0.22)),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: cyan, size: 25),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(color: fg, fontSize: 15.5, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(sub,
                          style: TextStyle(
                              color: fg.withValues(alpha: 0.58), fontSize: 11.5, height: 1.4)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left_rounded, color: cyan, size: 22),
              ],
            ),
          ),
        ),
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
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 12, appScreenGutter, 24),
                  children: [
                    for (final e in entries)
                      _LibRow(
                        no: entries.indexOf(e) + 1,
                        icon: Icons.article_rounded,
                        title: e.title,
                        sub: e.subtitle ?? '',
                        ready: true,
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => EntryScreen(entry: e))),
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
