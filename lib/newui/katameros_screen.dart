import 'package:flutter/material.dart';

import '../content/daily_readings.dart';
import 'tokens.dart';
import 'v3/v3.dart' show formatRef;
import 'widgets.dart';

/// القطمارس باللغة الجديدة: قراءات اليوم من المخزّن المحلي.
/// لو اليوم مش متخزن، بنقولها بصراحة — مفيش نص بديل مولّد.
class KatamerosNxScreen extends StatefulWidget {
  const KatamerosNxScreen({super.key});

  @override
  State<KatamerosNxScreen> createState() => _KatamerosNxScreenState();
}

class _KatamerosNxScreenState extends State<KatamerosNxScreen> {
  DailyReadings? _day;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    DailyReadingsStore.forDate(DateTime.now()).then((d) {
      if (!mounted) return;
      setState(() {
        _day = d;
        _loading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = _day;
    return NxScaffold(
      title: 'قراءات اليوم',
      subtitle: d == null ? null : Nx.arDigits(d.coptic),
      showBack: true,
      child: _loading
          ? const Center(child: CircularProgressIndicator(color: Nx.cyan))
          : ListView(
              padding: const EdgeInsets.fromLTRB(Nx.gutter, 16, Nx.gutter, 24),
              children: [
                if (d == null)
                  NxGlassCard(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      'قراءات اليوم ده مش متخزنة على الجهاز. مش بيتم توليد نص بديل.',
                      style: Nx.ui.copyWith(fontSize: 13.5, height: 1.7, color: Nx.ink70),
                    ),
                  )
                else ...[
                  for (final s in d.services) ...[
                    _Service(service: s),
                    const SizedBox(height: 14),
                  ],
                  if (d.synaxariumMemorials.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    const NxSectionLabel('السنكسار'),
                    const SizedBox(height: 10),
                    NxGlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final m in d.synaxariumMemorials)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(m, style: Nx.ui.copyWith(fontSize: 13, height: 1.8, color: Nx.ink70)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
    );
  }
}

class _Service extends StatelessWidget {
  final DailyService service;
  const _Service({required this.service});

  @override
  Widget build(BuildContext context) {
    return NxGlassCard(
      radius: Nx.rCardBig,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.event_note_rounded, size: 19, color: Nx.cyan),
            const SizedBox(width: 10),
            Expanded(child: Text(service.name, style: Nx.h2.copyWith(fontSize: 16))),
          ]),
          const SizedBox(height: 12),
          for (final r in service.readings) ...[
            Row(children: [
              Container(width: 3, height: 14, color: Nx.cyan),
              const SizedBox(width: 8),
              Text(r.type, style: Nx.uiSmall.copyWith(color: Nx.cyan, fontSize: 11.5, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(Nx.arDigits(formatRef(r.ref)), style: Nx.uiSmall.copyWith(fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ]),
            const SizedBox(height: 6),
            if (r.hasText)
              Padding(
                padding: const EdgeInsets.only(right: 12, bottom: 12),
                child: Text(
                  r.verses.map((v) => v.t).join(' '),
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: Nx.scripture(size: 16, height: 1.85, color: Nx.ink70),
                ),
              )
            else
              const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
