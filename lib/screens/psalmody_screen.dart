import 'package:flutter/material.dart';

import '../app_state.dart';
import '../content/models.dart';
import '../content/local_content.dart';
import '../reading_plan.dart' show arNum;
import '../widgets.dart';

/// صور الهيدر لكل قسم من أقسام الإبصلمودية.
/// مؤقتًا من صور التطبيق الموجودة (صور الهيدر بتاعة الكتاب المقدس) لحد ما يبقى
/// لكل قسم صورة مخصصة.
const Map<String, String> kPsalmodyCategoryArt = {
  'annual': 'assets/headers/hdr_psalms.webp',
  'theotokia': 'assets/headers/hdr_solomon.webp',
  'doxology': 'assets/headers/hdr_mark.webp',
  'arba3': 'assets/headers/hdr_moses.webp',
  'epsalia': 'assets/headers/hdr_paul.webp',
  'kiahk': 'assets/headers/hdr_luke.webp',
  'dallal': 'assets/headers/hdr_isaiah.webp',
  'defnar': 'assets/headers/hdr_elijah.webp',
};

/// صفوف الإبصلمودية بقت بستايل الهوم (بار مسطّح، خط فاصل رفيع، أيقونة يمين،
/// شيفرون شمال). الكروت اللي فيها صورة هيدر لسه موجودة تحت الفلاج ده لو رجعلها.
const bool kPsalmodyFlatRows = true;

const Map<String, IconData> kPsalmodyCategoryIcon = {
  'annual': Icons.music_note,
  'theotokia': Icons.church,
  'doxology': Icons.auto_stories,
  'arba3': Icons.menu_book,
  'epsalia': Icons.queue_music,
  'kiahk': Icons.star,
  'dallal': Icons.explore,
  'defnar': Icons.celebration,
};

const Color _paper = Color(0xFFFFFFFF);
const Color _paperAlt = Color(0xFFF2F4F7);
const Color _paperInk = Color(0xFF1F2430);
const Color _paperRed = Color(0xFFC62828);
const Color _paperLine = Color(0xFFE3E7EE);

/// صيغة العدد بالعربي: واحد / مثنى / جمع قلة / تمييز.
String _countLabel(int n, String one, String two, String few, String many) {
  if (n == 1) return one;
  if (n == 2) return two;
  // أرقام لاتينية في السطور الصغيرة: الهنيدي ٥ في القاهرة بيتقري ٠ في الحجم ده.
  return '$n ${n >= 3 && n <= 10 ? few : many}';
}

/// قسم فيه لحن واحد بنفس اسم القسم: عنوان القسم فوق الصف يبقى تكرار.
bool _hidesHeader(ContentCategory c, List<ContentEntry> list) =>
    list.length == 1 && list.first.title.trim() == c.title.trim();

/// أيام الأسبوع زي ما هي في الكنيسة، بالترتيب اللي بتبدأ بيه التسبحة.
const List<(String, String, List<String>)> _kDayDefs = [
  ('sat', 'السبت', ['السبت']),
  ('sun', 'الأحد', ['الأحد', 'الاحد']),
  ('mon', 'الاثنين', ['الاثنين', 'الأثنين', 'الإثنين', 'الاتنين']),
  ('tue', 'الثلاثاء', ['الثلاثاء']),
  ('wed', 'الأربعاء', ['الأربعاء', 'الاربعاء']),
  ('thu', 'الخميس', ['الخميس']),
  ('fri', 'الجمعة', ['الجمعة']),
];

/// ختام الثيؤطوكيات بيتقال بعد ثيؤطوكية أي يوم، فبيتحط آخر كل يوم.
const String _kClosingTitle = 'ختام الثيؤطوكيات الواطس';

/// الأقسام اللي صفوفها متقسّمة بالأيام. باقي الأقسام مش مربوطة بيوم.
const List<String> _kDayEntries = ['ps-04', 'ps-02'];

