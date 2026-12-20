import 'package:flutter/material.dart';
import '../glass_core/glass_core.dart';

import '../app_state.dart';
import '../bible.dart';
import '../book_names.dart';
import '../reading_plan.dart';
import '../tracks.dart';
import '../widgets.dart';
import '../widgets/library_items.dart';
import 'reader_screen.dart';
import 'search_screen.dart';
import 'plan_screen.dart';
import 'bookmarks_screen.dart';
import 'library_screen.dart';
import 'about_screen.dart';
import '../newui/statistics.dart';
import '../newui/widgets.dart' show NxPressable, NxGlassCard, NxIconBar, NxIconBarItem, NxLayoutToggle, NxLayoutOption;
import '../liquid_glass.dart' show RefGlass;

const List<String> _ordinals = [
  'الأول',
  'الثاني',
  'الثالث',
  'الرابع',
  'الخامس',
  'السادس',
  'السابع',
  'الثامن',
  'التاسع',
  'العاشر',
];

String chapterName(int n) =>
    n >= 1 && n <= 10 ? 'الإصحاح ${_ordinals[n - 1]}' : 'الإصحاح $n';

/// أول شاشة في الكتاب المقدس: اختيار العهد.
class BibleScreen extends StatelessWidget {
  const BibleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    return Scaffold(
      body: SectionBackdrop(
        asset: kBibleSectionBg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'الكتاب المقدس', color: fg),
              Expanded(
                child: FutureBuilder<void>(
                  future: Bible.load(),
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const Center(child: SplashLoader(size: 54));
                    }
                    var ot = 0;
                    var nt = 0;
                    for (final b in Bible.books) {
                      if (b.deutero) continue;
                      b.ot ? ot++ : nt++;
                    }
                    return ListView(
                      padding: EdgeInsets.fromLTRB(appScreenGutter, 4, appScreenGutter, 24),
                      children: [
                        // ١) هيرو: كارت كبير بصورة الكتاب المقدس.
                        const _BibleHero(),
                        const SizedBox(height: _gap),
                        // ٢) كارت العهدين — بنفس ارتفاع الهيرو بالظبط.
                        _TestamentsCard(
                          ot: ot,
                          nt: nt,
                          fg: fg,
                          selectedOt: _lastOt(),
                          onOt: () => _open(
                            context,
                            const ReaderChoiceScreen(ot: true),
                          ),
                          onNt: () => _open(
                            context,
                            const ReaderChoiceScreen(ot: false),
                          ),
                        ),
                        const SizedBox(height: _gap),
                        // ٣) تلات صفوف بنفس الارتفاع: تقدمك، الخطة، البحث.
                        const _ProgressRow(),
                        const SizedBox(height: _gap),
                        const _PlanRow(),
                        const SizedBox(height: _gap),
                        _SearchRow(
                          onTap: () => _open(context, const SearchScreen()),
                        ),
                        const SizedBox(height: _gap),
                        // ترتيب بصري: العلامات أقصى اليمين، إحصائيات في النص،
                        // عن التطبيق أقصى الشمال (طلب ماركو باللفظ: «اعكس مكان
                        // العلامات وعن التطبيق»). التلاتة بنفس العرض والارتفاع
                        // والإطار، موزعين بالتساوي على الصف.
                        NxIconBar(
                          items: [
                            NxIconBarItem(
                              icon: Icons.bookmark_outline,
                              tooltip: 'العلامات',
                              onTap: () => _open(context, const LibraryScreen()),
                            ),
                            NxIconBarItem(
                              icon: Icons.insights_outlined,
                              tooltip: 'إحصائيات',
                              onTap: () => _open(context, const NxStatisticsScreen()),
                            ),
                            NxIconBarItem(
                              icon: Icons.info_outline,
                              tooltip: 'عن التطبيق',
                              onTap: () => _open(context, const AboutScreen()),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}

// اتساق الشاشة: نفس نصف القطر ونفس التعبية ونفس المسافة، وارتفاعات ثابتة
// عشان الكارتين الكبار يبقوا بنفس الارتفاع بالظبط والصفوف والمربعات كمان.
const double _r = 16;
const double _gap = appContentGap;
const double _bigH = 190; // الكارتين الكبار
const double _rowH = 76; // الصفوف والمربعات

/// ١) هيرو: كارت كبير بصورة الكتاب المقدس.
class _BibleHero extends StatelessWidget {
  const _BibleHero();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _bigH,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/headers/hdr_bible.jpg',
              fit: BoxFit.cover,
              alignment: const Alignment(0, 0.1),
            ),
            const IgnorePointer(child: _GlassGloss()),
            // نفس حد الكروت التانية عشان الشكل يبقى واحد.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// العهد اللي المستخدم كان فيه آخر مرة (من آخر سفر فتحه)، أو null لو مافتحش.
bool? _lastOt() {
  final b = AppState.lastBook;
  if (b.isEmpty) return null;
  final i = Bible.indexOfBook(b);
  if (i < 0) return null;
  return Bible.books[i].ot;
}

/// ٢) كارت العهدين: العهد القديم والجديد جوه بطاقة واحدة بنفس ستايل باقي الكروت.
class _TestamentsCard extends StatelessWidget {
  final int ot;
  final int nt;
  final Color fg;
  final VoidCallback onOt;
  final VoidCallback onNt;

  /// العهد اللي المستخدم كان فيه آخر مرة: true = القديم، false = الجديد،
  /// null = لسه مافتحش حاجة. المختار بيبان مضيء والتاني أغمق.
  final bool? selectedOt;
  const _TestamentsCard({
    required this.ot,
    required this.nt,
    required this.fg,
    required this.onOt,
    required this.onNt,
    this.selectedOt,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _bigH,
      child: NxGlassCard(radius: _r, padding: const EdgeInsets.fromLTRB(12, 12, 12, 8), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'اختَر العهد',
              style: TextStyle(
                color: fg,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: _TestamentRow(
                title: 'العهد القديم',
                subtitle: '${uiNum(ot)} سفر',
                header: 'assets/headers/hdr_moses.webp',
                onTap: onOt,
                selected: selectedOt,
              ),
            ),
            // فراغ حقيقي بين العهدين بدل خط رفيع: العين تفرّق بينهم على طول.
            const SizedBox(height: 12),
            Expanded(
              child: _TestamentRow(
                title: 'العهد الجديد',
                subtitle: '${uiNum(nt)} سفر',
                header: 'assets/headers/hdr_john.webp',
                onTap: onNt,
                selected: selectedOt == null ? null : !selectedOt!,
              ),
            ),
          ],
        )),
    );
  }
}

/// صف عهد واحد: صورة السفر + الاسم + عدد الأسفار.
class _TestamentRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String header;
  final VoidCallback onTap;

  /// true = العهد المختار (مضيء)، false = التاني (أغمق)، null = مفيش اختيار.
  final bool? selected;
  const _TestamentRow({
    required this.title,
    required this.subtitle,
    required this.header,
    required this.onTap,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: NxPressable(glass: true, selected: selected == true, 
borderRadius: BorderRadius.circular(_r),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          decoration: glassStrip(BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected == null
                ? null
                : selected!
                    ? Colors.white.withValues(alpha: 0.12)
                    : const Color(0xFF071B3B).withValues(alpha: 0.45),
          )),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Image.asset(header, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: lbni.withValues(alpha: selected == false ? 0.62 : 1.0),
                        fontSize: 18,
                        fontWeight: selected == false ? FontWeight.w700 : FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: lbni.withValues(alpha: selected == false ? 0.45 : 0.70),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_left, color: accentNow(), size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// نفس وصفة زجاج الأزرار (مسحة قطرية + لمعة علوية وسفلية) بس أقوى، مرسومة
/// فوق صورة كارت العهد عشان تبان كزرار بارز.
class _GlassGloss extends StatelessWidget {
  const _GlassGloss();

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(28);
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: r,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.20),
                  Colors.transparent,
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.18),
                ],
                stops: const [0.0, 0.28, 0.7, 1.0],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: r,
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [
                  Colors.white.withValues(alpha: 0.30),
                  Colors.transparent,
                  Colors.transparent,
                  Colors.white.withValues(alpha: 0.30),
                ],
                stops: const [0.0, 0.22, 0.78, 1.0],
              ),
            ),
          ),
        ),
        Positioned(
          top: 0, left: 22, right: 22, height: 2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                Colors.transparent,
                Colors.white.withValues(alpha: 0.9),
                Colors.transparent,
              ]),
            ),
          ),
        ),
        Positioned(
          bottom: 0, left: 22, right: 22, height: 2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                Colors.transparent,
                Colors.white.withValues(alpha: 0.5),
                Colors.transparent,
              ]),
            ),
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(3.4),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24.5),
                border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// أسفار العهد المختار.
