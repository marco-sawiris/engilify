import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../reading_plan.dart' show arNum;
import '../content/models.dart';
import '../content/agpeya_content.dart';
import '../content/store.dart';
import '../widgets.dart';
import 'daily_readings_screen.dart';

/// صف في قايمة تحريرية: رقم، عنوان، وصف، حالة.
class EntryRow extends StatelessWidget {
  final ContentEntry entry;
  final bool last;
  final VoidCallback onTap;
  const EntryRow({super.key, required this.entry, required this.onTap, this.last = false});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.bgById(AppState.bgId.value));
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.12)))),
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
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    final q = _q.text.trim();
    final list = m.entries.where((e) => q.isEmpty || e.title.contains(q)).toList();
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
                                    Text('القطمارس والسنكسار من المصدر المخزّن', style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 12)),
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
                        EntryRow(
                          entry: e,
                          last: e.id == ContentStore.lastEntry(m.id),
                          onTap: () async {
                            await Navigator.push(context, MaterialPageRoute(builder: (_) => EntryScreen(entry: e)));
                            if (mounted) setState(() {});
                          },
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
    final fg = textOn(AppState.bgById(AppState.bgId.value));
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: cyan.withValues(alpha: 0.8), width: 2.5)),
      ),
      child: Text(
        'الهيكل والأقسام جاهزة. المحتوى: غير متوفر حاليًا، لأن كل نص لازم يتضاف بمصدر موثّق وترخيص واضح.\n'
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

  @override
  void initState() {
    super.initState();
    ContentStore.setLast(widget.entry.moduleId, widget.entry.id);
    _load();
  }

  Future<void> _load() async {
    final s = await AgpeyaContent.sections(widget.entry.id);
    if (mounted && s != null && s.isNotEmpty) setState(() => _loaded = s);
  }

  String _licenseText(SourceInfo? s) {
    if (s == null) return 'المصدر: لم يُحدد بعد. الترخيص: غير معروف.';
    final lic = switch (s.license) {
      LicenseStatus.unknown => 'غير معروف',
      LicenseStatus.publicDomain => 'ملكية عامة',
      LicenseStatus.licensed => 'مرخّص',
      LicenseStatus.permissionGranted => 'بإذن',
      LicenseStatus.restricted => 'مقيّد',
    };
    return 'المصدر: ${s.name}\nالترخيص: $lic';
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    final marked = ContentStore.isMarked(e.id);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(
                title: e.title,
                color: fg,
                actions: [
                  IconButton(
                    icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border, color: marked ? cyan : fg),
                    onPressed: () async {
                      await ContentStore.toggleMark(e.id);
                      if (mounted) setState(() {});
                    },
                  ),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                  children: [
                    if ((_loaded ?? e.sections).isNotEmpty)
                      SectionAccordion(sections: _loaded ?? e.sections)
                    else
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(border: Border(right: BorderSide(color: cyan.withValues(alpha: 0.8), width: 2.5))),
                        child: Text(
                          'نص هذه الصلاة غير متوفر حاليًا. الشاشة والقارئ جاهزين، والنص هيتضاف بعد التأكد من مصدره وترخيصه.\n'
                          'الصوت: ${e.hasAudio ? 'متوفر' : 'لسه غير متوفر'}.',
                          style: TextStyle(color: fg.withValues(alpha: 0.8), fontSize: 13.5, height: 1.9),
                        ),
                      ),
                    if ((_loaded ?? e.sections).isNotEmpty && !e.hasText && _loaded == null) ...[
                      const SizedBox(height: 14),
                      Text(
                        'الأجزاء اللي فوق جاهزة كقايمة. النصوص نفسها لسه قيد التوثيق، وهتظهر في مكانها أول ما يبقى لها مصدر موثّق.',
                        style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 12, height: 1.8),
                      ),
                    ],
                    const SizedBox(height: 22),
                    Text(_licenseText(e.source), style: TextStyle(color: fg.withValues(alpha: 0.5), fontSize: 11.5, height: 1.8)),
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

/// أقسام الصلاة كصفوف قابلة للفتح: رقم، عنوان، سهم بيلف. القسم المفتوح بيعرض النص بخط كبير.
class SectionAccordion extends StatefulWidget {
  final List<ContentSection> sections;
  final int initiallyOpen;
  const SectionAccordion({super.key, required this.sections, this.initiallyOpen = 0});

  @override
  State<SectionAccordion> createState() => _SectionAccordionState();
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
  return [for (final p in lines) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(p, style: TextStyle(color: fg, fontSize: 19, height: 2)))];
}

class _SectionAccordionState extends State<SectionAccordion> {
  late int open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.bgById(AppState.bgId.value));
    const digits = '٠١٢٣٤٥٦٧٨٩';
    String ar(int n) => '$n'.split('').map((c) => digits[int.parse(c)]).join();
    return Column(
      children: [
        for (var i = 0; i < widget.sections.length; i++) ...[
          InkWell(
            onTap: () => setState(() => open = open == i ? -1 : i),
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
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.fromLTRB(0, 4, 14, 8),
              decoration: const BoxDecoration(border: Border(right: BorderSide(color: cyan, width: 2.5))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _body(widget.sections[i], fg),
              ),
            ),
        ],
      ],
    );
  }
}
