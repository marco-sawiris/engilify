import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../bible.dart';
import '../../content/agpeya_content.dart';
import '../../content/daily_readings.dart';
import '../../content/models.dart' show ContentEntry, ContentModule;
import '../../content/registry.dart';
import '../../reading_plan.dart';
import '../../screens/bible_screen.dart' show bookHeaderAsset;
import '../../screens/module_screen.dart' show EntryScreen;
import '../../tracks.dart';
import '../../screens/reader_screen.dart';
import '../katameros_screen.dart';
import '../module_screen.dart';
import '../search_screen.dart';
import '../../listen_stats.dart';
import 'agpeya_v3.dart';
import 'books_v3.dart';
import 'entries_v3.dart';
import 'library_v3.dart';
import 'progress_v3.dart';
import '../sheets.dart';
import 'more_v3.dart';
import 'reader_v3.dart';
import 'readings_v3.dart';
import 'v3.dart';

/// الصفحات الحقيقية للشكل الجديد: كل رقم ونص هنا جاي من حالة التطبيق أو من
/// ملفات المحتوى المحلية، وكل عنصر بيتضغط بيفتح الشاشة اللي كانت بتفتح من
/// الشكل القديم (مفيش وجهة مخترعة).

void _push(BuildContext context, Widget screen) => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );

const _months = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

/// عنصر الساعة جوه موديول «agpeya» (المفاتيح agpeya-prime… مش موديولات).
ContentEntry? _agpeyaEntry(String id) {
  for (final e in ContentRegistry.byId('agpeya').entries) {
    if (e.id == id) return e;
  }
  return null;
}

// ───────────────────────────────────────────────────────────── الرئيسية
class V3HomePage extends StatefulWidget {
  const V3HomePage({super.key});

  @override
  State<V3HomePage> createState() => _V3HomePageState();
}

class _V3HomePageState extends State<V3HomePage> {
  String _datePill = '';
  String _verse = '';
  String _verseRef = '';
  String _contTitle = 'لسه ما بدأتش قراءة';
  String _contMeta = 'اختار سفر وابدأ';
  double _contProgress = 0;
  int? _contBook;
  int _contChapter = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final now = DateTime.now();
    final d = await DailyReadingsStore.forDate(now);
    // آية اليوم: نفس اللي التطبيق بيعرضه — يوحنا ٨:١٢ من نص الكتاب المحمّل.
    var verse = '';
    try {
      final ch = Bible.books[42].chapters[7];
      if (ch.length > 11) verse = '«${ch[11]}»';
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _datePill = d == null
          ? '${now.day} ${_monthName(now.month)}'
          : '${d.coptic.replaceAll(' 1743', '')} — ${now.day} ${_monthName(now.month)}';
      _verse = verse.isEmpty ? 'آية اليوم لسه مش محمّلة' : verse;
      _verseRef = 'يوحنا 8:12';
      // «تابع» من آخر موضع محفوظ في AppState نفسه.
      final book = AppState.lastBook;
      final idx = book.isEmpty ? -1 : Bible.indexOfBook(book);
      if (idx >= 0) {
        _contBook = idx;
        _contChapter = AppState.lastChapter;
        _contTitle = '$book — الأصحاح ${AppState.lastChapter}';
        final total = Bible.books[idx].chapters.length;
        _contProgress = total == 0 ? 0 : (_contChapter / total).clamp(0.0, 1.0);
        _contMeta = 'الأصحاح ${AppState.lastChapter} من $total';
      }
    });
  }

  static String _monthName(int m) => _months[m - 1];

  void _openLast() {
    final i = _contBook;
    if (i == null) {
      _push(context, const V3BooksPage());
      return;
    }
    _push(context, V3ReaderPage(bookIndex: i, chapter: _contChapter));
  }

  @override
  Widget build(BuildContext context) => V3Home(
        datePill: _datePill,
        verse: _verse,
        verseRef: _verseRef,
        continueTitle: _contTitle,
        continueMeta: _contMeta,
        continueProgress: _contProgress,
        onSearch: () => _push(context, const SearchNxScreen()),
        onListenVerse: () => _push(
          context,
          const V3ReaderPage(bookIndex: 42, chapter: 8),
        ),
        onContinue: _openLast,
        onSection: (i) {
          switch (i) {
            case 0:
              _push(context, const V3BooksPage());
            case 1:
              _push(context, const V3AgpeyaPage());
            case 2:
              _push(context, const V3ReadingsPage(tab: 0));
            default:
              _push(context, const KatamerosNxScreen());
          }
        },
        navActive: 0,
        onNav: (i) => V3NavRoute.open(context, i),
      );
}