/// القراء وما عندهم من أسفار. برسوم القمص إسحق: بشائر ملحنة وتراتيل وأسفار محددة، د. عادل: الكتاب كله.
const String kReaderBarsoum = 'برسوم القمص إسحق';
const String kReaderAdel = 'د. عادل نصحي';
const Map<String, String> kBarsoumBooks = {
  'متى': 'بشارة ملحنة',
  'مرقس': 'بشارة ملحنة',
  'لوقا': 'بشارة ملحنة',
  'يوحنا': 'بشارة ملحنة',
  'الأمثال': 'ترتيل',
  'الجامعة': 'ترتيل',
  'نشيد الأنشاد': 'ترتيل',
  'المزامير': 'ترتيل',
  'أعمال الرسل': 'قراءة',
  'رؤيا يوحنا': 'قراءة',
  'بطرس الأولى': 'قراءة',
  'يوحنا الأولى': 'قراءة',
  'يوحنا الثانية': 'قراءة',
  'يوحنا الثالثة': 'قراءة',
  'يهوذا': 'قراءة',
  'يعقوب': 'قراءة',
  'العبرانيين': 'قراءة',
  'غلاطية': 'قراءة',
  'تسالونيكي الأولى': 'قراءة',
  'تيموثاوس الأولى': 'قراءة',
  'أفسس': 'قراءة',
};

/// الخطوة التانية: اختيار القارئ قبل الأسفار.
/// للمعاينة بس: يظهر كارت الدراما الكتابية (لسه من غير صوت).
bool kShowDramaPreview = false;

