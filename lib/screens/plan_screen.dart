import 'package:flutter/material.dart';

import '../app_state.dart';
import '../glass.dart';
import '../bible.dart';
import '../reading_plan.dart';
import '../widgets.dart';
import 'reader_screen.dart';

/// قائمة خطط القراءة.
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    Plans.build();
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'خطة القراءة', color: fg),
              Expanded(
                child: FutureBuilder<void>(
                  future: Bible.load(),
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return Center(child: CircularProgressIndicator(color: accentNow()));
                    }
                    Plans.build();
                    return ListView(
                      padding: EdgeInsets.fromLTRB(appScreenGutter, 4, appScreenGutter, 24),
                      children: [
                        GlassCard(
                          child: Text(
                            'خطة بسيطة تتابع بيها نفسك. التقدم بيتحسب على الجهاز، من غير حساب ولا إنترنت.',
                            style: TextStyle(color: fg.withValues(alpha: 0.85), fontSize: 12.5, height: 1.7),
                          ),
                        ),
                        const SizedBox(height: 14),
                        ...Plans.all.map((p) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _PlanCard(plan: p, onTap: () {
                                Navigator.push(context,
                                    MaterialPageRoute(builder: (_) => PlanDetailScreen(plan: p)));
                              }),
                            )),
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
}

class _PlanCard extends StatelessWidget {
  final ReadingPlan plan;
  final VoidCallback onTap;
  const _PlanCard({required this.plan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.bgById(AppState.bgId.value));
    var done = 0;
    for (final d in plan.days) {
      if (AppState.isPlanDayDone(plan.id, d.day)) done++;
    }
    final v = plan.total == 0 ? 0.0 : done / plan.total;
    return PressScale(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.event_available, color: accentNow(), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(plan.title,
                      style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700)),
                ),
                Text('${arNum((v * 100).round())}٪',
                    style: TextStyle(color: accentNow(), fontSize: 13, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 6),
            Text(plan.subtitle, style: TextStyle(color: fg.withValues(alpha: 0.62), fontSize: 11.5)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 5,
                backgroundColor: fg.withValues(alpha: 0.16),
                valueColor: AlwaysStoppedAnimation<Color>(accentNow()),
              ),
            ),
            const SizedBox(height: 8),
            Text('خلصت ${arNum(done)} من ${arNum(plan.total)} يوم',
                style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

/// أيام الخطة.
class PlanDetailScreen extends StatefulWidget {
  final ReadingPlan plan;
  const PlanDetailScreen({super.key, required this.plan});

  @override
  State<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends State<PlanDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    final plan = widget.plan;
    var done = 0;
    for (final d in plan.days) {
      if (AppState.isPlanDayDone(plan.id, d.day)) done++;
    }
    final v = plan.total == 0 ? 0.0 : done / plan.total;
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: plan.title, color: fg),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text('${arNum((v * 100).round())}٪',
                              style: TextStyle(color: accentNow(), fontSize: 20, fontWeight: FontWeight.w800)),
                          const SizedBox(width: 10),
                          Text('خلصت ${arNum(done)} من ${arNum(plan.total)} يوم',
                              style: TextStyle(color: fg.withValues(alpha: 0.75), fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: v,
                          minHeight: 5,
                          backgroundColor: fg.withValues(alpha: 0.16),
                          valueColor: AlwaysStoppedAnimation<Color>(accentNow()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: plan.days.length,
                  itemBuilder: (context, i) {
                    final d = plan.days[i];
                    final isDone = AppState.isPlanDayDone(plan.id, d.day);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GestureDetector(
                        onTap: () {
                          final first = d.refs.first;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ReaderScreen(bookIndex: first.book, chapter: first.chapter)),
                          ).then((_) => setState(() {}));
                        },
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isDone
                                      ? accentNow().withValues(alpha: 0.22)
                                      : Colors.white.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(arNum(d.day),
                                    style: TextStyle(
                                        color: isDone ? accentNow() : fg.withValues(alpha: 0.75),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(d.label,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            color: isDone ? fg.withValues(alpha: 0.55) : fg,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 2),
                                    Text('اليوم ${arNum(d.day)} من ${arNum(plan.total)}',
                                        style: TextStyle(color: fg.withValues(alpha: 0.5), fontSize: 10.5)),
                                  ],
                                ),
                              ),
                              GlassIconButton(
                                icon: isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                onTap: () {
                                  AppState.togglePlanDay(plan.id, d.day);
                                  setState(() {});
                                },
                                size: 40,
                                iconSize: 19,
                                tooltip: isDone ? 'إلغاء إتمام اليوم' : 'تحديد اليوم كمكتمل',
                              ),
                            ],
                          ),
                        ),
                      ),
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
}
