import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../reading_plan.dart' show arNum;
import '../content/models.dart';
import '../content/store.dart';
import '../widgets.dart';

/// صف في قايمة تحريرية: رقم، عنوان، وصف، حالة.
class EntryRow extends StatelessWidget {
  final ContentEntry entry;
  final bool last;
  final VoidCallback onTap;
  const EntryRow({super.key, required this.entry, required this.onTap, this.last = false});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.bgById(AppState.bgId.value));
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
            radius: 20,
            strength: 0.62,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.title, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700)),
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
    final bg = AppState.bgById(AppState.bgId.value);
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
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 12, appScreenGutter, 30),
                  children: [
                    GlassCard(
                      radius: 20,
                      strength: 0.65,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: cyan.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(color: cyan.withValues(alpha: 0.22)),
                            ),
                            child: Icon(m.icon, color: cyan, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.title, style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Text(m.subtitle, style: TextStyle(color: fg.withValues(alpha: 0.72), fontFamily: 'Cairo', fontSize: 12, height: 1.5)),
                                const SizedBox(height: 7),
                                Text('${m.categories.length} أقسام • ${m.entries.length} عناصر', style: const TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 10.5, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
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
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GlassCard(
                            radius: appControlRadius,
                            strength: 0.55,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                            child: TextField(
                              controller: _q,
                              onChanged: (_) => setState(() {}),
                              style: TextStyle(color: fg, fontSize: 14),
                              decoration: InputDecoration(
                                isDense: true,
                                hintText: 'بحث',
                                hintStyle: TextStyle(color: fg.withValues(alpha: 0.5)),
                                prefixIcon: const Icon(Icons.search, color: cyan, size: 20),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 13),
                              ),
                            ),
                          ),
                        ),
                      for (final category in m.categories)
                        if (list.any((e) => e.category == category.id)) ...[
                          Padding(
                            padding: const EdgeInsetsDirectional.only(start: 2, end: 2, top: 8, bottom: 9),
                            child: Row(children: [
                              Container(width: 3, height: 17, decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(4))),
                              const SizedBox(width: 9),
                              Expanded(child: Text(category.title, style: TextStyle(color: fg.withValues(alpha: 0.88), fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800))),
                              Text('${list.where((e) => e.category == category.id).length}', style: TextStyle(color: fg.withValues(alpha: 0.42), fontFamily: 'Cairo', fontSize: 11)),
                            ]),
                          ),
                          for (final e in list.where((entry) => entry.category == category.id))
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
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
    return GlassCard(
      radius: 18,
      strength: 0.6,
      padding: EdgeInsets.zero,
      child: Container(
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
  @override
  void initState() {
    super.initState();
    ContentStore.setLast(widget.entry.moduleId, widget.entry.id);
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
                  GlassIconButton(
                    icon: marked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    onTap: () async {
                      await ContentStore.toggleMark(e.id);
                      if (mounted) setState(() {});
                    },
                    size: 40,
                    iconSize: 19,
                    tooltip: marked ? 'إزالة العلامة' : 'إضافة علامة',
                  ),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 8, appScreenGutter, 28),
                  children: [
                    if (e.hasText)
                      SectionAccordion(sections: e.sections)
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
  if (r != null) {
    final vs = Bible.books[r.book].chapters[r.chapter - 1];
    for (var v = r.from; v <= r.to && v <= vs.length; v++) {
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