class _ReaderSquare extends StatelessWidget {
  final String name, note;
  final String? image;
  final Color fg;
  const _ReaderSquare({
    required this.name,
    required this.note,
    required this.image,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FractionallySizedBox(
            widthFactor: 0.66,
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: cyan.withValues(alpha: 0.7),
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: image == null
                      ? const Icon(Icons.person, color: Colors.white70)
                      : Image.asset(
                          image!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.person, color: Colors.white70),
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: fg,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: 36,
            child: Text(
              note,
              textAlign: TextAlign.center,
              maxLines: 3,
              style: TextStyle(
                color: fg.withValues(alpha: 0.7),
                fontSize: 11.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReaderChoiceScreen extends StatelessWidget {
  final bool ot;
  const ReaderChoiceScreen({super.key, required this.ot});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final names = [
      kReaderBarsoum,
      kReaderAdel,
      kReaderOnav,
      'الكتاب المقدس الدرامي',
    ];
    final imgs = <String?>[
      'assets/img/barsoum.jpg',
      'assets/img/nasshi.jpg',
      'assets/img/reader_onav.jpg',
      'assets/img/reader_drama.png',
    ];
    final notes = [
      ot
          ? 'ترتيل الأمثال والجامعة ونشيد الأنشاد والمزامير'
          : 'البشائر الملحنة وأسفار مختارة',
      'ترجمة سميث فان دايك',
      'بث مباشر أونلاين فقط',
      'صوت درامي',
    ];
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: PickerGradient(
          child: SafeArea(
            child: Column(
              children: [
                TopBar(title: ot ? 'العهد القديم' : 'العهد الجديد', color: fg),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: ot ? [indigo, violet] : [royal, cyan],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          ot ? 'أنت في: العهد القديم' : 'أنت في: العهد الجديد',
                          style: const TextStyle(
                            color: lbni,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, c) {
                          const gap = 12.0;
                          final w = (c.maxWidth - gap) / 2;
                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              for (var i = 0; i < names.length; i++)
                                SizedBox(
                                  width: w,
                                  child: NxPressable(
                                    onTap: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => BookListScreen(
                                                ot: ot,
                                                reader: names[i],
                                              ),
                                            ),
                                          ),
                                    child: Opacity(
                                      opacity: 1,
                                      child: _ReaderSquare(
                                        name: names[i] == kReaderAdel
                                            ? 'الكتاب المقدس'
                                            : names[i] == kReaderBarsoum
                                            ? 'برسوم القمص إسحق'
                                            : names[i],
                                        note: notes[i],
                                        image: imgs[i],
                                        fg: fg,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BookListScreen extends StatelessWidget {
  final bool ot;
  final String? reader;
  const BookListScreen({super.key, required this.ot, this.reader});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(
                title: reader == null
                    ? (ot ? 'العهد القديم' : 'العهد الجديد')
                    : reader!,
                color: fg,
              ),
              _LayoutToggle(
                fg: fg,
                value: AppState.booksLayout,
                onChange: AppState.setBooksLayout,
              ),
              Expanded(
                child: ValueListenableBuilder<String>(
                  valueListenable: AppState.booksLayout,
                  builder: (context, layout, _) => FutureBuilder<void>(
                    future: Bible.load(),
                    builder: (context, snap) {
                      if (snap.connectionState != ConnectionState.done) {
                        return const Center(child: SplashLoader(size: 54));
                      }
                      final grid = layout == 'grid';
                      final sections = <MapEntry<int, List<int>>>[];
                      // 0 = جديد، 1 = قديم، 2 = الأسفار القانونية الثانية
                      final kinds = reader == kReaderBarsoum
                          ? (ot ? [1, 0] : [0, 1])
                          : reader == kReaderOnav
                          ? (ot ? [1] : [0])
                          : (ot ? [1, 2] : [0]);
                      for (final t in kinds) {
                        final l = <int>[];
                        for (var i = 0; i < Bible.books.length; i++) {
                          final bk = Bible.books[i];
                          final kind = bk.deutero ? 2 : (bk.ot ? 1 : 0);
                          if (kind != t) continue;
                          if (reader == kReaderBarsoum &&
                              !kBarsoumBooks.containsKey(Bible.books[i].name))
                            continue;
                          l.add(i);
                        }
                        if (l.isNotEmpty) sections.add(MapEntry(t, l));
                      }
                      Widget card(int i) {
                        final b = Bible.books[i];
                        return NxPressable(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReaderPageScreen(
                                bookIndex: i,
                                readerName: reader,
                              ),
                            ),
                          ),
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  b.name,
                                  style: TextStyle(
                                    color: fg,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  reader == kReaderBarsoum
                                      ? '${kBarsoumBooks[b.name]} · ${uiNum(b.chapterCount)} إصحاح'
                                      : '${uiNum(b.chapterCount)} إصحاح',
                                  style: TextStyle(
                                    color: fg.withValues(alpha: 0.6),
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      Widget gridCard(int i) {
                        final b = Bible.books[i];
                        // الكتاب اللي المستخدم كان فيه آخر مرة: إطار أوضح ونص أنور،
                        // من غير لون (قاعدة ماركو: التحديد مالوش لون).
                        final isLast = AppState.lastBook == b.name;
                        return NxPressable(glass: true, selected: isLast, borderRadius: BorderRadius.circular(6), 
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReaderPageScreen(
                                bookIndex: i,
                                readerName: reader,
                              ),
                            ),
                          ),
                          child: Container(
                            clipBehavior: Clip.antiAlias,
                            decoration: glassStrip(BoxDecoration(
                              color: const Color(0xFF08080C),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isLast
                                    ? const Color(0xFFE2453C).withValues(alpha: 0.55)
                                    : Colors.white.withValues(alpha: 0.06),
                                width: isLast ? 1.5 : 1,
                              ),
                            )),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // صورة السفر جوه المربع، والباقي اسمه وعدد الإصحاحات.
                                Expanded(
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      if (bookHeaderAsset(b.name) != null)
                                        Image.asset(
                                          bookHeaderAsset(b.name)!,
                                          fit: BoxFit.cover,
                                          alignment: Alignment.topLeft,
                                        ),
                                      // تغميق خفيف عشان الاسم يبان فوق الصورة.
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.black.withValues(alpha: 0.10),
                                              Colors.black.withValues(alpha: 0.55),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(2, 4, 2, 8),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        b.name,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          // ماركو وافق: السفر اللي هو واقف فيه يبقى أحمر.
                                          color: isLast ? const Color(0xFFE2453C) : Colors.white.withValues(alpha: 0.95),
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          height: 1.15,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        '${uiNum(b.chapterCount)} إصحاح',
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.55),
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return CustomScrollView(
                        slivers: [
                          for (final sec in sections) ...[
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  12,
                                  16,
                                  4,
                                ),
                                child: Row(
                                  children: [
                                    if (grid)
                                      Text(
                                        sec.key == 2
                                            ? 'الأسفار القانونية الثانية'
                                            : sec.key == 1
                                            ? 'العهد القديم'
                                            : 'العهد الجديد',
                                        style: TextStyle(
                                          color: fg,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.4,
                                        ),
                                      )
                                    else
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: sec.key == 2
                                              ? [violet, royal]
                                              : sec.key == 1
                                              ? [indigo, violet]
                                              : [royal, cyan],
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        sec.key == 2
                                            ? 'الأسفار القانونية الثانية'
                                            : sec.key == 1
                                            ? 'العهد القديم'
                                            : 'العهد الجديد',
                                        style: const TextStyle(
                                          color: lbni,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      '${uiNum(sec.value.length)} سفر',
                                      style: TextStyle(
                                        color: fg.withValues(alpha: 0.6),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.all(16),
                              sliver: SliverGrid(
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: grid ? 4 : 2,
                                      mainAxisSpacing: grid ? 8 : 10,
                                      crossAxisSpacing: grid ? 8 : 10,
                                      childAspectRatio: grid ? 1.0 : 2.6,
                                    ),
                                delegate: SliverChildBuilderDelegate(
                                  (c, k) => grid
                                      ? gridCard(sec.value[k])
                                      : card(sec.value[k]),
                                  childCount: sec.value.length,
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// صفحة القارئ: صورة القارئ واختيار الإصحاح.
class ReaderPageScreen extends StatefulWidget {
  final int bookIndex;
  final String? readerName;
  const ReaderPageScreen({super.key, required this.bookIndex, this.readerName});

  @override
  State<ReaderPageScreen> createState() => _ReaderPageScreenState();
}

class _ReaderPageScreenState extends State<ReaderPageScreen> {
  int _reader = 0;

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final book = Bible.books[widget.bookIndex];
    final bookTracks = tracks
        .where(
          (t) =>
              trackIsBook(t, widget.bookIndex, book.name) &&
              (widget.readerName == null || t.subtitle == widget.readerName),
        )
        .toList();
    // كل إصحاحات السفر بتظهر دايمًا؛ اللي مالهوش صوت عند القارئ المختار بيبان باهت.
    final chapterNums = [
      for (var c = 1; c <= book.chapterCount; c++) c,
    ];
    // قراء السفر من غير تكرار (كل إصحاح له تراك، فنفس القارئ كان بيتكرر).
    final readerTracks = <Track>[];
    for (final t in bookTracks) {
      if (!readerTracks.any((r) => r.subtitle == t.subtitle))
        readerTracks.add(t);
    }
    final selReader = readerTracks.isEmpty
        ? null
        : readerTracks[_reader.clamp(0, readerTracks.length - 1)].subtitle;
    final reader = selReader == null
        ? null
        : bookTracks.firstWhere((t) => t.subtitle == selReader);

    // صوت القارئ المختار بس: لو مالوش تسجيل للإصحاح يبقى null،
    // مش بناخد صوت قارئ تاني مكانه.
    Track? audioFor(int ch) {
      for (final t in bookTracks) {
        if (t.chapter != ch) continue;
        if (selReader == null || t.subtitle == selReader) return t;
      }
      return null;
    }

    void open(int ch) {
      final a = audioFor(ch);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReaderScreen(
            bookIndex: widget.bookIndex,
            chapter: ch,
            track: a,
            missingAudioReader: a == null ? selReader : null,
          ),
        ),
      );
    }

    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: book.name, color: fg),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 4, appScreenGutter, 24),
                  children: [
                    _ReaderHero(
                      book: book,
                      reader: reader,
                      onListen: reader == null
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReaderScreen(
                                  bookIndex: widget.bookIndex,
                                  chapter: reader.chapter ?? 1,
                                  track: reader,
                                ),
                              ),
                            ),
                    ),
                    if (readerTracks.length > 1) ...[
                      const SizedBox(height: 12),
                      ReaderPetals(
                        names: readerTracks.map((t) => t.subtitle).toList(),
                        images: readerTracks.map((t) => t.image).toList(),
                        selected: _reader,
                        onSelect: (i) => setState(() => _reader = i),
                        fg: fg,
                      ),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Text(
                          'اختَر الإصحاح',
                          style: TextStyle(
                            color: fg,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        _LayoutToggle(
                          fg: fg,
                          value: AppState.chapterLayout,
                          onChange: AppState.setChapterLayout,
                          dense: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ValueListenableBuilder<String>(
                      valueListenable: AppState.chapterLayout,
                      builder: (context, layout, _) => layout == 'grid'
                          ? _ChapterGrid(
                              chapters: chapterNums,
                              audioFor: audioFor,
                              onTap: open,
                              fg: fg,
                            )
                          : Column(
                              children: [
                                for (final ch in chapterNums)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: _ChapterRow(
                                      chapter: ch,
                                      hasAudio: audioFor(ch) != null,
                                      fg: fg,
                                      onTap: () => open(ch),
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// لون «مش متاح»: كهرماني فاتح بيتقرا على الخلفية الغامقة.
const Color _amberSoft = Color(0xFF20C7E8);

/// صف إصحاح في عرض القائمة: رقم + اسم الإصحاح، وحالة «مش متاح» شيب واضح
/// على الإصحاحات اللي مالهاش صوت بس (اسم القارئ فوق في الهيدر).
class _ChapterRow extends StatelessWidget {
  final int chapter;
  final bool hasAudio;
  final Color fg;
  final VoidCallback onTap;
  const _ChapterRow({
    required this.chapter,
    required this.hasAudio,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NxPressable(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: hasAudio ? 0.22 : 0.10),
                borderRadius: BorderRadius.circular(12),
                border: hasAudio
                    ? null
                    : Border.all(color: fg.withValues(alpha: 0.18)),
              ),
              child: Text(
                uiNum(chapter),
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: hasAudio ? Colors.white : fg.withValues(alpha: 0.55),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                chapterName(chapter),
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: hasAudio ? fg : fg.withValues(alpha: 0.55),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
            if (hasAudio)
              Icon(Icons.play_circle_fill, color: primary, size: 22)
            else
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: _amberSoft.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _amberSoft.withValues(alpha: 0.6)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.headset_off_rounded,
                      size: 12,
                      color: _amberSoft,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'مش متاح',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        color: _amberSoft,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// عرض الشبكة: دواير بأرقام الإصحاحات، واللي مالهوش صوت بيبان باهت
/// وعليه قفل صغير على الدايره نفسها.
class _ChapterGrid extends StatelessWidget {
  final List<int> chapters;
  final Track? Function(int) audioFor;
  final void Function(int) onTap;
  final Color fg;
  const _ChapterGrid({
    required this.chapters,
    required this.audioFor,
    required this.onTap,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: chapters.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, i) {
        final ch = chapters[i];
        return NxPressable(
          onTap: () => onTap(ch),
          child: _ChapterCircle(
            chapter: ch,
            hasAudio: audioFor(ch) != null,
            fg: fg,
          ),
        );
      },
    );
  }
}

class _ChapterCircle extends StatelessWidget {
  final int chapter;
  final bool hasAudio;
  final Color fg;
  const _ChapterCircle({
    required this.chapter,
    required this.hasAudio,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: hasAudio
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        primary.withValues(alpha: 0.34),
                        royal.withValues(alpha: 0.22),
                      ],
                    )
                  : null,
              color: hasAudio ? null : fg.withValues(alpha: 0.05),
              border: Border.all(
                color: hasAudio
                    ? primary.withValues(alpha: 0.55)
                    : fg.withValues(alpha: 0.16),
                width: 1,
              ),
            ),
            child: Text(
              uiNum(chapter),
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: hasAudio ? Colors.white : fg.withValues(alpha: 0.42),
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                fontFamily: 'Cairo',
              ),
            ),
          ),
        ),
        if (!hasAudio)
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: Container(
              width: 14,
              height: 14,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF04122A),
                border: Border.all(
                  color: _amberSoft.withValues(alpha: 0.85),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.lock_rounded,
                size: 8,
                color: _amberSoft,
              ),
            ),
          ),
      ],
    );
  }
}

class _ReaderHero extends StatelessWidget {
  final Book book;
  final Track? reader;
  final VoidCallback? onListen;
  const _ReaderHero({
    required this.book,
    required this.reader,
    required this.onListen,
  });

  @override
  Widget build(BuildContext context) {
    final t = reader;
    return Container(
      height: 230,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: cyan.withValues(alpha: 0.48), width: 1.2),
        boxShadow: [BoxShadow(color: cyan.withValues(alpha: 0.16), blurRadius: 22, offset: const Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Builder(
              builder: (_) {
                final fallback = t?.image != null
                    ? Image.asset(
                        t!.image!,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -0.4),
                        errorBuilder: (_, __, ___) => Container(color: royal),
                      )
                    : Container(color: royal);
                final hdr = bookHeaderAsset(book.name);
                if (hdr == null) return fallback;
                // لو الصورة غير موجودة نرجع للشكل الأصلي.
                return Image.asset(
                  hdr,
                  fit: BoxFit.cover,
                  alignment: const Alignment(-0.7, -0.3),
                  errorBuilder: (_, __, ___) => fallback,
                );
              },
            ),
            // تدرج غامق من تحت ولون بنفسجي زي كارت الـ CodePen
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    navy.withValues(alpha: 0.10),
                    deepNavy.withValues(alpha: 0.92),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Builder(builder: (_) {
                    final ls = bookNameLines(book.name);
                    return Text(
                      ls.join('\n'),
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        color: lbni,
                        fontSize: bookNameFontSize(ls),
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                      ),
                    );
                  }),
                  const SizedBox(height: 2),
                  Text(
                    t?.subtitle ?? 'قراءة نصية',
                    style: TextStyle(
                      color: lbni.withValues(alpha: 0.75),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (onListen != null)
                    NxPressable(
                      onTap: onListen,
                      child: GlassCard(
                        radius: 16,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.play_circle_fill, color: lbni, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'اسمع الآن',
                              style: TextStyle(
                                color: lbni,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// شبكة الإصحاحات (بتتستخدم من البحث والعلامات).
class ChaptersScreen extends StatelessWidget {
  final int bookIndex;
  const ChaptersScreen({super.key, required this.bookIndex});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final book = Bible.books[bookIndex];
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: book.name, color: fg),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 72,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.92,
                  ),
                  itemCount: book.chapterCount,
                  itemBuilder: (context, i) {
                    return Material(
                      color: Colors.transparent,
                      child: NxPressable(
borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                              bookIndex: bookIndex,
                              chapter: i + 1,
                            ),
                          ),
                        ),
                        child: GlassCard(
                          padding: EdgeInsets.zero,
                          radius: 16,
                          strength: 0.55,
                          child: Center(
                            child: Text(
                              uiNum(i + 1),
                              style: TextStyle(
                                color: fg,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// حقل البحث بعدسة الزجاج السائل (ماركو 3 ديسمبر): بنفس عرض كروت العهد،
/// بيفتح شاشة البحث. النص والأيقونة حادّين فوق الزجاج.
/// صف واحد بنفس الارتفاع ونفس الستايل لكل الصفوف التلاتة.
class _RowCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _RowCard({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _rowH,
      child: Material(
        color: Colors.transparent,
        child: NxPressable(
          borderRadius: BorderRadius.circular(_r),
          onTap: onTap,
          child: NxGlassCard(radius: _r, padding: const EdgeInsets.symmetric(horizontal: 12), child: Center(child: child)),
        ),
      ),
    );
  }
}

/// «تقدمك في الكتاب»: النسبة والشريط والتفصيل، في نفس ارتفاع باقي الصفوف.
class _ProgressRow extends StatelessWidget {
  const _ProgressRow();

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    var otT = 0, ntT = 0, otR = 0, ntR = 0;
    for (var i = 0; i < Bible.books.length; i++) {
      final b = Bible.books[i];
      if (b.ot) {
        otT += b.chapterCount;
      } else {
        ntT += b.chapterCount;
      }
      for (var c = 1; c <= b.chapterCount; c++) {
        if (AppState.readChapters.contains('$i:$c')) {
          if (b.ot) {
            otR++;
          } else {
            ntR++;
          }
        }
      }
    }
    final t = otT + ntT, r = otR + ntR;
    String pct(int a, int b) => b == 0
        ? isoNum('٠٪')
        : (a > 0 && a * 100 < b
            ? 'أقل من ${isoNum('١٪')}'
            : isoNum('${uiNum((a * 100 / b).round())}٪'));
    return _RowCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.insights_rounded,
                  color: cyan.withValues(alpha: 0.85), size: 16),
              const SizedBox(width: 7),
              Text('تقدمك في الكتاب',
                  style: TextStyle(
                      color: fg.withValues(alpha: 0.92),
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
              const Spacer(),
              Text(t == 0 ? pct(0, 1) : pct(r, t),
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                      color: cyan.withValues(alpha: 0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: t == 0 ? 0 : r / t,
              minHeight: 5,
              backgroundColor: Colors.white.withValues(alpha: 0.10),
              valueColor: const AlwaysStoppedAnimation(cyan),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            r == 0
                ? 'العهد القديم ${pct(otR, otT)} · العهد الجديد ${pct(ntR, ntT)} · لسه ما بدأتش من ${isoNum(arNum(t))} إصحاح'
                : 'العهد القديم ${pct(otR, otT)} · العهد الجديد ${pct(ntR, ntT)} · اقرأت ${isoNum(arNum(r))} من ${isoNum(arNum(t))} إصحاح',
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

/// «خطة القراءة»: نفس ارتفاع باقي الصفوف.
class _PlanRow extends StatelessWidget {
  const _PlanRow();

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    Plans.build();
    if (Plans.all.isEmpty) return const SizedBox(height: _rowH);
    final plan = Plans.all.first;
    var done = 0;
    PlanDay? next;
    for (final d in plan.days) {
      if (AppState.isPlanDayDone(plan.id, d.day)) {
        done++;
      } else {
        next ??= d;
      }
    }
    final sub = next == null
        ? 'خلصت الخطة كاملة'
        : 'الورد الجاي: ${next.label} · خلصت ${isoNum(uiNum(done))} من ${isoNum(uiNum(plan.total))} يوم';
    return _RowCard(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const PlanScreen())),
      child: Row(
        children: [
          Icon(Icons.checklist_rtl_rounded, color: accentNow(), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('خطة القراءة',
                    style: TextStyle(
                        color: fg,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: fg.withValues(alpha: 0.60), fontSize: 11.5)),
              ],
            ),
          ),
          Icon(Icons.chevron_left, color: accentNow(), size: 22),
        ],
      ),
    );
  }
}

/// «البحث»: نفس ارتفاع باقي الصفوف.
class _SearchRow extends StatelessWidget {
  final VoidCallback onTap;
  const _SearchRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _RowCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(Icons.search, color: accentNow(), size: 20),
          const SizedBox(width: 10),
          Text(
            'ابحث داخل الكتاب المقدس',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

/// العلامات / إحصائيات / عن التطبيق: تلات كبسولات بعدسة الزجاج السائل تحت
/// حقل البحث (العلامات يمين، إحصائيات في النص، عن التطبيق شمال).
/// الكاوستك والإطار الداخلي مقفولين: على الحجم الصغير ده كانوا بيبانوا كإطار
/// تاني جوه الكبسولة، فالزرار بيبقي بإطار واحد بس.
class _TextAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _TextAction({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: NxPressable(
        borderRadius: BorderRadius.circular(_r),
        onTap: onTap,
        child: SizedBox(
 height: _rowH,
 child: NxGlassCard(radius: _r, padding: EdgeInsets.zero, child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: accentNow(), size: 20),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          )),
 ),
      ),
    );
  }
}

/// متابعة آخر قراءة: زرار زجاج واحد بنفس أسلوب العلامات/إحصائيات/عن التطبيق.
const Map<String, String> kBookAbbr = {
  'التكوين': 'تك',
  'الخروج': 'خر',
  'اللاويين': 'لا',
  'العدد': 'عد',
  'التثنية': 'تث',
  'يشوع': 'يش',
  'القضاة': 'قض',
  'راعوث': 'را',
  'صموئيل الأول': 'صم1',
  'صموئيل الثاني': 'صم2',
  'الملوك الأول': 'مل1',
  'الملوك الثاني': 'مل2',
  'أخبار الأيام الأول': 'أخ1',
  'أخبار الأيام الثاني': 'أخ2',
  'عزرا': 'عز',
  'نحميا': 'نح',
  'أستير': 'أس',
  'أيوب': 'أي',
  'المزامير': 'مز',
  'الأمثال': 'أم',
  'الجامعة': 'جا',
  'نشيد الأنشاد': 'نش',
  'إشعياء': 'إش',
  'إرميا': 'إر',
  'مراثي إرميا': 'مرا',
  'حزقيال': 'حز',
  'دانيال': 'دا',
  'هوشع': 'هو',
  'يوئيل': 'يوئ',
  'عاموس': 'عا',
  'عوبديا': 'عو',
  'يونان': 'يون',
  'ميخا': 'مي',
  'ناحوم': 'نا',
  'حبقوق': 'حب',
  'صفنيا': 'صف',
  'حجي': 'حج',
  'زكريا': 'زك',
  'ملاخي': 'مل',
  'متى': 'مت',
  'مرقس': 'مر',
  'لوقا': 'لو',
  'يوحنا': 'يو',
  'أعمال الرسل': 'أع',
  'رومية': 'رو',
  'كورنثوس الأولى': 'كو1',
  'كورنثوس الثانية': 'كو2',
  'غلاطية': 'غل',
  'أفسس': 'أف',
  'فيلبي': 'في',
  'كولوسي': 'كو',
  'تسالونيكي الأولى': 'تس1',
  'تسالونيكي الثانية': 'تس2',
  'تيموثاوس الأولى': 'تي1',
  'تيموثاوس الثانية': 'تي2',
  'تيطس': 'تي',
  'فليمون': 'فل',
  'العبرانيين': 'عب',
  'يعقوب': 'يع',
  'بطرس الأولى': 'بط1',
  'بطرس الثانية': 'بط2',
  'يوحنا الأولى': 'يو1',
  'يوحنا الثانية': 'يو2',
  'يوحنا الثالثة': 'يو3',
  'يهوذا': 'يه',
  'رؤيا يوحنا': 'رؤ',
};

/// اختصار عربي للسفر (مشتق من الاسم): أول حروف الاسم الأساسي، ومعاه رقم لو فيه "الأولى/الثانية/الثالثة".
String bookAbbr(String name) {
  final fixed = kBookAbbr[name];
  if (fixed != null) return fixed;
  var n = AppState.stripTashkeel(name).trim();
  if (n.startsWith('أعمال')) return 'أع';
  var num = '';
  if (n.endsWith('الأولى')) num = '١';
  if (n.endsWith('الثانية')) num = '٢';
  if (n.endsWith('الثالثة')) num = '٣';
  for (final p in ['سفر ', 'رسالة ', 'إنجيل ', 'انجيل ', 'نبوة ', 'مزامير ']) {
    if (n.startsWith(p) && n.length > p.length) {
      n = n.substring(p.length);
      break;
    }
  }
  var w = n.split(' ').first;
  if (w.startsWith('ال') && w.length > 4) w = w.substring(2);
  final len = num.isEmpty ? 3 : 2;
  w = w.length > len ? w.substring(0, len) : w;
  return num.isEmpty ? w : '$num $w';
}

/// اختيار شكل قائمة الأسفار (قائمة / شبكة) على [NxLayoutToggle].
/// نسخة [dense] جنب عنوان داخل الصفحة، والعادية بمسافة جانبية.
class _LayoutToggle extends StatelessWidget {
  final Color fg;
  final ValueNotifier<String> value;
  final ValueChanged<String> onChange;

  /// نسخة مصغّرة تتحط جنب عنوان داخل الصفحة (مش فوق لوحدها).
  final bool dense;
  const _LayoutToggle({
    required this.fg,
    required this.value,
    required this.onChange,
    this.dense = false,
  });

  static const _options = [
    NxLayoutOption(id: 'list', icon: Icons.view_agenda_outlined, tooltip: 'قائمة'),
    NxLayoutOption(id: 'grid', icon: Icons.grid_view, tooltip: 'شبكة'),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: value,
      builder: (context, v, _) {
        final bar = NxLayoutToggle(
          options: _options,
          value: v,
          onChange: onChange,
          dense: dense,
        );
        if (dense) return bar;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
          child: bar,
        );
      },
    );
  }
}

const _headerGroups = <String, List<String>>{
  'paul': [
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
  'moses': ['التكوين', 'الخروج', 'اللاويين', 'العدد', 'التثنية'],
  'joshua': [
    'يشوع',
    'القضاة',
    'راعوث',
    'صموئيل الأول',
    'الملوك الثاني',
    'أخبار الأيام الأول',
    'عزرا',
    'نحميا',
    'أستير',
    'طوبيا',
    'يهوديت',
    'المكابيين الأول',
    'المكابيين الثاني',
  ],
  'solomon': [
    'الملوك الأول',
    'أخبار الأيام الثاني',
    'أيوب',
    'الأمثال',
    'الجامعة',
    'نشيد الأنشاد',
    'الحكمة',
    'يشوع بن سيراخ',
  ],
  'isaiah': ['إشعياء', 'إرميا', 'مراثي إرميا', 'حزقيال', 'دانيال', 'باروخ'],
  'elijah': [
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
  'peter': ['يعقوب', 'بطرس الأولى', 'بطرس الثانية', 'يهوذا'],
  'matthew': ['متى'],
  'mark': ['مرقس'],
  'luke': ['لوقا'],
  'john': ['يوحنا', 'يوحنا الأولى', 'يوحنا الثانية', 'يوحنا الثالثة'],
  'psalms': ['المزامير', 'صموئيل الثاني'],
  'acts': ['أعمال الرسل'],
  'revelation': ['رؤيا يوحنا'],
};

const _bookOwnHeader = <String, String>{
  'القضاة': 'gideon',
  'راعوث': 'ruth',
  'صموئيل الأول': 'samuel1',
  'الملوك الثاني': 'kings2',
  'أخبار الأيام الأول': 'chron1',
  'عزرا': 'ezra',
  'نحميا': 'nehemiah',
  'أستير': 'esther',
  'أيوب': 'job',
  'إرميا': 'jeremiah',
  'مراثي إرميا': 'lamentations',
  'حزقيال': 'ezekiel',
  'دانيال': 'daniel',
  'طوبيا': 'tobit',
  'يهوديت': 'judith',
  'الحكمة': 'wisdom',
  'يشوع بن سيراخ': 'sirach',
  'باروخ': 'baruch',
  'المكابيين الأول': 'maccabees',
  'المكابيين الثاني': 'maccabees',
  'هوشع': 'hosea',
  'يوئيل': 'joel',
  'عاموس': 'amos',
  'عوبديا': 'obadiah',
  'يونان': 'jonah',
  'ميخا': 'micah',
  'ناحوم': 'nahum',
  'حبقوق': 'habakkuk',
  'صفنيا': 'zephaniah',
  'حجي': 'haggai',
  'زكريا': 'zechariah',
  'ملاخي': 'malachi',
  'يعقوب': 'james',
  'يهوذا': 'jude',
};

String? bookHeaderAsset(String name) {
  final own = _bookOwnHeader[name];
  if (own != null) return 'assets/headers/hdr_$own.webp';
  for (final e in _headerGroups.entries) {
    if (e.value.contains(name)) return 'assets/headers/hdr_${e.key}.webp';
  }
  return null;
}
