import 'package:flutter/material.dart';
import '../glass_core/glass_core.dart';

import '../app_state.dart';
import '../content/models.dart';
import '../content/local_content.dart';
import '../reading_plan.dart' show arNum, uiNum;
import '../liturgical_day.dart';
import '../widgets.dart';
import '../liquid_glass.dart' show RefGlass;
import '../newui/widgets.dart' show NxPressable, NxGlassCard, NxGlowBackdrop;
import '../newui/tokens.dart' show Nx;
import 'nx_port_button.dart';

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

/// أسماء مجموعات كيهك زي ما هي في داتا المرجع — بتتقدّم على عنوان المدخل
/// المرقّم اللي في السجل (كان بيطلع «تسبيحة كيهك 4» للمدايح).
const Map<String, String> kPsalmodyGroupTitles = {
  'ps-10': 'كيهك - الهوسات ولبشها',
  'ps-11': 'كيهك - الثيؤطوكيات',
  'ps-12': 'كيهك - الإبصاليات',
  'ps-13': 'كيهك - المدايح',
  'ps-14': 'كيهك - الطروح',
  'ps-15': 'كيهك - التفاسير',
  'ps-16': 'كيهك - القطع',
  'ps-17': 'كيهك - ألحان ثابتة وختام',
};

String psalmodyTitle(ContentEntry e) => kPsalmodyGroupTitles[e.id] ?? e.title;
const Color _paperLine = Color(0xFFE3E7EE);
// خط فاصل العمودين: أغمق من خطوط الأقسام عشان يبان فعلاً (ماركو:
// الخط مش موجود في الرندر — كان #E3E7EE على أبيض، فرق ٢٨ درجة بس).
const Color _paperDivider = Color(0xFFAAB5C4);

/// صيغة العدد بالعربي: واحد / مثنى / جمع قلة / تمييز.
String _countLabel(int n, String one, String two, String few, String many) =>
    pluralCount(n, one: one, two: two, few: few, many: many);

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