/// صف جوّه يوم: بيتفتح على القسم الأصلي عنده.
class PsalmodyDayRow {
  final String entryId;
  final int index;
  final String title;
  const PsalmodyDayRow({required this.entryId, required this.index, required this.title});
}

class PsalmodyDay {
  final String id;
  final String title;
  final List<PsalmodyDayRow> rows;
  const PsalmodyDay({required this.id, required this.title, required this.rows});
}

/// اليوم اللي في عنوان الصف، أو null لو العنوان مسمّاش يوم واحد بس.
String? _dayOf(String title) {
  final s = title.replaceAll('\u00a0', ' ');
  String? hit;
  var n = 0;
  for (final d in _kDayDefs) {
    for (final w in d.$3) {
      if (s.contains(w)) {
        hit = d.$1;
        n++;
        break;
      }
    }
  }
  return n == 1 ? hit : null;
}

/// بيقسّم صفوف الأقسام اليومية على الأيام، ويضيف الختام آخر كل يوم.
Future<List<PsalmodyDay>> buildPsalmodyDays(String moduleId) async {
  final byDay = <String, List<PsalmodyDayRow>>{for (final d in _kDayDefs) d.$1: []};
  String? closingTitle;
  var closingIdx = 0;
  var closingEntry = '';
  for (final eid in _kDayEntries) {
    final secs = await LocalContent.sections(moduleId, eid) ?? const <ContentSection>[];
    for (var i = 0; i < secs.length; i++) {
      final t = secs[i].title.replaceAll('\u00a0', ' ').trim();
      final d = _dayOf(t);
      if (d != null) {
        byDay[d]!.add(PsalmodyDayRow(entryId: eid, index: i, title: t));
      } else if (t.startsWith(_kClosingTitle)) {
        closingTitle = t;
        closingIdx = i;
        closingEntry = eid;
      } else if (eid == 'ps-02') {
        // الإنجيل اللي جوّه ثيؤطوكية الأحد جزء من ترتيب اليوم نفسه.
        byDay['sun']!.add(PsalmodyDayRow(entryId: eid, index: i, title: t));
      }
    }
  }
  final out = <PsalmodyDay>[];
  for (final d in _kDayDefs) {
    final rows = byDay[d.$1]!;
    if (closingTitle != null) {
      rows.add(PsalmodyDayRow(entryId: closingEntry, index: closingIdx, title: closingTitle));
    }
    if (rows.isNotEmpty) out.add(PsalmodyDay(id: d.$1, title: d.$2, rows: rows));
  }
  return out;
}

/// قايمة الإبصلمودية: الأقسام التمانية بكروت فيها صورة هيدر، ودروب داون فوق
/// بينقل على القسم على طول.
class PsalmodyScreen extends StatefulWidget {
  final ContentModule module;
  const PsalmodyScreen({super.key, required this.module});

  @override
  State<PsalmodyScreen> createState() => _PsalmodyScreenState();
}

class _PsalmodyScreenState extends State<PsalmodyScreen> {
  final _q = TextEditingController();
  final _sc = ScrollController();
  final Map<String, GlobalKey> _keys = {};
  Map<String, int>? _counts;
  List<PsalmodyDay>? _days;

  @override
  void initState() {
    super.initState();
    LocalContent.counts(widget.module.id).then((c) {
      if (mounted) setState(() => _counts = c);
    });
    buildPsalmodyDays(widget.module.id).then((d) {
      if (mounted) setState(() => _days = d);
    });
  }

  @override
  void dispose() {
    _q.dispose();
    _sc.dispose();
    super.dispose();
  }

