import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../bible.dart';
import '../../reader_images.dart';
import 'v3.dart';

/// قائمة الأسفار بالشكل الجديد: pill علوي، سيجمنت عهدين، وصفوف أسفار
/// كل صف فيه اسم السفر وعدد الأصحاحات وزر اختيار بشكل كلود.
/// إجمالي القراءة للكتاب كله — من [AppState.readChapters] نفسها.
class V3ReadProgress {
  final int otRead, otTotal, ntRead, ntTotal;
  const V3ReadProgress({
    required this.otRead,
    required this.otTotal,
    required this.ntRead,
    required this.ntTotal,
  });
  int get read => otRead + ntRead;
  int get total => otTotal + ntTotal;

  /// من [AppState.readChapters] الحقيقية — نفس حساب الشاشة القديمة.
  static V3ReadProgress fromAppState() {
    var otT = 0, ntT = 0, otR = 0, ntR = 0;
    for (var i = 0; i < Bible.books.length; i++) {
      final b = Bible.books[i];
      if (b.ot) {
        otT += b.chapterCount;
      } else {
        ntT += b.chapterCount;
      }
      for (var c = 1; c <= b.chapterCount; c++) {
        if (!AppState.isRead(i, c)) continue;
        if (b.ot) {
          otR++;
        } else {
          ntR++;
        }
      }
    }
    return V3ReadProgress(
        otRead: otR, otTotal: otT, ntRead: ntR, ntTotal: ntT);
  }
}

/// اختصارات الأسفار — من جدول ماركو (١٩/١٢) حرفيًا، والسبعة الزيادة
/// اختصارات مقترحة بنفس الأسلوب (مستنية موافقته).
const Map<String, String> kBookAbbr = {
  // العهد القديم
  'التكوين': 'تك', 'الخروج': 'خر', 'اللاويين': 'لا', 'العدد': 'عد',
  'التثنية': 'تث', 'يشوع': 'يش', 'القضاة': 'قض', 'راعوث': 'را',
  'صموئيل الأول': '1صم', 'صموئيل الثاني': '2صم',
  'الملوك الأول': '1مل', 'الملوك الثاني': '2مل',
  'أخبار الأيام الأول': '1أخ', 'أخبار الأيام الثاني': '2أخ',
  'عزرا': 'عز', 'نحميا': 'نح', 'أستير': 'أس', 'أيوب': 'أي',
  'المزامير': 'مز', 'الأمثال': 'أم', 'الجامعة': 'جا',
  'نشيد الأنشاد': 'نش', 'إشعياء': 'إش', 'إرميا': 'إر',
  'مراثي إرميا': 'مرا', 'حزقيال': 'حز', 'دانيال': 'دا',
  'هوشع': 'هو', 'يوئيل': 'يؤ', 'عاموس': 'عا', 'عوبديا': 'عو',
  'يونان': 'يون', 'ميخا': 'مي', 'ناحوم': 'نا', 'حبقوق': 'حب',
  'صفنيا': 'صف', 'حجي': 'حج', 'زكريا': 'زك', 'ملاخي': 'ملا',
  // العهد الجديد
  'متى': 'مت', 'مرقس': 'مر', 'لوقا': 'لو', 'يوحنا': 'يو',
  'أعمال الرسل': 'أع', 'رومية': 'رو',
  'كورنثوس الأولى': '1كو', 'كورنثوس الثانية': '2كو',
  'غلاطية': 'غلا', 'أفسس': 'أف', 'فيلبي': 'في', 'كولوسي': 'كو',
  'تسالونيكي الأولى': '1تس', 'تسالونيكي الثانية': '2تس',
  'تيموثاوس الأولى': '1تي', 'تيموثاوس الثانية': '2تي',
  'تيطس': 'تي', 'فليمون': 'فل', 'العبرانيين': 'عب', 'يعقوب': 'يع',
  'بطرس الأولى': '1بط', 'بطرس الثانية': '2بط',
  'يوحنا الأولى': '1يو', 'يوحنا الثانية': '2يو', 'يوحنا الثالثة': '3يو',
  'يهوذا': 'يه', 'رؤيا يوحنا': 'رؤ',
  // الأسفار القانونية الثانية (مش في جدول ماركو — مقترحات)
  'طوبيا': 'طو', 'يهوديت': 'يهد', 'الحكمة': 'حك',
  'يشوع بن سيراخ': 'سي', 'باروخ': 'با',
  'المكابيين الأول': '1مك', 'المكابيين الثاني': '2مك',
};

