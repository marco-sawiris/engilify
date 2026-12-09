import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../reading_plan.dart';
import '../tracks.dart';
import '../widgets.dart';
import 'reader_screen.dart';
import 'search_screen.dart';
import 'bookmarks_screen.dart';
import 'about_screen.dart';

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

String chapterName(int n) => n >= 1 && n <= 10 ? 'الإصحاح ${_ordinals[n - 1]}' : 'الإصحاح $n';

/// أول شاشة في الكتاب المقدس: اختيار العهد.
class BibleScreen extends StatelessWidget {
  const BibleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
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
                      padding: EdgeInsets.fromLTRB(appScreenGutter, 12, appScreenGutter, 28),
                      children: [
                        GlassCard(
                          radius: 24,
                          strength: 0.58,
                          padding: const EdgeInsets.fromLTRB(18, 17, 18, 17),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Container(
                                width: 44, height: 46,
                                decoration: BoxDecoration(
                                  color: cyan.withValues(alpha: 0.11),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: cyan.withValues(alpha: 0.23)),
                                ),
                                child: const Icon(Icons.menu_book_rounded, color: cyan, size: 23),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('الكتاب المقدس', style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 3),
                                Text('اختَر العهد وابدأ رحلتك في القراءة', style: TextStyle(color: fg.withValues(alpha: 0.58), fontFamily: 'Cairo', fontSize: 11)),
                              ])),
                              const Icon(Icons.auto_stories_rounded, color: cyan, size: 22),
                            ]),
                            const SizedBox(height: 14),
                            Row(children: [
                              Expanded(child: _BibleStat(label: 'العهد القديم', value: arNum(ot))),
                              const SizedBox(width: 8),
                              Expanded(child: _BibleStat(label: 'العهد الجديد', value: arNum(nt))),
                            ]),
                          ]),
                        ),
                        const SizedBox(height: 18),
                        Text('اختَر العهد',
                            style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 12),
                        _CovenantCard(
                          title: 'العهد القديم',
                          subtitle: '${arNum(ot)} سفر',
                          icon: Icons.auto_stories,
                          colors: [navy, cyan.withValues(alpha: 0.48)],
                          onTap: () => _open(context, const ReaderChoiceScreen(ot: true)),
                        ),
                        const SizedBox(height: 16),
                        _CovenantCard(
                          title: 'العهد الجديد',
                          subtitle: '${arNum(nt)} سفر',
                          icon: Icons.menu_book,
                          colors: [navy, cyan.withValues(alpha: 0.58)],
                          onTap: () => _open(context, const ReaderChoiceScreen(ot: false)),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(child: _MiniTile(icon: Icons.search, title: 'بحث', onTap: () => _open(context, const SearchScreen()))),
                            const SizedBox(width: 10),
                            Expanded(child: _MiniTile(icon: Icons.bookmark_outline, title: 'العلامات', onTap: () => _open(context, const BookmarksScreen()))),
                            const SizedBox(width: 10),
                            Expanded(child: _MiniTile(icon: Icons.info_outline, title: 'عن التطبيق', onTap: () => _open(context, const AboutScreen()))),
                          ],
                        ),
                        if (AppState.lastBook.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _MiniTile(
                            icon: Icons.play_circle_outline,
                            title: 'متابعة القراءة: ${AppState.lastBook} ${AppState.lastChapter}',
                            onTap: () {
                              final i = Bible.indexOfBook(AppState.lastBook);
                              if (i >= 0) _open(context, ReaderScreen(bookIndex: i, chapter: AppState.lastChapter, startVerse: AppState.savedVerseFor(AppState.lastBook, AppState.lastChapter)));
                            },
                          ),
                        ],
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

class _BibleStat extends StatelessWidget {
  final String label;
  final String value;
  const _BibleStat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
    decoration: BoxDecoration(
      color: cyan.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: cyan.withValues(alpha: 0.16)),
    ),
    child: Row(children: [
      Text(value, style: const TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w800)),
      const SizedBox(width: 7),
      Expanded(child: Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.68), fontFamily: 'Cairo', fontSize: 10.5))),
    ]),
  );
}

