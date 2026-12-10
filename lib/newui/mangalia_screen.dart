import 'package:flutter/material.dart';

import '../content/daily_readings.dart';
import '../content/liturgy_content.dart';
import '../content/models.dart';
import '../content/registry.dart';
import '../screens/coptic_screens.dart' show SynaxariumScreen;
import '../screens/daily_readings_screen.dart';
import '../screens/home_cards_screen.dart' show HomeCardsScreen;
import '../screens/liturgy_screen.dart'
    show DallalScreen, LiturgyDocScreen, LiturgyGroupScreen, LiturgyRef;
import '../screens/module_screen.dart' show EntryScreen;
import '../screens/psalmody_screen.dart' show PsalmodyScreen;
import '../widgets.dart' show pluralCount;
import 'tokens.dart';
import 'widgets.dart';

/// بند واحد في «أقسام المكتبة». العنوان والوصف زي ما هما في الشاشة القديمة
/// بالحرف، و[tag] كلمة قصيرة بتقول نوع المحتوى عشان الأنواع تبان من أول نظرة.
class NxMangaliaItem {
  final String id;
  final IconData icon;
  final String title;
  final String sub;
  final String tag;

  /// الإبصلمودية هي كارت التسابيح والمدائح: بتاخد كارت أوسع ومساحة أكبر.
  final bool featured;

  const NxMangaliaItem({
    required this.id,
    required this.icon,
    required this.title,
    required this.sub,
    required this.tag,
    this.featured = false,
  });
}

/// تعريف المنجلية زي ما هو في الشاشة القديمة.
const String nxMangaliaIntro =
    'المنجلية هي حاملة الإنجيل في الكنيسة القبطية، وبيتُقرأ منها كتب الكنيسة على مدار السنة. هنا تجد كتب الكنيسة في مكان واحد.';

/// الأقسام السبعة بنفس الترتيب ونفس النصوص، وعدد ألحان الإبصلمودية من الداتا.
List<NxMangaliaItem> nxMangaliaItems() {
  final psalmody = ContentRegistry.byId('psalmody');
  final n = psalmody.entries.length;
  return [
    const NxMangaliaItem(
      id: 'khulagy',
      icon: Icons.menu_book_rounded,
      title: 'الخولاجي',
      sub: 'رفع البخور · المردات · اللقانات · القنديل',
      tag: 'صلوات وطقوس',
    ),
    const NxMangaliaItem(
      id: 'katameros',
      icon: Icons.event_note_rounded,
      title: 'القطمارس',
      sub: 'قراءات كل يوم مربوطة بالتقويم',
      tag: 'قراءات يومية',
    ),
    const NxMangaliaItem(
      id: 'synaxarium',
      icon: Icons.auto_stories_rounded,
      title: 'السنكسار',
      sub: 'سير القديسين والشهداء حسب اليوم القبطي',
      tag: 'سِيَر',
    ),
    NxMangaliaItem(
      id: 'psalmody',
      icon: Icons.music_note_rounded,
      title: 'الإبصلمودية',
      sub:
          'التسبحة السنوية والكيهكية · ${pluralCount(n, one: 'لحن', two: 'لحنان', few: 'ألحان', many: 'لحنًا')}',
      tag: 'تسابيح ومدائح',
      featured: true,
    ),
    const NxMangaliaItem(
      id: 'dallal',
      icon: Icons.dark_mode_rounded,
      title: 'دلل أسبوع الآلام',
      sub: 'البصخة المقدسة يوم بيوم، من سبت لعازر لعيد القيامة',
      tag: 'ألحان البصخة',
    ),
    const NxMangaliaItem(
      id: 'other',
      icon: Icons.water_drop_rounded,
      title: 'صلوات أخرى',
      sub: 'صلاة السجدة',
      tag: 'صلوات',
    ),
    const NxMangaliaItem(
      id: 'liturgy',
      icon: Icons.church_rounded,
      title: 'صلوات القداس',
      sub: 'الباسيلي · الغريغوري · الكيرلسي · القسمة',
      tag: 'صلوات القداس',
    ),
  ];
}