/// أقسام العهد القديم بأسماء أسفارها (ترتيب ماركو ١٩/١٢).
const kBibleSectionsOT = <(String, List<String>)>[
  ('الشريعة', ['التكوين', 'الخروج', 'اللاويين', 'العدد', 'التثنية']),
  ('التاريخية', [
    'يشوع', 'القضاة', 'راعوث', 'صموئيل الأول', 'صموئيل الثاني',
    'الملوك الأول', 'الملوك الثاني', 'أخبار الأيام الأول',
    'أخبار الأيام الثاني', 'عزرا', 'نحميا', 'أستير',
    'طوبيا', 'يهوديت', 'المكابيين الأول', 'المكابيين الثاني',
  ]),
  ('الشعرية والحكمية', [
    'أيوب', 'المزامير', 'الأمثال', 'الجامعة', 'نشيد الأنشاد',
    'الحكمة', 'يشوع بن سيراخ',
  ]),
  ('النبوية', [
    'إشعياء', 'إرميا', 'مراثي إرميا', 'باروخ', 'حزقيال', 'دانيال',
    'هوشع', 'يوئيل', 'عاموس', 'عوبديا', 'يونان', 'ميخا',
    'ناحوم', 'حبقوق', 'صفنيا', 'حجي', 'زكريا', 'ملاخي',
  ]),
];

/// أقسام العهد الجديد (تقسيمة ماركو المعتمدة ١٩/١٢: ٨ أقسام في الكتاب،
/// ٤ في كل عهد، ومفيش قسم «أعمال الرسل» لوحده).
const kBibleSectionsNT = <(String, List<String>)>[
  ('الأناجيل وأعمال الرسل', ['متى', 'مرقس', 'لوقا', 'يوحنا', 'أعمال الرسل']),
  ('رسائل بولس', [
    'رومية', 'كورنثوس الأولى', 'كورنثوس الثانية', 'غلاطية', 'أفسس',
    'فيلبي', 'كولوسي', 'تسالونيكي الأولى', 'تسالونيكي الثانية',
    'تيموثاوس الأولى', 'تيموثاوس الثانية', 'تيطس', 'فليمون', 'العبرانيين',
  ]),
  ('الرسائل الجامعة', [
    'يعقوب', 'بطرس الأولى', 'بطرس الثانية', 'يوحنا الأولى',
    'يوحنا الثانية', 'يوحنا الثالثة', 'يهوذا',
  ]),
  ('الرؤيا', ['رؤيا يوحنا']),
];

class V3Books extends StatelessWidget {
  final String title;
  final String sub;
  /// (اسم السفر، عدد الأصحاحات، متاح بالصوت)
  final List<(String, int, bool, String)> books; // (الاسم، الأصحاحات، فيه صوت؟، صورة السفر)
  final int tab; // 0 العهد القديم، 1 العهد الجديد، 2 الأسفار القانونية الثانية

  /// القراء المتاحين لكل سفر: اسم السفر → أسماء القراء اللي ليهم تسجيل.
  final Map<String, List<String>> readers;

  /// إصحاحات مقروءة لكل سفر: اسم السفر → العدد (٠ = لسه ما اتقراش).
  final Map<String, int> read;

  /// صف «تقدمك في الكتاب» فوق القايمة (زي القديم).
  final V3ReadProgress? progress;
  final String searchHint;

  /// أقسام القايمة بترتيب ظهورها: (عنوان القسم، عدد أسفاره).
  /// فاضية = قايمة من غير أقسام.
  final List<(String, int)> groups;

