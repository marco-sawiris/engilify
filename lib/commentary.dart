import 'dart:convert';
import 'dart:io' show gzip;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'bible.dart';
import 'reading_plan.dart' show arNum;
import 'widgets.dart';

/// تفسير الإنجيل للقمص تادرس يعقوب ملطي، من موقع الأنبا تكلا هيمانوت.
/// المصدر موثق بموافقة مارك على مسؤوليته الشخصية (تفسير فقط).
const kCommentaryAuthors = {'m': 'تفسير القمص تادرس يعقوب ملطي', 'f': 'تفسير القمص أنطونيوس فكري'};
const kCommentarySource = 'المصدر: موقع الأنبا تكلا هيمانوت (St-Takla.org)';

Future<Map<String, dynamic>?> _loadCommentaryAsset(String path) async {
  try {
    final data = await rootBundle.load('$path.gz');
    return jsonDecode(utf8.decode(gzip.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes))))
        as Map<String, dynamic>;
  } catch (_) {
    return jsonDecode(await rootBundle.loadString(path)) as Map<String, dynamic>;
  }
}

class Commentary {
  static const int matthewIndex = 39;
  static const int markIndex = 40;
  static const int lukeIndex = 41;
  static const int johnIndex = 42;

  /// الملفات المخزّنة محليًا لكل سفر، بالترتيب اللي بيتعرض بيه: ملطي الأول وبعده فكري.
  /// الملفات دي مش في المستودع العام. مرقس بيبدأ بملفه القديم زي ما هو.
  static const Map<int, List<String>> _assets = {
    matthewIndex: [
      'assets/local_content/commentary_matt_malaty.json',
      'assets/local_content/commentary_matt_fekry.json',
    ],
    markIndex: [
      'assets/mark_commentary.json',
      'assets/local_content/commentary_mark_fekry.json',
    ],
    lukeIndex: [
      'assets/local_content/commentary_luke_malaty.json',
      'assets/local_content/commentary_luke_fekry.json',
    ],
    johnIndex: [
      'assets/local_content/commentary_john_malaty.json',
      'assets/local_content/commentary_john_fekry.json',
    ],
    0: [
      'assets/local_content/commentary_genesis_malaty.json',
      'assets/local_content/commentary_genesis_fekry.json',
    ],
    1: [
      'assets/local_content/commentary_exodus_malaty.json',
      'assets/local_content/commentary_exodus_fekry.json',
    ],
    2: [
      'assets/local_content/commentary_leviticus_malaty.json',
      'assets/local_content/commentary_leviticus_fekry.json',
    ],
    3: [
      'assets/local_content/commentary_numbers_malaty.json',
      'assets/local_content/commentary_numbers_fekry.json',
    ],
    4: [
      'assets/local_content/commentary_deuteronomy_malaty.json',
      'assets/local_content/commentary_deuteronomy_fekry.json',
    ],
    5: [
      'assets/local_content/commentary_joshua_malaty.json',
      'assets/local_content/commentary_joshua_fekry.json',
    ],
    6: [
      'assets/local_content/commentary_judges_malaty.json',
      'assets/local_content/commentary_judges_fekry.json',
    ],
    7: [
      'assets/local_content/commentary_ruth_malaty.json',
      'assets/local_content/commentary_ruth_fekry.json',
    ],
    8: [
      'assets/local_content/commentary_1samuel_malaty.json',
      'assets/local_content/commentary_1samuel_fekry.json',
    ],
    9: [
      'assets/local_content/commentary_2samuel_malaty.json',
      'assets/local_content/commentary_2samuel_fekry.json',
    ],
    10: [
      'assets/local_content/commentary_1kings_malaty.json',
      'assets/local_content/commentary_1kings_fekry.json',
    ],
    11: [
      'assets/local_content/commentary_2kings_malaty.json',
      'assets/local_content/commentary_2kings_fekry.json',
    ],
    12: [
      'assets/local_content/commentary_1chronicles_malaty.json',
      'assets/local_content/commentary_1chronicles_fekry.json',
    ],
    13: [
      'assets/local_content/commentary_2chronicles_malaty.json',
      'assets/local_content/commentary_2chronicles_fekry.json',
    ],
    14: [
      'assets/local_content/commentary_ezra_fekry.json',
    ],
    15: [
      'assets/local_content/commentary_nehemiah_fekry.json',
    ],
    16: [
      'assets/local_content/commentary_esther_fekry.json',
    ],
    17: [
      'assets/local_content/commentary_job_malaty.json',
      'assets/local_content/commentary_job_fekry.json',
    ],
    18: [
      'assets/local_content/commentary_psalms_malaty.json',
      'assets/local_content/commentary_psalms_fekry.json',
    ],
    19: [
      'assets/local_content/commentary_proverbs_malaty.json',
    ],
    20: [
      'assets/local_content/commentary_ecclesiastes_malaty.json',
      'assets/local_content/commentary_ecclesiastes_fekry.json',
    ],
    21: [
      'assets/local_content/commentary_songofsolomon_malaty.json',
      'assets/local_content/commentary_songofsolomon_fekry.json',
    ],
    22: [
      'assets/local_content/commentary_isaiah_malaty.json',
      'assets/local_content/commentary_isaiah_fekry.json',
    ],
    23: [
      'assets/local_content/commentary_jeremiah_malaty.json',
      'assets/local_content/commentary_jeremiah_fekry.json',
    ],
    24: [
      'assets/local_content/commentary_lamentations_fekry.json',
    ],
    25: [
      'assets/local_content/commentary_ezekiel_malaty.json',
      'assets/local_content/commentary_ezekiel_fekry.json',
    ],
    26: [
      'assets/local_content/commentary_daniel_malaty.json',
      'assets/local_content/commentary_daniel_fekry.json',
    ],
    27: [
      'assets/local_content/commentary_hosea_malaty.json',
      'assets/local_content/commentary_hosea_fekry.json',
    ],
    28: [
      'assets/local_content/commentary_joel_malaty.json',
    ],
    29: [
      'assets/local_content/commentary_amos_malaty.json',
    ],
    30: [
      'assets/local_content/commentary_obadiah_malaty.json',
      'assets/local_content/commentary_obadiah_fekry.json',
    ],
    31: [
      'assets/local_content/commentary_jonah_malaty.json',
      'assets/local_content/commentary_jonah_fekry.json',
    ],
    32: [
      'assets/local_content/commentary_micah_fekry.json',
    ],
    33: [
      'assets/local_content/commentary_nahum_malaty.json',
    ],
    34: [
      'assets/local_content/commentary_habakkuk_malaty.json',
    ],
    36: [
      'assets/local_content/commentary_haggai_malaty.json',
      'assets/local_content/commentary_haggai_fekry.json',
    ],
    37: [
      'assets/local_content/commentary_zechariah_malaty.json',
      'assets/local_content/commentary_zechariah_fekry.json',
    ],
    38: [
      'assets/local_content/commentary_malachi_fekry.json',
    ],
    43: [
      'assets/local_content/commentary_acts_malaty.json',
      'assets/local_content/commentary_acts_fekry.json',
    ],
    44: [
      'assets/local_content/commentary_romans_malaty.json',
      'assets/local_content/commentary_romans_fekry.json',
    ],
    45: [
      'assets/local_content/commentary_1corinthians_fekry.json',
    ],
    46: [
      'assets/local_content/commentary_2corinthians_fekry.json',
    ],
    47: [
      'assets/local_content/commentary_galatians_fekry.json',
    ],
    48: [
      'assets/local_content/commentary_ephesians_malaty.json',
      'assets/local_content/commentary_ephesians_fekry.json',
    ],
    49: [
      'assets/local_content/commentary_philippians_malaty.json',
    ],
    50: [
      'assets/local_content/commentary_colossians_malaty.json',
      'assets/local_content/commentary_colossians_fekry.json',
    ],
    52: [
      'assets/local_content/commentary_2thessalonians_malaty.json',
    ],
    53: [
      'assets/local_content/commentary_1timothy_malaty.json',
      'assets/local_content/commentary_1timothy_fekry.json',
    ],
    54: [
      'assets/local_content/commentary_2timothy_malaty.json',
      'assets/local_content/commentary_2timothy_fekry.json',
    ],
    55: [
      'assets/local_content/commentary_titus_fekry.json',
    ],
    56: [
      'assets/local_content/commentary_philemon_malaty.json',
      'assets/local_content/commentary_philemon_fekry.json',
    ],
    57: [
      'assets/local_content/commentary_hebrews_malaty.json',
      'assets/local_content/commentary_hebrews_fekry.json',
    ],
    58: [
      'assets/local_content/commentary_james_fekry.json',
    ],
    59: [
      'assets/local_content/commentary_1peter_fekry.json',
    ],
    61: [
      'assets/local_content/commentary_1john_malaty.json',
      'assets/local_content/commentary_1john_fekry.json',
    ],
    62: [
      'assets/local_content/commentary_2john_malaty.json',
    ],
    63: [
      'assets/local_content/commentary_3john_malaty.json',
    ],
    64: [
      'assets/local_content/commentary_jude_malaty.json',
    ],
    65: [
      'assets/local_content/commentary_revelation_malaty.json',
      'assets/local_content/commentary_revelation_fekry.json',
    ],
    66: [
      'assets/local_content/commentary_tobit_fekry.json',
    ],
    68: [
      'assets/local_content/commentary_wisdomofsolomon_malaty.json',
    ],
    70: [
      'assets/local_content/commentary_baruch_fekry.json',
    ],
    71: [
      'assets/local_content/commentary_1maccabees_fekry.json',
    ],
    72: [
      'assets/local_content/commentary_2maccabees_fekry.json',
    ],
  };

