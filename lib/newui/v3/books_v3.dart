import 'package:flutter/material.dart';

import 'v3.dart';

/// قائمة الأسفار بالشكل الجديد: pill علوي، سيجمنت عهدين، وصفوف أسفار
/// كل صف فيه اسم السفر وعدد الأصحاحات وزر اختيار بشكل كلود.
class V3Books extends StatelessWidget {
  final String title;
  final String sub;
  /// (اسم السفر، عدد الأصحاحات، متاح بالصوت)
  final List<(String, int, bool, String)> books; // (الاسم، الأصحاحات، فيه صوت؟، صورة السفر)
  final int tab; // 0 العهد القديم، 1 العهد الجديد
  final String searchHint;
  const V3Books({
    super.key,
    this.title = 'الكتاب المقدس',
    this.sub = '٦٦ سفرًا · العهدان',
    this.books = const [],
    this.tab = 1,
    this.searchHint = 'ابحث في الأسفار أو الأصحاحات',
    this.onBack,
    this.onTab,
    this.onBook,
    this.onSearch,
    this.navActive = 1,
    this.onNav,
  });

  /// الأفعال (فاضي = العنصر مش بيتضغط).
  final VoidCallback? onBack;
  final ValueChanged<int>? onTab;
  final ValueChanged<int>? onBook;
  final VoidCallback? onSearch;
  final int navActive;
  final ValueChanged<int>? onNav;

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
                      child: const Icon(Icons.search_rounded,
                          size: 21, color: V3.ink2),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.bookmark_border_rounded, size: 21, color: V3.ink2),
                  ]),
                  const SizedBox(height: 12),
                  // خانة بحث بشكل كلود
                  Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: V3Claude.shell(radius: 21),
                    child: Row(children: [
                      const Icon(Icons.search_rounded, size: 18, color: V3.ink2),
                      const SizedBox(width: 8),
                      Text(searchHint, style: V3.ui(12, FontWeight.w500, V3.ink3)),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  V3ClaudeSeg(
                      items: const ['العهد القديم', 'العهد الجديد'],
                      active: tab,
                      onPick: onTab),
                  const SizedBox(height: 14),
                  for (var bi = 0; bi < books.length; bi++) ...[
                    GestureDetector(
                      onTap: onBook == null ? null : () => onBook!(bi),
                      child: _BookRow(books[bi]),
                    ),
                    const SizedBox(height: 8),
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

class _BookRow extends StatelessWidget {
  final (String, int, bool, String) b;
  const _BookRow(this.b);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: V3Claude.row(radius: 16),
      child: Row(children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: V3.cardLine),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              b.$4,
              fit: BoxFit.cover,
              // فن السفر الشخصية على شمال الصورة، فبناخد المربع الشمال
              alignment: Alignment.centerLeft,
              errorBuilder: (_, __, ___) => Container(
                color: V3.cyan.withValues(alpha: 0.10),
                child: const Icon(Icons.menu_book_rounded, size: 18, color: V3.cyan),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(western(b.$1), style: V3.ui(14, FontWeight.w700, V3.ink)),
            const SizedBox(height: 2),
            Text(arCount(b.$2, 'أصحاح واحد', 'أصحاحان', 'أصحاحات', 'أصحاحًا'),
                style: V3.ui(11.5, FontWeight.w500, V3.ink3, h: 1.9)),
          ]),
        ),
        const SizedBox(width: 8),
        if (b.$3) const V3ClaudeChip('صوت', icon: Icons.graphic_eq_rounded),
        const SizedBox(width: 8),
        const V3ClaudeRound(Icons.chevron_right_rounded, size: 30),
      ]),
    );
  }
}
