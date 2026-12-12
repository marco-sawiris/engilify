import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../book_names.dart';
import '../glass.dart' show PressScale;
import '../reading_plan.dart' show uiNum;
import '../screens/bible_screen.dart' show bookHeaderAsset;
import '../screens/bookmarks_screen.dart';
import '../screens/reader_screen.dart';
import '../screens/search_screen.dart';
import 'glass_button.dart';
import 'statistics.dart';
import 'tokens.dart';
import 'widgets.dart';
import '../book_abbr.dart';

/// تصنيفات الأسفار بالترتيب الكنسي. الأسماء هنا هي نفس أسماء Bible.books
/// بالحرف؛ أي اسم مش موجود في البيانات بيتشال تلقائيًا ومش بيظهر.
const List<(String, List<String>)> _otCategories = [
  ('أسفار موسى الخمسة', ['التكوين', 'الخروج', 'اللاويين', 'العدد', 'التثنية']),
  (
    'الأسفار التاريخية',
    [
      'يشوع',
      'القضاة',
      'راعوث',
      'صموئيل الأول',
      'صموئيل الثاني',
      'الملوك الأول',
      'الملوك الثاني',
      'أخبار الأيام الأول',
      'أخبار الأيام الثاني',
      'عزرا',
      'نحميا',
      'طوبيا',
      'يهوديت',
      'أستير',
      'المكابيين الأول',
      'المكابيين الثاني',
    ],
  ),
  (
    'أسفار الحكمة والشعر',
    [
      'أيوب',
      'المزامير',
      'الأمثال',
      'الجامعة',
      'نشيد الأنشاد',
      'الحكمة',
      'يشوع بن سيراخ',
    ],
  ),
  (
    'الأنبياء الكبار',
    ['إشعياء', 'إرميا', 'مراثي إرميا', 'باروخ', 'حزقيال', 'دانيال'],
  ),
  (
    'الأنبياء الصغار',
    [
      'هوشع',
      'يوئيل',
      'عاموس',
      'عوبديا',
      'يونان',
      'ميخا',
      'ناحوم',
      'حبقوق',
      'صفنيا',
      'حجي',
      'زكريا',
      'ملاخي',
    ],
  ),
];

const List<(String, List<String>)> _ntCategories = [
  ('الأناجيل الأربعة', ['متى', 'مرقس', 'لوقا', 'يوحنا']),
  ('أعمال الرسل', ['أعمال الرسل']),
  (
    'رسائل معلمنا بولس الرسول',
    [
      'رومية',
      'كورنثوس الأولى',
      'كورنثوس الثانية',
      'غلاطية',
      'أفسس',
      'فيلبي',
      'كولوسي',
      'تسالونيكي الأولى',
      'تسالونيكي الثانية',
      'تيموثاوس الأولى',
      'تيموثاوس الثانية',
      'تيطس',
      'فليمون',
      'العبرانيين',
    ],
  ),
  (
    'الرسائل الجامعة وسفر الرؤيا',
    [
      'يعقوب',
      'بطرس الأولى',
      'بطرس الثانية',
      'يوحنا الأولى',
      'يوحنا الثانية',
      'يوحنا الثالثة',
      'يهوذا',
      'رؤيا يوحنا',
    ],
  ),
];

/// الكتاب المقدس: العهدين، البحث، آخر قراءاتك، وتصنيفات الأسفار بكروت
/// بصور الأسفار الحقيقية وعدد الإصحاحات.
/// كثافة شبكة الأسفار — بتتغيّر من الرندر بس لحد ما ماركو يختار واحدة.
enum BookDensity {
  /// الحالي: ٢ في السطر، بلاطة 3:2.
  tall2,

  /// ٢ في السطر ببلاطة أقصر (2:1).
  short2,

  /// ٣ في السطر، بلاطة 16:9 مضغوطة.
  compact3,

  /// ٢ في السطر ببلاطة مربّعة كبيرة (الصورة 96×96).
  compact2,

