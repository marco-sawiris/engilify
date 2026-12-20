import 'package:flutter/material.dart';
import '../glass_core/glass_core.dart';

import '../app_state.dart' show cyan;
import '../content/daily_readings.dart';
import '../feasts.dart';
import '../reading_plan.dart' show arNum, arDigitsIn, uiNum;
import '../widgets.dart';
import '../newui/widgets.dart' show NxGlassIconButton, NxPressable, NxGlowBackdrop;
import '../newui/tokens.dart' show Nx;

const _line = Color(0x3D267AFF);

Widget _dayBar(DateTime d, String coptic, VoidCallback prev, VoidCallback next) {
  final g = '${uiNum(d.day)} / ${uiNum(d.month)} / ${uiNum(d.year)}';
  return Container(
    padding: const EdgeInsets.symmetric(vertical: Nx.space4),
    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _line))),
    child: Row(children: [
      NxGlassIconButton(onPressed: next, icon: const Icon(Icons.chevron_left, color: cyan)),
      Expanded(
        child: Column(children: [
          Text(coptic, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
          Text(g, style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 12)),
        ]),
      ),
      NxGlassIconButton(onPressed: prev, icon: const Icon(Icons.chevron_right, color: cyan)),
    ]),
  );
}

/// السنكسار: تذكارات اليوم القبطي من الملف المحلي، النص كامل بالضغط على التذكار.
class SynaxariumScreen extends StatefulWidget {
  final DateTime? date;
  const SynaxariumScreen({super.key, this.date});
  @override
  State<SynaxariumScreen> createState() => _SynaxariumScreenState();
}

class _SynaxariumScreenState extends State<SynaxariumScreen> {
  late DateTime _d = widget.date ?? DateTime.now();
  DailyReadings? _day;
  bool _loading = true;
  int? _open;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await DailyReadingsStore.forDate(_d);
    if (mounted) setState(() { _day = r; _loading = false; _open = null; });
  }

  void _go(int days) {
    _d = _d.add(Duration(days: days));
    _loading = true;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final c = gregToCoptic(_d);
    final cop = '${uiNum(c.$1)} ${FeastDay.copticMonths[c.$2 - 1]} ${uiNum(c.$3)}';
    final e = _day?.synaxariumEntries ?? const <(String, String)>[];
    final memorials = _day?.synaxariumMemorials ?? const <String>[];
    return NxGlowBackdrop(child: Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(children: [
          const TopBar(title: 'السنكسار'),
          _dayBar(_d, arDigitsIn(_day?.coptic.isNotEmpty == true ? _day!.coptic : cop), () => _go(-1), () => _go(1)),
          Expanded(
            child: _loading
                ? const SizedBox()
                : ListView(padding: const EdgeInsets.fromLTRB(18, Nx.space8, 18, Nx.space24), children: [
                    if (e.isEmpty && memorials.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: Nx.space24),
                        child: Text('سنكسار اليوم ده مش متخزن على الجهاز.', style: TextStyle(color: Color(0xB8FFFFFF), fontSize: 14)),
                      ),
                    if (e.isEmpty)
                      for (final m in memorials)
                        Padding(padding: const EdgeInsets.symmetric(vertical: Nx.space8), child: Text(m, style: const TextStyle(color: Colors.white, fontSize: 15))),
                    for (var i = 0; i < e.length; i++)
                      NxPressable(glass: true, borderRadius: BorderRadius.circular(16), ripple: true, 
                        onTap: () => setState(() => _open = _open == i ? null : i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: Nx.space12),
                          decoration: glassStrip(const BoxDecoration(border: Border(bottom: BorderSide(color: _line)))),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            Row(children: [
                              Icon(_open == i ? Icons.expand_less : Icons.expand_more, color: cyan, size: 22),
                              const SizedBox(width: Nx.space8),
                              Expanded(child: Text(arDigitsIn(e[i].$1), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700))),
                            ]),
                            if (_open == i && e[i].$2.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: Nx.space8),
                                child: Text(arDigitsIn(e[i].$2), textDirection: TextDirection.rtl, style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.9)),
                              ),
                          ]),
                        ),
                      ),
                  ]),
          ),
        ]),
      ),
    ));
  }
}

/// التقويم القبطي: تاريخ اليوم بالقبطي، والأعياد والأصوام القادمة من حساب feasts.dart.
class CopticCalendarScreen extends StatelessWidget {
  final DateTime? today;
  const CopticCalendarScreen({super.key, this.today});

  @override
  Widget build(BuildContext context) {
    final now = today ?? DateTime.now();
    final t = DateTime.utc(now.year, now.month, now.day);
    final c = gregToCoptic(t);
    final feasts = [...feastsOfYear(t.year), ...feastsOfYear(t.year + 1)]
        .where((f) => !f.g.isBefore(t))
        .take(14)
        .toList();
    return NxGlowBackdrop(child: Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(children: [
          const TopBar(title: 'التقويم القبطي'),
          Container(
            padding: const EdgeInsets.fromLTRB(Nx.space20, Nx.space8, Nx.space20, Nx.space12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _line))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('${uiNum(c.$1)} ${FeastDay.copticMonths[c.$2 - 1]} ${uiNum(c.$3)}',
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: Nx.space4),
              Text('${FeastDay.weekdays[t.weekday % 7]}  •  ${uiNum(t.day)} / ${uiNum(t.month)} / ${uiNum(t.year)}',
                  style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 13)),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(18, Nx.space8, 18, Nx.space24), children: [
              const Text('الأعياد والمناسبات القادمة', style: TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w700)),
              for (final f in feasts)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: Nx.space12),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _line))),
                  child: Row(children: [
                    Text('${uiNum(f.g.day)} / ${uiNum(f.g.month)}', style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 12.5)),
                    const Spacer(),
                    Flexible(
                      flex: 5,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(f.name, textAlign: TextAlign.right, style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w700)),
                        Text('${f.weekday}  •  ${arDigitsIn(f.coptic)}', style: const TextStyle(color: Color(0x80FFFFFF), fontSize: 11.5)),
                      ]),
                    ),
                  ]),
                ),
            ]),
          ),
        ]),
      ),
    ));
  }
}
