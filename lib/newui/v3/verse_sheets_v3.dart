import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../bible.dart';
import '../../verse_card.dart' show VerseCard;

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
          child: V3GlassBox(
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
                height: V3.h(32),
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
                  glass: false,
                  onTap: () {
                    Navigator.maybePop(context);
                    onPick(e.$1);
                  },
                  builder: (p) => Container(
                    width: 56,
                    height: V3.h(56),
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
        (_) => V3CommentarySheet(bookIndex: bookIndex, chapter: chapter, verse: verse),
        // تعتيم أغمق ورا شيت التفسير عشان نص التفسير يبقى مقروء (ماركو ٢٤/١٢).
        barrierAlpha: 0.95);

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

  /// المقطع كامل — بيتعرض لما المستخدم يطلب «عرض المقطع كامل».
  final List<String>? full;

  /// نطاق المقطع الكامل (للعنوان بتاع سطر «عرض المقطع كامل»).
  final int? fullFrom;
  final int? fullTo;

  /// المقطع مش متقسّم على أرقام آيات، فبنعرضه كله ونقول كده.
  final bool unsplit;
  const _CommPart(this.author, this.from, this.to, this.paras, this.title,
      {this.full, this.fullFrom, this.fullTo, this.unsplit = false});
}

class _V3CommentarySheetState extends State<V3CommentarySheet> {
  List<_CommPart>? _items;
  /// المفسّر المعروض: 'all' أو 'm' (تادرس) أو 'f' (أنطونيوس).
  String _who = 'all';
  bool _noBook = false;
  final _scroll = ScrollController();

  /// أجزاء اتفتحت بالكامل («عرض المقطع كامل»).
  final Set<int> _expanded = {};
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
  /// علامات أرقام الآيات جوّه نص التفسير: «١.» أو «2)» أو «في آية (4)»
  /// أو «الآيات (1-6)». بترجع (من، إلى) أو null.
  static (int, int)? _markerAt(String p) {
    final t = p.trimLeft();
    // «4.» أو «4)» أو «4- » — التلاتة مستخدمين في الملفات.
    var m = RegExp(r'^(\d{1,3})\s*[\.\)]\s').firstMatch(t) ??
        RegExp(r'^(\d{1,3})\s*[-–]\s+').firstMatch(t);
    if (m != null) {
      final v = int.parse(m.group(1)!);
      return (v, v);
    }
    m = RegExp(r'^(?:في\s+)?الآيات\s*\(\s*(\d{1,3})\s*[-–]\s*(\d{1,3})\s*\)')
        .firstMatch(t);
    if (m != null) {
      final a = int.parse(m.group(1)!);
      final b = int.parse(m.group(2)!);
      return a <= b ? (a, b) : (b, a);
    }
    m = RegExp(r'^(?:في\s+)?(?:آية|الآية)\s*\(?\s*(\d{1,3})\s*\)?')
        .firstMatch(t);
    if (m != null) {
      final v = int.parse(m.group(1)!);
      return (v, v);
    }
    return null;
  }