  /// ٤ في السطر، بلاطة 16:9 صغيرة جدًا (ماركو، ١٢ ديسمبر).
  compact4,
}

class NxBibleBooksScreen extends StatefulWidget {
  /// الكثافة المستخدمة في الشبكة. ماركو اختار ٣ في السطر (١٢ ديسمبر).
  static BookDensity density = BookDensity.compact3;

  /// لون اسم السفر على الكارت. فاضي = أبيض (الحالي). ماركو طلب أوبشن لبني
  /// فاتح (١٢ ديسمبر) — عدد الإصحاحات بياخد نفس الدرجة أغمق شوية.
  static Color? nameColor;

  final bool ot;

  /// صورة السفر × multiply مع كحلي الكارت. ماركو رفضها (١٠ ديسمبر) فرجعنا
  /// للدمج العادي، والفلاج باقي مقفول للعرض والمقارنة بس.
  final bool artMultiply;
  const NxBibleBooksScreen({
    super.key,
    this.ot = true,
    this.artMultiply = false,
  });

  @override
  State<NxBibleBooksScreen> createState() => _NxBibleBooksScreenState();
}

class _NxBibleBooksScreenState extends State<NxBibleBooksScreen> {
  late bool _ot = widget.ot;

  /// آخر إصحاح مقروء لكل سفر (من recentReads: "bookIndex|chapter|minutes").
  Map<int, int> get _recentChapters {
    final m = <int, int>{};
    for (final e in AppState.recentReads) {
      final p = e.split('|');
      if (p.length != 3) continue;
      final bi = int.tryParse(p[0]);
      final ch = int.tryParse(p[1]);
      if (bi == null || ch == null) continue;
      m.putIfAbsent(bi, () => ch);
    }
    return m;
  }

