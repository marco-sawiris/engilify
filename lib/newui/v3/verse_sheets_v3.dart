import 'package:flutter/material.dart';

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

class _V3CommentarySheetState extends State<V3CommentarySheet> {
  List<({String a, int v, List<String> p, String? t})>? _items;
  bool _noBook = false;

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
      setState(() => _items = widget.verse == null ? l : l.where((e) => e.v == widget.verse).toList());
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.verse == null
        ? 'الإصحاح ${isolateDigits('${widget.chapter}')}'
        : 'الآية ${isolateDigits('${widget.verse}')}';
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
                  _noBook ? 'مفيش تفسير للسفر ده' : 'مفيش تفسير للجزء ده',
                  style: V3.ui(12.5, FontWeight.w500, V3.ink2),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (_, i) {
                    final e = items[i];
                    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Row(children: [
                        Text(kCommentaryAuthors[e.a] ?? e.a,
                            style: V3.ui(11.5, FontWeight.w800, V3.cyan)),
                        if (e.v > 0) ...[
                          const SizedBox(width: 8),
                          Text('آية ${isolateDigits('${e.v}')}',
                              style: V3.ui(10.5, FontWeight.w600, V3.ink2)),
                        ],
                      ]),
                      if (e.t != null) ...[
                        const SizedBox(height: 4),
                        Text(e.t!, style: V3.ui(13, FontWeight.w700, V3.ink)),
                      ],
                      const SizedBox(height: 6),
                      for (final p in e.p)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(p,
                              textDirection: TextDirection.rtl,
                              style: V3.ui(12.5, FontWeight.w400, V3.ink).copyWith(height: 1.7)),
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
