import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../bible.dart';
import 'v3.dart';
import 'glass_image_button.dart';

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
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(152)),
                children: [
                  V3Enter(
                    index: 0,
                    child: Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack, glass: true),
                    // العنوان لوحده من غير سطر «46 سفراً · العهد القديم»
                    // (ماركو ٢٣/١٢).
                    Expanded(child: Center(child: V3PillHead(title: title))),
                    V3IconBtn(Icons.search_rounded, onTap: onSearch, glass: true),
                    const SizedBox(width: 12),
                    V3IconBtn(Icons.bookmark_border_rounded,
                        onTap: onBookmarks, glass: true),
                  ])),
                  const SizedBox(height: 12),
                  // خانة بحث بشكل كلود
                  V3Enter(
                    index: 1,
                    child: V3GlassBox(
                    height: V3.h(42),
                    padding: EdgeInsets.symmetric(horizontal: V3.h(12)),
                    decoration: V3Claude.shell(radius: 8),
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
                      glass: true,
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
                        glass: true,
                        // ماركو ٢٤/١٢: رجعهم ٤ في الصف (كان ٢×٢ لفترة قصيرة).
                        columns: 4,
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
      // عمودين في الصف (ماركو ٢٤/١٢: «خليها عمودين ٢ في الصف»)، وعناوين
      // الأقسام بتفضل بعرض الشاشة كلها.
      Widget cell(int bi) => V3Pressable(
            glass: false,
            onTap: onBook == null ? null : () => onBook!(bi),
            builder: (p) => V3ListRow(
              pressed: p,
              padding: EdgeInsets.zero,
              child: _BookRow(books[bi],
                  read: read[books[bi].$1] ?? 0, compact: true),
            ),
          );
      final out = <Widget>[];
      var i = 0;
      while (i < books.length) {
        // عنوان القسم بيتحط قبل السفر الأول فيه، والسفر نفسه لسه بيترسم
        // (مفيش i++ هنا — أول سفر في القسم كان بيتشال).
        if (_headAt(i)) out.add(_groupHead(_groupOf(i)));
        final run = <int>[];
        while (i < books.length && !(run.isNotEmpty && _headAt(i))) {
          run.add(i);
          i++;
        }
        for (var k = 0; k < run.length; k += 2) {
          final a = run[k];
          final b2 = (k + 1 < run.length) ? run[k + 1] : null;
          // فاصل رأسي رفيع بين العمودين (ماركو ٢٤/١٢)، بارتفاع الصف.
          out.add(IntrinsicHeight(
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cell(a)),
                  const SizedBox(width: 6),
                  Container(width: 0.8, color: V3.divider),
                  const SizedBox(width: 6),
                  Expanded(child: b2 == null ? const SizedBox() : cell(b2)),
                ]),
          ));
        }
      }
      return out;
    }
    final base = switch (layout) {
      'compact' => 2,
      'grid' => 3,
      'squares' => 4,
      _ => 2,
    };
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
                  // كارت السفر بقى زر ماركو الجديد GlassImageButton
                  // (ماركو ٢٣/١٢): الصورة بتملا الكارت، إطار conic، لمعة،
                  // ظل خارجي، وميل ٥° وقت الضغط.
                  child: GlassImageButton(
                    image: AssetImage(books[j].$4),
                    size: w,
                    // كرف الكارت ١٤ (ماركو ٢٣/١٢)، مش ٣٨ افتراضي الملف ولا ٢٠.
                    borderRadius: 14,
                    // حافة رفيعة زي زر كلود (ماركو ٢٣/١٢).
                    borderWidth: 1.5,
                    imageAlignment: Alignment.centerLeft,
                    onPressed: onBook == null ? null : () => onBook!(j),
                    overlay:
                        _BookLabel(books[j], read: read[books[j].$1] ?? 0),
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

  /// true = كل خانة زر زجاج (GlassButton) بدل السطح القديم.
  final bool glass;

  /// عدد الخانات في الصف لما expand = true. ٤ = صف واحد (الافتراضي)،
  /// ٢ = ٢×٢ (ماركو ٢٤/١٢: شاشة الكتاب المقدس).
  final int columns;
  const V3LayoutBar({
    super.key,
    required this.layout,
    this.onPick,
    this.expand = false,
    this.height = 32,
    this.glass = false,
    this.columns = 4,
  });
  static const _kinds = ['compact', 'list', 'squares', 'grid'];

  /// مستطيل زجاجي واضح لكل طريقة عرض (ماركو ٢٠/١٢: «رجع دول» — القديم كان
  /// مستطيلات زجاجية مش أيقونات سايبة).
  /// المختار بيتعرّف من لون الأيقونة بس: مفيش إطار ولا تعبئة مميزة عليه،
  /// والخانات الأربعة شكلها واحد (ماركو ٢٣/١٢).
  static BoxDecoration _layoutPill(bool pressed) => BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: pressed ? 0.16 : 0.10),
            Colors.white.withValues(alpha: pressed ? 0.10 : 0.05),
          ],
        ),
        border: Border.all(
          color: V3.veil(0.30),
          width: 0.8,
        ),
      );
  @override
  Widget build(BuildContext context) {
    final cells = [
      for (final k in _kinds)
        if (glass)
          v3GlassButton(
            onTap: onPick == null ? null : () => onPick!(k),
            radius: 13,
            padding: EdgeInsets.zero,
            interactive: onPick != null,
            shine: false,
            fillColors:
                layout == k ? kV3GlassDarkFillOn : kV3GlassDarkFill,
            rimAlpha: kV3GlassDarkRim,
            pressTiltDeg: 8,
            pressScale: 0.94,
            child: SizedBox(
              width: expand ? double.infinity : V3.h(38),
              height: V3.h(height),
              child: Center(
                child: CustomPaint(
                  size: const Size(16, 16),
                  // ماركو ٢٤/١٢: المختار في شريط أشكال العرض بيلوّن
                  // لبني فاتح #20C7E8 في الفاتح (زي شيت طريقة العرض).
                  painter: V3LayoutGlyph(
                      k,
                      layout == k
                          ? (V3.onLight
                              ? const Color(0xFF20C7E8)
                              : V3.cyan)
                          : V3.ink3),
                ),
              ),
            ),
          )
        else
          V3Pressable(
            glass: false,
          onTap: onPick == null ? null : () => onPick!(k),
          builder: (p) => V3GlassBox(
            width: expand ? null : V3.h(38),
            height: V3.h(height),
            alignment: Alignment.center,
            decoration: _layoutPill(p),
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
    // الزرار المختار يبقى آخر واحد في الصف (ماركو ٢٣/١٢: «خلي اللي متعلم
    // عليها آخر وحدة في الترتيب»)، والباقي بيفضل بترتيبه ويتزحزح.
    final sel = _kinds.indexOf(layout);
    final ordered = sel < 0
        ? cells
        : <Widget>[
            for (var i = 0; i < cells.length; i++)
              if (i != sel) cells[i],
            cells[sel],
          ];
    if (expand) {
      // صفوف من `columns` خانات (٢×٢ في الكتاب المقدس — ماركو ٢٤/١٢).
      final rows = <Widget>[];
      for (var i = 0; i < ordered.length; i += columns) {
        final chunk = ordered.sublist(
            i, (i + columns) > ordered.length ? ordered.length : i + columns);
        if (rows.isNotEmpty) rows.add(const SizedBox(height: 8));
        rows.add(Row(children: [
          for (var j = 0; j < chunk.length; j++) ...[
            if (j > 0) const SizedBox(width: 8),
            Expanded(child: chunk[j]),
          ],
          // لو آخر صف ناقص، الخانات الفاضية بتاخد نفس المساحة عشان
          // المقاسات تفضل زي الصف الكامل.
          for (var j = chunk.length; j < columns; j++) ...[
            const SizedBox(width: 8),
            const Expanded(child: SizedBox()),
          ],
        ]));
      }
      return Column(mainAxisSize: MainAxisSize.min, children: rows);
    }
    return Row(children: [
      for (var i = 0; i < ordered.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        ordered[i],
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

  /// عدد الإصحاحات المقروءة من السفر (تقدمك لكل سفر).
  final int read;

  /// عمود من عمودين: حشو أصغر وصورة أصغر ومن غير سهم، عشان الصف يعدّي
  /// نص عرض الشاشة (ماركو ٢٤/١٢).
  final bool compact;
  const _BookRow(this.b, {this.read = 0, this.compact = false});
  @override
  Widget build(BuildContext context) {
    final ts = compact ? V3.h(34) : V3.h(38);
    return Padding(
      padding: compact
          // صفوف أقرب لبعض في وضع العمودين (ماركو ٢٤/١٢).
          ? const EdgeInsets.fromLTRB(8, 5, 8, 5)
          : EdgeInsets.all(V3.h(12)),
      child: Row(children: [
        // صورة السفر مربع بكرف ٨، والصورة كاملة مش مقصوصة (ماركو ٢٣/١٢).
        Container(
          width: ts,
          height: ts,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: V3.cardLine),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: Image.asset(
              b.$4,
              // الشخص في صور الأسفار واقف على شمال اللوحة (١٦:٩)، والقص
              // من النص كان بيقطع وشه. centerLeft بيوسّط الشخص نفسه في
              // المربع (ماركو ٢٤/١٢: «خلي الصورة تكون في النص»).
              alignment: Alignment.centerLeft,
              // الصورة تملأ المربع كله من غير شرايط سودة فوق وتحت
              // (ماركو ٢٣/١٢)، والحواف الدائرية زي ما هي.
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: V3.cyan.withValues(alpha: 0.10),
                child: Icon(Icons.menu_book_rounded, size: 18, color: V3.cyan),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(western(b.$1),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: V3.ui(14, FontWeight.w700, V3.ink)),
            const SizedBox(height: 2),
            Row(children: [
              Flexible(
                child: Text(
                    arCount(b.$2, 'أصحاح واحد', 'أصحاحان', 'أصحاحات', 'أصحاحًا'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: V3.ui(11.5, FontWeight.w500, V3.ink3, h: 1.9)),
              ),
              if (read > 0) ...[
                Text(' · ', style: V3.ui(11.5, FontWeight.w500, V3.ink3, h: 1.9)),
                Text('قريت ${western('$read')}',
                    maxLines: 1,
                    style: V3.ui(11.5, FontWeight.w700, V3.cyan, h: 1.9)),
              ],
            ]),
            if (read > 0) ...[
              const SizedBox(height: 5),
              V3BookProgress(read: read, total: b.$2),
            ],
          ]),
        ),
        if (!compact) ...[
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded, size: 20, color: V3.ink3),
        ],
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

/// اسم السفر وعدد الإصحاحات فوق صورة الكارت — بيتحط جوه GlassImageButton
/// عشان يتحرك مع الكارت وقت الضغط (ماركو ٢٣/١٢).
class _BookLabel extends StatelessWidget {
  final (String, int, bool, String) b;
  final int read;
  const _BookLabel(this.b, {this.read = 0});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
        // الاسم سطر واحد دايمًا: بيصغّر نفسه بدل ما يلتف على سطرين.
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
        if (read > 0) ...[
          const SizedBox(height: 4),
          V3BookProgress(read: read, total: b.$2),
        ],
      ]),
    );
  }
}
