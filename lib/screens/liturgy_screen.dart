import 'package:flutter/material.dart';

import '../app_state.dart';
import '../content/liturgy_content.dart';
import '../content/registry.dart';
import '../widgets.dart';
import '../widgets/library_items.dart';
import 'module_screen.dart' show EntryScreen;
import '../newui/widgets.dart' show NxGlassIconButton;
import '../newui/tokens.dart' show Nx;

/// مراجع الآيات في النصوص الجاهزة (أر 8: 17-22، يو 13: 33-38؛ 14: 25-1) بتتقلب
/// لو سبناها في السطر العربي، فبنلفّ الأرقام في عزل LTR (U+2066 … U+2069).
final RegExp _numRun = RegExp(r'[0-9\u0660-\u0669]+(?:\s*[:.,\-\u2013]\s*[0-9\u0660-\u0669]+)*');

String isoRefs(String s) => s.replaceAllMapped(_numRun, (m) => '\u2066${m[0]}\u2069');

/// سطر الأعداد تحت الصف: بنعرض اللي موجود بس، مش «٠ صفحة» جنب عدد الفقرات.
String? _countSub({int pages = 0, int paragraphs = 0}) {
  final parts = <String>[
    if (pages > 0) pluralCount(pages, one: 'صفحة', two: 'صفحتان', few: 'صفحات', many: 'صفحة'),
    if (paragraphs > 0) pluralCount(paragraphs, one: 'فقرة', two: 'فقرتان', few: 'فقرات', many: 'فقرة'),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// ورقة القراءة: خلفية بيضاء ونص عربي كبير، والإنجليزي تحته بخط أصغر باهت.
const Color _paper = Color(0xFFFFFFFF);
const Color _ink = Color(0xFF1F2430);
const Color _rubric = Color(0xFFC62828);
const Color _faint = Color(0xFF6B7484);

/// مرجع لصف في مجموعة صلوات: إما جزء من الخولاجي، أو ملف صلاة من الأنبا تكلا.
class LiturgyRef {
  final String title;
  final String? sub;
  final String? entryId;
  final String? asset;
  final int? itemIndex;

  const LiturgyRef.entry(this.title, this.sub, String this.entryId)
      : asset = null,
        itemIndex = null;

  const LiturgyRef.doc(this.title, this.sub, String this.asset, [this.itemIndex])
      : entryId = null;
}

/// مجموعة صلوات مختلطة: أجزاء الخولاجي + صلوات من ملفات الأنبا تكلا.
class LiturgyGroupScreen extends StatelessWidget {
  final String title;
  final List<LiturgyRef> refs;
  const LiturgyGroupScreen({super.key, required this.title, required this.refs});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final kh = ContentRegistry.byId('khulagy');
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: title, color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, Nx.space4, 18, Nx.space24),
                  children: [
                    for (final r in refs)
                      GlossRow(
                        icon: Icons.article_rounded,
                        label: r.title,
                        sub: r.sub,
                        onTap: () {
                          final id = r.entryId;
                          if (id != null) {
                            final e = kh.entries.where((x) => x.id == id);
                            if (e.isEmpty) return;
                            Navigator.push(context, MaterialPageRoute(builder: (_) => EntryScreen(entry: e.first)));
                            return;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LiturgyDocScreen(
                                title: r.title,
                                asset: r.asset!,
                                itemIndex: r.itemIndex,
                              ),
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

/// دلل أسبوع الآلام: الأيام العشرة، وكل يوم بيتفتح لوحده.
class DallalScreen extends StatefulWidget {
  const DallalScreen({super.key});

  @override
  State<DallalScreen> createState() => _DallalScreenState();
}

class _DallalScreenState extends State<DallalScreen> {
  List<LiturgyDay>? _days;

  @override
  void initState() {
    super.initState();
    LiturgyContent.days().then((d) {
      if (mounted) setState(() => _days = d);
    });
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
              TopBar(title: 'دلل أسبوع الآلام', color: fg),
              Expanded(
                child: _days == null
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(18, Nx.space4, 18, Nx.space24),
                        children: [
                          Text('طقس البصخة المقدسة حسب ترتيب الكنيسة القبطية الأرثوذكسية',
                              style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 13.5, height: 1.5)),
                          const SizedBox(height: Nx.space12),
                          for (final d in _days!)
                            GlossRow(
                              icon: Icons.menu_book_rounded,
                              label: isoRefs(d.title),
                              sub: _countSub(pages: d.pages, paragraphs: d.paragraphs),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LiturgyDocScreen(title: d.title, asset: d.file),
                                ),
                              ),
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

/// ملف صلاة: قايمة أقسام، ولو قسم واحد بيفتح على طول.
class LiturgyDocScreen extends StatefulWidget {
  final String title;
  final String asset;
  final int? itemIndex;
  const LiturgyDocScreen({super.key, required this.title, required this.asset, this.itemIndex});

  @override
  State<LiturgyDocScreen> createState() => _LiturgyDocScreenState();
}

class _LiturgyDocScreenState extends State<LiturgyDocScreen> {
  List<LiturgySection>? _secs;

  @override
  void initState() {
    super.initState();
    LiturgyContent.sections(widget.asset, itemIndex: widget.itemIndex).then((s) {
      if (!mounted) return;
      if (s.length == 1) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LiturgySectionScreen(title: widget.title, section: s.first)),
        );
        return;
      }
      setState(() => _secs = s);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final secs = _secs;
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: widget.title, color: fg),
              Expanded(
                child: secs == null
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(18, Nx.space4, 18, Nx.space24),
                        children: [
                          for (var i = 0; i < secs.length; i++)
                            GlossRow(
                              icon: Icons.format_list_bulleted_rounded,
                              label: isoRefs(secs[i].title),
                              sub: _countSub(pages: secs[i].pages.length, paragraphs: secs[i].paraCount),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LiturgySectionScreen(title: secs[i].title, section: secs[i]),
                                ),
                              ),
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

/// قسم: لو فيه صفحات كتير بيعرض قايمتها، ولو صفحة واحدة بيعرض النص على طول.
class LiturgySectionScreen extends StatelessWidget {
  final String title;
  final LiturgySection section;
  const LiturgySectionScreen({super.key, required this.title, required this.section});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final pages = section.pages;
    if (pages.length == 1) return LiturgyTextScreen(title: title, pages: pages, start: 0);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: title, color: fg),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(18, Nx.space4, 18, Nx.space24),
                  itemCount: pages.length,
                  itemBuilder: (context, i) {
                    // عنوان الصفحة في المصدر طويل وفيه المرجع بعد النقطتين، فبنقسمه:
                    // العنوان فوق، والمراجع تحت مع عدد الفقرات، عشان مفيش كلمة تتقص.
                    final raw = pages[i].title;
                    final cut = raw.indexOf(':');
                    final head = cut > 0 ? raw.substring(0, cut).trim() : raw;
                    final tail = cut > 0 ? raw.substring(cut + 1).trim() : '';
                    final count = pluralCount(pages[i].paras.length, one: 'فقرة', two: 'فقرتان', few: 'فقرات', many: 'فقرة');
                    return GlossRow(
                    labelLines: 4,
                    icon: Icons.description_outlined,
                    label: head.isEmpty ? 'صفحة ${i + 1}' : isoRefs(head),
                    sub: tail.isEmpty ? count : '$count · ${isoRefs(tail)}',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => LiturgyTextScreen(title: title, pages: pages, start: i)),
                    ),
                  );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// نص الصلاة على ورقة بيضاء، مع تنقل بين صفحات القسم.
class LiturgyTextScreen extends StatefulWidget {
  final String title;
  final List<LiturgyPage> pages;
  final int start;
  const LiturgyTextScreen({super.key, required this.title, required this.pages, required this.start});

  @override
  State<LiturgyTextScreen> createState() => _LiturgyTextScreenState();
}

class _LiturgyTextScreenState extends State<LiturgyTextScreen> {
  late int _i = widget.start;
  final _sc = ScrollController();

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  void _go(int i) {
    if (i < 0 || i >= widget.pages.length) return;
    setState(() => _i = i);
    if (_sc.hasClients) _sc.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final page = widget.pages[_i];
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: widget.title, color: fg),
              if (widget.pages.length > 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, Nx.space4),
                  child: Row(
                    children: [
                      _navBtn(Icons.chevron_right, _i > 0 ? () => _go(_i - 1) : null, fg),
                      Expanded(
                        child: Text(
                          'صفحة ${_i + 1} من ${widget.pages.length}',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                      _navBtn(Icons.chevron_left, _i < widget.pages.length - 1 ? () => _go(_i + 1) : null, fg),
                    ],
                  ),
                ),
              Expanded(
                child: ListView(
                  controller: _sc,
                  padding: const EdgeInsets.fromLTRB(Nx.space16, Nx.space4, Nx.space16, Nx.space24),
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, Nx.space16, 18, Nx.space24),
                      decoration: BoxDecoration(
                        color: _paper,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (page.title.isNotEmpty) ...[
                            Text(
                              isoRefs(page.title),
                              textDirection: TextDirection.rtl,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                color: _rubric,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: Nx.space8),
                          ],
                          for (final p in page.paras)
                            Padding(
                              padding: EdgeInsets.only(bottom: p.isArabic ? Nx.space8 : Nx.space4),
                              child: Text(
                                isoRefs(p.text.replaceAll(RegExp(r'[ \t]{2,}'), ' ')),
                                textDirection: p.isArabic ? TextDirection.rtl : TextDirection.ltr,
                                textAlign: p.isArabic ? TextAlign.right : TextAlign.left,
                                style: p.isArabic
                                    ? const TextStyle(
                                        fontFamily: 'Cairo',
                                        color: _ink,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w500,
                                        height: 1.9,
                                      )
                                    : const TextStyle(
                                        fontFamily: 'Cairo',
                                        color: _faint,
                                        fontSize: 13.5,
                                        height: 1.6,
                                      ),
                              ),
                            ),
                        ],
                      ),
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

  Widget _navBtn(IconData icon, VoidCallback? onTap, Color fg) => NxGlassIconButton(
        onPressed: onTap,
        icon: Icon(icon, color: onTap == null ? fg.withValues(alpha: 0.25) : fg, size: 22),
      );
}