// ───────────────────────────────────────────────────────────── الأجبية
class V3AgpeyaPage extends StatefulWidget {
  const V3AgpeyaPage({super.key, this.startHour = 1});

  /// فهرس الساعة اللي بتتفتح أول مرة (نفس ترتيب [V3Agpeya.hours]).
  final int startHour;

  @override
  State<V3AgpeyaPage> createState() => _V3AgpeyaPageState();
}

class _V3AgpeyaPageState extends State<V3AgpeyaPage> {
  static const _labels = ['باكر', 'الثالثة', 'السادسة', 'التاسعة', 'الغروب', 'النوم', 'نصف الليل'];
  static const _ids = [
    'agpeya-prime', 'agpeya-terce', 'agpeya-sext', 'agpeya-none',
    'agpeya-vespers', 'agpeya-compline', 'agpeya-night1',
  ];

  late int _hour = widget.startHour;
  List<(String, String, int)> _rows = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load(_hour);
  }

  Future<void> _load(int hour) async {
    setState(() => _loading = true);
    final secs = await AgpeyaContent.sections(_ids[hour]) ?? const [];
    if (!mounted) return;
    setState(() {
      _rows = [
        for (final s in secs)
          (
            s.title,
            s.paragraphs.isEmpty ? '' : s.paragraphs.first.replaceAll('\n', ' '),
            s.title.contains('مقدمة')
                ? 0
                : (s.title.contains('مزمور') || s.title.contains('مزامير') ? 1 : 2),
          ),
      ];
      _loading = false;
    });
  }

  void _openHour() {
    // نفس وجهة الشكل القديم: عنصر الساعة في السجل → شاشة القراءة.
    final entry = _agpeyaEntry(_ids[_hour]);
    if (entry == null) return;
    _push(context, EntryScreen(entry: entry));
  }

  @override
  Widget build(BuildContext context) => V3Agpeya(
        hours: _labels,
        selectedHour: _hour,
        hourTitle: 'صلاة الساعة ${_labels[_hour]}',
        // سطر تحت العنوان: وصف العنصر نفسه، وإلا عدد الأجزاء الحقيقي.
        hourSub: _loading
            ? 'بيتحمّل…'
            : (_agpeyaEntry(_ids[_hour])?.subtitle ??
                arCount(_rows.length, 'جزء واحد', 'جزءان', 'أجزاء', 'جزء')),
        fullDuration: _loading ? '' : ltr('${_rows.length}'),
        rows: _rows,
        playing: false,
        onBack: () => Navigator.maybePop(context),
        onHour: (i) {
          setState(() => _hour = i);
          _load(i);
        },
        onPlay: _openHour,
        onRow: (_) => _openHour(),
        navActive: 2,
        onNav: (i) => V3NavRoute.open(context, i),
      );
}

// ───────────────────────────────────────────────────────────── القراءات
class V3ReadingsPage extends StatefulWidget {
  const V3ReadingsPage({super.key, this.tab = 0});

  final int tab;

  @override
  State<V3ReadingsPage> createState() => _V3ReadingsPageState();
}

class _V3ReadingsPageState extends State<V3ReadingsPage> {
  late int _tab = widget.tab;
  DailyReadings? _day;