  void _jump(String catId) {
    final ctx = _keys[catId]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.module;
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final q = _q.text.trim();
    final cats = m.categories;
    final byCat = <String, List<ContentEntry>>{
      for (final c in cats)
        c.id: m.entries
            .where((e) =>
                e.category == c.id &&
                !_kDayEntries.contains(e.id) &&
                (q.isEmpty || e.title.contains(q) || (e.subtitle?.contains(q) ?? false)))
            .toList(),
    };

    // الأيام بتتفلتر بنفس البحث: اليوم اللي مفيش فيه نتيجة بيختفي.
    final dayList = <PsalmodyDay>[
      for (final d in _days ?? const <PsalmodyDay>[])
        if (q.isEmpty || d.title.contains(q) || d.rows.any((r) => r.title.contains(q)))
          q.isEmpty
              ? d
              : PsalmodyDay(id: d.id, title: d.title, rows: d.rows.where((r) => r.title.contains(q)).toList()),
    ];

    void open(ContentEntry e) => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PsalmodyEntryScreen(entry: e)),
        );

    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: m.title, color: fg),
              Expanded(
                child: ListView(
                  controller: _sc,
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                  children: [
                    Text(m.subtitle, style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 13.5)),
                    const SizedBox(height: 12),
                    _CategoryDropdown(
                      items: [
                        for (final d in dayList) ('day-${d.id}', d.title, d.rows.length),
                        for (final c in cats) (c.id, c.title, byCat[c.id]!.length),
                      ],
                      onPick: _jump,
                      fg: fg,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _q,
                      onChanged: (_) => setState(() {}),
                      style: TextStyle(color: fg),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'بحث في ألحان الإبصلمودية',
                        hintStyle: TextStyle(color: fg.withValues(alpha: 0.45)),
                        prefixIcon: Icon(Icons.search, color: fg.withValues(alpha: 0.6), size: 20),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: fg.withValues(alpha: 0.2))),
                        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: cyan)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (dayList.isNotEmpty) ...[
                      _GroupLabel(title: 'أيام الأسبوع', count: null, fg: fg),
                      for (final d in dayList)
                        KeyedSubtree(
                          key: _keys.putIfAbsent('day-${d.id}', () => GlobalKey()),
                          child: _DayRow(
                            title: d.title,
                            sub: _countLabel(d.rows.length, 'لحن واحد', 'لحنان', 'ألحان', 'لحنًا'),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => PsalmodyDayScreen(day: d, module: m)),
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      _GroupLabel(title: 'أقسام تانية', count: null, fg: fg),
                    ],
                    for (final c in cats)
                      if (byCat[c.id]!.isNotEmpty) ...[
                        // القسم اللي فيه لحن واحد بنفس اسم القسم مش محتاج عنوان فوقه.
                        if (!_hidesHeader(c, byCat[c.id]!))
                          _GroupLabel(
                            title: c.title,
                            count: _countLabel(byCat[c.id]!.length, 'لحن واحد', 'لحنان', 'ألحان', 'لحنًا'),
                            fg: fg,
                          ),
                        for (var i = 0; i < byCat[c.id]!.length; i++)
                          KeyedSubtree(
                            key: i == 0 ? _keys.putIfAbsent(c.id, () => GlobalKey()) : null,
                            child: kPsalmodyFlatRows
                                ? _PsalmodyRow(entry: byCat[c.id]![i], sections: _counts?[byCat[c.id]![i].id], onTap: () => open(byCat[c.id]![i]))
                                : _PsalmodyCard(entry: byCat[c.id]![i], sections: _counts?[byCat[c.id]![i].id], onTap: () => open(byCat[c.id]![i])),
                          ),
                        const SizedBox(height: 6),
                      ],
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

class _CategoryDropdown extends StatelessWidget {
  final List<(String, String, int)> items;
  final ValueChanged<String> onPick;
  final Color fg;
  const _CategoryDropdown({required this.items, required this.onPick, required this.fg});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onPick,
      offset: const Offset(0, 48),
      color: const Color(0xFF101A33),
      elevation: 12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: cyan.withValues(alpha: 0.35))),
      itemBuilder: (_) => [
        for (final it in items)
          PopupMenuItem<String>(
            value: it.$1,
            height: 46,
            child: Row(
              children: [
                Expanded(child: Text(it.$2, style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w600))),
                Text(
                  _countLabel(it.$3, 'لحن واحد', 'لحنان', 'ألحان', 'لحنًا'),
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 12),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0B1226).withValues(alpha: 0.62),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cyan.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            const Icon(Icons.format_list_bulleted, color: cyan, size: 20),
            const SizedBox(width: 10),
            Text('روح للقسم', style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w700)),
            const Spacer(),
            const SizedBox(width: 6),
            Icon(Icons.expand_more, color: fg.withValues(alpha: 0.7), size: 20),
          ],
        ),
      ),
    );
  }
}