  /// عرض الأسفار: list / compact (مستطيلات ٢ في السطر) / grid (٣) / squares (٤).
  final String layout;
  final ValueChanged<String>? onLayout;
  const V3Books({
    super.key,
    this.title = 'الكتاب المقدس',
    this.sub = '٦٦ سفرًا · العهدان',
    this.books = const [],
    this.tab = 1,
    this.readers = const {},
    this.read = const {},
    this.progress,
    this.searchHint = 'ابحث في الأسفار أو الأصحاحات',
    this.groups = const [],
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
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                // مسافة تحت القايمة أكبر من باقي الصفحات عشان آخر صف
                // مربعات يوصل فوق البار السفلي بمسافة مريحة (ماركو ٢٠/١٢).
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(124)),
                children: [
                  V3Enter(
                    index: 0,
                    child: Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    Expanded(
                        child: Center(child: V3PillHead(title: title, sub: sub))),
                    V3IconBtn(Icons.search_rounded, onTap: onSearch),
                    const SizedBox(width: 12),
                    V3IconBtn(Icons.bookmark_border_rounded, onTap: onBookmarks),
                  ])),
                  const SizedBox(height: 12),
                  // خانة بحث بشكل كلود
                  V3Enter(
                    index: 1,
                    child: V3GlassBox(
                    height: V3.h(42),
                    padding: EdgeInsets.symmetric(horizontal: V3.h(12)),
                    decoration: V3Claude.shell(radius: 21),
                    child: Row(children: [
                      Icon(Icons.search_rounded, size: 18, color: V3.ink2),
                      const SizedBox(width: 8),
                      Text(searchHint, style: V3.ui(12, FontWeight.w500, V3.ink3)),
                    ]),
                  )),
                  const SizedBox(height: 12),
                  V3Enter(
                    index: 2,
                    child: V3ClaudeSeg(
                      items: const [
                        'العهد القديم',
                        'العهد الجديد',
                      ],
                      active: tab,
                      onPick: onTab)),
                  const SizedBox(height: 14),
                  V3Enter(
                    index: 3,
                    // أربع أيقونات عرض متساوية بعرض الشاشة كلها، من غير
                    // كلام (ماركو ٢٠/١٢: كانت متكدسة على جنب).
                    child: V3LayoutBar(
                        layout: layout,
                        onPick: onLayout,
                        expand: true,
                        height: 44)),
                  if (progress != null) ...[
                    const SizedBox(height: 12),
                    V3BooksProgress(progress!),
                  ],
                  const SizedBox(height: 12),
                  // فاصل العهد: اسم العهد وعدد أسفاره فوق أول قسم — عشان
                  // الفرق بين العهدين يبان (ماركو ٢٢/١٢).
                  V3Enter(index: 4, child: _testamentHead()),
                  ...v3Stagger(_booksBody(), start: 5),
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
  /// بدايات الأقسام جوه القايمة (فهرس أول سفر في كل قسم).
  List<int> get _groupStarts {
    var acc = 0;
    final out = <int>[];
    for (final g in groups) {
      out.add(acc);
      acc += g.$2;
    }
    return acc == books.length ? out : const [];
  }

  int _groupOf(int bi) => _groupStarts.indexOf(bi);

  /// فاصل العهد (ماركو ٢٢/١٢): اسم العهد + عدد أسفاره في شريط واضح فوق
  /// أول قسم، بنفس لغة باقي الأقسام.
  Widget _testamentHead() => Container(
        margin: EdgeInsets.only(bottom: V3.h(10)),
        padding: EdgeInsets.symmetric(horizontal: V3.h(12), vertical: V3.h(9)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: V3.cyan.withValues(alpha: 0.10),
          border: Border.all(color: V3.cyan.withValues(alpha: 0.32), width: 1),
        ),
        child: Row(children: [
          Text(tab == 0 ? 'العهد القديم' : 'العهد الجديد',
              style: V3.ui(13, FontWeight.w800, V3.ink)),
          const SizedBox(width: 8),
          Text(
              arCount(books.length, 'سفر واحد', 'سفران', 'أسفار', 'سفرًا'),
              style: V3.ui(10.5, FontWeight.w600, V3.cyan)),
        ]),
      );