  @override
  void initState() {
    super.initState();
    DailyReadingsStore.forDate(DateTime.now()).then((d) {
      if (mounted) setState(() => _day = d);
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = _day;
    final rows = <(String, String)>[];
    for (final sv in d?.services ?? const <DailyService>[]) {
      for (final r in sv.readings) {
        rows.add((r.type, r.ref));
      }
    }
    final syn = d?.synaxariumEntries ?? const <(String, String)>[];
    final now = DateTime.now();
    return V3Readings(
      title: d == null
          ? 'القراءات اليومية'
          : 'القراءات اليومية — ${d.coptic.split(' ').take(2).join(' ')}',
      // التاريخ الميلادي بس — القبطي في العنوان فوق، ومفيش تكرار.
      sub: '${now.day} ${_months[now.month - 1]}',
      tab: _tab,
      saintTitle: syn.isEmpty ? 'لا يوجد سنكسار لهذا اليوم' : syn.first.$1,
      saintText: syn.isEmpty ? '' : syn.first.$2,
      readings: rows,
      onBack: () => Navigator.maybePop(context),
      onTab: (i) => setState(() => _tab = i),
      onSaint: () => _push(context, const KatamerosNxScreen()),
      onReading: (_) => _push(context, const KatamerosNxScreen()),
      navActive: 3,
      onNav: (i) => V3NavRoute.open(context, i),
    );
  }
}

// ───────────────────────────────────────────── التنقل السفلي الموحّد
class V3NavRoute {
  const V3NavRoute._();

  static void open(BuildContext context, int i) {
    if (i == 0) {
      Navigator.of(context).popUntil((r) => r.isFirst);
      return;
    }
    final Widget screen = switch (i) {
      1 => const V3BooksPage(),
      2 => const V3AgpeyaPage(),
      3 => const V3ReadingsPage(),
      _ => const V3MorePage(),
    };
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}

// ───────────────────────────────────────────────────────────── الكتاب المقدس
class V3BooksPage extends StatefulWidget {
  const V3BooksPage({super.key, this.tab = 1});

  final int tab;

  @override
  State<V3BooksPage> createState() => _V3BooksPageState();
}

class _V3BooksPageState extends State<V3BooksPage> {
  late int _tab = widget.tab;

  /// الأسفار من [Bible.books] نفسها: الاسم، عدد الأصحاحات، فيه صوت؟، صورة السفر.
  List<(String, int, bool, String)> _books({required bool ot}) {
    final out = <(String, int, bool, String)>[];
    for (var i = 0; i < Bible.books.length; i++) {
      final b = Bible.books[i];
      if (b.ot != ot) continue;
      final hasAudio = tracks.any((t) => t.bookName == b.name);
      out.add((
        b.name,
        b.chapterCount,
        hasAudio,
        bookHeaderAsset(b.name) ?? 'assets/headers/hdr_bible.webp',
      ));
    }
    return out;
  }

  void _openBook(int i) {
    final ot = _tab == 0;
    final idx = <int>[
      for (var k = 0; k < Bible.books.length; k++)
        if (Bible.books[k].ot == ot) k,
    ];
    if (i < 0 || i >= idx.length) return;
    _push(context, V3ReaderPage(bookIndex: idx[i], chapter: 1));
  }

  @override
  Widget build(BuildContext context) {
    final ot = _tab == 0;
    final books = _books(ot: ot);
    final count = books.length;
    return V3Books(
      title: 'الكتاب المقدس',
      sub: arCount(count, 'سفر واحد', 'سفران', 'أسفار', 'سفرًا') +
          (ot ? ' · العهد القديم' : ' · العهد الجديد'),
      books: books,
      tab: _tab,
      onBack: () => Navigator.maybePop(context),
      onTab: (i) => setState(() => _tab = i),
      onBook: _openBook,
      onSearch: () => _push(context, const SearchNxScreen()),
      navActive: 1,
      onNav: (i) => V3NavRoute.open(context, i),
    );
  }
}

// ───────────────────────────────────────────────────────────── المكتبة
class V3MangaliaPage extends StatelessWidget {
  const V3MangaliaPage({super.key});

  /// الموديولات اللي بتتعرض في المكتبة — الأجبية ليها شاشتها.
  List<ContentModule> _modules() =>
      [for (final m in ContentRegistry.modules) if (m.id != 'agpeya') m];

  @override
  Widget build(BuildContext context) {
    final mods = _modules();
    final rows = <(IconData, String, String, int, bool)>[
      for (final m in mods)
        (
          m.icon,
          m.title,
          m.subtitle,
          m.entries.length,
          m.entries.any((e) => e.sections.isNotEmpty || e.localContent),
        ),
    ];
    return V3Mangalia(
      rows: rows,
      onBack: () => Navigator.maybePop(context),
      onRow: (i) => _push(context, V3ModulePage(module: mods[i])),
      navActive: 4,
      onNav: (n) => V3NavRoute.open(context, n),
    );
  }
}

// ───────────────────────────────────────────────────────────── المزيد
class V3MorePage extends StatelessWidget {
  const V3MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return V3More(
      bookmarkCount: AppState.bookmarks.length,
      todayMinutes: ListenStats.todayMinutes(),
      onRow: (title) {
        final Widget? dest = switch (title) {
          'المنجلية' => const V3MangaliaPage(),
          'التسبيحات' => const _PsalmodyModule(),
          'العلامات' => const V3BookmarksPage(),
          'الآيات الملونة' => const _HighlightsModule(),
          'الإحصائيات' => const V3StatsPage(),
          'تقدّمي' => const V3ProgressPage(),
          'خطة القراءة' => const V3PlanPage(),
          'الإعدادات' => const V3SettingsPage(),
          'عن التطبيق' => const V3AboutPage(),
          _ => null,
        };
        if (dest != null) _push(context, dest);
      },
      navActive: 4,
      onNav: (i) => V3NavRoute.open(context, i),
    );
  }
}

/// التسبيحات = موديول «psalmody» من السجل نفسه.
class _PsalmodyModule extends StatelessWidget {
  const _PsalmodyModule();
  @override
  Widget build(BuildContext context) =>
      NxModuleScreen(module: ContentRegistry.byId('psalmody'));
}

/// الآيات الملونة = قائمة العلامات بلون الآيات (Highlights).
class _HighlightsModule extends StatelessWidget {
  const _HighlightsModule();
  @override
  Widget build(BuildContext context) => V3Highlights(
        items: const [],
        onBack: () => Navigator.maybePop(context),
        navActive: 4,
        onNav: (n) => V3NavRoute.open(context, n),
      );
}

/// تقدّمي = القراءة حسب السفر (V3Progress).
class V3ProgressPage extends StatelessWidget {
  const V3ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final rows = <(String, int, int, String)>[];
    var read = 0, total = 0;
    for (var i = 0; i < Bible.books.length; i++) {
      final b = Bible.books[i];
      total += b.chapterCount;
      final r = AppState.readCountInBook(i);
      read += r;
      if (r == 0) continue;
      rows.add((
        b.name,
        r,
        b.chapterCount,
        bookHeaderAsset(b.name) ?? 'assets/headers/hdr_bible.webp',
      ));
    }
    return V3Progress(
      readChapters: read,
      totalChapters: total,
      books: rows,
      onBack: () => Navigator.maybePop(context),
      navActive: 4,
      onNav: (n) => V3NavRoute.open(context, n),
    );
  }
}

// ───────────────────────────────────────────────────────────── العلامات
class V3BookmarksPage extends StatelessWidget {
  const V3BookmarksPage({super.key});

