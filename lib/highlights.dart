import 'dart:convert';

import 'package:flutter/material.dart';
import 'glass_core/glass_core.dart';

import 'app_state.dart';
import 'bible.dart';
import 'reading_plan.dart' show arNum, uiNum;
import 'screens/reader_screen.dart';
import 'glass.dart';
import 'widgets.dart';
import 'newui/widgets.dart' show NxPressable;

/// ألوان التلوين (4 بس من لوحة انجيلفاي).
const Map<String, Color> kHighlightColors = {
  'blue': Color(0xFF267AFF),
  'cyan': Color(0xFF20C7E8),
  'violet': Color(0xFF8B6CFF),
  'indigo': Color(0xFFFF9F43),
};

/// تخزين محلي للآيات الملونة. المفتاح ثابت: سفر:أصحاح:آية (الآية من 1).
class Highlights {
  static final ValueNotifier<Map<String, String>> map = ValueNotifier({});

  static String key(int book, int chapter, int verse) => '$book:$chapter:$verse';

  static void load() {
    final raw = AppState.prefs.getString('highlights_v1');
    if (raw == null) return;
    try {
      map.value = Map<String, String>.from(jsonDecode(raw) as Map);
    } catch (_) {}
  }

  static void _save() => AppState.prefs.setString('highlights_v1', jsonEncode(map.value));

  static void set(Iterable<String> keys, String? color) {
    final m = Map<String, String>.from(map.value);
    for (final k in keys) {
      if (color == null) {
        m.remove(k);
      } else {
        m[k] = color;
      }
    }
    map.value = m;
    _save();
  }
}

class HighlightsScreen extends StatefulWidget {
  const HighlightsScreen({super.key});

  @override
  State<HighlightsScreen> createState() => _HighlightsScreenState();
}

class _HighlightsScreenState extends State<HighlightsScreen> {
  String? _filter; // null = الكل

  Widget _chip(String label, String? key, int count, Color? dot) {
    final on = _filter == key;
    return PressScale(glass: true, selected: on, borderRadius: BorderRadius.circular(20), 
      onTap: () => setState(() => _filter = key),
      child: AnimatedContainer(
        duration: motion(context, 180),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: glassStrip(BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: on ? (dot ?? primary).withValues(alpha: 0.30) : Colors.white.withValues(alpha: 0.06),
          border: Border.all(color: on ? (dot ?? cyan) : Colors.white.withValues(alpha: 0.12), width: 0.9),
        )),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (dot != null) ...[
            Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: dot)),
            const SizedBox(width: 6),
          ],
          Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: on ? Colors.white : Colors.white70)),
          const SizedBox(width: 6),
          Text(uiNum(count), style: const TextStyle(fontSize: 11.5, color: Colors.white54)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(children: [
            TopBar(title: 'الآيات الملونة', color: fg),
            Expanded(
              child: ValueListenableBuilder<Map<String, String>>(
                valueListenable: Highlights.map,
                builder: (context, m, _) {
                  final all = m.entries.where((e) {
                    final p = e.key.split(':').map(int.tryParse).toList();
                    return p.length == 3 && p.every((v) => v != null) && Bible.validReference(p[0]!, p[1]!, p[2]!);
                  }).map((e) {
                    final p = e.key.split(':').map(int.parse).toList();
                    return (b: p[0], c: p[1], v: p[2], color: e.value, key: e.key);
                  }).toList()
                    ..sort((a, b) => a.b != b.b ? a.b.compareTo(b.b) : a.c != b.c ? a.c.compareTo(b.c) : a.v.compareTo(b.v));
                  if (all.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(36),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Container(
                            width: 64, height: 64,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.06), border: Border.all(color: Colors.white12)),
                            child: const Icon(Icons.format_color_fill_rounded, color: cyan, size: 28),
                          ),
                          const SizedBox(height: 16),
                          Text('لسه مفيش آيات ملونة', style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Text('اضغط مطولًا على أي آية في القراءة، ثم اختار تلوين.',
                              textAlign: TextAlign.center, style: TextStyle(color: fg.withValues(alpha: 0.65), fontSize: 14, height: 1.8)),
                        ]),
                      ),
                    );
                  }
                  final counts = <String, int>{for (final k in kHighlightColors.keys) k: all.where((e) => e.color == k).length};
                  final items = _filter == null ? all : all.where((e) => e.color == _filter).toList();
                  return Column(children: [
                    SizedBox(
                      height: 46,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                        children: [
                          _chip('الكل', null, all.length, null),
                          for (final e in kHighlightColors.entries)
                            if (counts[e.key]! > 0) _chip('', e.key, counts[e.key]!, e.value),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final it = items[i];
                          final book = Bible.books[it.b];
                          final text = book.chapters[it.c - 1][it.v - 1];
                          final col = kHighlightColors[it.color] ?? cyan;
                          return Rise(
                            index: i.clamp(0, 5),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: NxPressable(glass: true, borderRadius: BorderRadius.circular(20), 
                                onTap: () => Navigator.push(context,
                                    MaterialPageRoute(builder: (_) => ReaderScreen(bookIndex: it.b, chapter: it.c))),
                                child: Container(
                                  decoration: glassStrip(BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFF030711).withValues(alpha: 0.55),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.10), width: 0.8),
                                    boxShadow: [BoxShadow(color: col.withValues(alpha: 0.16), blurRadius: 20, spreadRadius: -8)],
                                  )),
                                  child: IntrinsicHeight(
                                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                                      Container(
                                        width: 4,
                                        decoration: BoxDecoration(
                                          color: col,
                                          borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)),
                                        ),
                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
                                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                            Row(children: [
                                              Text('${book.name} ${arNum(it.c)}:${arNum(it.v)}',
                                                  style: const TextStyle(color: cyan, fontSize: 13.5, fontWeight: FontWeight.w800)),
                                              const Spacer(),
                                              PressScale(
                                                onTap: () => Highlights.set([it.key], null),
                                                child: const Padding(
                                                  padding: EdgeInsets.all(4),
                                                  child: Icon(Icons.delete_outline_rounded, size: 19, color: Colors.white54),
                                                ),
                                              ),
                                              const Icon(Icons.chevron_left, size: 20, color: Colors.white38),
                                            ]),
                                            const SizedBox(height: 6),
                                            Text(AppState.stripTashkeel(text), style: TextStyle(color: fg, fontSize: 16, height: 1.85)),
                                          ]),
                                        ),
                                      ),
                                    ]),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ]);
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