  /// رأس قسم: العنوان + عدد الأسفار + خط رفيع بياخد باقي السطر.
  Widget _groupHead(int gi) => Padding(
        padding: EdgeInsets.only(top: V3.h(2), bottom: V3.h(5)),
        child: Row(children: [
          Text(groups[gi].$1, style: V3.ui(12.5, FontWeight.w700, V3.ink)),
          const SizedBox(width: 7),
          Text(
              arCount(groups[gi].$2, 'سفر واحد', 'سفران', 'أسفار', 'سفرًا'),
              style: V3.ui(10, FontWeight.w600, V3.cyan)),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 1,
              color: V3.veil(0.10),
            ),
          ),
        ]),
      );

  bool _headAt(int bi) => _groupStarts.contains(bi);

  List<Widget> _booksBody() {
    if (layout == 'list') {
      return [
        for (var bi = 0; bi < books.length; bi++) ...[
          if (_headAt(bi)) _groupHead(_groupOf(bi)),
          V3Pressable(
            onTap: onBook == null ? null : () => onBook!(bi),
            builder: (pressed) => _BookRow(books[bi],
                pressed: pressed,
                readers: readers[books[bi].$1] ?? const [],
                read: read[books[bi].$1] ?? 0,
                onTap: onBook == null ? null : () => onBook!(bi)),
          ),
          const SizedBox(height: 8),
        ],
      ];
    }
    final base = switch (layout) {
      'compact' => 2,
      'grid' => 3,
      'squares' => 4,
      _ => 2,
    };
    final onImage = layout != 'list';
    // كل قسم بيترسم لوحده عشان عدد الأعمدة يتظبط على عدد أسفاره، فمافيش
    // صف فاضي في الآخر (ماركو ٢٠/١٢: «أعمال الرسل» كان لوحده في صف كامل).
    final out = <Widget>[];
    var start = 0;
    for (var gi = 0; gi < groups.length; gi++) {
      final n = groups[gi].$2;
      if (n <= 0) continue;
      final cols = _colsFor(n, base);
      final first = start;
      out.add(_groupHead(gi));
      out.add(LayoutBuilder(
        builder: (context, c) {
          const gap = 8.0;
          final w = (c.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (var j = first; j < first + n && j < books.length; j++)
                SizedBox(
                  width: w,
                  child: V3Pressable(
                    onTap: onBook == null ? null : () => onBook!(j),
                    builder: (pressed) => _BookTile(books[j],
                        pressed: pressed,
                        cols: cols,
                        nameOnImage: onImage,
                        read: read[books[j].$1] ?? 0),
                  ),
                ),
            ],
          );
        },
      ));
      start += n;
    }
    return out;
  }

  /// عدد الأعمدة للقسم: ٤ زي العادي (ماركو ٢٠/١٢)، وبـ٣ بس لو الـ٤ هتسيب
  /// سفر واحد لوحده في صف كامل (٥ أسفار = ٣+٢ بدل ٤+١).
  int _colsFor(int n, int base) {
    if (base != 4) return base;
    if (n > 1 && n % 4 == 1) return 3;
    return 4;
  }
}

/// شريط أشكال العرض الأربعة (مستطيلات ٢ / قائمة / مربعات ٤ / مصغّرات ٣).
class V3LayoutBar extends StatelessWidget {
  final String layout;
  final ValueChanged<String>? onPick;

  /// بعرض الشاشة (الإعدادات): أربع خانات متساوية من غير كلام.
  final bool expand;
  final double height;
  const V3LayoutBar({
    super.key,
    required this.layout,
    this.onPick,
    this.expand = false,
    this.height = 32,
  });
  static const _kinds = ['compact', 'list', 'squares', 'grid'];