  /// «يوحنا 3:16» → (فهرس السفر، الإصحاح). بيرجع null لو الاسم مش معروف.
  (int, int)? _parse(String ref) {
    final t = ref.trim();
    final i = t.lastIndexOf(' ');
    if (i <= 0) return null;
    final name = t.substring(0, i).trim();
    final tail = t.substring(i + 1);
    final ch = int.tryParse(RegExp(r'^([0-9]+)').firstMatch(tail)?.group(1) ?? '');
    final b = Bible.indexOfBook(name);
    if (b < 0 || ch == null) return null;
    return (b, ch);
  }

  @override
  Widget build(BuildContext context) {
    final items = [for (final b in AppState.bookmarks) (b, '')];
    return V3Bookmarks(
      items: items,
      onBack: () => Navigator.maybePop(context),
      onItem: (i) {
        final p = _parse(AppState.bookmarks[i]);
        if (p == null) return;
        _push(context, V3ReaderPage(bookIndex: p.$1, chapter: p.$2));
      },
      navActive: 4,
      onNav: (n) => V3NavRoute.open(context, n),
    );
  }
}

// ───────────────────────────────────────────────────────────── الإحصائيات
class V3StatsPage extends StatelessWidget {
  const V3StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    var read = 0;
    for (var i = 0; i < Bible.books.length; i++) {
      read += AppState.readCountInBook(i);
    }
    var total = 0;
    for (final b in Bible.books) {
      total += b.chapterCount;
    }
    return V3Stats(
      todayMinutes: ListenStats.todayMinutes(),
      totalHours: ListenStats.totalHours(),
      streakDays: ListenStats.streakDays(),
      readChapters: read,
      totalChapters: total,
      onBack: () => Navigator.maybePop(context),
      navActive: 4,
      onNav: (n) => V3NavRoute.open(context, n),
    );
  }
}

