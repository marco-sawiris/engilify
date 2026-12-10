import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../book_names.dart';
import '../glass.dart' show PressScale;
import '../reading_plan.dart' show uiNum;
import '../screens/bible_screen.dart' show bookHeaderAsset;
import '../screens/reader_screen.dart';
import '../screens/search_screen.dart';
import 'tokens.dart';
import 'widgets.dart';

/// تصنيفات الأسفار بالترتيب الكنسي. الأسماء هنا هي نفس أسماء Bible.books
/// بالحرف؛ أي اسم مش موجود في البيانات بيتشال تلقائيًا ومش بيظهر.
const List<(String, List<String>)> _otCategories = [
  ('أسفار موسى الخمسة', [
    'التكوين',
    'الخروج',
    'اللاويين',
    'العدد',
    'التثنية',
  ]),
  ('الأسفار التاريخية', [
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
  ]),
  ('أسفار الحكمة والشعر', [
    'أيوب',
    'المزامير',
    'الأمثال',
    'الجامعة',
    'نشيد الأنشاد',
    'الحكمة',
    'يشوع بن سيراخ',
  ]),
  ('الأنبياء الكبار', [
    'إشعياء',
    'إرميا',
    'مراثي إرميا',
    'باروخ',
    'حزقيال',
    'دانيال',
  ]),
  ('الأنبياء الصغار', [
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
  ]),
];

const List<(String, List<String>)> _ntCategories = [
  ('الأناجيل الأربعة', ['متى', 'مرقس', 'لوقا', 'يوحنا']),
  ('أعمال الرسل', ['أعمال الرسل']),
  ('رسائل بولس', [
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
  ]),
  ('الرسائل الجامعة', [
    'يعقوب',
    'بطرس الأولى',
    'بطرس الثانية',
    'يوحنا الأولى',
    'يوحنا الثانية',
    'يوحنا الثالثة',
    'يهوذا',
  ]),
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
      child: FutureBuilder<void>(
        future: Bible.load(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: Nx.cyan, strokeWidth: 2),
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
            padding: const EdgeInsets.fromLTRB(Nx.gutter, 10, Nx.gutter, 28),
            children: [
              _testaments(otCount, ntCount),
              const SizedBox(height: 12),
              _searchRow(),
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
      child: Row(children: [
        seg('العهد القديم', '${uiNum(otCount)} سفر', true),
        const SizedBox(width: 6),
        seg('العهد الجديد', '${uiNum(ntCount)} سفر', false),
      ]),
    );
  }

  Widget _searchRow() => NxGlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SearchScreen()),
        ),
        child: Row(children: [
          const Icon(Icons.search_rounded, color: Nx.cyan, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'ابحث في الكتاب المقدس',
              style: Nx.ui.copyWith(color: Nx.ink45, fontSize: 13),
            ),
          ),
        ]),
      );

  // ------------------------------------------------------- آخر قراءاتك

  Widget _recentStrip(Map<int, int> recent) {
    final entries = recent.entries.take(3).toList();
    return Row(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _recentCard(entries[i].key, entries[i].value)),
        ],
        // بيملأ الفراغ لو أقل من 3 عشان الكروت تفضل بنفس العرض.
        for (var i = entries.length; i < 3; i++) ...[
          const SizedBox(width: 8),
          const Expanded(child: SizedBox()),
        ],
      ],
    );
  }

  Widget _recentCard(int index, int chapter) {
    if (index < 0 || index >= Bible.books.length) return const SizedBox();
    final b = Bible.books[index];
    return NxGlassCard(
      padding: const EdgeInsets.all(8),
      onTap: () => _openBook(index, chapter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              bookHeaderAsset(b.name) ?? 'assets/headers/hdr_bible.jpg',
              height: 54,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            b.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Nx.uiSmall.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Nx.ink,
            ),
          ),
          Text(
            'الإصحاح ${uiNum(chapter)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Nx.uiSmall.copyWith(fontSize: 10, color: Nx.cyan),
          ),
        ],
      ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NxSectionLabel('$title · ${uiNum(items.length)}'),
        const SizedBox(height: 10),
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
                    child: _bookCard(i, books[i], recent[i] ?? 0),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  /// اسم السفر على الكارت: الاسم الكامل لو بيمشي في سطرين، والأسماء الطويلة
  /// (رسائل بولس) بتتكتب «رسالة + الاسم + الترتيب» عشان ما تتقطعش بنقط.
  static const _ordinals = [
    'الأول',
    'الثاني',
    'الثالث',
    'الأولى',
    'الثانية',
    'الثالثة',
  ];

  String _cardName(Book b) {
    final ls = kBookNameLines[b.name] ?? [b.name];
    final full = ls.join(' ');
    if (full.length <= 23) return full;
    var last = ls.last;
    for (final p in ['إلى أهل ', 'إلى ']) {
      if (last.startsWith(p)) {
        last = last.substring(p.length);
        break;
      }
    }
    final kind = ls.first.split(' ').first;
    final ord = ls.length >= 3 ? ls[ls.length - 2] : '';
    return _ordinals.contains(ord)
        ? '$kind $last $ord'
        : '$kind $last';
  }

  Widget _bookCard(int index, Book b, int recentChapter) {
    final name = _cardName(b);
    return NxGlassCard(
      padding: const EdgeInsets.all(10),
      onTap: () => _openBook(index, recentChapter > 0 ? recentChapter : 1),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Image.asset(
            bookHeaderAsset(b.name) ?? 'assets/headers/hdr_bible.jpg',
            width: 52,
            height: 52,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Nx.uiSmall.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Nx.ink,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 3),
              Row(children: [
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
                Flexible(
                  child: Text(
                    '${uiNum(b.chapterCount)} إصحاح',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Nx.uiSmall.copyWith(fontSize: 10.5, color: Nx.ink45),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ]),
    );
  }
}