  void _openBook(int index, int chapter) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReaderScreen(bookIndex: index, chapter: chapter),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return NxScaffold(
      title: 'الكتاب المقدس',
      showBack: true,
      actions: _topActions(context),
      child: ValueListenableBuilder<String>(
        valueListenable: AppState.booksLayout,
        builder: (context, layout, _) => ValueListenableBuilder<String>(
          valueListenable: AppState.bookNameStyle,
          builder: (context, nameStyle, __) => FutureBuilder<void>(
            future: Bible.load(),
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Nx.cyan,
                    strokeWidth: 2,
                  ),
                );
              }
              final books = Bible.books;
              final recent = _recentChapters;
              final otCount = books.where((b) => b.ot).length;
              final ntCount = books.where((b) => !b.ot).length;
              final shown = books.where((b) => b.ot == _ot).toList();
              final chapters = shown.fold<int>(0, (a, b) => a + b.chapterCount);
              final cats = _ot ? _otCategories : _ntCategories;

              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  Nx.gutter,
                  10,
                  Nx.gutter,
                  28,
                ),
                children: [
                  _testaments(otCount, ntCount),
                  const SizedBox(height: 12),
                  _searchRow(),
                  const SizedBox(height: 10),
                  _viewControls(),
                  if (recent.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const NxSectionLabel('آخر قراءاتك'),
                    const SizedBox(height: 10),
                    _recentStrip(recent),
                  ],
                  const SizedBox(height: 16),
                  for (final cat in cats) ...[
                    _category(cat.$1, cat.$2, books, recent),
                    const SizedBox(height: 14),
                  ],
                  Center(
                    child: Text(
                      '${uiNum(shown.length)} سفر · ${uiNum(chapters)} إصحاح',
                      style: Nx.uiSmall.copyWith(color: Nx.ink45),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------- العهدان

  Widget _testaments(int otCount, int ntCount) {
    Widget seg(String label, String sub, bool ot) {
      final on = _ot == ot;
      return Expanded(
        child: PressScale(
          onTap: () => setState(() => _ot = ot),
          // المختار بيبان بلون النص بس — مفيش تعبئة ولا حافة في أي حالة،
          // زي باقي مجموعات الأزرار في التطبيق.
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Nx.ui.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: on ? Nx.cyan : Nx.ink70,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  textAlign: TextAlign.center,
                  style: Nx.uiSmall.copyWith(
                    fontSize: 11,
                    color: on ? Nx.cyan.withValues(alpha: 0.8) : Nx.ink45,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return NxGlassCard(
      padding: const EdgeInsets.all(6),
      child: Row(
        children: [
          seg('العهد القديم', '${uiNum(otCount)} سفر', true),
          const SizedBox(width: 6),
          seg('العهد الجديد', '${uiNum(ntCount)} سفر', false),
        ],
      ),
    );
  }

  Widget _searchRow() => NxGlassCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    ),
    child: Row(
      children: [
        const Icon(Icons.search_rounded, color: Nx.cyan, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'ابحث في الكتاب المقدس',
            style: Nx.ui.copyWith(color: Nx.ink45, fontSize: 13),
          ),
        ),
      ],
    ),
  );

  // --------------------------------------------------- شكل العرض والأسماء

  /// اختيار المستخدم: شبكة أو قايمة، واسم كامل أو مختصر. الاتنين بيتحفظوا
  /// في AppState ويفضلوا زي ما هما لما يفتح التطبيق تاني.
  /// الأزرار كلها من NxButton — مفيش ستايل زر هنا.
  /// صف عرض الأسفار: أربع أيقونات في صف واحد، بس مجموعتين مستقلتين
  /// (شكل العرض + شكل الاسم) — كل مجموعة `NxLayoutToggle` بتاع كلود زي ما هو.
  static const List<NxLayoutOption> _layoutOptions = [
    NxLayoutOption(id: 'grid', icon: Icons.grid_view_rounded, tooltip: 'شبكة'),
    NxLayoutOption(id: 'list', icon: Icons.view_list_rounded, tooltip: 'قائمة'),
  ];

  static const List<NxLayoutOption> _nameOptions = [
    NxLayoutOption(id: 'full', icon: Icons.subject, tooltip: 'أسماء كاملة'),
    NxLayoutOption(
      id: 'short',
      icon: Icons.short_text,
      tooltip: 'أسماء مختصرة',
    ),
  ];

  /// أيقونات الشريط العلوي: العلامات وإحصائيات. «عن التطبيق» اتشال من
  /// شاشة الكتاب المقدس بطلب ماركو (١٢ ديسمبر)، وموجود في الإعدادات.
  List<Widget> _topActions(BuildContext context) => [
    NxIconButton(
      icon: Icons.bookmark_border_rounded,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const BookmarksScreen()),
      ),
    ),
    NxIconButton(
      icon: Icons.insights_outlined,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const NxStatisticsScreen()),
      ),
    ),
  ];

