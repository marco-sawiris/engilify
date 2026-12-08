import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../reading_plan.dart';
import '../widgets.dart';

/// "تقدمي": نسبة اللي اتقرأ في كل سفر.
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
                      return Center(child: CircularProgressIndicator(color: accentNow()));
                    }
                    var total = 0;
                    for (final b in Bible.books) {
                      total += b.chapterCount;
                    }
                    final read = AppState.readChapters.length;
                    final v = total == 0 ? 0.0 : read / total;
                    return ListView(
                      padding: EdgeInsets.fromLTRB(appScreenGutter, 4, appScreenGutter, 24),
                      children: [
                        GlassCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(read > 0 && v < 0.01 ? 'أقل من ١٪' : '${arNum((v * 100).round())}٪',
                                      style: TextStyle(
                                          color: accentNow(), fontSize: 34, fontWeight: FontWeight.w800)),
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
                              ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: LinearProgressIndicator(
                                  value: v,
                                  minHeight: 7,
                                  backgroundColor: fg.withValues(alpha: 0.16),
                                  valueColor: AlwaysStoppedAnimation<Color>(accentNow()),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text('${arNum(read)} إصحاح من ${arNum(total)}',
                                  style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 12)),
                              const SizedBox(height: 4),
                              Text('بنحسب الإصحاح اللي فتحته وقرأته.',
                                  style: TextStyle(color: fg.withValues(alpha: 0.5), fontSize: 10.5)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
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
                      style: TextStyle(color: accentNow().withValues(alpha: 0.9), fontSize: 11)),
                ],
              ),
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: bv,
                  minHeight: 5,
                  backgroundColor: fg.withValues(alpha: 0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(accentNow()),
                ),
              ),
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