/// عنوان مجموعة: خط صغير لبني على الشمال زي الهوم.
class _GroupLabel extends StatelessWidget {
  final String title;
  final String? count;
  final Color fg;
  const _GroupLabel({required this.title, this.count, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 2),
      child: Row(
        children: [
          Container(width: 3, height: 13, decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 7),
          Expanded(
            child: Text(title, style: TextStyle(color: cyan.withValues(alpha: 0.9), fontSize: 12.5, fontWeight: FontWeight.w700)),
          ),
          if (count != null) Text(count!, style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 12.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// صف اليوم في القايمة (السبت / الأحد …).
class _DayRow extends StatelessWidget {
  final String title;
  final String sub;
  final VoidCallback onTap;
  const _DayRow({required this.title, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.white.withValues(alpha: 0.03),
        child: Container(
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x3D267AFF)))),
          padding: const EdgeInsets.fromLTRB(4, 15, 4, 15),
          child: Row(
            children: [
              const Icon(Icons.today_rounded, color: Color(0xFF267AFF), size: 24),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: fg, fontSize: 15.5, fontWeight: FontWeight.w700, height: 1.25)),
                    const SizedBox(height: 3),
                    Text(sub, style: TextStyle(color: fg.withValues(alpha: 0.58), fontSize: 13, fontWeight: FontWeight.w500, height: 1.35)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_left, size: 20, color: Colors.white.withValues(alpha: 0.30)),
            ],
          ),
        ),
      ),
    );
  }
}

/// صف مرقّم جوّه اليوم: ١ ٢ ٣ … بنفس ترتيب الطقس.
class _NumberedRow extends StatelessWidget {
  final int n;
  final String title;
  final VoidCallback onTap;
  const _NumberedRow({required this.n, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.white.withValues(alpha: 0.03),
        child: Container(
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x3D267AFF)))),
          padding: const EdgeInsets.fromLTRB(4, 13, 4, 13),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text('${arNum(n)}.',
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(color: Color(0xFF267AFF), fontSize: 13.5, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: fg, fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.35),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_left, size: 18, color: Colors.white.withValues(alpha: 0.24)),
            ],
          ),
        ),
      ),
    );
  }
}

/// شاشة يوم واحد: ألحان اليوم مرقّمة بترتيبها الطقسي، والختام آخرها.
class PsalmodyDayScreen extends StatelessWidget {
  final PsalmodyDay day;
  final ContentModule module;
  const PsalmodyDayScreen({super.key, required this.day, required this.module});