class _CovenantCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;
  const _CovenantCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        radius: 28,
        strength: 1.0,
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: 168,
          child: Stack(
            children: [
              PositionedDirectional(
                end: -16,
                bottom: -22,
                child: Icon(
                  icon,
                  size: 154,
                  color: colors.last.withValues(alpha: 0.075),
                ),
              ),
              PositionedDirectional(
                top: 0,
                start: 0,
                end: 0,
                child: Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: cyan.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: cyan.withValues(alpha: 0.24)),
                          ),
                          child: Icon(icon, color: cyan, size: 21),
                        ),
                        const Spacer(),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: lbni.withValues(alpha: 0.62),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      title,
                      style: const TextStyle(
                        color: lbni,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GlassButton(
                      label: 'اختَر',
                      icon: Icons.arrow_back_ios_new,
                      onTap: onTap,
                      width: 132,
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

/// أسفار العهد المختار.
/// القراء وما عندهم من أسفار. القمص برسوم: بشائر ملحنة وتراتيل وأسفار محددة، د. عادل: الكتاب كله.
const String kReaderBarsoum = 'القمص برسوم إسحاق';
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
class ReaderChoiceScreen extends StatelessWidget {
  final bool ot;
  const ReaderChoiceScreen({super.key, required this.ot});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    final names = [kReaderBarsoum, kReaderAdel];
    final imgs = <String?>['assets/img/barsoum.jpg', 'assets/img/nasshi.jpg'];
    final notes = [
      ot ? 'ترتيل الأمثال والجامعة ونشيد الأنشاد والمزامير' : 'البشائر الملحنة وأسفار مختارة',
      ot ? 'العهد القديم كله' : 'العهد الجديد كله',
    ];
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: ot ? 'العهد القديم' : 'العهد الجديد', color: fg),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 8, appScreenGutter, 24),
                  children: [
                    Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [navy, cyan.withValues(alpha: 0.48)]),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(ot ? 'أنت في: العهد القديم' : 'أنت في: العهد الجديد',
                          style: const TextStyle(
                              color: lbni, fontSize: 19, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(height: 14),
                    Text('اختَر القارئ',
                        style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    for (var i = 0; i < names.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => BookListScreen(ot: ot, reader: names[i])),
                          ),
                          child: GlassCard(
                            radius: 30,
                            child: Row(
                              children: [
                                GlassImageFrame(
                                  width: 64,
                                  height: 64,
                                  circular: true,
                                  child: Image.asset(
                                    imgs[i]!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.person, color: Colors.white70),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(names[i],
                                          style: TextStyle(
                                              color: fg, fontSize: 17, fontWeight: FontWeight.w800)),
                                      const SizedBox(height: 3),
                                      Text(notes[i],
                                          style: TextStyle(
                                              color: fg.withValues(alpha: 0.7), fontSize: 12.5)),
                                    ],
                                  ),
                                ),
                                Icon(Icons.arrow_back_ios_new, size: 14, color: fg.withValues(alpha: 0.6)),
                              ],
                            ),
                          ),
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

class BookListScreen extends StatelessWidget {
  final bool ot;
  final String? reader;
  const BookListScreen({super.key, required this.ot, this.reader});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: reader == null ? (ot ? 'العهد القديم' : 'العهد الجديد') : reader!, color: fg),
              Expanded(
                child: FutureBuilder<void>(
                  future: Bible.load(),
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const Center(child: SplashLoader(size: 54));
                    }
                    final sections = <MapEntry<int, List<int>>>[];
                    // 0 = جديد، 1 = قديم، 2 = الأسفار القانونية الثانية
                    final kinds = reader == kReaderBarsoum
                        ? (ot ? [1, 0] : [0, 1])
                        : (ot ? [1, 2] : [0]);
                    for (final t in kinds) {
                      final l = <int>[];
                      for (var i = 0; i < Bible.books.length; i++) {
                        final bk = Bible.books[i];
                        final kind = bk.deutero ? 2 : (bk.ot ? 1 : 0);
                        if (kind != t) continue;
                        if (reader == kReaderBarsoum && !kBarsoumBooks.containsKey(Bible.books[i].name)) continue;
                        l.add(i);
                      }
                      if (l.isNotEmpty) sections.add(MapEntry(t, l));
                    }
                    Widget card(int i) {
                      final b = Bible.books[i];
                      return GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ReaderPageScreen(bookIndex: i)),
                        ),
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(b.name,
                                  style: TextStyle(color: fg, fontSize: 14.5, fontWeight: FontWeight.w700),
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text(
                                  reader == kReaderBarsoum
                                      ? '${kBarsoumBooks[b.name]} · ${arNum(b.chapterCount)} إصحاح'
                                      : '${arNum(b.chapterCount)} إصحاح',
                                  style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 11.5)),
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
                              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                              child: Row(children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                        colors: [navy, cyan.withValues(alpha: sec.key == 2 ? 0.38 : 0.52)]),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(sec.key == 2 ? 'الأسفار القانونية الثانية' : sec.key == 1 ? 'العهد القديم' : 'العهد الجديد',
                                      style: const TextStyle(
                                          color: lbni, fontSize: 15, fontWeight: FontWeight.w800)),
                                ),
                                const SizedBox(width: 10),
                                Text('${arNum(sec.value.length)} سفر',
                                    style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 12)),
                              ]),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.all(16),
                            sliver: SliverGrid(
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 10,
                                childAspectRatio: 2.6,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                  (c, k) => card(sec.value[k]),
                                  childCount: sec.value.length),
                            ),
                          ),
                        ],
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
}

