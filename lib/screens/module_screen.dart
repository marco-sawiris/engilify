import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../reading_plan.dart' show arNum;
import '../content/models.dart';
import '../content/agpeya_content.dart';
import '../content/local_content.dart';
import '../content/store.dart';
import '../widgets.dart';
import 'daily_readings_screen.dart';

/// صف في قايمة تحريرية: رقم، عنوان، وصف، حالة.
/// صور هيدر الصلوات: رمزية (فجر، نار، صليب، غروب، قمر، ستار، قنديل، نجمة)، من غير وجوه.
/// للرندر بس: يستبدل صور الهيدر.
Map<String, String>? debugHeaderImages;

String? entryHeaderImage(ContentEntry e) {
  if (e.moduleId != 'agpeya') return null;
  final o = debugHeaderImages?[e.id];
  if (o != null) return o;
  const m = {
    'agpeya-prime': 'ap_prime', 'agpeya-terce': 'ap_terce', 'agpeya-sext': 'ap_sext', 'agpeya-none': 'ap_none',
    'agpeya-vespers': 'ap_vespers', 'agpeya-compline': 'ap_compline', 'agpeya-veil': 'ap_veil',
    'agpeya-night1': 'ap_midnight', 'agpeya-night2': 'ap_midnight2', 'agpeya-night3': 'ap_midnight3',
  };
  final f = m[e.id];
  return f == null ? null : 'assets/img/$f.jpg';
}

/// هيدر الصلاة: كارت زجاجي زي كارت العهدين، الصورة كاملة (مربعة) والعنوان والساعة تحتها.
class PrayerHeaderCard extends StatelessWidget {
  final ContentEntry entry;
  final String image;
  final bool last;
  final VoidCallback? onTap;
  const PrayerHeaderCard({super.key, required this.entry, required this.image, this.last = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            decoration: BoxDecoration(borderRadius: radius, color: Colors.white.withValues(alpha: 0.07), border: Border.all(color: glassBorderHi, width: 1.1)),
            padding: const EdgeInsets.all(7),
            child: Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(14), child: SizedBox(width: 130, child: AspectRatio(aspectRatio: 3 / 2, child: Image.asset(image, fit: BoxFit.contain)))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(entry.title, style: const TextStyle(color: lbni, fontSize: 17, fontWeight: FontWeight.w800)),
                  if (entry.subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(entry.subtitle!, style: TextStyle(color: lbni.withValues(alpha: 0.8), fontSize: 12.5)),
                  ],
                  if (last) const Padding(padding: EdgeInsets.only(top: 2), child: Text('آخر ما فتحت', style: TextStyle(color: cyan, fontSize: 11, fontWeight: FontWeight.w700))),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class EntryRow extends StatelessWidget {
  final ContentEntry entry;
  final bool last;
  final VoidCallback onTap;
  const EntryRow({super.key, required this.entry, required this.onTap, this.last = false});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    final img = entryHeaderImage(entry);
    if (img != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Ink(
                height: 92,
                decoration: BoxDecoration(image: DecorationImage(image: AssetImage(img), fit: BoxFit.cover)),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: cyan.withValues(alpha: 0.35)),
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(begin: Alignment.centerRight, end: Alignment.centerLeft, colors: [Colors.black.withValues(alpha: 0.72), Colors.black.withValues(alpha: 0.08)]),
                  ),
                  child: Row(children: [
                    Expanded(
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(entry.title, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                        if (entry.subtitle != null) Text(entry.subtitle!, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        if (last) const Padding(padding: EdgeInsets.only(top: 2), child: Text('آخر ما فتحت', style: TextStyle(color: cyan, fontSize: 11, fontWeight: FontWeight.w700))),
                      ]),
                    ),
                    if (ContentStore.isMarked(entry.id)) const Padding(padding: EdgeInsets.only(left: 8), child: Icon(Icons.bookmark, color: cyan, size: 18)),
                    const Icon(Icons.chevron_left, color: cyan, size: 22),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          splashColor: cyan.withValues(alpha: 0.08),
          highlightColor: Colors.white.withValues(alpha: 0.035),
          onTap: onTap,
          child: GlassCard(
            radius: 18,
            strength: 0.55,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.title, style: TextStyle(color: fg, fontSize: 16.5, fontWeight: FontWeight.w600)),
                  if (entry.subtitle != null)
                    Text(entry.subtitle!, style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 12)),
                  if (last)
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Text('آخر ما فتحت', style: TextStyle(color: cyan, fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
            ),
            if (ContentStore.isMarked(entry.id)) const Padding(padding: EdgeInsets.only(left: 8), child: Icon(Icons.bookmark, color: cyan, size: 18)),
            if (!entry.hasText)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text('قيد التوثيق', style: TextStyle(color: fg.withValues(alpha: 0.45), fontSize: 10.5)),
              ),
            const Icon(Icons.chevron_left, color: cyan, size: 22),
          ],
            ),
          ),
        ),
      ),
    );
  }
}

