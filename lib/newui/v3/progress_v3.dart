import 'package:flutter/material.dart';

import 'v3.dart';

/// الآيات الملوّنة (Highlights) بالشكل الجديد.
class V3Highlights extends StatelessWidget {
  final VoidCallback? onBack;
  final int navActive;
  final ValueChanged<int>? onNav;
  /// (المرجع، نص الآية، لون العلامة)
  final List<(String, String, Color)> items;
  /// الضغط على صف = يفتح الآية نفسها.
  final ValueChanged<int>? onItem;
  const V3Highlights({
    this.onBack,
    this.onItem,
    this.navActive = 4,
    this.onNav,super.key, this.items = const []});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(120)),
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    const Spacer(),
                    V3PillHead(
                      title: 'الآيات الملوّنة',
                      sub: items.isEmpty
                          ? null
                          : arCount(items.length, 'آية واحدة', 'آيتان', 'آيات', 'آية'),
                    ),
                    const Spacer(),
                    const SizedBox(width: 26),
                  ]),
                  const SizedBox(height: 14),
                  if (items.isEmpty)
                    V3GlassBox(
                      padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(22), V3.h(18), V3.h(22)),
                      decoration: V3.card(strong: true),
                      child: Column(children: [
                        const V3ClaudeRound(Icons.brush_rounded, size: 52),
                        const SizedBox(height: 12),
                        Text('لسه مفيش آيات ملوّنة', style: V3.ui(15, FontWeight.w700, V3.ink)),
                        const SizedBox(height: 4),
                        Text(
                            'علّم أي آية أثناء القراءة بلون، وهتلاقيها هنا بترتيبها.',
                            textAlign: TextAlign.center,
                            style: V3.ui(11.5, FontWeight.w500, V3.ink2, h: 1.85)),
                        const SizedBox(height: 14),
                        const V3Claude(text: 'افتح الكتاب المقدس', icon: Icons.menu_book_rounded, height: 38),
                      ]),
                    )
                  else
                    for (var ii = 0; ii < items.length; ii++) ...[
                      V3Pressable(
                        glass: false,
                        onTap: onItem == null ? null : () => onItem!(ii),
                        builder: (pressed) => V3GlassBox(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                        decoration: V3Claude.row(radius: 8, pressed: pressed),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(color: items[ii].$3, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 6),
                            Text(western(items[ii].$1), style: V3.ui(11.5, FontWeight.w700, V3.ink)),
                            const Spacer(),
                            Icon(Icons.chevron_right_rounded, size: 18, color: V3.ink3),
                          ]),
                          const SizedBox(height: 8),
                          Text(western(items[ii].$2),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: V3.ui(11.5, FontWeight.w500, V3.ink2, h: 1.9)),
                        ]),
                      )),
                      const SizedBox(height: 8),
                    ],
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}

/// «تقدمي»: إجمالي القراءة وتقدّم كل سفر.
class V3Progress extends StatelessWidget {
  final VoidCallback? onBack;
  final int navActive;
  final ValueChanged<int>? onNav;
  final int readChapters;
  final int totalChapters;
  /// (اسم السفر، مقروء، إجمالي، صورة السفر)
  final List<(String, int, int, String)> books;
  const V3Progress({
    this.onBack,
    this.navActive = 4,
    this.onNav,
    super.key,
    this.readChapters = 0,
    this.totalChapters = 0,
    this.books = const [],
  });

  @override
  Widget build(BuildContext context) {
    final pct = totalChapters == 0 ? 0.0 : readChapters / totalChapters;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(120)),
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    const Spacer(),
                    const V3PillHead(title: 'تقدّمي', sub: 'القراءة الكاملة'),
                    const Spacer(),
                    const SizedBox(width: 26),
                  ]),
                  const SizedBox(height: 14),
                  V3GlassBox(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    decoration: V3.card(strong: true),
                    child: Column(children: [
                      Text(isolateDigits('${(pct * 100).round()}%'),
                          style: V3.ui(30, FontWeight.w800, V3.cyan, h: 1.2)),
                      const SizedBox(height: 4),
                      Text(
                          ltr('$readChapters / $totalChapters'),
                          style: V3.ui(11, FontWeight.w500, V3.ink3, h: 2.0)),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 7,
                          backgroundColor: const Color(0xFF12325A),
                          valueColor: const AlwaysStoppedAnimation(V3.cyan),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  for (final b in books) ...[
                    V3GlassBox(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      decoration: V3Claude.row(radius: 16),
                      child: Row(children: [
                        // صورة السفر مربع بحواف دائرية ٨ زي الزرار، والصورة
                        // كاملة مش مقصوصة (ماركو ٢٣/١٢).
                        Container(
                          width: V3.h(38),
                          height: V3.h(38),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: V3.cardLine),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            // تملأ المربع من غير فراغ أسود (ماركو ٢٣/١٢).
                            child:
                                Image.asset(b.$4, fit: BoxFit.cover),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Text(western(b.$1), style: V3.ui(12.5, FontWeight.w700, V3.ink)),
                              const Spacer(),
                              Text(ltr('${b.$2} / ${b.$3}'),
                                  style: V3.ui(10, FontWeight.w600, V3.ink3, h: 1.9)),
                            ]),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: b.$3 == 0 ? 0 : b.$2 / b.$3,
                                minHeight: 4,
                                backgroundColor: const Color(0xFF12233F),
                                valueColor: const AlwaysStoppedAnimation(V3.cyan),
                              ),
                            ),
                          ]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 8),
                  ],
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}
