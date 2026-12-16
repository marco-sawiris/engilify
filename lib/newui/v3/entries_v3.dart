import 'package:flutter/material.dart';

import 'v3.dart';

/// الأصحاحات: شبكة أرقام بستايل كلود، والمقروء منها معلّم.
class V3Chapters extends StatelessWidget {
  final VoidCallback? onBack;
  final ValueChanged<int>? onItem;
  final VoidCallback? onSearch;
  final int navActive;
  final ValueChanged<int>? onNav;
  final String bookName;
  final int chapterCount;
  final Set<int> read;
  final int? resumeAt;
  const V3Chapters({
    this.onBack,
    this.onItem,
    this.onSearch,
    this.navActive = 4,
    this.onNav,
    super.key,
    this.bookName = '',
    this.chapterCount = 0,
    this.read = const {},
    this.resumeAt,
  });

  @override
  Widget build(BuildContext context) {
    final next = resumeAt ?? (read.isEmpty ? 1 : (read.reduce((a, b) => a > b ? a : b) + 1));
    final safeNext = next > chapterCount ? chapterCount : next;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.ground,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 92),
                children: [
                  Row(children: [
                    GestureDetector(
                      onTap: onBack,
                      child: const Icon(Icons.chevron_left_rounded,
                          size: 26, color: V3.ink2),
                    ),
                    const Spacer(),
                    V3PillHead(
                      title: bookName,
                      sub: arCount(chapterCount, 'أصحاح واحد', 'أصحاحان', 'أصحاحات', 'أصحاحًا'),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: onSearch,
                      child: const Icon(Icons.search_rounded, size: 21, color: V3.ink2),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    decoration: V3.card(strong: true),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(western('كمّل من الإصحاح $safeNext'),
                              style: V3.ui(13, FontWeight.w700, V3.ink)),
                          const SizedBox(height: 2),
                          Text(
                              'مقروء: ${arCount(read.length, 'أصحاح واحد', 'أصحاحان', 'أصحاحات', 'أصحاحًا')}',
                              style: V3.ui(10, FontWeight.w500, V3.ink3, h: 1.9)),
                        ]),
                      ),
                      V3Claude(text: 'كمّل', height: 36, icon: Icons.play_arrow_rounded),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 9,
                    runSpacing: 9,
                    children: [
                      for (var i = 1; i <= chapterCount; i++)
                        _ChapterTile(n: i, isRead: read.contains(i), isNext: i == safeNext),
                    ],
                  ),
                ],
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  final int n;
  final bool isRead;
  final bool isNext;
  const _ChapterTile({required this.n, this.isRead = false, this.isNext = false});

  @override
  Widget build(BuildContext context) {
    final accent = isNext;
    return Container(
      width: 50,
      height: 50,
      decoration: V3Claude.row(radius: 15, on: accent),
      child: Center(
        child: Text(isolateDigits('$n'),
            style: V3.ui(14, FontWeight.w800, accent ? V3.cyan : V3.ink)),
      ),
    );
  }
}

