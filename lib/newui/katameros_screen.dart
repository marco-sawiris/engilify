import 'package:flutter/material.dart';

import '../content/local_content.dart';
import '../content/models.dart' show ContentSection;
import 'tokens.dart';
import 'widgets.dart';

/// القطمارس بالواجهة الجديدة، من الداتا المحلية جوه التطبيق:
/// ٢٦ مدخل — ١٣ شهر للأيام + ١٣ شهر للآحاد — وكل مدخل مقسوم بأقسامه
/// («اليوم ١ من توت» / «الأحد ١ من توت») بنصوصها الكاملة.
class KatamerosNxScreen extends StatefulWidget {
  const KatamerosNxScreen({super.key});

  @override
  State<KatamerosNxScreen> createState() => _KatamerosNxScreenState();
}

class _KatamerosNxScreenState extends State<KatamerosNxScreen> {
  List<Map<String, dynamic>> _index = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    LocalContent.index('katamars').then((x) {
      if (!mounted) return;
      setState(() {
        _index = x;
        _loading = false;
      });
    });
  }

  List<Map<String, dynamic>> _group(String cat) =>
      [for (final e in _index) if (e['category'] == cat) e];

  @override
  Widget build(BuildContext context) {
    final days = _group('katamars_days');
    final sundays = _group('katamars_sundays');
    return NxScaffold(
      title: 'القطمارس',
      subtitle: _index.isEmpty ? null : '${_index.length} مدخل',
      showBack: true,
      child: _loading
          ? const Center(child: CircularProgressIndicator(color: Nx.cyan))
          : ListView(
              padding: const EdgeInsets.fromLTRB(Nx.gutter, 14, Nx.gutter, 26),
              children: [
                if (_index.isEmpty)
                  NxGlassCard(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      'داتا القطمارس مش متخزنة على الجهاز.',
                      style: Nx.ui.copyWith(
                          fontSize: 13.5, height: 1.7, color: Nx.ink70),
                    ),
                  )
                else ...[
                  const NxSectionLabel('أيام الشهر'),
                  const SizedBox(height: 10),
                  for (final e in days) ...[
                    _MonthRow(entry: e, unit: 'يوم'),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 14),
                  const NxSectionLabel('آحاد الشهر'),
                  const SizedBox(height: 10),
                  for (final e in sundays) ...[
                    _MonthRow(entry: e, unit: 'أحد'),
                    const SizedBox(height: 8),
                  ],
                ],
              ],
            ),
    );
  }
}

/// صف شهر واحد في الفهرس: العنوان زي ما هو في الداتا، وعدد أقسامه.
class _MonthRow extends StatelessWidget {
  final Map<String, dynamic> entry;
  final String unit;
  const _MonthRow({required this.entry, required this.unit});

  @override
  Widget build(BuildContext context) {
    final title = entry['title'] as String? ?? '';
    final n = entry['count'] as int? ?? 0;
    return NxGlassCard(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => KatamerosMonthNxScreen(
            entryId: entry['id'] as String,
            title: title,
          ),
        ),
      ),
      child: Row(children: [
        const Icon(Icons.event_note_rounded, size: 18, color: Nx.cyan),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: Nx.ui.copyWith(
                fontSize: 14.5, fontWeight: FontWeight.w600, color: Nx.ink),
          ),
        ),
        const SizedBox(width: 8),
        Text('$n $unit',
            style: Nx.ui.copyWith(fontSize: 11.5, color: Nx.ink70)),
        const SizedBox(width: 4),
        const Icon(Icons.chevron_left_rounded, size: 18, color: Nx.ink70),
      ]),
    );
  }
}

/// أقسام شهر واحد: «اليوم ١ من توت»، «اليوم ٢ من توت»…
class KatamerosMonthNxScreen extends StatefulWidget {
  final String entryId;
  final String title;
  const KatamerosMonthNxScreen(
      {super.key, required this.entryId, required this.title});

  @override
  State<KatamerosMonthNxScreen> createState() =>
      _KatamerosMonthNxScreenState();
}

class _KatamerosMonthNxScreenState extends State<KatamerosMonthNxScreen> {
  List<ContentSection>? _sections;

  @override
  void initState() {
    super.initState();
    LocalContent.sections('katamars', widget.entryId).then((s) {
      if (mounted) setState(() => _sections = s ?? const []);
    });
  }

  @override
  Widget build(BuildContext context) {
    final secs = _sections;
    return NxScaffold(
      title: widget.title,
      subtitle: secs == null ? null : '${secs.length} قسم',
      showBack: true,
      child: secs == null
          ? const Center(child: CircularProgressIndicator(color: Nx.cyan))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(Nx.gutter, 14, Nx.gutter, 26),
              itemCount: secs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (c, i) {
                final s = secs[i];
                return NxGlassCard(
                  padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                  onTap: () => Navigator.push(
                    c,
                    MaterialPageRoute(
                      builder: (_) => KatamerosSectionNxScreen(
                        monthTitle: widget.title,
                        section: s,
                      ),
                    ),
                  ),
                  child: Row(children: [
                    Container(width: 3, height: 16, color: Nx.cyan),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.title,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: Nx.ui.copyWith(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: Nx.ink),
                      ),
                    ),
                    Text('${s.paragraphs.length} فقرة',
                        style:
                            Nx.ui.copyWith(fontSize: 11.5, color: Nx.ink70)),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_left_rounded,
                        size: 18, color: Nx.ink70),
                  ]),
                );
              },
            ),
    );
  }
}

/// نص قسم واحد: كل فقرة، ولو فيها «اسم الجزء:» بيبان كعنوان صغير فوقها.
class KatamerosSectionNxScreen extends StatelessWidget {
  final String monthTitle;
  final ContentSection section;
  const KatamerosSectionNxScreen(
      {super.key, required this.monthTitle, required this.section});

  @override
  Widget build(BuildContext context) {
    return NxScaffold(
      title: section.title,
      subtitle: monthTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 14, Nx.gutter, 30),
        children: [
          NxGlassCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final p in section.paragraphs) _Paragraph(text: p),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  final String text;
  const _Paragraph({required this.text});

  @override
  Widget build(BuildContext context) {
    final i = text.indexOf(':');
    final hasLabel = i > 0 && i <= 40 && !text.substring(0, i).contains('\n');
    final label = hasLabel ? text.substring(0, i).trim() : null;
    final body = hasLabel ? text.substring(i + 1).trim() : text;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                label,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: Nx.ui.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Nx.cyan),
              ),
            ),
          Text(
            body,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: Nx.scripture(size: 15, height: 1.95, color: Nx.ink),
          ),
        ],
      ),
    );
  }
}
