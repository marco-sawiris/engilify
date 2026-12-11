import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../screens/agpeya_screen.dart';
import '../screens/bookmarks_screen.dart';
import '../screens/mangalia_screen.dart';
import '../screens/nx_port_button.dart';
import '../screens/reader_screen.dart';
import '../screens/search_screen.dart';
import 'bible_books.dart';
import 'settings_screen.dart';
import 'tokens.dart';
import 'widgets.dart';
import '../book_abbr.dart';

/// الرئيسية — تصميم جديد (١٠ ديسمبر)، على خلفية فسيفساء الشفاعة اللي اعتمدها
/// ماركو، وبنفس نظام الزجاج المعتمد في باقي الشاشات.
///
/// ترتيب الأقسام حسب الأهمية: «كمّل من حيث وقفت» الأول (هو اللي المستخدم
/// بيفتح التطبيق عشانه)، بعده الاختصارات، وبعدهم آية اليوم.
class NxHomeScreen extends StatelessWidget {
  const NxHomeScreen({
    super.key,
    this.bgAsset = 'assets/bg/ph-deesis.jpg',
    this.bgScrim = true,
  });

  /// صورة الخلفية. الافتراضي فسيفساء الشفاعة؛ الخلفيتين المتفق عليهما
  /// (الهيكل والبني) بيتبعتوا من هنا.
  final String bgAsset;

  /// تغميق تحت الكروت. بيتقفل لو الصورة نفسها غامقة أصلاً.
  final bool bgScrim;