/// المنجلية بالتصميم الجديد: آية اليوم وقراءات اليوم فوق، وبعدهم أقسام المكتبة
/// السبعة. مفيش «جاهز» على الصفوف (ماركو شالها)، ومفيش زرار من غير وظيفة.
class NxMangaliaScreen extends StatelessWidget {
  final List<NxMangaliaItem>? items;

  /// بيانات جاهزة للعرض والرندر؛ لو null الشاشة بتقراها من نفس مصادر التطبيق.
  final String? verseText;
  final String? verseRef;
  final String? readingsSub;

  /// الضغط على قسم: لو مفيش callback الشاشة بتفتح نفس وجهة الشاشة القديمة.
  final ValueChanged<String>? onSection;
  final VoidCallback? onReadings;
  final bool showBack;

  const NxMangaliaScreen({
    super.key,
    this.items,
    this.verseText,
    this.verseRef,
    this.readingsSub,
    this.onSection,
    this.onReadings,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    final list = items ?? nxMangaliaItems();
    return NxScaffold(
      title: 'المنجلية',
      subtitle: 'مكتبة الكنيسة',
      showBack: showBack,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 14, Nx.gutter, 30),
        children: [
          _VerseCard(text: verseText, ref: verseRef),
          const SizedBox(height: 12),
          _ReadingsCard(
            sub: readingsSub,
            onTap: onReadings ?? () => _openReadings(context),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Expanded(child: NxSectionLabel('أقسام المكتبة')),
              const SizedBox(width: 10),
              Nx.digits(
                '${list.length}',
                style: Nx.uiSmall.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              Text('أقسام', style: Nx.uiSmall.copyWith(fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < list.length; i++) ...[
            _SectionCard(
              no: i + 1,
              item: list[i],
              onTap: () =>
                  (onSection ?? (id) => _openSection(context, id))(list[i].id),
            ),
            if (i != list.length - 1) const SizedBox(height: 10),
          ],
          const SizedBox(height: 18),
          _IntroCard(),
        ],
      ),
    );
  }

  void _openReadings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DailyReadingsScreen()),
    );
  }

  void _openSection(BuildContext context, String id) {
    switch (id) {
      case 'khulagy':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const LiturgyGroupScreen(
              title: 'الخولاجي',
              refs: [
                LiturgyRef.entry(
                  'رفع بخور عشية وباكر',
                  'الخولاجي',
                  'kh-vespers',
                ),
                LiturgyRef.entry('مردات خدمة الشماس', 'الخولاجي', 'kh-maradat'),
                LiturgyRef.doc(
                  'لقان عيد الرسل',
                  'اللقانات الثلاثة',
                  LiturgyContent.lakan,
                  0,
                ),
                LiturgyRef.doc(
                  'لقان خميس العهد',
                  'اللقانات الثلاثة',
                  LiturgyContent.lakan,
                  1,
                ),
                LiturgyRef.doc(
                  'لقان عيد الغطاس',
                  'اللقانات الثلاثة',
                  LiturgyContent.lakan,
                  2,
                ),
                LiturgyRef.entry('صلاة القنديل', 'الخولاجي', 'kh-qandil'),
              ],
            ),
          ),
        );
        break;
      case 'katameros':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DailyReadingsScreen()),
        );
        break;
      case 'synaxarium':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SynaxariumScreen()),
        );
        break;
      case 'psalmody':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                PsalmodyScreen(module: ContentRegistry.byId('psalmody')),
          ),
        );
        break;
      case 'dallal':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DallalScreen()),
        );
        break;
      case 'other':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const LiturgyDocScreen(
              title: 'صلاة السجدة',
              asset: LiturgyContent.sagda,
            ),
          ),
        );
        break;
      case 'liturgy':
        final kh = ContentRegistry.byId('khulagy');
        List<ContentEntry> pick(List<String> ids) => [
          for (final id in ids)
            if (kh.entries.any((e) => e.id == id))
              kh.entries.firstWhere((e) => e.id == id),
        ];
        final entries = pick([
          'kh-basil',
          'kh-gregory',
          'kh-cyril',
          'sv-kesma',
        ]);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                _GroupScreen(title: 'صلوات القداس', entries: entries),
          ),
        );
        break;
    }
  }
}

