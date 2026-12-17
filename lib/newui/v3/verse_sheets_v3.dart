import 'package:flutter/material.dart';

import '../../bible.dart';
import '../../commentary.dart';
import '../../highlights.dart' show kHighlightColors;
import '../sheets.dart' show nxShowSettingsSheet;
import 'v3.dart';

/// شيت ألوان التلوين — أربع ألوان من لوحة انجيلفاي + مسح.
Future<void> showV3HighlightSheet(
  BuildContext context, {
  required ValueChanged<String?> onPick,
  String? current,
}) =>
    nxShowSettingsSheet(context, (_) => V3HighlightSheet(onPick: onPick, current: current));

class V3HighlightSheet extends StatelessWidget {
  final ValueChanged<String?> onPick;
  final String? current;
  const V3HighlightSheet({super.key, required this.onPick, this.current});

  /// اسم اللون في التخزين + الاسم العربي اللي بيتعرض.
  static const _names = <(String, String)>[
    ('blue', 'أزرق'),
    ('cyan', 'سماوي'),
    ('violet', 'بنفسجي'),
    ('indigo', 'برتقالي'),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        type: MaterialType.transparency,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          decoration: V3.card(strong: true),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Text('لون الآية', style: V3.ui(14, FontWeight.w800, V3.ink)),
              const Spacer(),
              V3Claude(
                text: 'مسح',
                icon: Icons.format_color_reset_rounded,
                height: 32,
                onTap: () {
                  Navigator.maybePop(context);
                  onPick(null);
                },
              ),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              for (final e in _names) ...[
                V3Pressable(
                  onTap: () {
                    Navigator.maybePop(context);
                    onPick(e.$1);
                  },
                  builder: (p) => Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: kHighlightColors[e.$1],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: current == e.$1 ? Colors.white : Colors.white24,
                        width: current == e.$1 ? 3 : 1,
                      ),
                    ),
                    child: current == e.$1
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 26)
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
              ],
            ]),
          ]),
        ),
        ),
      ),
    );
  }
}

/// شيت التفسير بالشكل الجديد. من غير رقم آية = تفسير الإصحاح كله،
/// ومع رقم آية = تفسير الآية دي بس.
Future<void> showV3CommentarySheet(
  BuildContext context, {
  required int bookIndex,
  required int chapter,
  int? verse,
}) =>
    nxShowSettingsSheet(context,
        (_) => V3CommentarySheet(bookIndex: bookIndex, chapter: chapter, verse: verse));

class V3CommentarySheet extends StatefulWidget {
  final int bookIndex;
  final int chapter;
  final int? verse;
  const V3CommentarySheet({super.key, required this.bookIndex, required this.chapter, this.verse});

  @override
  State<V3CommentarySheet> createState() => _V3CommentarySheetState();
}

/// جزء تفسير جاهز للعرض: مفسّر + نطاق الآيات اللي بيغطيه + فقراته.
class _CommPart {
  final String author;
  final int from;
  final int? to;
  final List<String> paras;
  final String? title;
  const _CommPart(this.author, this.from, this.to, this.paras, this.title);
}

class _V3CommentarySheetState extends State<V3CommentarySheet> {
  List<_CommPart>? _items;
  bool _noBook = false;
  final _scroll = ScrollController();
  final _targetKey = GlobalKey();
  bool _scrolled = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// أرقام الآيات مكتوبة جوّه الفقرة نفسها (زي «… 4 أَقُولُ لَكُمْ …»)،
  /// فبنقسّم الفقرة على الأرقام دي عشان نقدر نلوّن الآية المطلوبة لوحدها
  /// وننزل عليها. الرقم لازم يكون بعد بداية أو مسافة أو نقطة، وبعده كلمة عربية
  /// (عشان «1 - 11.» في العناوين مايتحسبش آية).
  static final _verseNum = RegExp(r'(?<=^|[.،؛:\s])(\d{1,3})(?=\s+[\u0621-\u064A])');

  /// «الآيات (3، 4)» أو «الآية (4)» في أول فقرة: المصدر ساعات بيجمع
  /// أكتر من آية تحت نطاق مكتوب بين قوسين، من غير رقم قبل نص كل آية.
  static final _rangeHead = RegExp(
      r'^\s*(?:الآيات|الآية|آيات|آية)\s*\(\s*(\d+)\s*(?:[-–،,]\s*(\d+))?\s*\)');