/// الأربع مداخل اللي فوق، زي خريطة المرجع: تسبحة اليوم، اضف قديسين،
/// ذكصولوجيات المناسبات، إبصاليات المناسبات. مش بتتكرر تحت في «أقسام تانية».
const List<String> _kMainEntries = ['ps-07', 'ps-08', 'ps-09'];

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
  Map<String, int>? _counts;
  List<PsalmodyDay>? _days;
  final _q = TextEditingController();
  List<_Hit>? _hits;

  @override
  void initState() {
    super.initState();
    LocalContent.counts(widget.module.id).then((c) {
      if (mounted) setState(() => _counts = c);
    });
    buildPsalmodyDays(widget.module.id).then((d) {
      if (mounted) setState(() => _days = d);
    });
    _buildIndex();
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  /// فهرس البحث: كل مدخل وكل مقطع جوّاه، عشان الواحد يلاقي لحن بالاسم.
  Future<void> _buildIndex() async {
    final out = <_Hit>[];
    for (final e in widget.module.entries) {
      out.add(_Hit(e.id, e.title, null, e.title));
      final secs = await LocalContent.sections(widget.module.id, e.id) ?? const <ContentSection>[];
      for (var i = 0; i < secs.length; i++) {
        out.add(_Hit(e.id, e.title, i, secs[i].title.replaceAll('\u00a0', ' ').trim()));
      }
    }
    if (mounted) setState(() => _hits = out);
  }

  ContentEntry? _entry(String id) {
    for (final e in widget.module.entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  void _open(BuildContext context, String entryId, {int? index}) {
    final e = _entry(entryId);
    if (e == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PsalmodyEntryScreen(entry: e, initialIndex: index)),
    );
  }

  int _sections(String id) => _counts?[id] ?? 0;

  @override
  Widget build(BuildContext context) {
    final m = widget.module;
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final days = _days ?? const <PsalmodyDay>[];
    final todayId = psalmodyDayId(liturgicalToday());
    final today = days.isEmpty ? null : days.firstWhere((d) => d.id == todayId, orElse: () => days.first);
    final q = _norm(_q.text.trim());
    final hits = q.isEmpty
        ? null
        : (_hits ?? const <_Hit>[])
            .where((h) => _norm(h.title).contains(q) || _norm(h.entryTitle).contains(q))
            .take(80)
            .toList();
    final cats = m.categories;
    final byCat = <String, List<ContentEntry>>{
      for (final c in cats)
        c.id: m.entries
            .where((e) => e.category == c.id && !_kDayEntries.contains(e.id) && !_kMainEntries.contains(e.id))
            .toList(),
    };

    return Scaffold(
      body: NxGlowBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: m.title, color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, Nx.space4, 18, Nx.space24),
                  children: [
                    Text(m.subtitle, style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 13.5)),
                    const SizedBox(height: Nx.space12),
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
                    if (hits != null) ...[
                      const SizedBox(height: Nx.space8),
                      if (_hits == null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: Nx.space12),
                          child: Text('بيدوّر…', style: TextStyle(color: fg.withValues(alpha: 0.5), fontSize: 13)),
                        )
                      else if (hits.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: Nx.space12),
                          child: Text('مفيش لحن بالاسم ده.', style: TextStyle(color: fg.withValues(alpha: 0.5), fontSize: 13)),
                        )
                      else
                        for (final h in hits) _HitRow(hit: h, onTap: () => _open(context, h.entryId, index: h.index)),
                    ] else ...[
                    const SizedBox(height: Nx.space12),
                    _MainRow(
                      icon: Icons.nights_stay_rounded,
                      title: today == null ? 'تسبحة اليوم' : 'تسبحة يوم ${today.title}',
                      sub: 'ألحان اليوم بالترتيب الطقسي',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PsalmodyDaysScreen(module: m, days: days, todayId: todayId)),
                      ),
                    ),
                    _MainRow(
                      icon: Icons.person_add_alt_1_rounded,
                      title: 'اضف قديسين',
                      sub: _countLabel(_sections('ps-07'), 'ذكصولوجية', 'ذكصولوجيتان', 'ذكصولوجيات', 'ذكصولوجية'),
                      onTap: () => _open(context, 'ps-07'),
                    ),
                    _MainRow(
                      icon: Icons.celebration_rounded,
                      title: 'ذكصولوجيات المناسبات والأعياد',
                      sub: _countLabel(_sections('ps-08'), 'لحن', 'لحنان', 'ألحان', 'لحنًا'),
                      onTap: () => _open(context, 'ps-08'),
                    ),
                    _MainRow(
                      icon: Icons.queue_music_rounded,
                      title: 'إبصاليات المناسبات والأعياد',
                      sub: _countLabel(_sections('ps-09'), 'إبصالية', 'إبصاليتان', 'إبصاليات', 'إبصالية'),
                      onTap: () => _open(context, 'ps-09'),
                    ),
                    const SizedBox(height: Nx.space16),
                    _GroupLabel(title: 'أقسام تانية', count: null, fg: fg),
                    for (final c in cats)
                      if (byCat[c.id]!.isNotEmpty) ...[
                        // القسم اللي فيه لحن واحد بنفس اسم القسم مش محتاج عنوان فوقه.
                        if (!_hidesHeader(c, byCat[c.id]!))
                          _GroupLabel(title: c.title, count: null, fg: fg),
                        for (final e in byCat[c.id]!)
                          _PsalmodyRow(
                            entry: e,
                            sections: _counts?[e.id],
                            onTap: () => _open(context, e.id),
                          ),
                        const SizedBox(height: Nx.space4),
                      ],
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

/// مدخل من الأربعة اللي فوق: صف عريض بستايل الهوم.
class _MainRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;
  const _MainRow({required this.icon, required this.title, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    return Material(
      color: Colors.transparent,
      child: NxPressable(glass: true, borderRadius: BorderRadius.circular(16), 
        onTap: onTap,
        noSplash: true,
        highlightColor: Colors.white.withValues(alpha: 0.03),
        child: Container(
          decoration: glassStrip(const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x3D267AFF))))),
          padding: const EdgeInsets.fromLTRB(Nx.space4, Nx.space16, Nx.space4, Nx.space16),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFF267AFF), size: 26),
              const SizedBox(width: Nx.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: fg, fontSize: 16.5, fontWeight: FontWeight.w700, height: 1.25)),
                    const SizedBox(height: Nx.space4),
                    Text(sub, style: TextStyle(color: fg.withValues(alpha: 0.58), fontSize: 13, fontWeight: FontWeight.w500, height: 1.35)),
                  ],
                ),
              ),
              const SizedBox(width: Nx.space8),
              Icon(Icons.chevron_left, size: 20, color: Colors.white.withValues(alpha: 0.30)),
            ],
          ),
        ),
      ),
    );
  }
}