  Widget _viewControls() {
    return Row(
      children: [
        Expanded(
          child: NxLayoutToggle(
            options: _layoutOptions,
            value: AppState.booksLayout.value,
            onChange: AppState.setBooksLayout,
            dense: true,
          ),
        ),
        // مسافة ١٦ عشان المجموعتين يبانوا كوبنتين مش صف واحد.
        const SizedBox(width: 16),
        Expanded(
          child: NxLayoutToggle(
            options: _nameOptions,
            value: AppState.bookNameStyle.value,
            onChange: AppState.setBookNameStyle,
            dense: true,
            // المجموعة التانية: بوردر أزرق من غير تعبئة.
            activeFilled: false,
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------- آخر قراءاتك

  /// «آخر قراءاتك»: أزرار زجاج نصّية بس، بنفس زر التطبيق (NxPortButton)،
  /// من غير صور، وكل زر بيفتح آخر إصحاح وقفت عنده.
  Widget _recentStrip(Map<int, int> recent) {
    final entries = recent.entries.take(3).toList();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.start,
      children: [
        for (final e in entries)
          NxButton(
            label: '${bookLabel(Bible.books[e.key].name)} ${uiNum(e.value)}',
            em: 12.5,
            onTap: () => _openBook(e.key, e.value),
          ),
      ],
    );
  }

  // ----------------------------------------------------------- التصنيفات

  Widget _category(
    String title,
    List<String> names,
    List<Book> books,
    Map<int, int> recent,
  ) {
    final items = <int>[];
    for (final n in names) {
      final i = books.indexWhere((b) => b.name == n);
      if (i >= 0) items.add(i);
    }
    if (items.isEmpty) return const SizedBox.shrink();
    final grid = AppState.booksLayout.value == 'grid';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionStrip(title, items.length),
        const SizedBox(height: 10),
        if (grid)
          LayoutBuilder(
            builder: (context, c) {
              // مربعات صغيرة ٣ في السطر: القايمة كلها بقت أقصر بكتير من
              // الكروت العريضة (ماركو: «التقسيمة حلوة بس طويلة أوي»).
              final d = NxBibleBooksScreen.density;
              final perRow = switch (d) {
                BookDensity.compact4 => 4,
                BookDensity.compact3 => 3,
                _ => 2,
              };
              final gap = d == BookDensity.compact4 ? 6.0 : 9.0;
              final w = (c.maxWidth - gap * (perRow - 1)) / perRow;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final i in items)
                    SizedBox(
                      width: w,
                      child: _bookTile(i, books[i], recent[i] ?? 0),
                    ),
                ],
              );
            },
          )
        else
          Column(
            children: [
              for (var k = 0; k < items.length; k++) ...[
                if (k > 0) const SizedBox(height: 8),
                _bookCard(
                  items[k],
                  books[items[k]],
                  recent[items[k]] ?? 0,
                  grid: false,
                ),
              ],
            ],
          ),
      ],
    );
  }

  /// عنوان القسم كشريط طويل واضح (ماركو عجبه «أسفار موسى الخمسة» وعايزه
  /// أوضح): شريط زجاج بعرض الشاشة، خط جانبي سماوي، الاسم كبير والعدد على الطرف.
  Widget _sectionStrip(String title, int count) {
    // زي ريفرنس ماركو: مفيش حبة مليانة — خط رفيع فاتح بعرض الشاشة والاسم
    // والعدد جنبه على نفس السطر على اليمين باللون السماوي الفاتح.
    return Row(
      children: [
        Expanded(
          child: Container(height: 1, color: Nx.cyan.withValues(alpha: 0.35)),
        ),
        const SizedBox(width: 8),
        Text(
          '$title · ${uiNum(count)}',
          textDirection: TextDirection.rtl,
          style: Nx.label.copyWith(
            fontSize: 12,
            color: Nx.cyan.withValues(alpha: 0.92),
          ),
        ),
      ],
    );
  }

  /// مربّع صغير للسفر: صورة السفر مالية المربع والاسم تحتها على تظليل،
  /// ورقم آخر إصحاح مقروء شارة صغيرة فوق. نفس الصور اللي في الكروت.
  Widget _bookTile(int index, Book b, int recentChapter) {
    final name = _cardName(b);
    final asset = bookHeaderAsset(b.name) ?? 'assets/headers/hdr_bible.jpg';
    final d = NxBibleBooksScreen.density;
    if (d == BookDensity.compact3 ||
        d == BookDensity.compact2 ||
        d == BookDensity.compact4) {
      return _bookTileCompact(index, b, recentChapter, name, asset);
    }
    final aspect = switch (d) {
      BookDensity.tall2 => 3 / 2,
      BookDensity.short2 => 2 / 1,
      BookDensity.compact3 => 16 / 9,
      BookDensity.compact2 => 16 / 9,
      BookDensity.compact4 => 16 / 9,
    };
    final nameSize = switch (d) {
      BookDensity.tall2 => 12.0,
      BookDensity.short2 => 11.0,
      BookDensity.compact3 => 10.0,
      BookDensity.compact2 => 10.0,
      BookDensity.compact4 => 9.0,
    };
    final subSize = switch (d) {
      BookDensity.tall2 => 9.5,
      BookDensity.short2 => 9.0,
      BookDensity.compact3 => 8.0,
      BookDensity.compact2 => 8.0,
      BookDensity.compact4 => 6.5,
    };
    final textW = switch (d) {
      BookDensity.tall2 => 78.0,
      BookDensity.short2 => 74.0,
      BookDensity.compact3 => 52.0,
      BookDensity.compact2 => 52.0,
      BookDensity.compact4 => 44.0,
    };
    // زي الريفرنس: مربّع، الصورة مالية الحواف، والاسم وعدد الإصحاحات جنبها
    // على اليمين جوه المربع نفسه (مش تحتها).
    return PressScale(
      onTap: () => _openBook(index, recentChapter > 0 ? recentChapter : 1),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Nx.rCard),
        child: AspectRatio(
          aspectRatio: aspect,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                asset,
                fit: BoxFit.cover,
                // نفس قاعدة الكارت الكبير: القص تحت مش فوق، عشان الراس
                // تفضل كاملة.
                alignment: Alignment.topLeft,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: [
                      Colors.black.withValues(alpha: 0.42),
                      Colors.black.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.55],
                  ),
                ),
              ),
              Positioned(
                right: 5,
                top: 0,
                bottom: 0,
                width: textW,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: Nx.ui.copyWith(
                        fontSize: nameSize,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        shadows: const [
                          Shadow(color: Color(0xCC000000), blurRadius: 6),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Nx.digits(
                      '${uiNum(b.chapterCount)} إصحاح',
                      style: Nx.uiSmall.copyWith(
                        fontSize: subSize,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              if (recentChapter > 0)
                Positioned(
                  top: 5,
                  left: 5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(7),
                      color: Colors.black.withValues(alpha: 0.45),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Nx.digits(
                      uiNum(recentChapter),
                      style: Nx.uiSmall.copyWith(
                        fontSize: 9,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// اسم السفر على الكارت حسب اختيار المستخدم: الاسم الكامل زي ما هو في
  /// بيانات التطبيق، أو الاسم المختصر.
  /// البلاطة المضغوطة (٣ في السطر): صورة مربّعة صغيرة على الشمال، والاسم
  /// وعدد الإصحاحات على اليمين — ماركو: «صغّر الصورة وكبّر الاسم»، وبعدها
  /// «خلّي أطول اسم في العهد الجديد يبان كامل» + «شيل البلوب الأزرق اللي
  /// حوالين الصورة».
  /// من غير أي تعبئة أو حد ورا الصورة: الصورة والاسم بس على خلفية الصفحة.
  /// المقاس محسوب بـTextPainter: أطول اسم (رسالة بولس الرسول الثانية إلى أهل
  /// تسالونيكي = 43 حرف) بياخد ٦ سطور عند 12.5 في عمود 66px، فالارتفاع 106.
  /// أكبر خط بين ١٤ و١١ بيخلي الاسم يدخل في سطرين جوّه عرض الحاوية.
  /// الأسماء الطويلة كانت بتخرج بره الكارت وبتعدّي على الرسمة.
  double _fitNameFont(
    String name,
    double maxW, {
    double hi = 14,
    double lo = 11,
  }) {
    var f = hi;
    while (f > lo) {
      final tp = TextPainter(
        text: TextSpan(
          text: name,
          style: Nx.ui.copyWith(
            fontSize: f,
            height: 1.3,
            letterSpacing: 0,
            wordSpacing: 0,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
        maxLines: 2,
      )..layout(maxWidth: maxW);
      // computeLineMetrics() بيرجّع سطرين حتى لو النص اتقص، فالمعيار الصح
      // هو didExceedMaxLines — من غيره الـauto-fit ماكانش بيصغّر خالص.
      if (!tp.didExceedMaxLines) return f;
      f -= 0.5;
    }
    return lo;
  }

  /// كارت السفر في الفهرس (موك ماركو، ١١ ديسمبر): ٢ في السطر، الكارت
  /// ١٨٣×١١٠ (نسبة ١.٦٦)، والصورة full-bleed مالية الكارت كله بـcover،
  /// وفوقها تدرّج أفقي شفاف من الشمال لكحلي التطبيق على اليمين عشان الاسم
  /// يبان. الاسم bold أبيض ١٤ وتحته عدد الإصحاحات ٩ باهت.
  Widget _bookTileCompact(
    int index,
    Book b,
    int recentChapter,
    String name,
    String asset,
  ) {
    return LayoutBuilder(
      builder: (context, c) {
        final cardW = c.maxWidth;
        final cardH = cardW * 110 / 183;
        final d = NxBibleBooksScreen.density;
        final wide = d == BookDensity.compact2;
        // ٤ في السطر: الكارت ~٨٩px فالمساحات كلها بتصغر بنسبتها.
        final four = d == BookDensity.compact4;
        final nameHi = wide ? 14.0 : (four ? 9.0 : 10.0);
        final nameLo = wide ? 11.0 : (four ? 8.0 : 9.0);
        final chapterSize = wide ? 9.0 : (four ? 6.5 : 7.0);
        final padStart = four ? 6.0 : 12.0;
        final nameSubGap = four ? 2.0 : 4.0;
        // الأوبشن اللبني: الاسم بلون الأكسنت، والعدد نفس الدرجة أغمق شوية.
        final accent = NxBibleBooksScreen.nameColor;
        final nameColor = accent ?? Colors.white;
        final chapterColor = accent == null
            ? Colors.white70
            : HSLColor.fromColor(accent)
                  .withLightness(
                    (HSLColor.fromColor(accent).lightness * 0.62).clamp(
                      0.0,
                      1.0,
                    ),
                  )
                  .toColor();
        return PressScale(
          onTap: () => _openBook(index, recentChapter > 0 ? recentChapter : 1),
          child: SizedBox(
            height: cardH,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Nx.rCard),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          asset,
                          // الصورة كاملة بنسبتها ١٦:٩ من غير أي قص: ١٨٣×١٠٣
                          // جوه كارت ١١٠، والفرق ٣.٥px فوق وتحت بلون الكارت.
                          fit: BoxFit.contain,
                          alignment: Alignment.centerLeft,
                        ),
                        // تدرّج أفقي: كحلي الكارت على اليمين وشفاف تمامًا
                        // عند ٨٠٪ من اليمين.
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              // solid من ناحية اليمين (مكان الاسم) وشفاف
                              // تمامًا عند ٨٠٪ من اليمين، فالصورة تندمج في
                              // لون الكارت من غير حافة.
                              begin: Alignment.centerRight,
                              end: Alignment.centerLeft,
                              colors: [
                                Nx.navy,
                                Nx.navy,
                                Nx.navy.withValues(alpha: 0),
                                Nx.navy.withValues(alpha: 0),
                              ],
                              stops: const [0.0, 0.4, 0.8, 1.0],
                            ),
                          ),
                        ),
                        if (recentChapter > 0)
                          Positioned(
                            bottom: 6,
                            left: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                                vertical: 0,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                color: Colors.black.withValues(alpha: 0.55),
                              ),
                              child: Nx.digits(
                                uiNum(recentChapter),
                                style: Nx.uiSmall.copyWith(
                                  fontSize: 8,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Padding(
                    // الحاوية على اليمين ٥٥٪ من الكارت بالكتير، والباقي
                    // مساحة للرسمة عشان مفيش اسم يلمسها.
                    padding: EdgeInsetsDirectional.only(
                      start: padStart,
                      end: cardW * 0.45,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: Nx.ui.copyWith(
                            fontSize: _fitNameFont(
                              name,
                              cardW * 0.55 - padStart,
                              hi: nameHi,
                              lo: nameLo,
                            ),
                            height: 1.3,
                            letterSpacing: 0,
                            wordSpacing: 0,
                            fontWeight: FontWeight.w700,
                            color: nameColor,
                          ),
                        ),
                        SizedBox(height: nameSubGap),
                        Nx.digits(
                          '${uiNum(b.chapterCount)} إصحاح',
                          style: Nx.uiSmall.copyWith(
                            fontSize: chapterSize,
                            letterSpacing: 0,
                            wordSpacing: 0,
                            color: chapterColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Nx.rCard),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _cardName(Book b) {
    if (AppState.bookNameStyle.value == 'short') return bookShortName(b.name);
    // أسماء الفهرس المختصرة، والاسم الليتورجي الكامل بيفضل في صفحة السفر.
    final indexed = kIndexName[b.name];
    if (indexed != null) return indexed;
    return (kBookNameLines[b.name] ?? [b.name]).join(' ');
  }

  /// صور فيها هالة أو أدوات فاتحة جنب الكتابة، فبتحتاج تظليل أقوى شوية
  /// عشان الاسم يفضل واضح.
  static const _strongScrim = {
    'hdr_samuel1.webp',
    'hdr_chron1.webp',
    'hdr_kings2.webp',
  };

  Widget _bookCard(int index, Book b, int recentChapter, {required bool grid}) {
    final name = _cardName(b);
    final asset = bookHeaderAsset(b.name) ?? 'assets/headers/hdr_bible.jpg';
    final strongScrim = _strongScrim.any(asset.endsWith);
    // الصورة مالية الكارت، والشخصية دايمًا على شمال الصورة، فبناخد الجزء
    // الشمال منها والكتابة بتقعد على الفاضي اللي على اليمين.
    return PressScale(
      onTap: () => _openBook(index, recentChapter > 0 ? recentChapter : 1),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Nx.rCard),
            child: AspectRatio(
              aspectRatio: grid ? 16 / 9 : 16 / 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    asset,
                    fit: BoxFit.cover,
                    // الكارت ١٦:٥ أضيق من الصورة (١٦:٩) فـcover بتقص فوق
                    // وتحت. المحاذاة لفوق بتخلي الراس كاملة دايمًا والقص
                    // كله في الرجلين (ماركو، ١٢ ديسمبر: الراس ما تتقصش).
                    alignment: Alignment.topLeft,
                    // الصورة × كحلي الكارت: بتدخل في السطح بدل ما تبقى
                    // مستطيل فاتح فوقه.
                    color: widget.artMultiply ? const Color(0xFF16233C) : null,
                    colorBlendMode: widget.artMultiply
                        ? BlendMode.multiply
                        : BlendMode.srcOver,
                  ),
                  // تظليل من ناحية الكتابة بس، عشان الاسم يبان على أي صورة.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          strongScrim
                              ? const Color(0xF20A1526)
                              : const Color(0xD90A1526),
                          const Color(0x000A1526),
                        ],
                        stops: [0.0, strongScrim ? 0.80 : 0.68],
                      ),
                    ),
                  ),
                  // الكتابة في نص الكارت اليمين بس، عشان تفضل على الفاضي من
                  // الصورة وما تركزش على وش القديس.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FractionallySizedBox(
                        widthFactor: grid ? 0.54 : 0.58,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: Nx.uiSmall.copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.25,
                                shadows: const [
                                  Shadow(
                                    color: Color(0x88000000),
                                    blurRadius: 7,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (recentChapter > 0) ...[
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: Nx.cyan,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                ],
                                Text(
                                  '${uiNum(b.chapterCount)} إصحاح',
                                  maxLines: 1,
                                  style: Nx.uiSmall.copyWith(
                                    fontSize: 10.5,
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // الحافة: شريطين 1px بتدرّج قطري (مرجع ١٠ ديسمبر).
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: NxGlassRim(radius: Nx.rCard)),
            ),
          ),
        ],
      ),
    );
  }
}
