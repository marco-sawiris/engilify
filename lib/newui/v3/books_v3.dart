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

  /// عرض الأسفار: list / compact (مستطيلات ٢ في السطر) / grid (٣) / squares (٤).
  final String layout;
  final ValueChanged<String>? onLayout;
  const V3Books({
    super.key,
    this.title = 'الكتاب المقدس',
    this.sub = '٦٦ سفرًا · العهدان',
    this.books = const [],
    this.tab = 1,
    this.searchHint = 'ابحث في الأسفار أو الأصحاحات',
    this.layout = 'list',
    this.onLayout,
    this.onBack,
    this.onTab,
    this.onBook,
    this.onSearch,
    this.onBookmarks,
    this.navActive = 1,
    this.onNav,
  });

  /// الأفعال (فاضي = العنصر مش بيتضغط).
  final VoidCallback? onBack;
  final ValueChanged<int>? onTab;
  final ValueChanged<int>? onBook;
  final VoidCallback? onSearch;
  final VoidCallback? onBookmarks;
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
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 92),
                children: [
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    const Spacer(),
                    Flexible(
                        flex: 5,
                        child: V3PillHead(title: title, sub: sub)),
                    const Spacer(),
                    V3IconBtn(Icons.search_rounded, onTap: onSearch),
                    const SizedBox(width: 12),
                    V3IconBtn(Icons.bookmark_border_rounded, onTap: onBookmarks),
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
                  _LayoutBar(layout: layout, onPick: onLayout),
                  const SizedBox(height: 12),
                  ..._booksBody(),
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


extension _BooksBody on V3Books {
  List<Widget> _booksBody() {
    if (layout == 'list') {
      return [
        for (var bi = 0; bi < books.length; bi++) ...[
          V3Pressable(
            onTap: onBook == null ? null : () => onBook!(bi),
            builder: (pressed) => _BookRow(books[bi],
                pressed: pressed,
                onTap: onBook == null ? null : () => onBook!(bi)),
          ),
          const SizedBox(height: 8),
        ],
      ];
    }
    final cols = switch (layout) {
      'compact' => 2,
      'grid' => 3,
      'squares' => 4,
      _ => 2,
    };
    final onImage = layout != 'list';
    return [
      LayoutBuilder(
        builder: (context, c) {
          const gap = 9.0;
          final w = (c.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (var bi = 0; bi < books.length; bi++)
                SizedBox(
                  width: w,
                  child: V3Pressable(
                    onTap: onBook == null ? null : () => onBook!(bi),
                    builder: (pressed) => _BookTile(books[bi],
                        pressed: pressed, cols: cols, nameOnImage: onImage),
                  ),
                ),
            ],
          );
        },
      ),
    ];
  }
}

/// شريط أشكال العرض الأربعة (مستطيلات ٢ / قائمة / مربعات ٤ / مصغّرات ٣).
class _LayoutBar extends StatelessWidget {
  final String layout;
  final ValueChanged<String>? onPick;
  const _LayoutBar({required this.layout, this.onPick});
  static const _kinds = ['compact', 'list', 'squares', 'grid'];
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      for (final k in _kinds) ...[
        V3Pressable(
          onTap: onPick == null ? null : () => onPick!(k),
          builder: (p) => Container(
            width: 38,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: layout == k ? V3.cyan.withValues(alpha: 0.14) : null,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: layout == k ? V3.cyan.withValues(alpha: 0.55) : V3.cardLine),
            ),
            child: CustomPaint(
              size: const Size(16, 16),
              painter: _GlyphPainter(k, layout == k ? V3.cyan : V3.ink3),
            ),
          ),
        ),
        const SizedBox(width: 8),
      ],
    ]);
  }
}

class _GlyphPainter extends CustomPainter {
  final String kind;
  final Color color;
  _GlyphPainter(this.kind, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    void r(double x, double y, double w, double h) =>
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h),
            const Radius.circular(1.2)), p);
    if (kind == 'compact') {
      // مستطيلين عريضين، واحد فوق التاني
      r(0, 1, size.width, 6);
      r(0, 9, size.width, 6);
    } else if (kind == 'list') {
      // ٣ صفوف رفيعة
      for (var i = 0; i < 3; i++) {
        r(0, i * 6.0, size.width, 3.4);
      }
    } else if (kind == 'squares') {
      // ٤ مربعات ٢×٢ كبيرة
      r(0, 0, 7, 7);
      r(9, 0, 7, 7);
      r(0, 9, 7, 7);
      r(9, 9, 7, 7);
    } else {
      // مصغّرات ٣×٣
      for (var y = 0; y < 3; y++) {
        for (var x = 0; x < 3; x++) {
          r(x * 5.6, y * 5.6, 4.2, 4.2);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter old) =>
      old.kind != kind || old.color != color;
}

class _BookRow extends StatelessWidget {
  final (String, int, bool, String) b;
  final bool pressed;
  final VoidCallback? onTap;
  const _BookRow(this.b, {this.pressed = false, this.onTap});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: V3Claude.shell(radius: 16, pressed: pressed),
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
        V3ClaudeRound(Icons.chevron_right_rounded, size: 30, onTap: onTap),
      ]),
    );
  }
}

/// كارت السفر في أوضاع الشبكة: ٢ مستطيلات / ٣ مصغّرات / ٤ مربعات.
/// الاسم بيتكتب فوق الصورة نفسها من غير شريط كحلي تحتها.
class _BookTile extends StatelessWidget {
  final (String, int, bool, String) b;
  final bool pressed;
  final int cols;
  final bool nameOnImage;
  const _BookTile(this.b,
      {this.pressed = false, this.cols = 2, this.nameOnImage = true});

  @override
  Widget build(BuildContext context) {
    final ratio = switch (cols) { 2 => 16 / 9, 3 => 4 / 3, _ => 1.0 };
    final nameSize = switch (cols) { 2 => 13.0, 3 => 10.0, _ => 8.8 };
    final chapSize = switch (cols) { 2 => 9.5, 3 => 9.0, _ => 8.0 };
    return Container(
      decoration: V3Claude.shell(radius: 18, pressed: pressed),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: ratio,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset(
            b.$4,
            fit: BoxFit.cover,
            alignment: Alignment.centerLeft,
            errorBuilder: (_, __, ___) => Container(
              color: V3.cyan.withValues(alpha: 0.10),
              child: const Icon(Icons.menu_book_rounded, size: 22, color: V3.cyan),
            ),
          ),
          // تعتيم سفلي خفيف باشر الاسم يتقري، من غير شريط كحلي
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  V3.ground.withValues(alpha: 0.45),
                  V3.ground.withValues(alpha: 0.93),
                ],
                stops: const [0.38, 0.62, 1],
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(8, 0, 8, cols >= 4 ? 8 : 7),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(b.$1,
                        maxLines: cols >= 3 ? 2 : 1,
                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                        style: V3.ui(nameSize, FontWeight.w700, V3.ink, h: 1.3)
                            .copyWith(shadows: const [
                          Shadow(
                              color: Color(0xCC000000),
                              blurRadius: 6,
                              offset: Offset(0, 1)),
                        ])),
                    if (cols <= 3)
                      Row(children: [
                        Text(
                            arCount(b.$2, 'أصحاح واحد', 'أصحاحان',
                                'أصحاحات', 'أصحاحًا'),
                            style: V3.ui(chapSize, FontWeight.w500, V3.ink3)),
                        const Spacer(),
                        if (b.$3)
                          const Icon(Icons.graphic_eq_rounded,
                              size: 12, color: V3.cyan),
                      ]),
                  ]),
            ),
          ),
        ]),
      ),
    );
  }
}