/// شاشة قسم عامة: قايمة العناصر أو حالة القسم لو لسه ما فيهوش عناصر.
class ModuleScreen extends StatefulWidget {
  final ContentModule module;
  const ModuleScreen({super.key, required this.module});

  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.module;
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final q = _q.text.trim();
    final list = m.entries.where((e) => q.isEmpty || e.title.contains(q) || (e.subtitle?.contains(q) ?? false)).toList();
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: m.title, color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                  children: [
                    Text(m.subtitle, style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 13.5)),
                    const SizedBox(height: 14),
                    if (m.id == 'readings') ...[
                      InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const DailyReadingsScreen()),
                        ),
                        child: GlassCard(
                          child: Row(
                            children: [
                              const Icon(Icons.today, color: cyan, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('قراءات اليوم', style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700)),
                                    Text('القطمارس والسنكسار من المحتوى المخزّن', style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 12)),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_left, color: cyan, size: 22),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (m.entries.isEmpty) ...[
                      const _Label('الأقسام'),
                      for (final c in m.categories)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.12)))),
                          child: Row(children: [
                            Expanded(child: Text(c.title, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w600))),
                            Text('قيد التوثيق', style: TextStyle(color: fg.withValues(alpha: 0.45), fontSize: 10.5)),
                          ]),
                        ),
                      const SizedBox(height: 18),
                      _StateNote(module: m),
                    ] else ...[
                      if (m.searchable)
                        TextField(
                          controller: _q,
                          onChanged: (_) => setState(() {}),
                          style: TextStyle(color: fg),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'بحث',
                            prefixIcon: Icon(Icons.search, color: fg.withValues(alpha: 0.6), size: 20),
                            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: fg.withValues(alpha: 0.2))),
                            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: cyan)),
                          ),
                        ),
                      for (final e in list)
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: EntryRow(
                            key: ValueKey(e.id),
                          entry: e,
                          last: e.id == ContentStore.lastEntry(m.id),
                          onTap: () async {
                              await Navigator.push(context, MaterialPageRoute(builder: (_) => EntryScreen(entry: e)));
                              if (mounted) setState(() {});
                            },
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

class _Label extends StatelessWidget {
  final String t;
  const _Label(this.t);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w700)),
      );
}

class _StateNote extends StatelessWidget {
  final ContentModule module;
  const _StateNote({required this.module});
  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: cyan.withValues(alpha: 0.8), width: 2.5)),
      ),
      child: Text(
        'الهيكل والأقسام جاهزة. المحتوى: غير متوفر حاليًا، لأن كل نص لازم يتضاف بعد التوثيق.\n'
        'البحث: ${module.searchable ? 'هيشتغل أول ما تتضاف النصوص' : 'مش مطلوب في هذا القسم'}.\n'
        'الصوت: لسه مفيش تسجيلات مضافة لهذا القسم.',
        style: TextStyle(color: fg.withValues(alpha: 0.75), fontSize: 12.5, height: 1.8),
      ),
    );
  }
}

/// شاشة عنصر: قارئ جاهز للنص، وبيانات المصدر، وعلامة مرجعية.
class EntryScreen extends StatefulWidget {
  final ContentEntry entry;
  const EntryScreen({super.key, required this.entry});

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  List<ContentSection>? _loaded;
  final _acc = GlobalKey<SectionAccordionState>();
  List<GlobalKey> _keys = [];
  int _cur = 0;

  @override
  void initState() {
    super.initState();
    ContentStore.setLast(widget.entry.moduleId, widget.entry.id);
    _load();
  }

  Future<void> _load() async {
    final s = LocalContent.has(widget.entry.moduleId)
        ? await LocalContent.sections(widget.entry.moduleId, widget.entry.id)
        : await AgpeyaContent.sections(widget.entry.id);
    if (mounted && s != null && s.isNotEmpty) setState(() => _loaded = s);
  }