  /// تقسيم فقرات المقطع على أرقام الآيات.
  ///
  /// الرقم ممكن يكون في أول الفقرة («٤ لِكَيْ يَتِمَّ…»)، أو جوّه فقرة واحدة
  /// فيها كل الآيات («الآيات (1-6): "١ أما يسوع… ٢ ثم حضر…"»). الاتنين
  /// بيتقسّموا، والفقرات اللي مالهاش رقم (شرح) بتتبع الآية اللي قبلها.
  /// بترجع null لو المقطع مش متقسّم خالص.
  static Map<int, List<String>>? _splitByMarkers(List<String> paras) {
    final out = <int, List<String>>{};
    int? cur;
    var any = false;
    for (final p in paras) {
      final chunks = _splitVerses(p);
      final numbered = [for (final c in chunks) if (c.v != null) c];
      if (numbered.isNotEmpty) {
        any = true;
        for (final c in numbered) {
          final v = c.v!;
          out.putIfAbsent(v, () => <String>[]).add(c.text);
          cur = v;
        }
        for (final c in chunks) {
          if (c.v == null && cur != null && c.text.trim().isNotEmpty) {
            out[cur]!.add(c.text);
          }
        }
        continue;
      }
      final mk = _markerAt(p);
      if (mk != null && mk.$1 == mk.$2) {
        any = true;
        cur = mk.$1;
        out.putIfAbsent(cur, () => <String>[]).add(p);
        continue;
      }
      if (cur != null) out[cur]!.add(p);
    }
    if (!any || out.isEmpty) return null;
    return out;
  }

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
      // ١) لو الملف فيه جزء مخصّص للآية نفسها (v == رقم الآية) — ده تفسير
      //    الآية بالحرف، ومفيش داعي لأي تقسيم.
      final exact = [
        for (final e in all)
          if (e.a == a && e.v == verse) e
      ];
      if (exact.isNotEmpty) {
        out.add(_CommPart(a, verse, verse,
            [for (final e in exact) ...e.p], exact.first.t));
        continue;
      }
      final r = commentarySegments(all, a);
      // لو أكتر من مقطع بيغطي الآية، بناخد الأضيق (كان بيطلع مقطعين مع بعض).
      final covering = <CommentarySegment>[
        for (final seg in r.segs)
          if (seg.from != null && seg.to != null && verse >= seg.from! && verse <= seg.to!)
            seg
      ]..sort((x, y) => (x.to! - x.from!).compareTo(y.to! - y.from!));
      for (final seg in covering.take(1)) {
        final from = seg.from!;
        final to = seg.to!;
        // الافتراضي: تفسير الآية بس. لو المقطع متقسّم بأرقام آيات بنعرض
        // فقرة الآية المطلوبة، والمقطع الكامل يبقى متاح بسطر تحتها.
        final split = _splitByMarkers(seg.paras);
        final mine = split?[verse];
        if (mine != null && mine.isNotEmpty) {
          out.add(_CommPart(a, verse, verse, mine, seg.title,
              full: seg.paras, fullFrom: from, fullTo: to));
        } else {
          out.add(_CommPart(a, from, to, seg.paras, seg.title,
              unsplit: true));
        }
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
    final itemsAll = _items;
    final items = itemsAll == null
        ? null
        : [
            for (final e in itemsAll)
              if (_who == 'all' || e.author == _who) e
          ];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        type: MaterialType.transparency,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          // تعبئة غامقة للبانل نفسه (ماركو ٢٤/١٢): النص اللي وراه ما يبانش
          // جوه الشيت خالص، مع نفس الحرف والحدود والزوايا — الحرف والحدود
          // زي ما هي، الغمقان في التعبئة بس.
          decoration: V3.card(strong: true)
              .copyWith(color: V3.sheet),
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.72),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Text('التفسير · $name', style: V3.ui(14, FontWeight.w800, V3.ink)),
              const Spacer(),
              V3ClaudeRound(Icons.close_rounded, size: 32, onTap: () => Navigator.maybePop(context)),
            ]),
            // اختيار المفسّر بالاسم (ماركو ١٩/١٢): تادرس ولا أنطونيوس ولا الاتنين.
            if (itemsAll != null && itemsAll.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(children: [
                for (final w in const ['all', 'm', 'f']) ...[
                  V3Pressable(
                    onTap: () => setState(() => _who = w),
                    builder: (p) => V3ClaudeChip(
                      w == 'all'
                          ? 'الاتنين'
                          : (w == 'm' ? 'تادرس يعقوب' : 'أنطونيوس فكري'),
                      on: _who == w,
                    ),
                  ),
                  if (w != 'f') const SizedBox(width: 7),
                ],
              ]),
            ],
            const SizedBox(height: 12),
            if (items == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: SizedBox(
                  width: 22,
                  height: V3.h(22),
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
                      // اسم المفسّر لما الاتنين معروضين — الشيت مكانش بيقول
                      // مين صاحب التفسير (ماركو ١٩/١٢).
                      if (_who == 'all' && items.length > 1)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                              e.author == 'm' ? 'تادرس يعقوب ملطي' : 'أنطونيوس فكري',
                              style: V3.ui(11, FontWeight.w800, V3.ink)),
                        ),
                      if (e.from > 0 &&
                          !(items.length == 1 && _rangeLabel(e.from, e.to) == oneRange))
                        Text(_rangeLabel(e.from, e.to),
                            style: V3.ui(10.5, FontWeight.w700, V3.cyan)),
                      if (e.title != null) ...[
                        const SizedBox(height: 4),
                        Text(e.title!, style: V3.ui(13, FontWeight.w700, V3.ink)),
                      ],
                      const SizedBox(height: 6),
                      // مفيش أي نص بيتفتح لوحده: المقطع غير المقسّم يفضل مقفول
                      // لحد ما المستخدم يدوس.
                      for (final p in (_expanded.contains(i) && e.full != null
                          ? e.full!
                          : e.paras))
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
                      // سياق إضافي عند الطلب: المقطع كامل، أو تنبيه إن المقطع
                      // مش متقسّم على الآيات.
                      if (e.full != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: V3Pressable(
                            glass: false,
                            onTap: () => setState(() {
                              if (!_expanded.remove(i)) _expanded.add(i);
                            }),
                            builder: (pressed) => V3GlassBox(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              decoration: V3Claude.shell(
                                  radius: 8, on: _expanded.contains(i), pressed: pressed),
                              child: Text(
                                  _expanded.contains(i)
                                      ? 'اقصر على تفسير الآية'
                                      : 'عرض المقطع كامل (${_rangeLabel(e.fullFrom ?? e.from, e.fullTo ?? e.to)})',
                                  style: V3.ui(10.5, FontWeight.w700,
                                      _expanded.contains(i) ? V3.cyan : V3.ink2)),
                            ),
                          ),
                        )
                      else if (e.unsplit && e.from > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                              'التفسير غير مقسّم على الآيات (${_rangeLabel(e.from, e.to)})',
                              style: V3.ui(10, FontWeight.w500, V3.ink3)),
                        ),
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