// ───────────────────────────────────────────────────────────── خطة القراءة
class V3PlanPage extends StatelessWidget {
  const V3PlanPage({super.key});

  /// «ابدأ الخطة» بيفتح أول يوم لسه ما اتقراش في القارئ الجديد.
  void _start(BuildContext context, ReadingPlan plan) {
    PlanDay? next;
    for (final d in plan.days) {
      if (!AppState.isPlanDayDone(plan.id, d.day)) {
        next = d;
        break;
      }
    }
    final day = next ?? (plan.days.isEmpty ? null : plan.days.first);
    if (day == null || day.refs.isEmpty) return;
    _push(
      context,
      V3ReaderPage(bookIndex: day.refs.first.book, chapter: day.refs.first.chapter),
    );
  }

  @override
  Widget build(BuildContext context) {
    Plans.build();
    final plans = Plans.all;
    return V3Plan(
      plans: [for (final p in plans) (p.title, p.subtitle, p.total)],
      onItem: (i) {
        if (i >= 0 && i < plans.length) _start(context, plans[i]);
      },
      onBack: () => Navigator.maybePop(context),
      navActive: 4,
      onNav: (n) => V3NavRoute.open(context, n),
    );
  }
}

// ───────────────────────────────────────────────────────────── الإعدادات
class V3SettingsPage extends StatelessWidget {
  const V3SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final fs = AppState.fontScale.value;
    final bg = AppState.bgById(AppState.bgId.value);
    return V3Settings(
      fontStep: fs < 0.95 ? 0 : (fs > 1.05 ? 2 : 1),
      fontId: AppState.fontFamily.value,
      tashkeel: AppState.tashkeel.value,
      focusMode: AppState.focusMode.value,
      paraMode: AppState.paraMode.value,
      bgName: bg.label,
      onFontStep: (i) => AppState.setFontScale(
          i == 0 ? 0.9 : (i == 2 ? 1.15 : 1.0)),
      onFontFamily: AppState.setFontFamily,
      onToggle: (key, v) => switch (key) {
        'tashkeel' => AppState.setTashkeel(v),
        'focus' => AppState.setFocusMode(v),
        _ => AppState.setParaMode(v),
      },
      onBackground: () => nxShowSettingsSheet(
        context,
        (_) => NxBackgroundSheet(
          activeId: AppState.bgId.value,
          onPick: AppState.setBg,
        ),
      ),
      onBack: () => Navigator.maybePop(context),
      navActive: 4,
      onNav: (n) => V3NavRoute.open(context, n),
    );
  }
}