  static const _verses = [
    ['يوحنا', 3, 16],
    ['المزامير', 23, 1],
    ['متى', 11, 28],
    ['فيلبي', 4, 13],
    ['رومية', 8, 28],
    ['إشعياء', 41, 10],
    ['الأمثال', 3, 5],
    ['يوحنا', 14, 27],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Nx.navyDeep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _backdrop(context),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _topBar(context),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      Nx.gutter,
                      4,
                      Nx.gutter,
                      16,
                    ),
                    children: [
                      // مساحة الصورة فوق: الوش والهالة بيبانوا هنا.
                      const SizedBox(height: 232),
                      _hero(context),
                      const SizedBox(height: 20),
                      const NxSectionLabel('اختصارات'),
                      const SizedBox(height: 10),
                      _shortcuts(context),
                      const SizedBox(height: 18),
                      const NxSectionLabel('آية اليوم'),
                      const SizedBox(height: 10),
                      _verseOfDay(),
                    ],
                  ),
                ),
                NxNavBar(active: 0, onTap: (i) => _nav(context, i)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- الخلفية

  /// فسيفساء الشفاعة (Christ Pantocrator، آيا صوفيا) مقصوصة على نسبة الشاشة،
  /// وتحت الكروت بتغمق عشان الكتابة والزجاج يبانوا.
  Widget _backdrop(BuildContext context) {
    final px =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round();
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(
          image: ResizeImage(AssetImage(bgAsset), width: px),
          fit: BoxFit.cover,
        ),
        if (bgScrim)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x4D030A18),
                  Color(0x00030A18),
                  Color(0x80030A18),
                  Color(0xD9030A18),
                  Color(0xEE030A18),
                  Color(0xEE030A18),
                ],
                stops: [0.0, 0.14, 0.30, 0.42, 0.55, 1.0],
              ),
            ),
          ),
      ],
    );
  }

  // ------------------------------------------------------------ التنقّل

  /// شريط التنقّل تحت: ٠ الرئيسية (إحنا فيها)، ١ الكتاب المقدس، ٢ الأجبية،
  /// ٣ المزيد (الإعدادات).
  void _nav(BuildContext context, int i) {
    switch (i) {
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NxBibleBooksScreen()),
        );
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AgpeyaScreen()),
        );
      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsNxScreen()),
        );
    }
  }

  void _openBible(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const NxBibleBooksScreen()),
  );

  void _openAgpeya(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const AgpeyaScreen()),
  );

  void _openMangalia(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const MangaliaScreen()),
  );

  void _openBookmarks(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const BookmarksScreen()),
  );

  void _openSettings(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const SettingsNxScreen()),
  );

  void _openSearch(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const SearchScreen()),
  );

  /// «كمّل القراءة»: يفتح آخر سفر/إصحاح محفوظ في AppState. لو مفيش قراءة
  /// محفوظة يفتح قايمة الأسفار.
  Future<void> _continueReading(BuildContext context) async {
    // لازم ننتظر تحميل الأسفار: لو الضغط جه قبل ما Bible.load تخلص،
    // البحث عن السفر كان بيفشل والشاشة تفتح قايمة الأسفار بدل القارئ.
    await Bible.load();
    if (!context.mounted) return;
    final idx = Bible.indexOfBook(_lastBookFull());
    if (idx < 0) {
      _openBible(context);
      return;
    }
    var ch = AppState.lastChapter;
    if (ch < 1) ch = 1;
    if (ch > Bible.books[idx].chapterCount) ch = Bible.books[idx].chapterCount;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReaderScreen(bookIndex: idx, chapter: ch),
      ),
    );
  }

  // -------------------------------------------------------------- الشريط

  Widget _topBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Nx.gutter, 10, Nx.gutter, 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                image: const DecorationImage(
                  image: AssetImage('assets/icon/app_icon.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Engilify',
            style: Nx.h2.copyWith(fontSize: 18, letterSpacing: 0.4),
          ),
          const Spacer(),
          NxGlassCard(
            radius: 20,
            padding: const EdgeInsets.all(9),
            onTap: () => _openSearch(context),
            child: const Icon(Icons.search_rounded, size: 20, color: Nx.ink),
          ),
          const SizedBox(width: 8),
          NxGlassCard(
            radius: 20,
            padding: const EdgeInsets.all(9),
            onTap: () => _openSettings(context),
            child: const Icon(Icons.settings_rounded, size: 20, color: Nx.ink),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------- كمّل من حيث

  /// أهم حاجة في الشاشة: آخر سفر وإصحاح وقف عنده، وزر يكمّل منه على طول.
  /// الكتابة على الصورة نفسها (زي اتجاه ماركو اللي اعتمده)، والزر زجاج.
  Widget _hero(BuildContext context) {
    final book = _lastBookName();
    final index = Bible.indexOfBook(_lastBookFull());
    final chapter = AppState.lastChapter < 1 ? 1 : AppState.lastChapter;
    final total = index >= 0 ? Bible.books[index].chapterCount : 0;
    final done = index < 0
        ? 0
        : AppState.readChapters.where((e) => e.startsWith('$index:')).length;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _continueReading(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bookmark_added_rounded,
                size: 15,
                color: Nx.cyan,
              ),
              const SizedBox(width: 7),
              Text('كمّل من حيث وقفت', style: Nx.label),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            book,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Nx.h1.copyWith(
              fontSize: 34,
              height: 1.1,
              shadows: const [Shadow(color: Color(0xB3000000), blurRadius: 14)],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'الإصحاح ${Nx.ar(chapter)}',
                style: Nx.uiSmall.copyWith(
                  fontSize: 13,
                  color: Nx.ink70,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (total > 0) ...[
                Text(' · ', style: Nx.uiSmall.copyWith(color: Nx.ink45)),
                Text(
                  '${Nx.ar(done)} من ${Nx.ar(total)} إصحاح',
                  style: Nx.uiSmall.copyWith(fontSize: 13, color: Nx.ink45),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          NxPortButton(
            label: 'كمّل القراءة',
            icon: Icons.play_arrow_rounded,
            em: 15,
            onTap: () => _continueReading(context),
          ),
        ],
      ),
    );
  }

  /// الاسم الكامل لآخر سفر مقروء — للفهرسة والتنقل (من غير اختصار).
  String _lastBookFull() {
    if (AppState.lastBook.isNotEmpty) return AppState.lastBook;
    for (final e in AppState.recentReads) {
      final p = e.split('|');
      if (p.length != 3) continue;
      final i = int.tryParse(p[0]);
      if (i == null || i < 0 || i >= Bible.books.length) continue;
      return Bible.books[i].name;
    }
    return Bible.books.isEmpty ? '' : Bible.books.first.name;
  }

  /// الاسم المعروض (كامل أو مختصر حسب اختيار المستخدم).
  String _lastBookName() => bookLabel(_lastBookFull());

  // ----------------------------------------------------------- الاختصارات

  Widget _shortcuts(BuildContext context) {
    Widget tile(IconData icon, String label, VoidCallback onTap) {
      return Expanded(
        child: SizedBox(
          height: 80,
          child: NxGlassCard(
            radius: 18,
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: Nx.cyan),
                const SizedBox(height: 8),
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: Nx.uiSmall.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Nx.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        tile(
          Icons.menu_book_rounded,
          'الكتاب المقدس',
          () => _openBible(context),
        ),
        const SizedBox(width: 10),
        tile(Icons.schedule_rounded, 'الأجبية', () => _openAgpeya(context)),
        const SizedBox(width: 10),
        tile(
          Icons.auto_stories_rounded,
          'المنجلية',
          () => _openMangalia(context),
        ),
        const SizedBox(width: 10),
        tile(
          Icons.bookmark_border_rounded,
          'المحفوظات',
          () => _openBookmarks(context),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ آية اليوم

  Widget _verseOfDay() {
    final now = DateTime.now();
    final day = now.difference(DateTime(now.year)).inDays;
    final ref = _verses[day % _verses.length];
    return FutureBuilder<void>(
      future: Bible.load(),
      builder: (context, snap) {
        final ready = snap.connectionState == ConnectionState.done;
        final i = ready ? Bible.indexOfBook(ref[0] as String) : -1;
        final text = i < 0
            ? ''
            : Bible.books[i].chapters[(ref[1] as int) - 1][(ref[2] as int) - 1];
        return NxGlassCard(
          radius: Nx.rCardBig,
          padding: const EdgeInsets.fromLTRB(18, 15, 18, 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text.isEmpty ? '…' : text,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: Nx.scripture(size: 17, height: 1.85),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.menu_book_outlined,
                    size: 13,
                    color: Nx.ink45,
                  ),
                  const SizedBox(width: 6),
                  Nx.digits(
                    '${ref[1]}:${ref[2]}',
                    style: Nx.uiSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Nx.ink70,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    bookLabel(ref[0] as String),
                    style: Nx.uiSmall.copyWith(color: Nx.ink70),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
