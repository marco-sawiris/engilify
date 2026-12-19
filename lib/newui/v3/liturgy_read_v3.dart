import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../content/liturgy_content.dart';
import '../../content/models.dart';
import 'font_sheet_v3.dart';
import 'reader_tools_v3.dart' show showV3SizeSheet;
import 'kyrie_v3.dart' show V3KyrieCounter;
import 'v3.dart';

/// جزء واحد في نص صلاة بالشكل الجديد: عنوان + صفحات (كل صفحة عنوانها وفقراتها).
class V3DocSection {
  final String title;
  final List<(String, List<String>)> pages;
  final int repeat;
  const V3DocSection(this.title, this.pages, {this.repeat = 0});

  int get paraCount => pages.fold(0, (a, p) => a + p.$2.length);

  /// أول سطر من النص — بيتعرض تحت العنوان في القايمة.
  String get firstLine {
    for (final p in pages) {
      for (final t in p.$2) {
        final s = t.trim().replaceAll(RegExp(r'\s+'), ' ');
        if (s.isNotEmpty) return s;
      }
    }
    return '';
  }
}

/// السطر التحتي للجزء: أول سطر نص، ولو مفيش (أو كان نفس العنوان) عدد الفقرات.
String _sub(V3DocSection s) {
  final f = s.firstLine;
  if (f.isEmpty || f == s.title.trim()) {
    return arCount(s.paraCount, 'فقرة', 'فقرتان', 'فقرات', 'فقرة');
  }
  return f;
}

/// تحويل أقسام المحتوى المحلي (الخولاجي) لشكل العرض الموحّد.
List<V3DocSection> docFromContent(List<ContentSection> secs) => [
      for (final s in secs)
        V3DocSection(s.title, [('', s.paragraphs)], repeat: s.repeat),
    ];

/// تحويل أقسام ملفات الصلوات (لقان/سجدة/بصخة) لشكل العرض الموحّد.
List<V3DocSection> docFromLiturgy(List<LiturgySection> secs) => [
      for (final s in secs)
        V3DocSection(s.title, [
          for (final p in s.pages) (p.title, [for (final q in p.paras) q.text]),
        ]),
    ];

/// قايمة أجزاء صلاة بالشكل الجديد. نفس لغة شاشات v3 (كارت، صفوف، شريط سفلي).
class V3DocListPage extends StatefulWidget {
  final String title;
  final String sub;
  final IconData icon;
  final String posKey;
  final Future<List<V3DocSection>> Function() load;
  final int navActive;
  final ValueChanged<int>? onNav;
  const V3DocListPage({
    super.key,
    required this.title,
    required this.sub,
    required this.load,
    this.icon = Icons.menu_book_rounded,
    this.posKey = '',
    this.navActive = 4,
    this.onNav,
  });

  @override
  State<V3DocListPage> createState() => _V3DocListPageState();
}

