import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../listen_stats.dart';
import 'empty.dart';
import 'tokens.dart';
import 'widgets.dart';
import '../book_abbr.dart';

/// الإحصائيات: أهم الأرقام فوق، رسمين بس، إنجازات، وسجل نشاط.
/// كل رقم هنا مقروء من حالة التطبيق الحقيقية (readChapters / recentReads /
/// ListenStats). مفيش رقم ثابت ولا رقم مخترع في الشاشة.
class NxStatisticsScreen extends StatelessWidget {
  const NxStatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final read = AppState.readChapters.length;
    final totalChapters = Bible.books.fold<int>(0, (a, b) => a + b.chapters.length);
    final listened = ListenStats.totalHours();
    final streak = ListenStats.streakDays();
    final recent = AppState.recentReads;
    final hasAny = read > 0 || listened > 0 || recent.isNotEmpty;

    return NxScaffold(
      title: 'الإحصائيات',
      showBack: true,
      child: ListView(
        // آخر عنصر لازم يطلع فوق شريط النظام (edge-to-edge).
        padding: EdgeInsets.fromLTRB(
            Nx.gutter, 12, Nx.gutter, 24 + MediaQuery.viewPaddingOf(context).bottom),
        children: [
          if (!hasAny) ...[
            NxGlassCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: const NxEmptyState(
                icon: Icons.insights_rounded,
                title: 'لسه مفيش إحصائيات',
                message: 'افتح أي إصحاح أو اسمع شوية، والأرقام هنا هتتكوّن لوحدها.',
              ),
            ),
          ] else ...[
            _hero(read, totalChapters),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: _numCard('إصحاحات مقروءة', '$read', Icons.menu_book_rounded),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _numCard('أيام متوالية', '$streak', Icons.event_repeat_rounded),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _numCard('ساعات سمع', _hours(listened), Icons.headphones_rounded),
              ),
            ]),
            const SizedBox(height: 12),
            _listenChart(),
            const SizedBox(height: 12),
            if (read > 0) ...[
              _booksCard(),
              const SizedBox(height: 12),
            ],
          ],
          _achievements(read, streak, listened),
          if (recent.isNotEmpty) ...[
            const SizedBox(height: 12),
            _activityCard(recent),
          ],
        ],
      ),
    );
  }

  String _hours(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

  // ------------------------------------------------------------ التقدم الكلي

  Widget _hero(int read, int total) {
    final pct = total == 0 ? 0 : ((read / total) * 100).round();
    return NxGlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const NxSectionLabel('تقدم القراءة'),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Nx.digits('$read',
                  style: Nx.h1.copyWith(fontSize: 34, color: Nx.ink)),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Nx.digits('من $total إصحاح',
                    style: Nx.uiSmall.copyWith(color: Nx.ink45)),
              ),
              const Spacer(),
              Nx.digits('$pct٪',
                  style: Nx.h2.copyWith(fontSize: 15, color: Nx.cyan)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(children: [
              Container(height: 8, color: Nx.ink25),
              FractionallySizedBox(
                widthFactor: total == 0 ? 0 : (read / total).clamp(0.0, 1.0),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Nx.cyan, Color(0xFF123FCE)],
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _numCard(String label, String value, IconData icon) => NxGlassCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: Nx.cyan),
        const SizedBox(height: 8),
        Nx.digits(value, style: Nx.h1.copyWith(fontSize: 20, color: Nx.ink)),
        const SizedBox(height: 4),
        Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Nx.uiSmall.copyWith(fontSize: 10.5, color: Nx.ink45)),
      ],
    ),
  );

  // ------------------------------------------------------------ رسم السمع

  Widget _listenChart() {
    final now = DateTime.now();
    final days = <(DateTime, int)>[
      for (var i = 6; i >= 0; i--)
        (
          now.subtract(Duration(days: i)),
          ListenStats.minutesOn(now.subtract(Duration(days: i)))
        ),
    ];
    final maxV = days.fold<int>(0, (a, d) => d.$2 > a ? d.$2 : a);
    final total = days.fold<int>(0, (a, d) => a + d.$2);
    return NxGlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Expanded(child: NxSectionLabel('السمع في آخر 7 أيام')),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Nx.digits(
                  '${ListenStats.todayMinutes()} / ${ListenStats.goalMinutes}',
                  style: Nx.uiSmall.copyWith(
                      fontSize: 10.5, color: Nx.ink45)),
              const SizedBox(width: 4),
              Text('دقيقة النهاردة',
                  style: Nx.uiSmall.copyWith(fontSize: 10.5, color: Nx.ink25)),
            ]),
          ]),
          const SizedBox(height: 12),
          if (total == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text('لسه مفيش سمع في الأيام دي',
                    style: Nx.ui.copyWith(fontSize: 12.5, color: Nx.ink45)),
              ),
            )
          else
            SizedBox(
              height: 112,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < days.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Nx.digits(
                            days[i].$2 == 0 ? '' : '${days[i].$2}',
                            style: Nx.uiSmall.copyWith(
                                fontSize: 9, color: Nx.ink45),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: maxV == 0
                                ? 4
                                : 4 + (66 * days[i].$2 / maxV),
                            decoration: BoxDecoration(
                              color: i == days.length - 1
                                  ? Nx.cyan
                                  : Nx.cyan.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Nx.digits('${days[i].$1.day}',
                              style: Nx.uiSmall
                                  .copyWith(fontSize: 9, color: Nx.ink25)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ أكثر الأسفار

  Widget _booksCard() {
    final rows = <(String, int, int)>[];
    for (var i = 0; i < Bible.books.length; i++) {
      final n = AppState.readCountInBook(i);
      if (n > 0) {
        rows.add((bookLabel(Bible.books[i].name), n, Bible.books[i].chapters.length));
      }
    }
    rows.sort((a, b) => b.$2.compareTo(a.$2));
    final top = rows.take(4).toList();
    return NxGlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const NxSectionLabel('أكتر أسفار قريتها'),
          const SizedBox(height: 12),
          for (var i = 0; i < top.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Row(children: [
              Expanded(
                flex: 4,
                child: Text(top[i].$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Nx.ui.copyWith(fontSize: 12.5, color: Nx.ink)),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 6,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: Stack(children: [
                    Container(height: 6, color: Nx.ink25),
                    FractionallySizedBox(
                      widthFactor:
                          (top[i].$2 / top[i].$3).clamp(0.02, 1.0),
                      child: Container(height: 6, color: Nx.cyan),
                    ),
                  ]),
                ),
              ),
              const SizedBox(width: 8),
              Nx.digits('${top[i].$2}',
                  style: Nx.uiSmall.copyWith(fontSize: 10.5, color: Nx.ink70)),
            ]),
          ],
        ],
      ),
    );
  }

  // ------------------------------------------------------------ الإنجازات

  Widget _achievements(int read, int streak, double hours) {
    final items = <(String, String, bool)>[
      ('أول إصحاح', 'اقرأ إصحاح واحد', read >= 1),
      ('5 إصحاحات', 'اقرأ 5 إصحاحات', read >= 5),
      ('25 إصحاح', 'اقرأ 25 إصحاح', read >= 25),
      ('100 إصحاح', 'اقرأ 100 إصحاح', read >= 100),
      ('3 أيام متوالية', 'اسمع 3 أيام ورا بعض', streak >= 3),
      ('7 أيام متوالية', 'اسمع 7 أيام ورا بعض', streak >= 7),
    ];
    return NxGlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const NxSectionLabel('الإنجازات'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final it in items)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: it.$3
                        ? Nx.cyan.withValues(alpha: 0.14)
                        : Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(Nx.rBtn),
                    border: Border.all(
                      color: it.$3 ? Nx.cyan : Nx.ink25,
                      width: 1,
                    ),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(
                      it.$3
                          ? Icons.check_circle_rounded
                          : Icons.lock_outline_rounded,
                      size: 14,
                      color: it.$3 ? Nx.cyan : Nx.ink25,
                    ),
                    const SizedBox(width: 4),
                    Text(it.$1,
                        style: Nx.uiSmall.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: it.$3 ? Nx.cyan : Nx.ink45)),
                  ]),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ سجل النشاط

  Widget _activityCard(List<String> recent) {
    final rows = <(String, String)>[];
    final nowMin = DateTime.now().millisecondsSinceEpoch ~/ 60000;
    for (final e in recent.take(5)) {
      final p = e.split('|');
      if (p.length < 3) continue;
      final bi = int.tryParse(p[0]);
      final ch = int.tryParse(p[1]);
      final when = int.tryParse(p[2]);
      if (bi == null || ch == null || when == null) continue;
      if (bi < 0 || bi >= Bible.books.length) continue;
      rows.add((
        '${bookLabel(Bible.books[bi].name)} ${ch}',
        _ago(nowMin - when),
      ));
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    return NxGlassCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const NxSectionLabel('سجل النشاط'),
          const SizedBox(height: 4),
          for (var i = 0; i < rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                border: i + 1 < rows.length
                    ? Border(bottom: BorderSide(color: Nx.hair))
                    : null,
              ),
              child: Row(children: [
                const Icon(Icons.history_rounded, size: 16, color: Nx.ink45),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(rows[i].$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Nx.ui.copyWith(fontSize: 12.5, color: Nx.ink)),
                ),
                Text(rows[i].$2,
                    style: Nx.uiSmall.copyWith(fontSize: 10.5, color: Nx.ink45)),
              ]),
            ),
        ],
      ),
    );
  }

  String _ago(int minutes) {
    if (minutes < 1) return 'الآن';
    if (minutes < 60) {
      return minutes == 1 ? 'من دقيقة' : 'من $minutes دقيقة';
    }
    final h = minutes ~/ 60;
    if (h < 24) {
      if (h == 1) return 'من ساعة';
      if (h == 2) return 'من ساعتين';
      return h <= 10 ? 'من $h ساعات' : 'من $h ساعة';
    }
    final d = h ~/ 24;
    if (d == 1) return 'امبارح';
    if (d == 2) return 'من يومين';
    return d <= 10 ? 'من $d أيام' : 'من $d يوم';
  }
}