  /// مستطيل زجاجي واضح لكل طريقة عرض، والمختار بإطار لبني وتعبئة زرقا خفيفة
  /// (ماركو ٢٠/١٢: «رجع دول» — القديم كان مستطيلات زجاجية مش أيقونات سايبة).
  static BoxDecoration _layoutPill(bool on, bool pressed) => BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: on
              ? [
                  V3.cyan.withValues(alpha: pressed ? 0.26 : 0.20),
                  V3.cyan.withValues(alpha: pressed ? 0.16 : 0.11),
                ]
              : [
                  Colors.white.withValues(alpha: pressed ? 0.16 : 0.10),
                  Colors.white.withValues(alpha: pressed ? 0.10 : 0.05),
                ],
        ),
        border: Border.all(
          color: on
              ? V3.cyan.withValues(alpha: 0.85)
              : Colors.white.withValues(alpha: 0.30),
          width: on ? 1.2 : 0.8,
        ),
      );
  @override
  Widget build(BuildContext context) {
    final cells = [
      for (final k in _kinds)
        V3Pressable(
          onTap: onPick == null ? null : () => onPick!(k),
          builder: (p) => V3GlassBox(
            width: expand ? null : V3.h(38),
            height: V3.h(height),
            alignment: Alignment.center,
            decoration: _layoutPill(layout == k, p),
            // Center عشان الزجاج ياخد عرض الخانة كلها مش مقاس الأيقونة بس.
            child: Center(
              child: CustomPaint(
                size: const Size(16, 16),
                painter: V3LayoutGlyph(k, layout == k ? V3.cyan : V3.ink3),
              ),
            ),
          ),
        ),
    ];
    if (expand) {
      return Row(children: [
        for (var i = 0; i < cells.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: cells[i]),
        ],
      ]);
    }
    return Row(children: [
      for (var i = 0; i < cells.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        cells[i],
      ],
    ]);
  }
}

class V3LayoutGlyph extends CustomPainter {
  final String kind;
  final Color color;
  V3LayoutGlyph(this.kind, this.color);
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
  bool shouldRepaint(covariant V3LayoutGlyph old) =>
      old.kind != kind || old.color != color;
}

class _BookRow extends StatelessWidget {
  final (String, int, bool, String) b;
  final bool pressed;

  /// القراء اللي ليهم تسجيل للسفر ده (شارات المتاحين).
  final List<String> readers;

  /// عدد الإصحاحات المقروءة من السفر (تقدمك لكل سفر).
  final int read;
  final VoidCallback? onTap;
  const _BookRow(this.b,
      {this.pressed = false,
      this.readers = const [],
      this.read = 0,
      this.onTap});
  @override
  Widget build(BuildContext context) {
    return V3GlassBox(
      padding: EdgeInsets.all(V3.h(12)),
      decoration: V3Claude.shell(radius: 16, pressed: pressed),
      child: Row(children: [
        Container(
          width: V3.h(36),
          height: V3.h(36),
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
            Row(children: [
              Text(arCount(b.$2, 'أصحاح واحد', 'أصحاحان', 'أصحاحات', 'أصحاحًا'),
                  style: V3.ui(11.5, FontWeight.w500, V3.ink3, h: 1.9)),
              if (read > 0) ...[
                Text(' · ', style: V3.ui(11.5, FontWeight.w500, V3.ink3, h: 1.9)),
                Text('قريت ${western('$read')}',
                    style: V3.ui(11.5, FontWeight.w700, V3.cyan, h: 1.9)),
              ],
            ]),
            if (read > 0) ...[
              const SizedBox(height: 5),
              V3BookProgress(read: read, total: b.$2),
            ],
          ]),
        ),
        const SizedBox(width: 8),
        if (readers.isNotEmpty) _ReaderBadges(readers),
        const SizedBox(width: 6),
        V3ClaudeRound(Icons.chevron_right_rounded, size: 30, onTap: onTap),
      ]),
    );
  }
}

/// «تقدمك في الكتاب»: النسبة والشريط والتفصيل، زي الشاشة القديمة.
class V3BooksProgress extends StatelessWidget {
  final V3ReadProgress p;
  const V3BooksProgress(this.p, {super.key});