class _V3DocListPageState extends State<V3DocListPage> {
  List<V3DocSection> _secs = const [];
  bool _loading = true;
  int _resume = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final secs = await widget.load();
    if (!mounted) return;
    final saved = widget.posKey.isEmpty
        ? 0
        : (AppState.prefs.getInt('v3doc_${widget.posKey}') ?? 0);
    setState(() {
      _secs = secs;
      _loading = false;
      _resume = saved > 0 && saved < secs.length ? saved : 0;
    });
  }

  void _open(int i) => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => V3DocReadPage(
          title: widget.title,
          sections: _secs,
          start: i,
          posKey: widget.posKey,
        ),
      ));

  @override
  Widget build(BuildContext context) {
    final total = _secs.length;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(92)),
                children: [
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded,
                        onTap: () => Navigator.maybePop(context)),
                    const Spacer(),
                    V3PillHead(
                      title: widget.title,
                      sub: _loading
                          ? 'بيتحمّل…'
                          : arCount(total, 'جزء واحد', 'جزءان', 'أجزاء', 'جزءًا'),
                    ),
                    const Spacer(),
                    const SizedBox(width: 36),
                  ]),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    decoration: V3.card(strong: true),
                    child: Row(children: [
                      Container(
                        width: 38,
                        height: V3.h(38),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: V3.cyan.withValues(alpha: 0.12),
                          border:
                              Border.all(color: V3.cyan.withValues(alpha: 0.45)),
                        ),
                        child: Icon(widget.icon, size: 19, color: V3.cyan),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(western(widget.sub),
                                  style: V3.ui(13.5, FontWeight.w700, V3.ink)),
                              const SizedBox(height: 2),
                              Text(
                                  _loading
                                      ? ''
                                      : western(total == 0
                                          ? 'مفيش أجزاء'
                                          : 'كمّل من الجزء ${_resume + 1}'),
                                  style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                            ]),
                      ),
                      if (!_loading && total > 0)
                        V3Claude(
                          text: 'كمّل',
                          icon: Icons.play_arrow_rounded,
                          height: V3.h(34),
                          fontSize: 11.5,
                          onTap: () => _open(_resume),
                        ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                          child: CircularProgressIndicator(
                              color: V3.cyan, strokeWidth: 2)),
                    )
                  else if (total == 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Center(
                          child: Text('مفيش نص محمّل للصلاة دي',
                              style: V3.ui(12.5, FontWeight.w500, V3.ink3))),
                    )
                  else
                    for (var i = 0; i < total; i++) ...[
                      V3Pressable(
                        onTap: () => _open(i),
                        builder: (p) => Container(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                          decoration: V3Claude.row(radius: 16, pressed: p),
                          child: Row(children: [
                            Container(
                              width: 28,
                              height: V3.h(28),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(9),
                                color: V3.cyan.withValues(alpha: 0.10),
                                border: Border.all(
                                    color: V3.cyan.withValues(alpha: 0.35)),
                              ),
                              child: Center(
                                child: Text(isolateDigits('${i + 1}'),
                                    style:
                                        V3.ui(11, FontWeight.w700, V3.cyan)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(western(_secs[i].title),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: V3.ui(13, FontWeight.w700, V3.ink)),
                                    const SizedBox(height: 2),
                                    Text(
                                        western(_sub(_secs[i])),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            V3.ui(10, FontWeight.w500, V3.ink3)),
                                  ]),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.chevron_right_rounded,
                                size: 18, color: V3.ink3),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                ],
              ),
            ),
            V3Nav(active: widget.navActive, onPick: widget.onNav),
          ]),
        ),
      ),
    );
  }
}

/// قارئ جزء واحد: نفس شكل قارئ الأجبية (فهرس/خط/حجم + السابق/التالي).
class V3DocReadPage extends StatefulWidget {
  final String title;
  final List<V3DocSection> sections;
  final int start;
  final String posKey;
  const V3DocReadPage({
    super.key,
    required this.title,
    required this.sections,
    this.start = 0,
    this.posKey = '',
  });

  @override
  State<V3DocReadPage> createState() => _V3DocReadPageState();
}