/// أيام الأسبوع السبعة: الطريق لـ«تسبحة اليوم».
/// أسماء الأيام السبعة بترتيب الأسبوع، ومفتاح اليوم في خريطة الألحان.
const List<(String, String)> _kWeekDays = [
  ('sat', 'السبت'),
  ('sun', 'الأحد'),
  ('mon', 'الاثنين'),
  ('tue', 'الثلاثاء'),
  ('wed', 'الأربعاء'),
  ('thu', 'الخميس'),
  ('fri', 'الجمعة'),
];

/// شاشة اختيار اليوم: السبت…الجمعة، وكل يوم بيفتح على ترتيب ألحانه من
/// خريطة التطبيق المرجعي. اليوم الطقسي بيقلب ٥ مساءً (ماركو، ١٢ ديسمبر).
class PsalmodyDaysScreen extends StatefulWidget {
  final ContentModule module;
  final List<PsalmodyDay> days;
  final String todayId;
  const PsalmodyDaysScreen({super.key, required this.module, required this.days, required this.todayId});

  @override
  State<PsalmodyDaysScreen> createState() => _PsalmodyDaysScreenState();
}

class _PsalmodyDaysScreenState extends State<PsalmodyDaysScreen> {
  List<Map<String, dynamic>>? _map;

  @override
  void initState() {
    super.initState();
    LocalContent.psalmodyDaysMap().then((m) {
      if (mounted) setState(() => _map = m);
    });
  }

  /// نسخ اليوم من الخريطة. الأحد ليه نسختين حسب الموسم، والباقي نسخة واحدة.
  List<Map<String, dynamic>> _variants(String id) {
    final map = _map ?? const <Map<String, dynamic>>[];
    return map.where((d) => (d['key'] as String).startsWith('sanwy_$id')).toList();
  }

  PsalmodyDay? _texts(String id) {
    for (final d in widget.days) {
      if (d.id == id) return d;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final map = _map;
    return Scaffold(
      body: NxGlowBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'تسبيحات الأيام', color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, Nx.space4, 18, Nx.space24),
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: cyan.withValues(alpha: 0.35)),
                        color: Colors.white.withValues(alpha: 0.04),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule_rounded, color: cyan, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'اليوم الطقسي بيبدأ 5 مساءً: بعد الخمسة بتدخل على تسبيحة اليوم اللي بعده.',
                              style: TextStyle(color: fg.withValues(alpha: 0.82), fontSize: 12.5, height: 1.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final d in _kWeekDays)
                      Builder(builder: (context) {
                        final variants = _variants(d.$1);
                        final texts = _texts(d.$1);
                        final n = variants.fold<int>(0, (a, v) => a + ((v['hymns'] as List).length));
                        final today = d.$1 == widget.todayId;
                        final sub = [
                          if (map == null) 'بيتحمّل…'
                          else if (variants.isEmpty) 'مفيش ألحان مسجّلة لليوم ده'
                          else if (variants.length > 1)
                            'نسختين حسب الموسم · ${uiNum((variants[0]['hymns'] as List).length)} و${uiNum((variants[1]['hymns'] as List).length)} لحن'
                          else _countLabel(n, 'لحن', 'لحنان', 'ألحان', 'لحنًا'),
                          if (today) 'النهاردة',
                        ].join(' · ');
                        return _DayRow(
                          title: d.$2,
                          sub: sub,
                          onTap: variants.isEmpty
                              ? null
                              : () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PsalmodyDayListScreen(
                                        dayName: d.$2,
                                        variants: variants,
                                        texts: texts,
                                        module: widget.module,
                                      ),
                                    ),
                                  ),
                        );
                      }),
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