/// صفحة القارئ: صورة القارئ واختيار الإصحاح.
class ReaderPageScreen extends StatefulWidget {
  final int bookIndex;
  const ReaderPageScreen({super.key, required this.bookIndex});

  @override
  State<ReaderPageScreen> createState() => _ReaderPageScreenState();
}

class _ReaderPageScreenState extends State<ReaderPageScreen> {
  int _reader = 0;

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    final book = Bible.books[widget.bookIndex];
    final bookTracks = tracks.where((t) => t.bookName == book.name).toList();
    final reader = bookTracks.isEmpty ? null : bookTracks[_reader.clamp(0, bookTracks.length - 1)];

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
                    if (bookTracks.length > 1) ...[
                      const SizedBox(height: 12),
                      ReaderPetals(
                        names: bookTracks.map((t) => t.subtitle).toList(),
                        images: bookTracks.map((t) => t.image).toList(),
                        selected: _reader,
                        onSelect: (i) => setState(() => _reader = i),
                        fg: fg,
                      ),
                    ],
                    const SizedBox(height: 18),
                    Text('اختَر الإصحاح',
                        style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    ...List.generate(book.chapterCount, (i) {
                      final ch = i + 1;
                      final tr = bookTracks.where((t) => t.chapter == ch).toList();
                      final audio = tr.isEmpty
                          ? null
                          : tr[_reader.clamp(0, tr.length - 1)];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReaderScreen(
                                bookIndex: widget.bookIndex,
                                chapter: ch,
                                track: audio,
                              ),
                            ),
                          ),
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: cyan.withValues(alpha: audio != null ? 0.18 : 0.08),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(arNum(ch),
                                      style: TextStyle(
                                          color: audio != null
                                              ? Colors.white
                                              : fg.withValues(alpha: 0.75),
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(chapterName(ch),
                                          style: TextStyle(
                                              color: fg,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600)),
                                      if (audio != null) ...[
                                        const SizedBox(height: 2),
                                        Text('مسموع · ${audio.subtitle}',
                                            style: TextStyle(
                                                color: cyan.withValues(alpha: 0.9),
                                                fontSize: 10.5)),
                                      ],
                                    ],
                                  ),
                                ),
                                Icon(
                                  audio != null ? Icons.play_circle_fill : Icons.chevron_left,
                                  color: audio != null ? cyan : fg.withValues(alpha: 0.4),
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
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

class _ReaderHero extends StatelessWidget {
  final Book book;
  final Track? reader;
  final VoidCallback? onListen;
  const _ReaderHero({required this.book, required this.reader, required this.onListen});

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
            if (t?.image != null)
              GlassImageFrame(
                radius: 24,
                child: Image.asset(
                  t!.image!,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.4),
                  errorBuilder: (_, __, ___) => Container(color: navy),
                ),
              )
            else
              Container(color: navy),
            // تدرج كحلي هادي يحافظ على وضوح النص فوق الصورة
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
                  Text(book.name,
                      style: const TextStyle(
                          color: lbni, fontSize: 30, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(t?.subtitle ?? 'قراءة نصية',
                      style: TextStyle(color: lbni.withValues(alpha: 0.75), fontSize: 13)),
                  const SizedBox(height: 14),
                  if (onListen != null)
                    GestureDetector(
                      onTap: onListen,
                      child: GlassCard(
                        radius: 16,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.play_circle_fill, color: lbni, size: 20),
                            SizedBox(width: 8),
                            Text('اسمع الآن',
                                style: TextStyle(
                                    color: lbni, fontWeight: FontWeight.w700, fontSize: 13.5)),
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
    final bg = AppState.bgById(AppState.bgId.value);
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
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(bookIndex: bookIndex, chapter: i + 1),
                          ),
                        ),
                        child: GlassCard(
                          padding: EdgeInsets.zero,
                          radius: 16,
                          strength: 0.55,
                          child: Center(
                            child: Text(arNum(i + 1),
                                style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w800)),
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

class _MiniTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _MiniTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.bgById(AppState.bgId.value));
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          radius: 22,
          strength: 0.55,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accentNow().withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: accentNow().withValues(alpha: 0.24)),
                ),
                child: Icon(icon, color: accentNow(), size: 20),
              ),
              const SizedBox(height: 9),
              Text(title, textAlign: TextAlign.center,
                  style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}