  void _go(int i, List<ContentSection> secs) {
    if (i < 0 || i >= secs.length) return;
    setState(() => _cur = i);
    _acc.currentState?.jumpTo(i);
  }

  /// شريط تحت القارئ: الجزء اللي بعده بزر واضح، والسابق جنبه، ورقم الجزء الحالي.
  /// اللمس على الشاشة نفسه مش بينقل جزء، عشان مفيش تنقل بالغلط أثناء الصلاة.
  Widget _pager(List<ContentSection> secs, Color fg, bool fabMode) {
    final next = _cur + 1 < secs.length ? _cur + 1 : -1;
    return Container(
      padding: EdgeInsets.fromLTRB(14, 8, fabMode ? 78 : 14, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1B33).withValues(alpha: 0.94),
        border: const Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Row(children: [
        if (fabMode) _pagerInfo(secs, fg),
        if (fabMode) const SizedBox(width: 10),
        if (next >= 0)
          Expanded(
            child: Material(
              color: cyan,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _go(next, secs),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.arrow_back, color: deepNavy, size: 18),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text('التالي: ${secs[next].title}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: deepNavy, fontSize: 14.5, fontWeight: FontWeight.w800)),
                    ),
                  ]),
                ),
              ),
            ),
          )
        else
          Expanded(
            child: Text('آخر جزء في الصلاة', style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 13.5)),
          ),
        if (!fabMode) const SizedBox(width: 10),
        if (!fabMode) _pagerInfo(secs, fg),
      ]),
    );
  }

  Widget _pagerInfo(List<ContentSection> secs, Color fg) => Column(mainAxisSize: MainAxisSize.min, children: [
        Text('${arNum(_cur + 1)} / ${arNum(secs.length)}', style: const TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w700)),
        if (_cur > 0)
          InkWell(
            onTap: () => _go(_cur - 1, secs),
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(children: [
                Text('السابق', style: TextStyle(color: fg.withValues(alpha: 0.75), fontSize: 12)),
                Icon(Icons.arrow_forward, color: fg.withValues(alpha: 0.75), size: 16),
              ]),
            ),
          ),
      ]);

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final marked = ContentStore.isMarked(e.id);
    final secs = _loaded ?? e.sections;
    if (_keys.length != secs.length) _keys = List.generate(secs.length, (_) => GlobalKey());
    final nav = AppState.partNav.value;
    return Scaffold(
      floatingActionButton: nav == 'fab' && secs.length > 1 ? _PartsFab(sections: secs, current: _cur, onPick: (i) => _acc.currentState?.jumpTo(i)) : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(
                title: e.title,
                color: fg,
                actions: [
                  if (secs.length > 1)
                    IconButton(
                      tooltip: 'طريقة التنقل بين الأجزاء',
                      icon: Icon(nav == 'fab' ? Icons.view_list_outlined : Icons.linear_scale, color: fg),
                      onPressed: () => setState(() => AppState.setPartNav(nav == 'fab' ? 'chips' : 'fab')),
                    ),
                  IconButton(
                    icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border, color: marked ? cyan : fg),
                    onPressed: () async {
                      await ContentStore.toggleMark(e.id);
                      if (mounted) setState(() {});
                    },
                  ),
                ],
              ),
              if (nav == 'chips' && secs.length > 1)
                _PartChips(sections: secs, current: _cur, onPick: (i) => _go(i, secs)),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
                  children: [
                    if (entryHeaderImage(e) != null)
                      Padding(padding: const EdgeInsets.only(bottom: 14), child: PrayerHeaderCard(entry: e, image: entryHeaderImage(e)!)),
                    if ((_loaded ?? e.sections).isNotEmpty)
                      SectionAccordion(
                          key: _acc,
                          sections: _loaded ?? e.sections,
                          keys: _keys,
                          onOpenChanged: (i) => setState(() => _cur = i < 0 ? _cur : i))
                    else
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(border: Border(right: BorderSide(color: cyan.withValues(alpha: 0.8), width: 2.5))),
                        child: Text(
                          'نص هذه الصلاة غير متوفر حاليًا. الشاشة والقارئ جاهزين، والنص هيتضاف بعد التوثيق.\n'
                          'الصوت: ${e.hasAudio ? 'متوفر' : 'لسه غير متوفر'}.',
                          style: TextStyle(color: fg.withValues(alpha: 0.8), fontSize: 13.5, height: 1.9),
                        ),
                      ),
                    if ((_loaded ?? e.sections).isNotEmpty && !e.hasText && _loaded == null) ...[
                      const SizedBox(height: 14),
                      Text(
                        'الأجزاء اللي فوق جاهزة كقايمة. النصوص نفسها لسه قيد التوثيق، وهتظهر في مكانها أول ما تتوثق.',
                        style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 12, height: 1.8),
                      ),
                    ],
                  ],
                ),
              ),
              if (secs.length > 1) _pager(secs, fg, nav == 'fab'),
            ],
          ),
        ),
      ),
    );
  }
}

