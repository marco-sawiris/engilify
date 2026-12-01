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
                    return Center(child: Text('التفسير قيد التوثيق', style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 15)));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final it = items[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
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
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(p, style: TextStyle(color: fg, fontSize: 16, height: 1.9)),
                            ),
                          Divider(color: Colors.white.withValues(alpha: 0.12), height: 18),
                          Text(kCommentaryAuthors[it.a] ?? '', style: TextStyle(color: fg.withValues(alpha: 0.85), fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(kCommentarySource, style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 11.5)),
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