/// آية اليوم: أعلى عنصر في الشاشة، النص الكتابي بخط القراءة.
class _VerseCard extends StatelessWidget {
  final String? text;
  final String? ref;
  const _VerseCard({this.text, this.ref});

  @override
  Widget build(BuildContext context) {
    if (text != null) return _card(text!, ref ?? '');
    return FutureBuilder<(String, String)?>(
      future: HomeCardsScreen.todaysVerse(),
      builder: (context, snap) {
        final v = snap.data;
        if (v == null) return const SizedBox.shrink();
        return _card(v.$1, v.$2);
      },
    );
  }

  Widget _card(String verse, String reference) {
    final now = DateTime.now();
    final date =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    return NxGlassCard(
      radius: Nx.rCardBig,
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 16),
      child: Stack(
        children: [
          Positioned(
            left: -4,
            top: -26,
            child: IgnorePointer(
              child: Text(
                '”',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 104,
                  height: 1,
                  color: Nx.cyan.withValues(alpha: 0.10),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 14,
                    color: Nx.cyan,
                  ),
                  const SizedBox(width: 6),
                  const Text('آية اليوم', style: Nx.label),
                  const Spacer(),
                  Nx.digits(date, style: Nx.uiSmall.copyWith(fontSize: 11)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                verse,
                textAlign: TextAlign.right,
                style: Nx.scripture(size: 19, height: 1.95),
              ),
              const SizedBox(height: 10),
              Container(height: 1, color: Nx.hair),
              const SizedBox(height: 8),
              Text(
                reference,
                textAlign: TextAlign.left,
                style: Nx.uiSmall.copyWith(
                  fontSize: 11.5,
                  color: Nx.cyan.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// قراءات اليوم: كارت فيه التاريخ القبطي وإنجيل القداس، بيفتح شاشة القراءات.
class _ReadingsCard extends StatelessWidget {
  final String? sub;
  final VoidCallback onTap;
  const _ReadingsCard({required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (sub != null) return _card(sub!);
    return FutureBuilder<DailyReadings?>(
      future: DailyReadingsStore.forDate(DateTime.now()),
      builder: (context, snap) {
        final d = snap.data;
        var s = 'القطمارس وتذكارات اليوم';
        if (d != null) {
          String? gospel;
          for (final sv in d.services) {
            for (final r in sv.readings) {
              if (r.type.contains('إنجيل')) {
                gospel = r.ref;
                break;
              }
            }
            if (gospel != null) break;
          }
          s = gospel == null ? d.coptic : '${d.coptic} · إنجيل القداس: $gospel';
        }
        return _card(s);
      },
    );
  }

  Widget _card(String s) {
    return NxGlassCard(
      onTap: onTap,
      radius: Nx.rCard,
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      child: Row(
        children: [
          const _IconTile(icon: Icons.today_outlined, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('قراءات اليوم', style: Nx.h2.copyWith(fontSize: 15.5)),
                const SizedBox(height: 3),
                Text(
                  s,
                  style: Nx.uiSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_left_rounded, size: 20, color: Nx.ink45),
        ],
      ),
    );
  }
}

/// كارت قسم واحد. الإبصلمودية (تسابيح ومدائح) كارت أوسع وبعنوان أكبر.
class _SectionCard extends StatelessWidget {
  final int no;
  final NxMangaliaItem item;
  final VoidCallback onTap;
  const _SectionCard({
    required this.no,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final big = item.featured;
    final row = Row(
      children: [
        SizedBox(
          width: 22,
          child: Nx.digits(
            '$no'.padLeft(2, '0'),
            style: Nx.uiSmall.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Nx.cyan.withValues(alpha: 0.75),
            ),
          ),
        ),
        const SizedBox(width: 10),
        _IconTile(icon: item.icon, size: big ? 50 : 44, radius: big ? 16 : 14),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 3,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Nx.h2.copyWith(fontSize: big ? 16.5 : 15),
                  ),
                  _Tag(item.tag, filled: big),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                item.sub,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Nx.uiSmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        const Icon(Icons.chevron_left_rounded, size: 20, color: Nx.ink45),
      ],
    );
    if (!big) {
      return NxGlassCard(
        onTap: onTap,
        radius: Nx.rCard,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: row,
      );
    }
    // كارت التسابيح والمدائح: شريط سماوي على الحرف وهالة خفيفة جواه.
    return NxGlassCard(
      onTap: onTap,
      radius: Nx.rCardBig,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      child: Stack(
        children: [
          PositionedDirectional(
            start: -14,
            top: -16,
            bottom: -16,
            child: Container(
              width: 3,
              decoration: BoxDecoration(
                color: Nx.cyan.withValues(alpha: 0.60),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          row,
        ],
      ),
    );
  }
}

/// مربّع الأيقونة الزجاجي: تعبئة سماوية خفيفة وحد رفيع.
class _IconTile extends StatelessWidget {
  final IconData icon;
  final double size;
  final double radius;
  const _IconTile({required this.icon, this.size = 44, this.radius = 14});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Nx.cyan.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Nx.cyan.withValues(alpha: 0.22), width: 0.9),
    ),
    alignment: Alignment.center,
    child: Icon(icon, size: size * 0.48, color: Nx.cyan),
  );
}

/// وسم نوع المحتوى: كلمة صغيرة تحت العنوان.
class _Tag extends StatelessWidget {
  final String text;
  final bool filled;
  const _Tag(this.text, {this.filled = false});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
    decoration: BoxDecoration(
      color: Nx.cyan.withValues(alpha: filled ? 0.18 : 0.10),
      borderRadius: BorderRadius.circular(7),
      border: Border.all(color: Nx.cyan.withValues(alpha: 0.22), width: 0.8),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 9.5,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: Nx.cyan.withValues(alpha: 0.95),
      ),
    ),
  );
}

/// تعريف المنجلية — نص الشاشة القديمة بالحرف، هادي تحت الأقسام.
class _IntroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Icon(
          Icons.info_outline_rounded,
          size: 15,
          color: Nx.ink.withValues(alpha: 0.28),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          nxMangaliaIntro,
          style: Nx.uiSmall.copyWith(fontSize: 11.5, height: 1.75),
        ),
      ),
    ],
  );
}

/// قايمة محتوى مجموعة (صلوات القداس) — نفس القديمة.
class _GroupScreen extends StatelessWidget {
  final String title;
  final List<ContentEntry> entries;
  const _GroupScreen({required this.title, required this.entries});

  @override
  Widget build(BuildContext context) {
    return NxScaffold(
      title: title,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 14, Nx.gutter, 24),
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            NxGlassCard(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EntryScreen(entry: entries[i]),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
              child: Row(
                children: [
                  _IconTile(icon: Icons.article_rounded, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entries[i].title,
                          style: Nx.h2.copyWith(fontSize: 15),
                          maxLines: 2,
                        ),
                        if ((entries[i].subtitle ?? '').isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            entries[i].subtitle!,
                            style: Nx.uiSmall,
                            maxLines: 1,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_left_rounded,
                    size: 20,
                    color: Nx.ink45,
                  ),
                ],
              ),
            ),
            if (i != entries.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