/// أقسام الصلاة كصفوف قابلة للفتح: رقم، عنوان، سهم بيلف. القسم المفتوح بيعرض النص بخط كبير.
class SectionAccordion extends StatefulWidget {
  final List<ContentSection> sections;
  final int initiallyOpen;
  final List<GlobalKey>? keys;
  final ValueChanged<int>? onOpenChanged;
  const SectionAccordion({super.key, required this.sections, this.initiallyOpen = 0, this.keys, this.onOpenChanged});

  @override
  State<SectionAccordion> createState() => SectionAccordionState();
}

List<Widget> _body(ContentSection sec, Color fg) {
  final lines = <String>[...sec.paragraphs];
  final r = sec.scripture;
  if (r != null && Bible.validReference(r.book, r.chapter)) {
    final vs = Bible.books[r.book].chapters[r.chapter - 1];
    for (var v = r.from < 1 ? 1 : r.from; v <= r.to && v <= vs.length; v++) {
      lines.add('${arNum(v)}  ${AppState.stripTashkeel(vs[v - 1])}');
    }
  }
  if (lines.isEmpty) {
    return [Padding(padding: const EdgeInsets.only(bottom: 10), child: Text('النص قيد التوثيق', style: TextStyle(color: fg.withValues(alpha: 0.5), fontSize: 14)))];
  }
  return [
    for (final p in lines) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(p, style: TextStyle(color: fg, fontSize: 19, height: 2))),
    if (sec.repeat > 0) RepeatCounter(total: sec.repeat, step: 3, lines: sec.paragraphs),
  ];
}

/// عدّاد الرد الجماعي: مستطيل عريض بيعرض السطر اللي لازم يتقال دلوقتي والعدد المتبقي.
/// كل ضغطة = ٣ كيريي: بتنقص ٣ وبتنقل للسطر اللي بعده. الأسطر ١-٣ بتتكرر ٤ مرات (١٢ ضغطة)،
/// بعدها سطر الـ٣ كيريي (ضغطة ١٣)، وآخر سطر (كيريي مرتين) هو الباقي: النهاية.
class RepeatCounter extends StatefulWidget {
  final int total;
  final int step;
  final List<String> lines;
  const RepeatCounter({super.key, required this.total, this.step = 3, this.lines = const []});

  @override
  State<RepeatCounter> createState() => _RepeatCounterState();
}

class _RepeatCounterState extends State<RepeatCounter> {
  int taps = 0;

  int get _maxTaps => widget.total ~/ widget.step;
  int get left => widget.total - taps * widget.step;
  bool get done => taps >= _maxTaps;

  String get _line {
    final l = widget.lines;
    if (l.isEmpty) return '';
    if (l.length < 5) return l[taps % l.length];
    if (done) return l[4];
    if (taps < _maxTaps - 1) return l[taps % 3];
    return l[3];
  }