/// الدخول للموديول: عنوان الموديول وصفوف مداخله.
class V3Module extends StatelessWidget {
  final VoidCallback? onBack;
  final ValueChanged<int>? onItem;
  final VoidCallback? onSearch;
  final int navActive;
  final ValueChanged<int>? onNav;
  final String title;
  final String sub;
  final IconData icon;
  /// (العنوان، السطر التحتي، فيه نص؟)
  final List<(String, String, bool)> rows;
  const V3Module({
    this.onBack,
    this.onItem,
    this.onSearch,
    this.navActive = 4,
    this.onNav,
    super.key,
    this.title = '',
    this.sub = '',
    this.icon = Icons.menu_book_rounded,
    this.rows = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.ground,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 92),
                children: [
                  Row(children: [
                    GestureDetector(
                      onTap: onBack,
                      child: const Icon(Icons.chevron_left_rounded,
                          size: 26, color: V3.ink2),
                    ),
                    const Spacer(),
                    V3PillHead(title: title, sub: sub),
                    const Spacer(),
                    GestureDetector(
                      onTap: onSearch,
                      child: const Icon(Icons.search_rounded, size: 21, color: V3.ink2),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                    decoration: V3.card(strong: true),
                    child: Row(children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: V3.cyan.withValues(alpha: 0.12),
                          border: Border.all(color: V3.cyan.withValues(alpha: 0.45)),
                        ),
                        child: Icon(icon, size: 19, color: V3.cyan),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(western(title), style: V3.ui(13.5, FontWeight.w700, V3.ink)),
                          const SizedBox(height: 2),
                          Text(western(sub), style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                        ]),
                      ),
                      V3ClaudeChip(
                          arCount(rows.length, 'مدخل واحد', 'مدخلان', 'مداخل', 'مدخلًا')),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < rows.length; i++) ...[
                    GestureDetector(
                      onTap: onItem == null ? null : () => onItem!(i),
                      child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
                      decoration: V3Claude.row(radius: 16),
                      child: Row(children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            color: V3.cyan.withValues(alpha: 0.10),
                            border: Border.all(color: V3.cyan.withValues(alpha: 0.35)),
                          ),
                          child: Center(
                            child: Text(isolateDigits('${i + 1}'),
                                style: V3.ui(11, FontWeight.w700, V3.cyan)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(western(rows[i].$1),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: V3.ui(13, FontWeight.w700, V3.ink)),
                            if (rows[i].$2.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(western(rows[i].$2),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: V3.ui(10, FontWeight.w500, V3.ink3)),
                            ],
                          ]),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.chevron_right_rounded, size: 18, color: V3.ink3),
                      ]),
                    ),
                    ),
                    const SizedBox(height: 7),
                  ],
                ],
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}

/// التسبيحات: أقسام الإبصلمودية بعدد ألحانها.
class V3Psalmody extends StatelessWidget {
  final VoidCallback? onBack;
  final ValueChanged<int>? onItem;
  final VoidCallback? onSearch;
  final int navActive;
  final ValueChanged<int>? onNav;
  /// (العنوان، العدد، الأيقونة)
  final List<(String, int, IconData)> cats;
  final String dayLabel;
  const V3Psalmody({
    this.onBack,
    this.onItem,
    this.onSearch,
    this.navActive = 4,
    this.onNav,super.key, this.cats = const [], this.dayLabel = ''});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.ground,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 92),
                children: [
                  Row(children: [
                    GestureDetector(
                      onTap: onBack,
                      child: const Icon(Icons.chevron_left_rounded,
                          size: 26, color: V3.ink2),
                    ),
                    const Spacer(),
                    V3PillHead(title: 'التسبيحات', sub: dayLabel.isEmpty ? 'الإبصلمودية' : dayLabel),
                    const Spacer(),
                    GestureDetector(
                      onTap: onSearch,
                      child: const Icon(Icons.search_rounded, size: 21, color: V3.ink2),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
                    decoration: V3.card(strong: true),
                    child: Row(children: [
                      const V3ClaudeRound(Icons.play_arrow_rounded, size: 42),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('ابدأ التسبحة', style: V3.ui(13.5, FontWeight.w700, V3.ink)),
                          const SizedBox(height: 2),
                          Text('من أولها بالترتيب الكنسي',
                              style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                        ]),
                      ),
                      V3Claude(text: 'تشغيل', height: 34, icon: Icons.graphic_eq_rounded),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  for (final c in cats) ...[
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      decoration: V3Claude.row(radius: 16),
                      child: Row(children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            color: V3.cyan.withValues(alpha: 0.10),
                            border: Border.all(color: V3.cyan.withValues(alpha: 0.40)),
                          ),
                          child: Icon(c.$3, size: 17, color: V3.cyan),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(western(c.$1),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: V3.ui(13, FontWeight.w700, V3.ink)),
                        ),
                        V3ClaudeChip(arCount(c.$2, 'لحن واحد', 'لحنان', 'ألحان', 'لحنًا')),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded, size: 18, color: V3.ink3),
                      ]),
                    ),
                    const SizedBox(height: 7),
                  ],
                ],
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}
