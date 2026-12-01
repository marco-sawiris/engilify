import 'dart:convert';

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

class Commentary {
  static const int matthewIndex = 39;
  static const int markIndex = 40;

  /// الملفات المخزّنة محليًا لكل سفر. الملفات دي مش في المستودع العام.
  static const Map<int, String> _assets = {
    matthewIndex: 'assets/local_content/commentary_matt_malaty.json',
    markIndex: 'assets/mark_commentary.json',
  };

  static bool has(int bookIndex) => _assets.containsKey(bookIndex);

  static Future<List<({String a, int v, List<String> p})>> chapter(int bookIndex, int ch) async {
    final path = _assets[bookIndex];
    if (path == null) return [];
    Map<String, dynamic>? root;
    try {
      root = jsonDecode(await rootBundle.loadString(path)) as Map<String, dynamic>;
    } catch (_) {
      return [];
    }
    // ملف مرقس القديم: {chapter: [...]} — ملفات المصدر الجديدة: {chapters: {chapter: [...]}}
    final map = (root['chapters'] as Map<String, dynamic>?) ?? root;
    final l = (map['$ch'] as List?) ?? [];
    return l.map((e) {
      final m = e as Map<String, dynamic>;
      return (a: m['a'] as String, v: m['v'] as int, p: (m['p'] as List).cast<String>());
    }).toList();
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
              child: FutureBuilder<List<({String a, int v, List<String> p})>>(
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
                          Text(i == 0 && it.v == 1 && it.a == 'm' ? 'مدخل الأصحاح' : 'من الآية ${arNum(it.v)}',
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
