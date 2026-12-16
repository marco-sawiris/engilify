import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../content/agpeya_content.dart';
import '../../content/models.dart' show ContentSection;
import 'v3.dart';

/// قراءة ساعة من الأجبية في الشكل الجديد: فهرس أجزاء الساعة فوق (كل مزمور
/// بند لوحده، وبعده الإنجيل، وبعده باقي الأجزاء)، والنص تحت، وزرار «التالي».
/// الفهرس بيعلّم الجزء اللي واقف فيه، والضغط على أي بند يوديه على طول.
class V3AgpeyaReadPage extends StatefulWidget {
  const V3AgpeyaReadPage({super.key, required this.entryId, required this.title});

  final String entryId;
  final String title;

  @override
  State<V3AgpeyaReadPage> createState() => _V3AgpeyaReadPageState();
}

class _V3AgpeyaReadPageState extends State<V3AgpeyaReadPage> {
  List<ContentSection> _sections = const [];
  int _i = 0;
  bool _loading = true;
  final _scroll = ScrollController();
  final _indexScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _indexScroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final secs = await AgpeyaContent.sections(widget.entryId) ?? const <ContentSection>[];
    if (!mounted) return;
    setState(() {
      _sections = secs;
      _loading = false;
    });
  }

  void _goTo(int i) {
    if (i < 0 || i >= _sections.length || i == _i) return;
    setState(() => _i = i);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    // الفهرس بيتزحزح عشان البند الحالي يبقى باين.
    if (_indexScroll.hasClients) {
      final w = _indexScroll.position.viewportDimension;
      _indexScroll.animateTo(
        (i * 96.0 - w / 2).clamp(0.0, _indexScroll.position.maxScrollExtent),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    }
  }

  /// عنوان مختصر للبند في الفهرس: «المزمور ٥٠» بدل «المزمور الخمسون».
  String _short(ContentSection s) {
    final t = s.title.trim();
    return t.isEmpty ? 'جزء' : t;
  }

  @override
  Widget build(BuildContext context) {
    final total = _sections.length;
    final cur = total == 0 ? null : _sections[_i];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.ground,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
              child: Row(children: [
                V3Pressable(
                  onTap: () => Navigator.maybePop(context),
                  builder: (p) => Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: V3Claude.shell(radius: 18, pressed: p),
                    child: const Icon(Icons.chevron_right_rounded,
                        size: 22, color: V3.ink),
                  ),
                ),
                const Spacer(),
                V3PillHead(
                  title: widget.title,
                  sub: _loading
                      ? 'بيتحمّل…'
                      : arCount(total, 'جزء واحد', 'جزءان', 'أجزاء', 'جزءًا'),
                  sound: true,
                ),
                const Spacer(),
                const SizedBox(width: 36),
              ]),
            ),
            const SizedBox(height: 10),
            // فهرس الأجزاء
            if (total > 0) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(children: [
                  Text('فهرس الساعة',
                      style: V3.ui(11.5, FontWeight.w600, V3.ink3)),
                  const Spacer(),
                  Text(ltr('${_i + 1} / $total'),
                      style: V3.ui(11.5, FontWeight.w700, V3.cyan)),
                ]),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 34,
                child: ListView.separated(
                  controller: _indexScroll,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: total,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, i) => V3SelectChip(
                    _short(_sections[i]),
                    dense: true,
                    on: i == _i,
                    onTap: () => _goTo(i),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: V3.cyan, strokeWidth: 2))
                  : cur == null
                      ? Center(
                          child: Text('مفيش أجزاء للساعة دي',
                              style: V3.ui(12.5, FontWeight.w500, V3.ink3)))
                      : ListView(
                          controller: _scroll,
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                          children: [
                            Container(
                              padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
                              decoration: V3.card(strong: true),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(cur.title,
                                      style: V3.ui(17, FontWeight.w800, V3.ink)),
                                  const SizedBox(height: 10),
                                  for (final p in cur.paragraphs)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: Text(
                                        tidyPunct(p),
                                        textDirection: TextDirection.rtl,
                                        textAlign: TextAlign.start,
                                        style: TextStyle(
                                          fontFamily: AppState.verseFontFamily,
                                          fontSize: (21 *
                                                  AppState.fontScale.value)
                                              .clamp(13.0, 34.0),
                                          fontWeight: AppState.verseWeight,
                                          height: 1.85,
                                          color: V3.ink,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
            ),
            // التنقل بين الأجزاء
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
              child: Row(children: [
                V3Claude(
                  text: 'السابق',
                  icon: Icons.chevron_right_rounded,
                  height: 40,
                  onTap: _i > 0 ? () => _goTo(_i - 1) : null,
                ),
                const Spacer(),
                V3Claude(
                  text: _i + 1 < total ? 'التالي' : 'خلصت الساعة',
                  icon: Icons.chevron_left_rounded,
                  height: 40,
                  fill: false,
                  on: _i + 1 < total,
                  onTap: _i + 1 < total ? () => _goTo(_i + 1) : null,
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