  // أرقام إنجليزي زي باقي التطبيق، وعلامة النسبة نفسها في كل الصف.
  static String _pct(int a, int b) {
    if (b == 0) return '0%';
    if (a > 0 && a * 100 < b) return 'أقل من 1٪';
    return '${western('${(a * 100 / b).round()}')}%';
  }

  @override
  Widget build(BuildContext context) {
    final v = p.total == 0 ? 0.0 : p.read / p.total;
    // النسبة بتتحوط LTR جوه سطر عربي، وإلا علامة % تطلع قبل الرقم.
    final ot = ltr(_pct(p.otRead, p.otTotal));
    final nt = ltr(_pct(p.ntRead, p.ntTotal));
    final line1 = 'العهد القديم $ot · العهد الجديد $nt';
    final line2 = p.read == 0
        ? 'لسه ما بدأتش من ${ltr(western('${p.total}'))} إصحاح'
        : 'اقرأت ${ltr(western('${p.read}'))} من ${ltr(western('${p.total}'))} إصحاح';
    return V3GlassBox(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: V3Claude.shell(radius: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(Icons.insights_rounded, size: 15, color: V3.cyan.withValues(alpha: 0.9)),
          const SizedBox(width: 7),
          Text('تقدمك في الكتاب', style: V3.ui(13, FontWeight.w700, V3.ink)),
          const Spacer(),
          // جملة «أقل من ١٪» عربية، فمينفعش تتفرض LTR وإلا كلماتها بتتقلب.
          Builder(builder: (_) {
            final total = _pct(p.read, p.total);
            return Text(total,
                textDirection: total.contains('٪')
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                style: V3.ui(13.5, FontWeight.w700, V3.cyan));
          }),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: v,
            minHeight: 5,
            backgroundColor: V3.ink.withValues(alpha: 0.10),
            valueColor: AlwaysStoppedAnimation(V3.cyan.withValues(alpha: 0.9)),
          ),
        ),
        const SizedBox(height: 6),
        // سطرين من غير قص: عهدين في سطر، والإجمالي في سطر.
        Text(line1,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.visible,
            softWrap: false,
            style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
        const SizedBox(height: 2),
        Text(line2,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.visible,
            softWrap: false,
            style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
      ]),
    );
  }
}

/// شارات المتاحين: دواير صور القراء اللي ليهم تسجيل للسفر ده، متراكبة شوية،
/// وتلاتة بالكتير وورا آخرهم «+N» لو فيه أكتر.
class _ReaderBadges extends StatelessWidget {
  final List<String> names;
  const _ReaderBadges(this.names);

  @override
  Widget build(BuildContext context) {
    final shown = names.take(2).toList();
    final extra = names.length - shown.length;
    const d = 22.0;
    const step = 15.0;
    return SizedBox(
      width: d + step * (shown.length - 1) + (extra > 0 ? step : 0),
      height: d,
      child: Stack(children: [
        for (var i = 0; i < shown.length; i++)
          Positioned(
            // من اليمين للشمال: الشارة الأولى على اليمين
            right: step * i,
            top: 0,
            child: Container(
              width: d,
              height: d,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: V3.ground, width: 1.4),
              ),
              child: ClipOval(
                child: Image.asset(
                  readerImage(shown[i]),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: V3.cyan.withValues(alpha: 0.16),
                    child: const Icon(Icons.person_rounded,
                        size: 12, color: V3.cyan),
                  ),
                ),
              ),
            ),
          ),
        if (extra > 0)
          Positioned(
            right: step * shown.length,
            top: 0,
            child: Container(
              width: d,
              height: d,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: V3.cyan.withValues(alpha: 0.14),
                border: Border.all(color: V3.ground, width: 1.4),
              ),
              child: Text('+${western('$extra')}',
                  style: V3.ui(8.5, FontWeight.w700, V3.cyan)),
            ),
          ),
      ]),
    );
  }
}