// ───────────────────────────────────────────────────────────── عن التطبيق
class V3AboutPage extends StatelessWidget {
  const V3AboutPage({super.key});

  @override
  Widget build(BuildContext context) => V3About(
        version: kAppVersion,
        onBack: () => Navigator.maybePop(context),
        navActive: 4,
        onNav: (n) => V3NavRoute.open(context, n),
      );
}

// ───────────────────────────────────────────────────────────── شاشة موديول
class V3ModulePage extends StatelessWidget {
  const V3ModulePage({super.key, required this.module});

  final ContentModule module;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String, bool)>[
      for (final e in module.entries)
        (
          e.title,
          e.subtitle ?? '',
          e.sections.isNotEmpty || e.localContent,
        ),
    ];
    return V3Module(
      title: module.title,
      sub: module.subtitle,
      icon: module.icon,
      rows: rows,
      onBack: () => Navigator.maybePop(context),
      onItem: (i) => _push(context, EntryScreen(entry: module.entries[i])),
      navActive: 4,
      onNav: (n) => V3NavRoute.open(context, n),
    );
  }
}

// ───────────────────────────────────────────────────────────── القارئ
class V3ReaderPage extends StatefulWidget {
  const V3ReaderPage({super.key, required this.bookIndex, required this.chapter});

  final int bookIndex;
  final int chapter;

  @override
  State<V3ReaderPage> createState() => _V3ReaderPageState();
}

class _V3ReaderPageState extends State<V3ReaderPage> {
  late int _book = widget.bookIndex;
  late int _chapter = widget.chapter;

  List<String> get _verses {
    final ch = Bible.books[_book].chapters;
    if (_chapter - 1 < 0 || _chapter - 1 >= ch.length) return const [];
    return ch[_chapter - 1];
  }

  String get _ref => '${Bible.books[_book].name} $_chapter';

  void _go(int chapter) {
    if (chapter < 1 || chapter > Bible.books[_book].chapters.length) return;
    setState(() => _chapter = chapter);
    AppState.savePosition(Bible.books[_book].name, chapter);
  }

  /// الاستماع بيفتح مشغّل الشاشة القديمة بالتراك الحقيقي للإصحاح (لو موجود).
  void _listen() {
    final name = Bible.books[_book].name;
    Track? t;
    for (final x in tracks) {
      if (x.bookName == name && x.chapter == _chapter) {
        t = x;
        break;
      }
    }
    _push(context,
        ReaderScreen(bookIndex: _book, chapter: _chapter, track: t));
  }

  @override
  Widget build(BuildContext context) {
    final book = Bible.books[_book];
    final marked = AppState.bookmarks.contains(_ref);
    return V3Reader(
      book: book.name,
      chapter: _chapter,
      chapters: book.chapterCount,
      verses: _verses,
      playing: false,
      bookmarked: marked,
      onBack: () => Navigator.maybePop(context),
      onChapter: _go,
      onBookmark: () => setState(() => AppState.toggleBookmark(_ref)),
      onListen: _listen,
      onCommentary: () => _push(
        context,
        ReaderScreen(bookIndex: _book, chapter: _chapter),
      ),
      onHighlight: () => _push(context, const V3BookmarksPage()),
      onFont: () => nxShowSettingsSheet(
        context,
        (_) => NxFontSheet(
          size: (kNxFontBase * AppState.fontScale.value).clamp(14.0, 30.0),
          weightStep: AppState.fontWeightStep.value,
          family: AppState.fontFamily.value,
          onSize: (v) => AppState.setFontScale(v / kNxFontBase),
          onWeightStep: AppState.setFontWeightStep,
          onFamily: AppState.setFontFamily,
        ),
      ),
      navActive: 1,
      onNav: (i) => V3NavRoute.open(context, i),
    );
  }
}
