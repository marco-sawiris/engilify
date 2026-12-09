import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../reading_plan.dart';
import '../widgets.dart';

/// "تقدمي": نسبة اللي اتقرأ في كل سفر.
class _ProgressMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _ProgressMetric({required this.label, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) => GlassCard(
    radius: 17,
    strength: 0.42,
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: cyan, size: 18),
      const SizedBox(height: 9),
      Text(value, style: const TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 2),
      Text(label, maxLines: 2, style: TextStyle(color: Colors.white.withValues(alpha: 0.58), fontFamily: 'Cairo', fontSize: 9.5, height: 1.3)),
    ]),
  );
}


class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'تقدمي', color: fg),
              Expanded(
                child: FutureBuilder<void>(
                  future: Bible.load(),
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const Center(child: SplashLoader(size: 46));
                    }
                    var total = 0;
                    for (final b in Bible.books) {
                      total += b.chapterCount;
                    }
                    final read = AppState.readChapters.length;
                    final v = total == 0 ? 0.0 : read / total;
                    return ListView(
                      padding: EdgeInsets.fromLTRB(appScreenGutter, 12, appScreenGutter, 28),
                      children: [
                        GlassCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(read > 0 && v < 0.01 ? 'أقل من ١٪' : '${arNum((v * 100).round())}٪',
                                      style: TextStyle(
                                          color: cyan, fontSize: 34, fontWeight: FontWeight.w800)),
                                  const SizedBox(width: 10),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Text('من الكتاب المقدس',
                                        style: TextStyle(
                                            color: fg.withValues(alpha: 0.7), fontSize: 12.5)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              GlassProgressBar(value: v, height: 8, color: cyan),
                              const SizedBox(height: 10),
                              Text('${arNum(read)} إصحاح من ${arNum(total)}',
                                  style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 12)),
                              const SizedBox(height: 4),
                              Text('بنحسب الإصحاح اللي فتحته وقرأته.',
                                  style: TextStyle(color: fg.withValues(alpha: 0.5), fontSize: 10.5)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(child: _ProgressMetric(label: 'الأسفار', value: arNum(Bible.books.length), icon: Icons.menu_book_rounded)),
                          const SizedBox(width: 8),
                          Expanded(child: _ProgressMetric(label: 'إصحاحات مقروءة', value: arNum(read), icon: Icons.check_circle_outline_rounded)),
                          const SizedBox(width: 8),
                          Expanded(child: _ProgressMetric(label: 'متبقي', value: arNum((total - read).clamp(0, total)), icon: Icons.bookmark_border_rounded)),
                        ]),
                        const SizedBox(height: 20),
                        Row(children: [
                          Container(width: 3, height: 18, decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(4))),
                          const SizedBox(width: 9),
                          Text('تفصيل القراءة حسب السفر', style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800)),
                        ]),
                        const SizedBox(height: 10),
                        ..._bookRows(fg),
                      ],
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

  List<Widget> _bookRows(Color fg) {
    final rows = <Widget>[];
    var untouched = 0;
    for (var i = 0; i < Bible.books.length; i++) {
      final b = Bible.books[i];
      final r = AppState.readCountInBook(i);
      if (r == 0) {
        untouched++;
        continue;
      }
      final bv = b.chapterCount == 0 ? 0.0 : r / b.chapterCount;
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          strength: 0.42,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(b.name,
                        style: TextStyle(color: fg, fontSize: 13.5, fontWeight: FontWeight.w600)),
                  ),
                  Text('${arNum(r)}/${arNum(b.chapterCount)}',
                      style: TextStyle(color: cyan.withValues(alpha: 0.9), fontSize: 11)),
                ],
              ),
              const SizedBox(height: 7),
              GlassProgressBar(value: bv, height: 6, color: cyan),
            ],
          ),
        ),
      ));
    }
    if (untouched > 0) {
      rows.add(Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text('وباقي ${arNum(untouched)} سفر لسه ما اتفتحوش',
            style: TextStyle(color: fg.withValues(alpha: 0.45), fontSize: 11)),
      ));
    }
    if (rows.isEmpty) {
      rows.add(Text('لسه ما فتحتش ولا إصحاح. ابدأ من الكتاب المقدس.',
          style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 12.5)));
    }
    return rows;
  }
}