/// شريط تقدم السفر: خط رفيع، الممتلئ سماوي.
class V3BookProgress extends StatelessWidget {
  final int read;
  final int total;
  const V3BookProgress({super.key, required this.read, required this.total});

  @override
  Widget build(BuildContext context) {
    final v = total <= 0 ? 0.0 : (read / total).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 3,
        width: double.infinity,
        child: Stack(fit: StackFit.expand, children: [
          ColoredBox(color: V3.ink.withValues(alpha: 0.10)),
          Align(
            alignment: Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: v,
              heightFactor: 1,
              child: ColoredBox(color: V3.cyan.withValues(alpha: 0.85)),
            ),
          ),
        ]),
      ),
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
  final int read;
  const _BookTile(this.b,
      {this.pressed = false,
      this.cols = 2,
      this.nameOnImage = true,
      this.read = 0});

  @override
  Widget build(BuildContext context) {
    if (cols >= 3) return _square();
    final ratio = switch (cols) { 2 => 16 / 9, 3 => 4 / 3, _ => 1.0 };
    final nameSize = switch (cols) { 2 => 13.0, 3 => 10.0, _ => 8.8 };
    final chapSize = switch (cols) { 2 => 9.5, 3 => 9.0, _ => 8.0 };
    return V3GlassBox(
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
              padding: EdgeInsets.fromLTRB(8, 0, 8, cols >= 4 ? 8 : 8),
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
                    if (read > 0) ...[
                      const SizedBox(height: 5),
                      V3BookProgress(read: read, total: b.$2),
                      const SizedBox(height: 4),
                    ],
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
/// مربع السفر في وضع الشبكة (٤ في الصف): صورة السفر بتغطي الكارت كله
/// والاسم وعدد الإصحاحات فوقها (ماركو ١١–١٢/١٢، ورجّعها ٢٠/١٢).
extension _BookSquare on _BookTile {
  Widget _square() {
    // من غير طبقة الزجاج البيضا فوق الصورة خالص (ماركو ٢٠/١٢: «بياض كتير
    // على الصور») — قص دايرة بس، وألوان الصورة زي ما هي.
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset(
            b.$4,
            fit: BoxFit.cover,
            // محاذاة شمال عشان شخصية الصورة ما تتقصّش.
            alignment: Alignment.centerLeft,
            errorBuilder: (_, __, ___) => Container(
              color: V3.cyan.withValues(alpha: 0.10),
              child: const Icon(Icons.menu_book_rounded,
                  size: 22, color: V3.cyan),
            ),
          ),
          // تعتيم سفلي باشر الاسم يتقري من غير شريط كحلي.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x00000000),
                  Color(0x33071B3B),
                  Color(0xD9071B3B),
                ],
                stops: [0.0, 0.55, 1.0],
              ),
            ),
          ),
          // إحساس اللمس: تغميق خفيف بس، مش فلتر أبيض.
          if (pressed) const ColoredBox(color: Color(0x1F000000)),
          Positioned(
            left: 4,
            right: 4,
            bottom: read > 0 ? 8 : 6,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // الاسم سطر واحد دايمًا: بيصغّر نفسه بدل ما يلتف على سطرين
              // (قاعدة ماركو ٢٠/١٢).
              SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: Text(b.$1,
                      maxLines: 1,
                      softWrap: false,
                      textAlign: TextAlign.center,
                      style: V3.ui(11.5, FontWeight.w800, V3.ink, h: 1.12)),
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: Text(
                      arCount(b.$2, 'إصحاح واحد', 'إصحاحان', 'إصحاحات', 'إصحاحًا'),
                      maxLines: 1,
                      softWrap: false,
                      textAlign: TextAlign.center,
                      style: V3.ui(8.5, FontWeight.w500, V3.ink3, h: 1.1)),
                ),
              ),
            ]),
          ),
          if (read > 0)
            Positioned(
              left: 8,
              right: 8,
              bottom: 3,
              child: V3BookProgress(read: read, total: b.$2),
            ),
        ]),
      ),
    );
  }
}