  static List<({int? v, int? from, int? to, String text})> _splitVerses(String p) {
    final out = <({int? v, int? from, int? to, String text})>[];
    final ms = _verseNum.allMatches(p).toList();
    if (ms.isEmpty) {
      // مفيش أرقام جوّه النص: لو الفقرة بادئة بنطاق «الآيات (3، 4)» يبقى
      // النطاق ده بيغطي الآيات اللي في الفقرة (زي مزمور ٢٣:٣-٤).
      final r = _rangeHead.firstMatch(p);
      final a = r == null ? null : int.tryParse(r.group(1)!);
      final b = r == null ? null : int.tryParse(r.group(2) ?? r.group(1)!);
      return [(v: null, from: a, to: b, text: p)];
    }
    if (ms.first.start > 0) {
      out.add((v: null, from: null, to: null, text: p.substring(0, ms.first.start).trim()));
    }
    for (var i = 0; i < ms.length; i++) {
      final start = ms[i].start;
      final end = i + 1 < ms.length ? ms[i + 1].start : p.length;
      final num = int.tryParse(ms[i].group(1)!);
      out.add((v: num, from: null, to: null, text: p.substring(start, end).trim()));
    }
    return out.where((x) => x.text.isNotEmpty).toList();
  }

  /// الشيت يفتح على مكان الآية المطلوبة، مش على أول النطاق.
  void _scrollToTarget() {
    if (_scrolled) return;
    final ctx = _targetKey.currentContext;
    if (ctx == null) return;
    _scrolled = true;
    Scrollable.ensureVisible(ctx,
        alignment: 0.05, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  /// عدد آيات الإصحاح الحالي — بيستخدمه fallback النطاق الأقرب.
  int get _verseCount {
    final b = widget.bookIndex;
    final c = widget.chapter;
    if (b < 0 || b >= Bible.books.length) return 0;
    final chs = Bible.books[b].chapters;
    if (c < 1 || c > chs.length) return 0;
    return chs[c - 1].length;
  }

  @override
  void initState() {
    super.initState();
    if (!Commentary.has(widget.bookIndex)) {
      _noBook = true;
      _items = const [];
      return;
    }
    Commentary.chapter(widget.bookIndex, widget.chapter).then((l) {
      if (!mounted) return;
      setState(() => _items = _partsFor(l, widget.verse, _verseCount));
      if (widget.verse != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToTarget());
      }
    });
  }

  /// أجزاء التفسير اللي بتغطي الآية المختارة بس.
  ///
  /// نص النطاق: «الآيات ١-٦» أو «آية ٤». الرقم-شرطة-رقم لازم يكونوا معزولين
  /// LTR كوحدة، وإلا العربي بيقلبهم لـ«٦-١»، والبداية دايمًا الأصغر.
  static String _rangeLabel(int from, int? to) {
    var a = from;
    var b = to ?? from;
    if (b < a) {
      final t = a;
      a = b;
      b = t;
    }
    if (b == a) return 'آية ${isolateDigits('$a')}';
    return 'الآيات ${ltr('${isolateDigits('$a')}-${isolateDigits('$b')}')}';
  }

  /// الملفات بتخزّن التفسير على أجزاء، وكل جزء بيغطي نطاق آيات (مثلًا الآيات
  /// ١-١١). قبل كده كان الفلتر بيقارن بداية الجزء بالآية، فالآية اللي جوّه
  /// الجزء مكانت بتلاقي حاجة، ولما مفيش جزء بيغطيها كان بيرجع للإصحاح كله.
  /// دلوقتي: نطاق الجزء هو اللي بيحدد، ومفيش رجوع للإصحاح.
  static List<_CommPart> _partsFor(
      List<({String a, int v, List<String> p, String? t})> all, int? verse,
      [int versesInChapter = 0]) {
    final authors = <String>[
      for (final a in const ['m', 'f'])
        if (all.any((e) => e.a == a)) a
    ];
    if (verse == null) {
      // من غير آية مختارة: كل التفسير زي ما هو.
      return [
        for (final e in all)
          _CommPart(e.a, e.v, null, e.p, e.t),
      ];
    }
    final out = <_CommPart>[];
    for (final a in authors) {
      final r = commentarySegments(all, a);
      for (final seg in r.segs) {
        final from = seg.from;
        if (from == null || seg.to == null) continue;
        if (verse < from || verse > seg.to!) continue;
        out.add(_CommPart(a, from, seg.to, seg.paras, seg.title));
      }
    }
    if (out.isEmpty) {
      // السفر ده مقسّم بالعناوين مش بالآيات (يهوديت): مفيش نطاق يغطي الآية،
      // فبنعرض الجزء الأقرب بترتيبه نسبةً لموقع الآية في الإصحاح — بدل ما
      // الشيت يطلع فاضي.
      for (final a in authors) {
        final r = commentarySegments(all, a);
        if (r.tied || r.segs.isEmpty) continue;
        final n = r.segs.length;
        final k = versesInChapter <= 1
            ? 0
            : (((verse - 1) * n) ~/ versesInChapter).clamp(0, n - 1);
        final seg = r.segs[k];
        out.add(_CommPart(a, 0, null, seg.paras, seg.title));
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    // العنوان بيقول النطاق الحقيقي اللي بيتعرض، مش بس رقم الآية المختارة.
    final items0 = _items;
    // نطاق واحد نضيف بس: نطاق المفسّر المعروض لما يكون مفسّر واحد.
    // لو فيه أكتر من مفسّر، العنوان بيفضل «الآية ٤» وكل مفسّر بيبان
    // بسطره ونطاقه لوحده — ممنوع نطاقات ملزوقة في العنوان (ماركو ١٧/١٢).
    String? oneRange;
    if (widget.verse != null && items0 != null && items0.length == 1) {
      final e = items0.first;
      // لو النطاق هو نفس الآية بالظبط، العنوان مايكررهاش («الآية 1 — آية 1»).
      final same = e.from == widget.verse && (e.to == null || e.to == e.from);
      oneRange = (e.from > 0 && !same) ? _rangeLabel(e.from, e.to) : null;
    }
    final name = widget.verse == null
        ? 'الإصحاح ${isolateDigits('${widget.chapter}')}'
        : 'الآية ${isolateDigits('${widget.verse}')}${oneRange == null ? '' : ' — $oneRange'}';
    final items = _items;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        type: MaterialType.transparency,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          decoration: V3.card(strong: true),
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.72),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Text('التفسير · $name', style: V3.ui(14, FontWeight.w800, V3.ink)),
              const Spacer(),
              V3ClaudeRound(Icons.close_rounded, size: 32, onTap: () => Navigator.maybePop(context)),
            ]),
            const SizedBox(height: 12),
            if (items == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  _noBook
                      ? 'مفيش تفسير للسفر ده'
                      : (widget.verse == null
                          ? 'مفيش تفسير للإصحاح ده'
                          : 'مفيش تفسير للآية ${isolateDigits('${widget.verse}')} عند المفسّرين'),
                  style: V3.ui(12.5, FontWeight.w500, V3.ink2),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  controller: _scroll,
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: items.length,
                  // فاصل رفيع بين أجزاء المفسّرين — بدون أسماء ولا ترقيم.
                  separatorBuilder: (_, __) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Container(height: 1, color: V3.ink3.withValues(alpha: 0.18)),
                  ),
                  itemBuilder: (_, i) {
                    final e = items[i];
                    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      // مفيش سطر إسناد ولا اسم مصدر (قرار ماركو ١٧/١٢):
                      // النص لوحده، والنطاق بس للتمييز بين الأجزاء.
                      if (e.from > 0 &&
                          !(items.length == 1 && _rangeLabel(e.from, e.to) == oneRange))
                        Text(_rangeLabel(e.from, e.to),
                            style: V3.ui(10.5, FontWeight.w700, V3.cyan)),
                      if (e.title != null) ...[
                        const SizedBox(height: 4),
                        Text(e.title!, style: V3.ui(13, FontWeight.w700, V3.ink)),
                      ],
                      const SizedBox(height: 6),
                      for (final p in e.paras)
                        for (final chunk in _splitVerses(p))
                          Builder(builder: (_) {
                            // الجزء اللي بيشرح الآية المختارة بيتلوّن، والشيت بيفتح عليه.
                            // الآية المطلوبة: إما رقم قبل النص، أو جوّه نطاق
                            // مكتوب في أول الفقرة «الآيات (3، 4)».
                            final hit = widget.verse != null &&
                                (chunk.v == widget.verse ||
                                    (chunk.from != null &&
                                        chunk.to != null &&
                                        widget.verse! >= chunk.from! &&
                                        widget.verse! <= chunk.to!));
                            final firstHit = hit && _targetKey.currentContext == null;
                            Widget row = Container(
                              padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
                              decoration: hit
                                  ? BoxDecoration(
                                      color: V3.cyan.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border(
                                          right: BorderSide(color: V3.cyan, width: 3)),
                                    )
                                  : null,
                              child: Text(chunk.text,
                                  textDirection: TextDirection.rtl,
                                  style: V3.ui(12.5,
                                          hit ? FontWeight.w700 : FontWeight.w400, V3.ink)
                                      .copyWith(height: 1.7)),
                            );
                            if (firstHit) {
                              row = KeyedSubtree(key: _targetKey, child: row);
                            }
                            return Padding(
                                padding: const EdgeInsets.only(bottom: 6), child: row);
                          }),
                    ]);
                  },
                ),
              ),
          ]),
        ),
        ),
      ),
    );
  }
}