class _V3DocReadPageState extends State<V3DocReadPage> {
  late int _i = widget.start.clamp(0, widget.sections.isEmpty ? 0 : widget.sections.length - 1);
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _goTo(int i) {
    if (i < 0 || i >= widget.sections.length) return;
    setState(() => _i = i);
    if (widget.posKey.isNotEmpty) AppState.prefs.setInt('v3doc_${widget.posKey}', i);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _openIndex(BuildContext context) async {
    final total = widget.sections.length;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: const Color(0xFF07080A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          child: ConstrainedBox(
            constraints:
                BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
            child: Material(
              type: MaterialType.transparency,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(3)),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  V3PillHead(title: widget.title, sub: 'اضغط على أي جزء'),
                  const Spacer(),
                  Text(ltr('${_i + 1} / $total'),
                      style: V3.ui(12, FontWeight.w700, V3.cyan)),
                ]),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: total,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (_, i) {
                      final on = i == _i;
                      return V3Pressable(
                        onTap: () {
                          Navigator.of(sheetCtx).pop();
                          _goTo(i);
                        },
                        builder: (p) => Container(
                          height: V3.h(40),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration:
                              V3Claude.shell(radius: 14, on: on, pressed: p),
                          child: Row(children: [
                            Text(isolateDigits('${i + 1}'),
                                style: V3.ui(11, FontWeight.w700,
                                    on ? V3.cyan : V3.ink3)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(western(widget.sections[i].title),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: V3.ui(12.5,
                                      on ? FontWeight.w700 : FontWeight.w500,
                                      on ? V3.cyan : V3.ink)),
                            ),
                            if (on)
                              const Icon(Icons.play_arrow_rounded,
                                  size: 16, color: V3.cyan),
                          ]),
                        ),
                      );
                    },
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.sections.length;
    final cur = total == 0 ? null : widget.sections[_i];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(0)),
              child: Column(children: [
                Row(children: [
                  V3Pressable(
                    onTap: () => Navigator.maybePop(context),
                    builder: (p) => Container(
                      width: 36,
                      height: V3.h(36),
                      alignment: Alignment.center,
                      decoration: V3Claude.shell(radius: 18, pressed: p),
                      child: const Icon(Icons.chevron_left_rounded,
                          size: 22, color: V3.ink),
                    ),
                  ),
                  const Spacer(),
                  V3PillHead(title: widget.title, sub: 'جزء ${_i + 1} من $total'),
                  const Spacer(),
                  const SizedBox(width: 36),
                ]),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  V3Claude(
                    text: 'الفهرس',
                    icon: Icons.list_rounded,
                    height: V3.h(34),
                    fontSize: 11.5,
                    onTap: total == 0 ? null : () => _openIndex(context),
                  ),
                  V3Claude(
                    text: 'الخط',
                    icon: Icons.text_fields_rounded,
                    height: V3.h(34),
                    fontSize: 11.5,
                    onTap: () => showV3FontSheet(context),
                  ),
                  V3Claude(
                    text: 'الحجم',
                    icon: Icons.format_size_rounded,
                    height: V3.h(34),
                    fontSize: 11.5,
                    onTap: () => showV3SizeSheet(context),
                  ),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  Flexible(
                    child: Text(cur == null ? '' : western(cur.title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: V3.ui(11.5, FontWeight.w700, V3.cyan)),
                  ),
                  const SizedBox(width: 8),
                  Text(ltr('${_i + 1} / $total'),
                      style: V3.ui(11.5, FontWeight.w700, V3.ink3)),
                  const Spacer(),
                ]),
              ]),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: cur == null
                  ? Center(
                      child: Text('مفيش أجزاء للصلاة دي',
                          style: V3.ui(12.5, FontWeight.w500, V3.ink3)))
                  : SingleChildScrollView(
                      controller: _scroll,
                      padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(0), V3.h(18), V3.h(16)),
                      child: Container(
                        // حشو أفقي 8 زي بلاطة الآية في قارئ الكتاب (مش 12):
                        // النص بيلزق في اليمين زي ما ماركو طلب (١٩/١٢).
                        padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
                        decoration: V3.card(strong: true),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(western(cur.title),
                                  textAlign: TextAlign.right,
                                  style: V3.ui(17, FontWeight.w800, V3.ink)),
                            ),
                            const SizedBox(height: 10),
                            for (final pg in cur.pages) ...[
                              if (pg.$1.trim().isNotEmpty) ...[
                                Text(western(pg.$1),
                                    style: V3.ui(11.5, FontWeight.w700, V3.cyan)),
                                const SizedBox(height: 6),
                              ],
                              for (final p in pg.$2)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Text(
                                    tidyPunct(p),
                                    textDirection: TextDirection.rtl,
                                    textAlign: TextAlign.right,
                                    textWidthBasis: TextWidthBasis.parent,
                                    style: TextStyle(
                                      fontFamily: AppState.verseFontFamily,
                                      fontSize:
                                          (21 * AppState.fontScale.value)
                                              .clamp(13.0, 34.0),
                                      fontWeight: AppState.verseWeight,
                                      // نفس تباعد أسطر قارئ الكتاب.
                                      height: 1.95,
                                      color: V3.ink,
                                    ),
                                  ),
                                ),
                            ],
                            if (cur.repeat > 0)
                              V3KyrieCounter(
                                  total: cur.repeat, lines: const []),
                          ],
                        ),
                      ),
                    ),
            ),
            // السابق / التالي
            Padding(
              padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(0), V3.h(18), V3.h(8)),
              child: Row(children: [
                Expanded(
                  child: V3Claude(
                    text: 'السابق',
                    icon: Icons.chevron_right_rounded,
                    height: V3.h(44),
                    fill: true,
                    onTap: _i == 0 ? null : () => _goTo(_i - 1),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: V3Claude(
                    text: 'التالي',
                    icon: Icons.chevron_left_rounded,
                    height: V3.h(44),
                    fill: true,
                    on: _i < total - 1,
                    onTap: _i >= total - 1 ? null : () => _goTo(_i + 1),
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// مجموعة صلوات: قايمة عناصر، كل عنصر بيفتح أجزاءه بالشكل الجديد.
class V3DocGroupPage extends StatefulWidget {
  final String title;
  final String sub;
  final List<(String, String, Future<List<V3DocSection>> Function())> items;
  final int navActive;
  final ValueChanged<int>? onNav;
  final IconData icon;
  final String cardNote;

  /// أشكال العدد في العنوان: واحد/اثنان/جمع قليل/كثير.
  final (String, String, String, String) unit;

  /// هل نحمّل عدد أجزاء كل صف قبل ما يتفتح؟ (لأسبوع الآلام بنأجّله:
  /// كل يوم ملف كبير لوحده.)
  final bool prefetch;
  const V3DocGroupPage({
    super.key,
    required this.title,
    required this.sub,
    required this.items,
    this.navActive = 4,
    this.onNav,
    this.icon = Icons.water_drop_rounded,
    this.cardNote = 'كل لقان بأجزائه وترتيبه',
    this.unit = ('صلاة واحدة', 'صلاة وصلاة', 'صلوات', 'صلاة'),
    this.prefetch = true,
  });

  @override
  State<V3DocGroupPage> createState() => _V3DocGroupPageState();
}

class _V3DocGroupPageState extends State<V3DocGroupPage> {
  final Map<int, int> _counts = {};

  @override
  void initState() {
    super.initState();
    if (!widget.prefetch) return;
    for (var i = 0; i < widget.items.length; i++) {
      final idx = i;
      widget.items[i].$3().then((s) {
        if (!mounted) return;
        setState(() => _counts[idx] = s.length);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(92)),
                children: [
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded,
                        onTap: () => Navigator.maybePop(context)),
                    const Spacer(),
                    V3PillHead(
                      title: widget.title,
                      sub: arCount(widget.items.length, widget.unit.$1,
                          widget.unit.$2, widget.unit.$3, widget.unit.$4),
                    ),
                    const Spacer(),
                    const SizedBox(width: 36),
                  ]),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    decoration: V3.card(strong: true),
                    child: Row(children: [
                      Container(
                        width: 38,
                        height: V3.h(38),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: V3.cyan.withValues(alpha: 0.12),
                          border:
                              Border.all(color: V3.cyan.withValues(alpha: 0.45)),
                        ),
                        child: Icon(widget.icon,
                            size: 19, color: V3.cyan),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(western(widget.sub),
                                  style: V3.ui(13.5, FontWeight.w700, V3.ink)),
                              const SizedBox(height: 2),
                              Text(western(widget.cardNote),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                            ]),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < widget.items.length; i++) ...[
                    V3Pressable(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => V3DocListPage(
                            title: widget.items[i].$1,
                            sub: widget.items[i].$2,
                            icon: widget.icon,
                            posKey: '${widget.title}_$i',
                            load: widget.items[i].$3,
                          ),
                        ),
                      ),
                      builder: (p) => Container(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                        decoration: V3Claude.row(radius: 16, pressed: p),
                        child: Row(children: [
                          Container(
                            width: 28,
                            height: V3.h(28),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                              color: V3.cyan.withValues(alpha: 0.10),
                              border: Border.all(
                                  color: V3.cyan.withValues(alpha: 0.35)),
                            ),
                            child: Center(
                              child: Text(isolateDigits('${i + 1}'),
                                  style: V3.ui(11, FontWeight.w700, V3.cyan)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(western(widget.items[i].$1),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          V3.ui(13, FontWeight.w700, V3.ink)),
                                  const SizedBox(height: 2),
                                  Text(
                                      _counts[i] == null
                                          ? western(widget.items[i].$2)
                                          : arCount(_counts[i]!,
                                              'جزء واحد', 'جزءان', 'أجزاء', 'جزءًا'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          V3.ui(10, FontWeight.w500, V3.ink3)),
                                ]),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.chevron_right_rounded,
                              size: 18, color: V3.ink3),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
            V3Nav(active: widget.navActive, onPick: widget.onNav),
          ]),
        ),
      ),
    );
  }
}

/// دلل أسبوع الآلام بالشكل الجديد: الأيام العشرة كصفوف، وكل يوم بأجزائه.
/// عدد الأجزاء بيتحمّل لما اليوم يتفتح بس (كل يوم ملف كبير لوحده).
class V3DallalPage extends StatefulWidget {
  const V3DallalPage({super.key, this.onNav, this.navActive = 4});
  final ValueChanged<int>? onNav;
  final int navActive;

  @override
  State<V3DallalPage> createState() => _V3DallalPageState();
}

class _V3DallalPageState extends State<V3DallalPage> {
  List<LiturgyDay>? _days;

  @override
  void initState() {
    super.initState();
    LiturgyContent.days().then((d) {
      if (mounted) setState(() => _days = d);
    });
  }

  static String _subOf(LiturgyDay d) {
    final parts = <String>[
      if (d.pages > 0) arCount(d.pages, 'صفحة', 'صفحتان', 'صفحات', 'صفحة'),
      if (d.paragraphs > 0)
        arCount(d.paragraphs, 'فقرة', 'فقرتان', 'فقرات', 'فقرة'),
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final days = _days;
    if (days == null) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: V3.pageBg,
          body: SafeArea(
            bottom: false,
            child: Column(children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(92)),
                  children: [
                    Row(children: [
                      V3IconBtn(Icons.chevron_left_rounded,
                          onTap: () => Navigator.maybePop(context)),
                      const Spacer(),
                      const V3PillHead(
                          title: 'دلل أسبوع الآلام', sub: 'بيتحمّل…'),
                      const Spacer(),
                      const SizedBox(width: 36),
                    ]),
                    const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                          child: CircularProgressIndicator(
                              color: V3.cyan, strokeWidth: 2)),
                    ),
                  ],
                ),
              ),
              V3Nav(active: widget.navActive, onPick: widget.onNav),
            ]),
          ),
        ),
      );
    }
    return V3DocGroupPage(
      title: 'دلل أسبوع الآلام',
      sub: 'طقس البصخة المقدسة حسب ترتيب الكنيسة القبطية الأرثوذكسية',
      icon: Icons.dark_mode_rounded,
      cardNote: 'البصخة يوم بيوم — كل يوم بيتفتح لوحده',
      unit: ('يوم واحد', 'يومان', 'أيام', 'يومًا'),
      prefetch: false,
      navActive: widget.navActive,
      onNav: widget.onNav,
      items: [
        for (final d in days)
          (
            d.title,
            isolateDigits(western(_subOf(d))),
            () async => docFromLiturgy(await LiturgyContent.sections(d.file)),
          ),
      ],
    );
  }
}