/// صفحة يوم واحد من الخريطة: ألحان اليوم مرقّمة بترتيبها. الصفوف للعرض بس،
/// لأن الخريطة مفيهاش ربط بين رقم اللحن ونصه في المداخل.
class PsalmodyDayListScreen extends StatelessWidget {
  final String dayName;
  final List<Map<String, dynamic>> variants;
  final PsalmodyDay? texts;
  final ContentModule module;
  const PsalmodyDayListScreen({
    super.key,
    required this.dayName,
    required this.variants,
    required this.module,
    this.texts,
  });

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    return Scaffold(
      body: NxGlowBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: dayName, color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                  children: [
                    for (final v in variants) ...[
                      if (variants.length > 1) _GroupLabel(title: (v['label'] as String), count: null, fg: fg),
                      for (var i = 0; i < (v['hymns'] as List).length; i++)
                        _NumberedRow(
                          n: i + 1,
                          title: (((v['hymns'] as List)[i] as Map)['title'] ?? '').toString(),
                        ),
                    ],
                    if (texts != null) ...[
                      const SizedBox(height: 18),
                      Center(
                        child: NxPortButton(
                          label: 'افتح تسبحة اليوم بالنصوص',
                          icon: Icons.menu_book_rounded,
                          em: 13,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PsalmodyDayScreen(day: texts!, module: module),
                            ),
                          ),
                        ),
                      ),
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

/// عنوان مجموعة: خط صغير لبني على الشمال زي الهوم.
class _GroupLabel extends StatelessWidget {
  final String title;
  final String? count;
  final Color fg;
  const _GroupLabel({required this.title, this.count, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Nx.space12, bottom: Nx.space4),
      child: Row(
        children: [
          Container(width: 3, height: 13, decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: Nx.space8),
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
  final VoidCallback? onTap;
  const _DayRow({required this.title, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    return Material(
      color: Colors.transparent,
      child: NxPressable(glass: true, borderRadius: BorderRadius.circular(16), 
        onTap: onTap,
        noSplash: true,
        highlightColor: Colors.white.withValues(alpha: 0.03),
        child: Container(
          decoration: glassStrip(const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x3D267AFF))))),
          padding: const EdgeInsets.fromLTRB(Nx.space4, Nx.space16, Nx.space4, Nx.space16),
          child: Row(
            children: [
              const Icon(Icons.today_rounded, color: Color(0xFF267AFF), size: 24),
              const SizedBox(width: Nx.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: fg, fontSize: 15.5, fontWeight: FontWeight.w700, height: 1.25)),
                    const SizedBox(height: Nx.space4),
                    Text(sub, style: TextStyle(color: fg.withValues(alpha: 0.58), fontSize: 13, fontWeight: FontWeight.w500, height: 1.35)),
                  ],
                ),
              ),
              const SizedBox(width: Nx.space8),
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
  final VoidCallback? onTap;
  const _NumberedRow({required this.n, required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    return Material(
      color: Colors.transparent,
      child: NxPressable(glass: true, borderRadius: BorderRadius.circular(16), 
        onTap: onTap,
        noSplash: true,
        highlightColor: Colors.white.withValues(alpha: 0.03),
        child: Container(
          decoration: glassStrip(const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x3D267AFF))))),
          padding: const EdgeInsets.fromLTRB(Nx.space4, Nx.space12, Nx.space4, Nx.space12),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text('${uiNum(n)}.',
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(color: Color(0xFF267AFF), fontSize: 13.5, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: Nx.space8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: fg, fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.35),
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: Nx.space8),
                Icon(Icons.chevron_left, size: 18, color: Colors.white.withValues(alpha: 0.24)),
              ],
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
      body: NxGlowBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: day.title, color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, Nx.space4, 18, Nx.space24),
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
      child: NxPressable(glass: true, borderRadius: BorderRadius.circular(16), 
        onTap: onTap,
        noSplash: true,
        highlightColor: Colors.white.withValues(alpha: 0.03),
        child: Container(
          decoration: glassStrip(const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x3D267AFF))))),
          padding: const EdgeInsets.fromLTRB(Nx.space4, Nx.space16, Nx.space4, Nx.space16),
          child: Row(
            children: [
              Icon(kPsalmodyCategoryIcon[entry.category] ?? Icons.music_note, color: const Color(0xFF267AFF), size: 24),
              const SizedBox(width: Nx.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      psalmodyTitle(entry),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: fg, fontSize: 15.5, fontWeight: FontWeight.w700, height: 1.25),
                    ),
                    const SizedBox(height: Nx.space4),
                    Text(
                      _countLabel(n, 'مقطع', 'مقطعان', 'مقاطع', 'مقطعًا'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: fg.withValues(alpha: 0.58), fontSize: 13, fontWeight: FontWeight.w500, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Nx.space8),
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
      padding: const EdgeInsets.only(bottom: Nx.space12),
      child: Material(
        color: Colors.transparent,
        child: NxPressable(
          borderRadius: BorderRadius.circular(18),
          splashColor: cyan.withValues(alpha: 0.08),
          onTap: onTap,
          child: NxGlassCard(radius: Nx.rCard, padding: EdgeInsets.zero, child: Column(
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
                        const ColoredBox(color: Color(0xFF0B2247)),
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
                  padding: const EdgeInsets.fromLTRB(Nx.space12, Nx.space8, Nx.space12, Nx.space12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(psalmodyTitle(entry), style: TextStyle(color: fg, fontSize: 16.5, fontWeight: FontWeight.w800)),
                            const SizedBox(height: Nx.space4),
                            Text(
                              _countLabel(sections ?? _sectionCount(entry.subtitle), 'مقطع', 'مقطعان', 'مقاطع', 'مقطعًا'),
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
            )),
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

  /// عرض عمود المعرب. بيتقفل لوحده للمقاطع اللي مالهاش معرب.
  bool _ma3rab = true;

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
      body: NxGlowBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: psalmodyTitle(widget.entry), color: fg),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, Nx.space12),
                child: secs == null
                    ? Text('بيتحمّل…', style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 13))
                    : Row(
                        children: [
                          Expanded(child: _SectionDropdown(secs: secs, index: _i, onPick: _go, fg: fg)),
                          const SizedBox(width: 8),
                          _Ma3rabToggle(
                            on: _ma3rab && (sec?.ma3rab != null),
                            enabled: sec?.ma3rab != null,
                            onTap: () => setState(() => _ma3rab = !_ma3rab),
                          ),
                        ],
                      ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, Nx.space8),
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
                                padding: const EdgeInsets.fromLTRB(Nx.space16, Nx.space12, Nx.space16, Nx.space12),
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
                                  itemCount: _psRowsOf(sec).length,
                                  itemBuilder: (_, i) {
                                    final r0 = _psRowsOf(sec)[i];
                                    final r = (_ma3rab || sec.ma3rab == null) ? r0 : _PsRow(r0.arabic);
                                    return Container(
                                      color: i.isEven ? _paper : _paperAlt,
                                      padding: const EdgeInsets.symmetric(horizontal: Nx.space12, vertical: Nx.space12),
                                      child: r.coptic == null
                                          ? Text(
                                              r.arabic,
                                              textDirection: TextDirection.rtl,
                                              textAlign: TextAlign.right,
                                              style: const TextStyle(color: _paperInk, fontSize: 15.5, height: 1.85),
                                            )
                                          : IntrinsicHeight(
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.stretch,
                                              children: [
                                                // العربي في ناحية، والقبطي المعرّب قصاده في الناحية التانية.
                                                // ماركو (١٢ ديسمبر): العربي دايمًا ناحية اليمين
                                                // والقبطي المعرّب ناحية الشمال.
                                                Expanded(
                                                  child: Text(
                                                    r.arabic,
                                                    textDirection: TextDirection.rtl,
                                                    textAlign: TextAlign.right,
                                                    style: const TextStyle(color: _paperInk, fontSize: 14.5, height: 1.8),
                                                  ),
                                                ),
                                                // خط رأسي في نص الشاشة بين العمودين،
                                                // وبينه وبين النص مسافة من الناحيتين.
                                                Container(
                                                  width: 1.5,
                                                  margin: const EdgeInsets.symmetric(horizontal: 12),
                                                  color: _paperDivider,
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    r.coptic!,
                                                    textDirection: TextDirection.rtl,
                                                    textAlign: TextAlign.right,
                                                    style: TextStyle(color: _paperInk.withValues(alpha: 0.78), fontSize: 13.5, height: 1.8),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                    );
                                  },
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

/// صف في شاشة قراءة الأرباع: قبطي معرّب + عربي قصاده، أو سطر لوحده.
class _PsRow {
  final String arabic;
  final String? coptic;
  const _PsRow(this.arabic, [this.coptic]);
}

/// نسبة الكلمات اللي بتبدأ بـ«ال» — علامة على إن السطر عربي مش قبطي معرّب.
double _arRatio(String t) {
  final w = t.split(RegExp(r'\s+')).map((x) => x.replaceAll(RegExp(r'^[*:،.,]+'), '')).where((x) => x.isNotEmpty).toList();
  if (w.isEmpty) return 0;
  return w.where((x) => x.startsWith('ال')).length / w.length;
}

bool _isLatin(String t) => RegExp(r'[A-Za-z]').allMatches(t).length > 3;

/// القبطي المعرّب: حروف عربية بس نسبة «ال» فيه قليلة.
bool _isCopticAr(String t) => !_isLatin(t) && _arRatio(t) < 0.25;

bool _isArabicAr(String t) => !_isLatin(t) && _arRatio(t) >= 0.25;

/// صفوف المدخل: لو المقطع جاي من داتا المرجع (فيه معرب لكل فقرة) بنستخدمه
/// على طول. لو لأ (النصوص القديمة) بنحاول نجوّز القبطي المعرّب مع العربي
/// بالعلامات اللي في النص.
List<_PsRow> _psRowsOf(ContentSection sec) {
  final ma = sec.ma3rab;
  if (ma != null) {
    return [
      for (var i = 0; i < sec.paragraphs.length; i++)
        _PsRow(sec.paragraphs[i], (i < ma.length && ma[i].trim().isNotEmpty) ? ma[i] : null)
    ];
  }
  return _psRows(sec.paragraphs);
}

List<_PsRow> _psRows(List<String> paras) {
  final out = <_PsRow>[];
  var i = 0;
  while (i < paras.length) {
    final a = paras[i];
    final b = i + 1 < paras.length ? paras[i + 1] : null;
    if (b != null && _isCopticAr(a) && _isArabicAr(b)) {
      out.add(_PsRow(b, a));
      i += 2;
      continue;
    }
    out.add(_PsRow(a));
    i += 1;
  }
  return out;
}

/// زرار «المعرب»: بيفتح/يقفل عمود القبطي المعرّب. مقفول للمقطع اللي مالهوش معرب.
class _Ma3rabToggle extends StatelessWidget {
  final bool on;
  final bool enabled;
  final VoidCallback onTap;
  const _Ma3rabToggle({required this.on, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // مفيش لون: الفرق بين شغّال ومقفول في الوضوح بس (نص أغمق وحدود أخفت).
    final c = enabled
        ? _paperInk.withValues(alpha: on ? 0.95 : 0.55)
        : _paperInk.withValues(alpha: 0.30);
    return GlassSurface(
      em: 12,
      enabled: enabled,
      selected: on && enabled,
      ink: c,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.translate_rounded, size: 15, color: c),
          const SizedBox(width: 5),
          Text('المعرب', style: TextStyle(fontFamily: 'Cairo', color: c, fontSize: 12.5, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}

class _SectionDropdown extends StatefulWidget {
  final List<ContentSection> secs;
  final int index;
  final ValueChanged<int> onPick;
  final Color fg;
  const _SectionDropdown({required this.secs, required this.index, required this.onPick, required this.fg});

  @override
  State<_SectionDropdown> createState() => _SectionDropdownState();
}

class _SectionDropdownState extends State<_SectionDropdown> {
  // المنيو نفسه (PopupMenuButton) زي ما هو؛ الزر الزجاجي بس اللي بيفتحه.
  final GlobalKey<PopupMenuButtonState<int>> _menuKey = GlobalKey<PopupMenuButtonState<int>>();

  @override
  Widget build(BuildContext context) {
    final secs = widget.secs, index = widget.index, onPick = widget.onPick, fg = widget.fg;
    final cur = secs[index.clamp(0, secs.length - 1)];
    return PopupMenuButton<int>(
      key: _menuKey,
      onSelected: onPick,
      offset: const Offset(0, 48),
      color: const Color(0xFF0B2247),
      elevation: 12,
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 380),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: cyan.withValues(alpha: 0.35))),
      itemBuilder: (_) => [
        for (var i = 0; i < secs.length; i++)
          PopupMenuItem<int>(
            value: i,
            height: 54,
            padding: EdgeInsets.zero,
            child: Builder(
              // عنصر القايمة بتفاعل زجاجي؛ الاختيار بيرجّع نفس القيمة (pop(i))
              // لنفس onSelected، فالمنطق مش بيتغيّر.
              builder: (itemCtx) => GlassSurface(
                overlay: true,
                quiet: true,
                inset: false,
                expand: true,
                em: 14,
                radius: 12,
                semanticButton: false,
                onTap: () => Navigator.of(itemCtx).pop(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
              children: [
                SizedBox(
                  width: 26,
                  child: Text(uiNum(i + 1), style: TextStyle(color: i == index ? cyan : Colors.white.withValues(alpha: 0.5), fontSize: 12.5, fontWeight: FontWeight.w700)),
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
              ),
            ),
          ),
      ],
      child: GlassSurface(
        radius: 16,
        em: 14,
        expand: true,
        onTap: () => _menuKey.currentState?.showButtonMenu(),
        child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Nx.space12, vertical: Nx.space12),
        child: Row(
          children: [
            Text('${uiNum(index + 1)} / ${uiNum(secs.length)}', style: const TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w800)),
            const SizedBox(width: Nx.space8),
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
      padding: const EdgeInsets.fromLTRB(18, 0, 18, Nx.space12),
      child: Row(
        children: [
          _btn('السابق', Icons.arrow_forward_ios, index > 0 ? onPrev : null, fg),
          const Spacer(),
          Text('${uiNum(index + 1)} / ${uiNum(total)}', style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 12.5)),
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
      child: NxPressable(glass: true, selected: on, 
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Nx.space12, vertical: Nx.space8),
          decoration: glassStrip(BoxDecoration(
            color: on ? const Color(0xFF0B2247).withValues(alpha: 0.62) : const Color(0xFF0B2247).withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: on ? cyan.withValues(alpha: 0.45) : Colors.white.withValues(alpha: 0.08)),
          )),
          child: Row(
            children: [
              Icon(icon, color: on ? cyan : c, size: 14),
              const SizedBox(width: Nx.space8),
              Text(label, style: TextStyle(color: c, fontSize: 14, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

/// سطر في نتايج البحث: يا إما مدخل كامل، يا إما مقطع جوّه مدخل.
class _Hit {
  final String entryId;
  final String entryTitle;
  final int? index;
  final String title;
  const _Hit(this.entryId, this.entryTitle, this.index, this.title);
}

/// تشكيل وتوحيد الحروف قبل المقارنة: عشان «ابصالية» تلاقي «إبصالية».
String _norm(String s) {
  var t = s.replaceAll('\u00a0', ' ');
  t = t.replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0640]'), '');
  return t
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه');
}

class _HitRow extends StatelessWidget {
  final _Hit hit;
  final VoidCallback onTap;
  const _HitRow({required this.hit, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    final isEntry = hit.index == null;
    return Material(
      color: Colors.transparent,
      child: NxPressable(glass: true, borderRadius: BorderRadius.circular(16), 
        onTap: onTap,
        noSplash: true,
        highlightColor: Colors.white.withValues(alpha: 0.03),
        child: Container(
          decoration: glassStrip(const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x3D267AFF))))),
          padding: const EdgeInsets.fromLTRB(Nx.space4, Nx.space12, Nx.space4, Nx.space12),
          child: Row(
            children: [
              Icon(isEntry ? Icons.queue_music_rounded : Icons.music_note_rounded,
                  color: const Color(0xFF267AFF), size: 22),
              const SizedBox(width: Nx.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hit.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w700, height: 1.25),
                    ),
                    const SizedBox(height: Nx.space4),
                    Text(
                      isEntry ? 'القسم كله' : hit.entryTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: fg.withValues(alpha: 0.58), fontSize: 12.5, fontWeight: FontWeight.w500, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Nx.space8),
              Icon(Icons.chevron_left, size: 20, color: Colors.white.withValues(alpha: 0.30)),
            ],
          ),
        ),
      ),
    );
  }
}