  @override
  Widget build(BuildContext context) {
    const digits = '٠١٢٣٤٥٦٧٨٩';
    String ar(int n) => '$n'.split('').map((c) => digits[int.parse(c)]).join();
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 8),
      child: Column(children: [
        SizedBox(
          width: double.infinity,
          child: Material(
            color: done ? cyan.withValues(alpha: 0.3) : cyan,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: done ? null : () => setState(() => taps++),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(done ? 'النهاية' : 'قُل الآن', style: const TextStyle(color: deepNavy, fontSize: 13, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text('المتبقي ${ar(left)}', style: const TextStyle(color: deepNavy, fontSize: 15, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 8),
                  Text(_line.replaceAll('يا رب ارحم', 'يا\u00A0رب\u00A0ارحم'), style: const TextStyle(color: deepNavy, fontSize: 20, fontWeight: FontWeight.w700, height: 1.7)),
                  const SizedBox(height: 6),
                  Text(done ? 'خلصت ٤١' : 'اضغط بعد كل سطر (−٣)', style: TextStyle(color: deepNavy.withValues(alpha: 0.7), fontSize: 12.5)),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class SectionAccordionState extends State<SectionAccordion> {
  late int open = widget.initiallyOpen;

  /// افتح الجزء i وانزل له على طول.
  void jumpTo(int i) {
    setState(() => open = i);
    widget.onOpenChanged?.call(i);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final k = widget.keys != null && i < widget.keys!.length ? widget.keys![i].currentContext : null;
      if (k != null) Scrollable.ensureVisible(k, alignment: 0.0, duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    const digits = '٠١٢٣٤٥٦٧٨٩';
    String ar(int n) => '$n'.split('').map((c) => digits[int.parse(c)]).join();
    return Column(
      children: [
        for (var i = 0; i < widget.sections.length; i++) ...[
          InkWell(
            key: widget.keys != null && i < widget.keys!.length ? widget.keys![i] : null,
            onTap: () {
              setState(() => open = open == i ? -1 : i);
              widget.onOpenChanged?.call(open);
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: open == i ? 0.0 : 0.12)))),
              child: Row(children: [
                SizedBox(width: 30, child: Text(ar(i + 1), style: const TextStyle(color: cyan, fontSize: 14, fontWeight: FontWeight.w700))),
                Expanded(child: Text(widget.sections[i].title, style: TextStyle(color: fg, fontSize: 16.5, fontWeight: open == i ? FontWeight.w800 : FontWeight.w600))),
                AnimatedRotation(turns: open == i ? 0.5 : 0, duration: const Duration(milliseconds: 180), child: const Icon(Icons.keyboard_arrow_down, color: cyan, size: 26)),
              ]),
            ),
          ),
          if (open == i)
            AnimatedSize(duration: const Duration(milliseconds: 240), curve: Curves.easeOutCubic, child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.fromLTRB(0, 4, 14, 8),
              decoration: const BoxDecoration(border: Border(right: BorderSide(color: cyan, width: 2.5))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _body(widget.sections[i], fg),
              ),
            ),
            ),
        ],
      ],
    );
  }
}

/// زر عايم: بيفتح قايمة أجزاء الصلاة، واللمس بينزل للجزء على طول.
class _PartsFab extends StatelessWidget {
  final List<ContentSection> sections;
  final int current;
  final ValueChanged<int> onPick;
  const _PartsFab({required this.sections, required this.current, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: cyan,
      foregroundColor: deepNavy,
      tooltip: 'أجزاء الصلاة',
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFF0B1B33),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
        builder: (ctx) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const SizedBox(height: 10),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 6),
                child: Align(alignment: Alignment.centerRight, child: Text('أجزاء الصلاة', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800))),
              ),
              Flexible(
                child: ListView(shrinkWrap: true, children: [
                  for (var i = 0; i < sections.length; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: i == current ? cyan.withValues(alpha: 0.16) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border(right: BorderSide(color: i == current ? cyan : Colors.transparent, width: 3)),
                      ),
                      child: ListTile(
                        dense: true,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        leading: Text(arNum(i + 1), style: const TextStyle(color: cyan, fontWeight: FontWeight.w700)),
                        title: Text(sections[i].title, style: TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: i == current ? FontWeight.w800 : FontWeight.w500)),
                        onTap: () {
                          Navigator.pop(ctx);
                          onPick(i);
                        },
                      ),
                    ),
                  const Divider(color: Colors.white12),
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.list, color: cyan, size: 20),
                    title: const Text('قايمة الساعات', style: TextStyle(color: Colors.white, fontSize: 15.5)),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.pop(context);
                    },
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
      child: const Icon(Icons.format_list_bulleted),
    );
  }
}

/// شريط أجزاء أفقي ثابت فوق النص: اللمس بينزل للجزء.
class _PartChips extends StatelessWidget {
  final List<ContentSection> sections;
  final int current;
  final ValueChanged<int> onPick;
  const _PartChips({required this.sections, required this.current, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        itemCount: sections.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final on = i == current;
          return GestureDetector(
            onTap: () => onPick(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? cyan : Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: on ? cyan : Colors.white24),
              ),
              child: Text(sections[i].title, style: TextStyle(color: on ? deepNavy : Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
            ),
          );
        },
      ),
    );
  }
}