  ContentEntry? _entry(String id) {
    for (final e in module.entries) {
      if (e.id == id) return e;
    }
    return null;
  }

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
              TopBar(title: day.title, color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                  children: [
                    for (var i = 0; i < day.rows.length; i++)
                      _NumberedRow(
                        n: i + 1,
                        title: day.rows[i].title,
                        onTap: () {
                          final e = _entry(day.rows[i].entryId);
                          if (e == null) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PsalmodyEntryScreen(entry: e, initialIndex: day.rows[i].index),
                            ),
                          );
                        },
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

/// صف مسطّح زي صفوف الهوم: عنوان أبيض، سطر ثانوي باهت، أيقونة زرقا يمين،
/// شيفرون شمال، وخط فاصل رفيع بلون حدود الهوم.
class _PsalmodyRow extends StatelessWidget {
  final ContentEntry entry;
  final int? sections;
  final VoidCallback onTap;
  const _PsalmodyRow({required this.entry, this.sections, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    final n = sections ?? _PsalmodyCard._sectionCount(entry.subtitle);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.white.withValues(alpha: 0.03),
        child: Container(
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x3D267AFF)))),
          padding: const EdgeInsets.fromLTRB(4, 15, 4, 15),
          child: Row(
            children: [
              Icon(kPsalmodyCategoryIcon[entry.category] ?? Icons.music_note, color: const Color(0xFF267AFF), size: 24),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: fg, fontSize: 15.5, fontWeight: FontWeight.w700, height: 1.25),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _countLabel(n, 'مقطع واحد', 'مقطعان', 'مقاطع', 'مقطعًا'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: fg.withValues(alpha: 0.58), fontSize: 13, fontWeight: FontWeight.w500, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_left, size: 20, color: Colors.white.withValues(alpha: 0.30)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PsalmodyCard extends StatelessWidget {
  final ContentEntry entry;
  final int? sections;
  final VoidCallback onTap;
  const _PsalmodyCard({required this.entry, this.sections, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    final art = kPsalmodyCategoryArt[entry.category];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          splashColor: cyan.withValues(alpha: 0.08),
          onTap: onTap,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFF0B1226).withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 84,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (art != null)
                        Image.asset(art, fit: BoxFit.cover, alignment: const Alignment(-0.6, -0.3))
                      else
                        const ColoredBox(color: Color(0xFF16213F)),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x0005010F), Color(0xCC05010F)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(entry.title, style: TextStyle(color: fg, fontSize: 16.5, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 3),
                            Text(
                              _countLabel(sections ?? _sectionCount(entry.subtitle), 'مقطع واحد', 'مقطعان', 'مقاطع', 'مقطعًا'),
                              style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_left, color: cyan, size: 22),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// العنوان الفرعي جاي من الريجستري بصيغة «16 لحنًا»، فبنطلع منه الرقم.
  static int _sectionCount(String? subtitle) {
    if (subtitle == null) return 0;
    final m = RegExp(r'[0-9٠-٩]+').firstMatch(subtitle);
    if (m == null) return 0;
    final s = m.group(0)!;
    const ar = '٠١٢٣٤٥٦٧٨٩';
    final latin = s.split('').map((c) {
      final i = ar.indexOf(c);
      return i >= 0 ? '$i' : c;
    }).join();
    return int.tryParse(latin) ?? 0;
  }
}

/// شاشة اللحن: دروب داون بالمقاطع فوق، عنوان أحمر، سطور بخلفية متبادلة،
/// وزرار السابق/التالي تحت.
class PsalmodyEntryScreen extends StatefulWidget {
  final ContentEntry entry;
  final int? initialIndex;
  const PsalmodyEntryScreen({super.key, required this.entry, this.initialIndex});

  @override
  State<PsalmodyEntryScreen> createState() => _PsalmodyEntryScreenState();
}

class _PsalmodyEntryScreenState extends State<PsalmodyEntryScreen> {
  List<ContentSection>? _secs;
  int _i = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await LocalContent.sections(widget.entry.moduleId, widget.entry.id);
    if (mounted && s != null && s.isNotEmpty) {
      setState(() {
        _secs = s;
        final start = widget.initialIndex ?? 0;
        _i = start.clamp(0, s.length - 1);
      });
    }
  }

  void _go(int i) {
    final n = _secs?.length ?? 0;
    if (i < 0 || i >= n) return;
    setState(() => _i = i);
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final secs = _secs;
    final sec = (secs == null || secs.isEmpty) ? null : secs[_i.clamp(0, secs.length - 1)];

    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: widget.entry.title, color: fg),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: secs == null
                    ? Text('بيتحمّل…', style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 13))
                    : _SectionDropdown(secs: secs, index: _i, onPick: _go, fg: fg),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(color: _paper, borderRadius: BorderRadius.circular(18)),
                    child: sec == null
                        ? Center(child: Text('لا يوجد نص', style: TextStyle(color: _paperInk.withValues(alpha: 0.5), fontSize: 14)))
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                color: _paper,
                                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                                child: Text(
                                  sec.title,
                                  textDirection: TextDirection.rtl,
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(color: _paperRed, fontSize: 18, height: 1.4, fontWeight: FontWeight.w800),
                                ),
                              ),
                              Container(height: 1, color: _paperLine),
                              Expanded(
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  itemCount: sec.paragraphs.length,
                                  itemBuilder: (_, i) => Container(
                                    color: i.isEven ? _paper : _paperAlt,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                                    child: Text(
                                      sec.paragraphs[i],
                                      textDirection: TextDirection.rtl,
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(color: _paperInk, fontSize: 15.5, height: 1.85),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              _NavBar(index: _i, total: secs?.length ?? 0, onPrev: () => _go(_i - 1), onNext: () => _go(_i + 1), fg: fg),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionDropdown extends StatelessWidget {
  final List<ContentSection> secs;
  final int index;
  final ValueChanged<int> onPick;
  final Color fg;
  const _SectionDropdown({required this.secs, required this.index, required this.onPick, required this.fg});

  @override
  Widget build(BuildContext context) {
    final cur = secs[index.clamp(0, secs.length - 1)];
    return PopupMenuButton<int>(
      onSelected: onPick,
      offset: const Offset(0, 48),
      color: const Color(0xFF101A33),
      elevation: 12,
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 380),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: cyan.withValues(alpha: 0.35))),
      itemBuilder: (_) => [
        for (var i = 0; i < secs.length; i++)
          PopupMenuItem<int>(
            value: i,
            height: 54,
            child: Row(
              children: [
                SizedBox(
                  width: 26,
                  child: Text(arNum(i + 1), style: TextStyle(color: i == index ? cyan : Colors.white.withValues(alpha: 0.5), fontSize: 12.5, fontWeight: FontWeight.w700)),
                ),
                Expanded(
                  child: Text(
                    secs[i].title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: i == index ? cyan : Colors.white, fontSize: 14, fontWeight: i == index ? FontWeight.w800 : FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: const Color(0xFF0B1226).withValues(alpha: 0.62),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cyan.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Text('${arNum(index + 1)} / ${arNum(secs.length)}', style: const TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w800)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                cur.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            Icon(Icons.expand_more, color: fg.withValues(alpha: 0.7), size: 20),
          ],
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  final int index;
  final int total;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final Color fg;
  const _NavBar({required this.index, required this.total, required this.onPrev, required this.onNext, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
      child: Row(
        children: [
          _btn('السابق', Icons.arrow_forward_ios, index > 0 ? onPrev : null, fg),
          const Spacer(),
          Text('${arNum(index + 1)} / ${arNum(total)}', style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 12.5)),
          const Spacer(),
          _btn('التالي', Icons.arrow_back_ios, index < total - 1 ? onNext : null, fg, next: true),
        ],
      ),
    );
  }

  Widget _btn(String label, IconData icon, VoidCallback? onTap, Color fg, {bool next = false}) {
    final on = onTap != null;
    final c = on ? fg : fg.withValues(alpha: 0.3);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: on ? const Color(0xFF0B1226).withValues(alpha: 0.62) : const Color(0xFF0B1226).withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: on ? cyan.withValues(alpha: 0.45) : Colors.white.withValues(alpha: 0.08)),
          ),
          child: Row(
            children: [
              Icon(icon, color: on ? cyan : c, size: 14),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(color: c, fontSize: 14, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}
