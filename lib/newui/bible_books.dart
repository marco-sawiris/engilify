import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../book_names.dart';
import '../glass.dart' show PressScale;
import '../liquid_glass.dart' show RefGlass;
import '../reading_plan.dart' show uiNum;
import '../screens/bible_screen.dart' show bookHeaderAsset;
import '../screens/nx_port_button.dart';
import '../screens/reader_screen.dart';
import '../screens/search_screen.dart';
import 'tokens.dart';
import 'widgets.dart';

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
    'رسائل بولس',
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
    'الرسائل الجامعة',
    [
      'يعقوب',
      'بطرس الأولى',
      'بطرس الثانية',
      'يوحنا الأولى',
      'يوحنا الثانية',
      'يوحنا الثالثة',
      'يهوذا',
    ],
  ),
  ('الرؤيا', ['رؤيا يوحنا']),
];

/// الكتاب المقدس: العهدين، البحث، آخر قراءاتك، وتصنيفات الأسفار بكروت
/// بصور الأسفار الحقيقية وعدد الإصحاحات.
class NxBibleBooksScreen extends StatefulWidget {
  final bool ot;
  const NxBibleBooksScreen({super.key, this.ot = true});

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
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: on ? Nx.cyan.withValues(alpha: 0.16) : Colors.transparent,
              borderRadius: BorderRadius.circular(Nx.rBtn),
              border: Border.all(
                color: on ? Nx.cyan : Colors.transparent,
                width: 1.2,
              ),
            ),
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
  Widget _viewControls() {
    Widget seg(
      List<(String, String, IconData?)> opts,
      String value,
      ValueChanged<String> onPick,
    ) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final o in opts) ...[
            if (o != opts.first) const SizedBox(width: 4),
            Builder(
              builder: (_) {
                final on = o.$1 == value;
                return PressScale(
                  onTap: () => onPick(o.$1),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: o.$3 == null ? 9 : 7,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: on
                          ? Nx.cyan.withValues(alpha: 0.16)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (o.$3 != null)
                          Icon(o.$3, size: 16, color: on ? Nx.cyan : Nx.ink70),
                        if (o.$3 != null && o.$2.isNotEmpty)
                          const SizedBox(width: 4),
                        if (o.$2.isNotEmpty)
                          Text(
                            o.$2,
                            style: Nx.uiSmall.copyWith(
                              fontSize: 11,
                              fontWeight: on
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: on ? Nx.cyan : Nx.ink70,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      );
    }

    return Row(
      children: [
        NxGlassCard(
          padding: const EdgeInsets.all(4),
          child: seg(
            const [
              ('grid', '', Icons.grid_view_rounded),
              ('list', '', Icons.view_list_rounded),
            ],
            AppState.booksLayout.value,
            AppState.setBooksLayout,
          ),
        ),
        const SizedBox(width: 8),
        NxGlassCard(
          padding: const EdgeInsets.all(4),
          child: seg(
            const [('full', 'نص كامل', null), ('short', 'اختصار', null)],
            AppState.bookNameStyle.value,
            AppState.setBookNameStyle,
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
          NxPortButton(
            label: '${Bible.books[e.key].name} ${uiNum(e.value)}',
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
        NxSectionLabel('$title · ${uiNum(items.length)}'),
        const SizedBox(height: 10),
        if (grid)
          LayoutBuilder(
            builder: (context, c) {
              const gap = 10.0;
              final w = (c.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final i in items)
                    SizedBox(
                      width: w,
                      child: _bookCard(i, books[i], recent[i] ?? 0, grid: true),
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

  /// اسم السفر على الكارت حسب اختيار المستخدم: الاسم الكامل زي ما هو في
  /// بيانات التطبيق، أو الاسم المختصر.
  String _cardName(Book b) {
    if (AppState.bookNameStyle.value == 'short') return b.name;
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
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Nx.rCard),
          border: Border.all(
            color: Colors.white.withValues(alpha: RefGlass.borderAlpha),
            width: RefGlass.borderWidth,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Nx.rCard),
          child: AspectRatio(
            aspectRatio: grid ? 16 / 9 : 16 / 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  alignment: Alignment.centerLeft,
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
                                Shadow(color: Color(0x88000000), blurRadius: 7),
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
      ),
    );
  }
}