  static bool has(int bookIndex) => _assets.containsKey(bookIndex);

  static Future<List<({String a, int v, List<String> p, String? t})>> chapter(int bookIndex, int ch) async {
    final paths = _assets[bookIndex];
    if (paths == null) return [];
    final out = <({String a, int v, List<String> p, String? t})>[];
    for (final path in paths) {
      Map<String, dynamic>? root;
      try {
        root = await _loadCommentaryAsset(path);
      } catch (_) {
        continue;
      }
      if (root == null) continue;
      // ملف مرقس القديم: {chapter: [...]} — ملفات المصدر الجديدة: {chapters: {chapter: [...]}}
      final map = (root['chapters'] as Map<String, dynamic>?) ?? root;
      final l = (map['$ch'] as List?) ?? [];
      for (final e in l) {
        final m = e as Map<String, dynamic>;
        out.add((
          a: m['a'] as String,
          v: (m['v'] as num).toInt(),
          p: (m['p'] as List).cast<String>(),
          t: m['t'] as String?,
        ));
      }
    }
    return out;
  }
}

class CommentaryScreen extends StatelessWidget {
  final int bookIndex;
  final int chapter;
  const CommentaryScreen({super.key, required this.bookIndex, required this.chapter});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    final name = Bible.books[bookIndex].name;
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(children: [
            TopBar(title: 'التفسير · $name ${arNum(chapter)}', color: fg),
            Expanded(
              child: FutureBuilder<List<({String a, int v, List<String> p, String? t})>>(
                future: Commentary.chapter(bookIndex, chapter),
                builder: (context, snap) {
                  final items = snap.data;
                  if (items == null) return const Center(child: CircularProgressIndicator());
                  if (items.isEmpty) {
                    return Center(child: Text('مفيش تفسير للفصل ده', style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 15)));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final it = items[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: Colors.white.withValues(alpha: 0.06),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(
                              (it.t != null && it.t!.isNotEmpty)
                                  ? it.t!
                                  : (it.v > 0 ? 'من الآية ${arNum(it.v)}' : 'تفسير'),
                              style: const TextStyle(color: cyan, fontWeight: FontWeight.w700, fontSize: 13.5)),
                          const SizedBox(height: 8),
                          for (final p in it.p)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(p, style: TextStyle(color: fg, fontSize: 16, height: 1.9)),
                            ),
                          Divider(color: Colors.white.withValues(alpha: 0.12), height: 18),
                          Text(kCommentaryAuthors[it.a] ?? '', style: TextStyle(color: fg.withValues(alpha: 0.85), fontSize: 12, fontWeight: FontWeight.w600)),
                        ]),
                      );
                    },
                  );
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// جزء من التفسير مربوط (أو لا) بنطاق آيات.
class CommentarySegment {
  final int? from;
  final int? to;
  final String? title;
  final List<String> paras = [];
  CommentarySegment(this.from, this.to, this.title);
}

final _verseMarker = RegExp(r'^\s*(?:الآيات|الآية|آيات|آية)\s*\(\s*(\d+)\s*(?:[-–،,]\s*(\d+))?\s*\)');
final _verseNumLead = RegExp(r'^\s*(\d{1,3})\s+[\u0600-\u06FF]');

/// يقسّم تفسير مفسّر واحد لأجزاء بنطاقات آيات. فكري بيحط "آية (n)" في أول كل جزء،
/// وملطي أحيانا بيبدأ الفقرة برقم الآية. لو مفيش علامات، الجزء بيفضل من غير نطاق.
({List<CommentarySegment> segs, bool tied}) commentarySegments(
    List<({String a, int v, List<String> p, String? t})> all, String author) {
  final segs = <CommentarySegment>[];
  CommentarySegment? cur;
  for (final it in all.where((e) => e.a == author)) {
    if (it.v > 0) {
      cur = CommentarySegment(it.v, null, it.t);
      segs.add(cur);
    } else if (it.t != null && it.t!.isNotEmpty) {
      cur = CommentarySegment(null, null, it.t);
      segs.add(cur);
    } else if (cur == null) {
      cur = CommentarySegment(null, null, null);
      segs.add(cur);
    }
    for (final para in it.p) {
      final m = _verseMarker.firstMatch(para);
      final n = m == null ? _verseNumLead.firstMatch(para) : null;
      if (m != null || n != null) {
        final f = int.parse((m ?? n)!.group(1)!);
        final t = m != null && m.group(2) != null ? int.parse(m.group(2)!) : f;
        cur = CommentarySegment(f, t, it.t);
        segs.add(cur);
      }
      cur!.paras.add(para);
    }
  }
  segs.removeWhere((x) => x.paras.isEmpty);
  // نهاية كل جزء: لحد بداية الجزء اللي بعده (أو نهاية الآية المكتوبة لو أكبر).
  final out = <CommentarySegment>[];
  for (var i = 0; i < segs.length; i++) {
    final x = segs[i];
    if (x.from == null) {
      out.add(x);
      continue;
    }
    int? nextFrom;
    for (var j = i + 1; j < segs.length; j++) {
      if (segs[j].from != null) {
        nextFrom = segs[j].from;
        break;
      }
    }
    var end = x.to ?? x.from!;
    if (nextFrom != null && nextFrom - 1 > end) end = nextFrom - 1;
    if (nextFrom == null && x.to == null) end = 100000;
    final y = CommentarySegment(x.from, end, x.title)..paras.addAll(x.paras);
    out.add(y);
  }
  return (segs: out, tied: out.any((x) => x.from != null));
}

void showCommentarySheet(BuildContext context, {required int bookIndex, required int chapter, required List<int> verses}) {
  final sel = verses.toSet();
  final name = Bible.books[bookIndex].name;
  final range = verses.length == 1 ? arNum(verses.first) : '${arNum(verses.first)}-${arNum(verses.last)}';
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (ctx) => GlassSheet(
      child: SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.78,
        child: FutureBuilder<List<({String a, int v, List<String> p, String? t})>>(
          future: Commentary.chapter(bookIndex, chapter),
          builder: (context, snap) {
            final all = snap.data;
            if (all == null) return const Center(child: CircularProgressIndicator());
            final authors = <String>[
              for (final a in const ['m', 'f'])
                if (all.any((e) => e.a == a)) a
            ];
            if (authors.isEmpty) {
              return const Center(child: Text('مفيش تفسير للفصل ده', style: TextStyle(color: Colors.white70, fontSize: 15)));
            }
            return DefaultTabController(
              length: authors.length,
              child: Column(children: [
                const SizedBox(height: 10),
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text('تفسير $name ${arNum(chapter)}:$range',
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                  ),
                ),
                TabBar(
                  indicatorColor: cyan,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white60,
                  dividerColor: Colors.white12,
                  labelStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 12.5),
                  tabs: [
                    for (final a in authors)
                      Tab(height: 58, child: Text(a == 'm' ? 'حسب القمص تادرس يعقوب ملطي' : 'حسب القمص أنطونيوس فكري', textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(height: 1.35))),
                  ],
                ),
                Expanded(
                  child: TabBarView(children: [
                    for (final a in authors)
                      Builder(builder: (context) {
                        final r = commentarySegments(all, a);
                        final allSegs = r.segs;
                        var shown = r.tied
                            ? allSegs.where((x) => x.from != null && sel.any((v) => v >= x.from! && v <= x.to!)).toList()
                            : allSegs;
                        // التفسير موجود للفصل ومقسّم على آيات، بس مفيش جزء بيغطي
                        // الآيات المختارة: نعرض تفسير الإصحاح كله بدل رسالة فاضية.
                        final fellBack = shown.isEmpty && allSegs.isNotEmpty;
                        if (fellBack) shown = allSegs;
                        if (shown.isEmpty) {
                          return const Center(
                              child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text('مفيش تفسير مرتبط بالآيات دي عند هذا المفسّر. جرّب المفسّر التاني.',
                                textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 14.5, height: 1.8)),
                          ));
                        }
                        return ListView(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          children: [
                            if (!r.tied && !fellBack)
                              const Padding(
                                padding: EdgeInsets.only(bottom: 12),
                                child: Text('تفسير هذا المفسّر لهذا الإصحاح غير مقسّم على الآيات، فده تفسير الإصحاح كله.',
                                    style: TextStyle(color: Colors.white60, fontSize: 12.5, height: 1.7)),
                              ),
                            if (fellBack)
                              const Padding(
                                padding: EdgeInsets.only(bottom: 12),
                                child: Text('مفيش جزء مخصص للآيات دي عند هذا المفسّر، فده تفسير الإصحاح كله.',
                                    style: TextStyle(color: Colors.white60, fontSize: 12.5, height: 1.7)),
                              ),
                            for (final it in shown) ...[
                              if (it.title != null && it.title!.isNotEmpty)
                                Text(it.title!, style: const TextStyle(color: cyan, fontWeight: FontWeight.w700, fontSize: 13.5)),
                              if (it.title != null && it.title!.isNotEmpty) const SizedBox(height: 6),
                              for (final p in it.paras)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Text(p, style: const TextStyle(color: Colors.white, fontSize: 15.5, height: 1.9)),
                                ),
                              const SizedBox(height: 6),
                            ],
                            Text(kCommentaryAuthors[a] ?? '',
                                style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        );
                      }),
                  ]),
                ),
              ]),
            );
          },
        ),
      ),
    ),
  );
}
