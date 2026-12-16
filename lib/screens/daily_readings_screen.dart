import 'package:flutter/material.dart';

import '../app_state.dart';
import '../liturgical_day.dart';
import '../content/daily_readings.dart';
import '../reading_plan.dart' show arNum;
import '../widgets.dart';
import '../newui/widgets.dart' show NxGlowBackdrop;
import '../newui/tokens.dart' show Nx;

/// قراءات يوم من القطمارس + تذكارات السنكسار، من الملف المحلي المخزّن.
/// لو اليوم مش مخزّن، بتقول الشاشة كده صريح وما بتعرضش نص بديل.
class DailyReadingsScreen extends StatefulWidget {
  final DateTime? date;
  const DailyReadingsScreen({super.key, this.date});

  @override
  State<DailyReadingsScreen> createState() => _DailyReadingsScreenState();
}

class _DailyReadingsScreenState extends State<DailyReadingsScreen> {
  DailyReadings? _day;
  bool _loading = true;

  DateTime get _date => widget.date ?? liturgicalToday();

  @override
  void initState() {
    super.initState();
    DailyReadingsStore.forDate(_date).then((d) {
      if (!mounted) return;
      setState(() {
        _day = d;
        _loading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final d = _day;
    return NxGlowBackdrop(child: Scaffold(
      backgroundColor: Colors.transparent,
      body: Builder(
        builder: (_) => SafeArea(
          child: Column(
            children: [
              TopBar(title: 'قراءات اليوم', color: fg),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator(color: cyan))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(18, Nx.space4, 18, Nx.space24),
                        children: [
                          Text(
                            d == null
                                ? '${_date.day} / ${_date.month} / ${_date.year}'
                                : '${_date.day} / ${_date.month} / ${_date.year}  •  ${d.coptic}',
                            style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 13),
                          ),
                          const SizedBox(height: Nx.space12),
                          if (d == null)
                            Text(
                              'قراءات اليوم ده مش متخزنة على الجهاز. مش بيتم توليد نص بديل.',
                              style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 14, height: 1.7),
                            )
                          else ...[
                            for (final s in d.services) ...[
                              _ServiceBlock(service: s, fg: fg),
                              const SizedBox(height: Nx.space16),
                            ],
                            if (d.synaxariumMemorials.isNotEmpty) ...[
                              Text('السنكسار', style: TextStyle(color: cyan, fontSize: 13, fontWeight: FontWeight.w700)),
                              const SizedBox(height: Nx.space4),
                              for (final m in d.synaxariumMemorials)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: Nx.space4),
                                  child: Text(m, style: TextStyle(color: fg, fontSize: 14, height: 1.7)),
                                ),
                            ],
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}

class _ServiceBlock extends StatelessWidget {
  final DailyService service;
  final Color fg;
  const _ServiceBlock({required this.service, required this.fg});

  @override
  Widget build(BuildContext context) {
    if (!service.hasText) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(service.name, style: TextStyle(color: cyan, fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: Nx.space4),
        for (final r in service.readings)
          if (r.hasText)
            Padding(
              padding: const EdgeInsets.only(bottom: Nx.space12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.type, style: TextStyle(color: fg.withValues(alpha: 0.85), fontSize: 13.5, fontWeight: FontWeight.w600)),
                  if (r.ref.isNotEmpty)
                    Text(r.ref, style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 12)),
                  const SizedBox(height: Nx.space4),
                  for (final v in r.verses)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Nx.space4),
                      child: Text.rich(
                        textDirection: TextDirection.rtl,
                        TextSpan(
                          style: DefaultTextStyle.of(context).style.copyWith(color: fg, fontSize: 16, height: 1.9),
                          children: [
                            TextSpan(
                              text: '${arNum(v.n)}  ',
                              style: const TextStyle(color: cyan, fontSize: 12),
                            ),
                            TextSpan(text: v.t),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
      ],
    );
  }
}