/// مشاركة آية من القارئ بالشكل الجديد: معاينة كارت الآية + زرار مشاركة
/// كصورة وزرار نسخ النص. (كان في الشاشة القديمة واتشال في v3.)
Future<void> showV3VerseShareSheet(
  BuildContext context, {
  required int bookIndex,
  required int chapter,
  required int verse,
}) async {
  final book = Bible.books[bookIndex];
  final text = book.chapters[chapter - 1][verse - 1];
  final boundary = GlobalKey();
  await showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: V3.barrier,
    isScrollControlled: true,
    builder: (ctx) => Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF07080A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: V3.veil(0.22)),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Text('مشاركة الآية', style: V3.ui(14, FontWeight.w700, V3.ink)),
            const Spacer(),
            Text('${book.name} $chapter:$verse',
                style: V3.ui(11, FontWeight.w500, V3.ink3)),
          ]),
          const SizedBox(height: 12),
          RepaintBoundary(
            key: boundary,
            child: VerseCard(
                bookName: book.name,
                chapter: chapter,
                verse: verse,
                text: text),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: V3ClaudeButton('مشاركة كصورة',
                  em: 12,
                  onTap: () async {
                    final path = await _capturePng(boundary);
                    if (path == null) return;
                    await SharePlus.instance.share(ShareParams(
                      files: [XFile(path, mimeType: 'image/png')],
                      text:
                          '$text — ${book.name} $chapter:$verse',
                    ));
                  }),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: V3ClaudeButton('نسخ النص',
                  em: 12,
                  onTap: () {
                    Clipboard.setData(ClipboardData(
                        text:
                            '$text — ${book.name} $chapter:$verse'));
                    Navigator.maybePop(ctx);
                  }),
            ),
          ]),
        ]),
      ),
    ),
  );
}

Future<String?> _capturePng(GlobalKey key) async {
  final ctx = key.currentContext;
  if (ctx == null) return null;
  final boundary = ctx.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) return null;
  final image = await boundary.toImage(pixelRatio: 3);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  if (bytes == null) return null;
  final dir = await getTemporaryDirectory();
  final file = File(
      '${dir.path}/engilify-verse-${DateTime.now().millisecondsSinceEpoch}.png');
  await file.writeAsBytes(bytes.buffer.asUint8List());
  return file.path;
}
