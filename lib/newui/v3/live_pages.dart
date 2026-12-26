import 'dart:async';
import 'package:audioplayers/audioplayers.dart' show PlayerState;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import '../../agpeya_player.dart';
import '../../audio.dart';
import '../../app_state.dart';
import '../../bible.dart';
import '../../content/agpeya_content.dart';
import '../../content/daily_readings.dart';
import '../../content/models.dart' show ContentEntry, ContentModule;
import '../../content/store.dart' show ContentStore;
import '../../hosted_audio.dart' show kAgpeyaCombinedNote;
import '../../content/registry.dart';
import '../../daily_verse.dart';
import '../../feasts.dart';
import '../../highlights.dart';
import '../../hosted_audio.dart'
    show agpeyaUrlFor, kAgpeyaReaderSlug, kAgpeyaFiles, kAgpeyaTitleToEntry, kAgpeyaBase;
import '../../offline.dart';
import '../../reading_plan.dart';
import '../../screens/bible_screen.dart' show bookHeaderAsset, bookAbbr;
import '../../content/liturgy_content.dart';
import '../../screens/module_screen.dart'
    show showAgpeyaReaderSheet;
import '../../word_timings.dart';
import '../../tracks.dart';
import '../../translations.dart';
import '../module_screen.dart';
import '../../screens/psalmody_screen.dart' show PsalmodyEntryScreen;
import 'verse_sheets_v3.dart';
import 'reader_tools_v3.dart';
import '../../listen_stats.dart';
import 'agpeya_read_v3.dart';
import 'agpeya_v3.dart';
import 'books_v3.dart';
import 'entries_v3.dart';
import 'liturgy_read_v3.dart';
import 'search_page_v3.dart';
import '../../content/local_content.dart';
import 'library_v3.dart';
import 'progress_v3.dart';
import '../sheets.dart';
import 'options_sheet_v3.dart';
import 'more_v3.dart';
import 'reader_v3.dart';
import 'readings_v3.dart';
import 'coptic_v3.dart' show V3Calendar, V3Katameros, V3Synaxarium;
import 'v3.dart';

/// الصفحات الحقيقية للشكل الجديد: كل رقم ونص هنا جاي من حالة التطبيق أو من
/// ملفات المحتوى المحلية، وكل عنصر بيتضغط بيفتح الشاشة اللي كانت بتفتح من
/// الشكل القديم (مفيش وجهة مخترعة).

/// فتح شاشة، ولما ترجع بنحدّث الرئيسية (كارت «تابع القراءة» بيتحرك
/// بعد أي قراءة في نفس الجلسة، مش بعد إعادة تشغيل بس).
Future<void> _push(BuildContext context, Widget screen) async {
  await Navigator.push(
    context,
    v3Route(context, screen),
  );
  if (!context.mounted) return;
  final s = context.findAncestorStateOfType<_V3HomePageState>();
  if (s != null && s.mounted) await s._load();
}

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
  // فاضي = مفيش قراءة سابقة، فكارت «تابع» ميتعرضش خالص (ماركو ٢٠/١٢).
  String _contTitle = '';
  String _contMeta = '';
  double _contProgress = 0;
  // آية اليوم نفسها (كتاب/إصحاح/آية) عشان المشاركة والحفظ.
  int _dvBook = -1;
  int _dvChapter = 1;
  int _dvVerse = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final now = DateTime.now();
    final d = await DailyReadingsStore.forDate(now);
    // آية اليوم: نفس قايمة الشاشة القديمة (lib/daily_verse.dart) — مش رقم ثابت.
    var verse = '';
    var ref = '';
    final dv = dailyVerseRef(now);
    _dvChapter = dv.chapter;
    _dvVerse = dv.verse;
    _dvBook = -1;
    try {
      final i = Bible.indexOfBook(dv.book);
      if (i >= 0) _dvBook = i;
      if (i >= 0) {
        final ch = Bible.books[i].chapters;
        if (dv.chapter >= 1 && dv.chapter <= ch.length) {
          final vs = ch[dv.chapter - 1];
          if (dv.verse >= 1 && dv.verse <= vs.length) verse = '«${vs[dv.verse - 1]}»';
        }
        // الشاهد بالاختصار من نفس جدول التطبيق (مز 23:1) — ماركو ٢٠/١٢.
        ref = '${bookAbbr(dv.book)} ${ltr('${dv.chapter}:${dv.verse}')}';
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      // من غير اللافتة اللاتينية (Abstinence وغيره) عشان الشريحة تكبر
      // والنص يفضل كامل (ماركو ٢٠/١٢).
      final coptic = d == null
          ? ''
          : d.coptic
              .replaceAll(' 1743', '')
              .replaceAll(RegExp(r'\s*[-–—]\s*[A-Za-z][A-Za-z ]*'), '')
              .trim();
      _datePill = d == null
          ? '${now.day} ${_monthName(now.month)}'
          : '$coptic / ${now.day} ${_monthName(now.month)}';
      _verse = verse.isEmpty ? 'آية اليوم لسه مش محمّلة' : verse;
      _verseRef = ref;
      // «تابع» من آخر موضع محفوظ في AppState نفسه.
      _refreshContinueCard();
    });
  }

  /// كارت «تابع» بيتقري من AppState لحظة البناء — نفس المصدر اللي
  /// _openLast بيفتح منه بالظبط — عشان الاسم والإصحاح مايفضلوش قديمين.
  void _refreshContinueCard() {
    final book = AppState.lastBook;
    final idx = book.isEmpty ? -1 : Bible.indexOfBook(book);
    if (idx < 0) {
      _contTitle = '';
      _contMeta = '';
      _contProgress = 0;
      return;
    }
    final chapter = AppState.lastChapter.clamp(1, Bible.books[idx].chapters.length);
    final total = Bible.books[idx].chapters.length;
    // سطر واحد بدل سطرين (ماركو ٢٣/١٢): «يوحنا — الأصحاح ٨ من ٢١».
    _contTitle = '$book — الأصحاح $chapter من $total';
    _contProgress = total == 0 ? 0 : (chapter / total).clamp(0.0, 1.0);
    _contMeta = '';
  }

  static String _monthName(int m) => _months[m - 1];

  /// فتح شاشة من الرئيسية، ولما ترجع بنعيد تحميل الكارت (آخر موضع قراءة).
  /// (الدالة العامة _push مش عارفة حاجة عن حالة الرئيسية، فمكانتش بتحدّثها.)
  Future<void> _open(Widget screen) async {
    await Navigator.of(context)
        .push(v3Route(context, screen));
    if (mounted) await _load();
  }

  void _openLast() {
    // بنقرا آخر موضع من AppState وقت الضغط نفسه، مش من قيمة محفوظة وقت
    // بناء الكارت (كانت بتفضل قديمة في نفس الجلسة).
    final book = AppState.lastBook;
    final i = book.isEmpty ? -1 : Bible.indexOfBook(book);
    if (i < 0) {
      _open(const V3BooksPage());
      return;
    }
    _open(V3ReaderPage(bookIndex: i, chapter: AppState.lastChapter));
  }

  @override
  Widget build(BuildContext context) {
    // الكارت يسمع على آخر موضع قراءة: أي تغيير من أي شاشة بيحدّثه فورًا،
    // مش بس لما الرئيسية تتعاد من _open.
    return ListenableBuilder(
      listenable: AppState.positionTick,
      builder: (context, _) {
        _refreshContinueCard();
        return _home();
      },
    );
  }

  Widget _home() => V3Home(
        datePill: _datePill,
        verse: _verse,
        verseRef: _verseRef,
        continueTitle: _contTitle,
        continueMeta: _contMeta,
        continueProgress: _contProgress,
        onSearch: () => _open(const V3SearchPage()),
        // «استمع للآية» = يفتح آية اليوم نفسها ويشغّل الصوت فورًا.
        onListenVerse: () {
          final dv = dailyVerseRef();
          final i = Bible.indexOfBook(dv.book);
          if (i < 0) {
            _open(const V3BooksPage());
            return;
          }
          _open(
            V3ReaderPage(
                bookIndex: i,
                chapter: dv.chapter,
                startVerse: dv.verse,
                autoPlay: true),
          );
        },
        onContinue: _openLast,
        // كارت «الإحصائيات» على الرئيسية (ماركو ٢٤/١٢).
        onStats: () => _open(const V3StatsPage()),
        // مشاركة آية اليوم كصورة (نفس شيت مشاركة الآية في القارئ).
        onShareVerse: _dvBook < 0
            ? null
            : () => showV3VerseShareSheet(
                  context,
                  bookIndex: _dvBook,
                  chapter: _dvChapter,
                  verse: _dvVerse,
                ),
        // حفظ إصحاح آية اليوم في العلامات (نفس علامات القارئ).
        // بعد ما تتحفظ، الزرار بيفتح قايمة العلامات — مش بيمسح (٢٥/١٢).
        onSaveVerse: _dvBook < 0
            ? null
            : () {
                final ref = '${Bible.books[_dvBook].name} $_dvChapter';
                if (AppState.isBookmarked(ref)) {
                  _open(const V3BookmarksPage());
                  return;
                }
                setState(() => AppState.toggleBookmark(ref));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('اتحفظت في العلامات'),
                    duration: Duration(seconds: 2)));
              },
        verseSaved: _dvBook >= 0 &&
            AppState.bookmarks
                .contains('${Bible.books[_dvBook].name} $_dvChapter'),
        onSection: (i) {
          switch (i) {
            case 0:
              _open(const V3BooksPage());
            case 1:
              _open(const V3AgpeyaPage());
            case 2:
              _open(const V3MangaliaPage());
            default:
              _open(const V3MangaliaPage());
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
  /// كل ساعات الأجبية من الريجستري نفسه، مش قايمة مكتوبة بالإيد:
  /// باكر، الثالثة، السادسة، التاسعة، الغروب، النوم، الستار، نصف الليل ١/٢/٣.
  static final List<ContentEntry> _hourEntries =
      ContentRegistry.byId('agpeya').entries;
  static List<String> get _ids => [for (final e in _hourEntries) e.id];
  static List<String> get _labels =>
      [for (final e in _hourEntries) _shortLabel(e.title)];

  /// صورة كل ساعة من أصول التطبيق الموجودة (نفس ملفات ap_*.jpg اللي
  /// شاشة الأجبية القديمة بتستخدمها) — ماركو ٢٤/١٢.
  static const Map<String, String> _hourImage = {
    'agpeya-prime': 'assets/img/ap_prime.jpg',
    'agpeya-terce': 'assets/img/ap_terce.jpg',
    'agpeya-sext': 'assets/img/ap_sext.jpg',
    'agpeya-none': 'assets/img/ap_none.jpg',
    'agpeya-vespers': 'assets/img/ap_vespers.jpg',
    'agpeya-compline': 'assets/img/ap_compline.jpg',
    'agpeya-veil': 'assets/img/ap_veil.jpg',
    'agpeya-night1': 'assets/img/ap_midnight.jpg',
    'agpeya-night2': 'assets/img/ap_midnight2.jpg',
    'agpeya-night3': 'assets/img/ap_midnight3.jpg',
  };
  static List<String> get _images =>
      [for (final e in _hourEntries) _hourImage[e.id] ?? ''];

  /// اسم مختصر للشيبس: «صلاة الساعة الثالثة» ← «الثالثة»،
  /// «نصف الليل: الخدمة الثانية» ← «نصف الليل ٢».
  static String _shortLabel(String title) {
    if (title.startsWith('نصف الليل')) {
      const ord = {'الأولى': '١', 'الثانية': '٢', 'الثالثة': '٣'};
      for (final e in ord.entries) {
        if (title.contains(e.key)) return 'نصف الليل ${e.value}';
      }
      return 'نصف الليل';
    }
    return title.replaceFirst('صلاة ', '').replaceFirst('الساعة ', '');
  }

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
            // زي الشاشة القديمة (سطر ٦٢٠): أيقونة الصف تتبع وجود تسجيل
            // للقارئ المختار لهذه الصلاة. مفيش تسجيل = سهم بس، مفيش زرار صوت
            // بيفتح على لا شيء.
            _urlFor(_ids[hour]) == null
                ? 1
                : (s.title.contains('مقدمة')
                    ? 0
                    : (s.title.contains('مزمور') || s.title.contains('مزامير')
                        ? 1
                        : 2)),
          ),
      ];
      _loading = false;
    });
  }

  /// فتح ساعة معيّنة (والعنصر بتاعها) — وبيبدأ من البند اللي المستخدم دوس عليه.
  void _openHour(int hour, {int section = 0}) {
    // قراءة الساعة في الشكل الجديد: فهرس الأجزاء + النص + «التالي».
    _push(
      context,
      V3AgpeyaReadPage(
        entryId: _ids[hour],
        title: _agpeyaEntry(_ids[hour])?.title ?? _labels[hour],
        startSection: section,
      ),
    );
  }

  // ── الصوت: نفس مشغّل الأجبية المشترك اللي الشاشة القديمة كانت بتستخدمه ──
  /// القارئ اللي المستخدم اختاره (نفس اختيار الشاشة القديمة) — مش قارئ ثابت.
  String get _reader {
    final n = _p.readerName;
    if (n.isNotEmpty && kAgpeyaReaderSlug.containsKey(n)) return n;
    return kAgpeyaReaderSlug.keys.first;
  }

  /// تسجيلات القارئ اللي مش بتخص ساعة واحدة (زي «الغروب والنوم»).
  List<(String, String)> get _extras {
    final slug = kAgpeyaReaderSlug[_reader];
    if (slug == null) return const [];
    return [
      for (final f in kAgpeyaFiles[slug] ?? const <(String, String)>[])
        if (!kAgpeyaTitleToEntry.containsKey(f.$2))
          (f.$2, '$kAgpeyaBase$slug/${f.$1}.opus'),
    ];
  }

  /// تشغيل تسجيل من «تسجيلات أخرى».
  Future<void> _playExtra(String url, String label) async {
    _syncLinks();
    await AgpeyaTimings.load();
    await _p.toggle(link: url, entry: 'agpeya-extra', name: label);
  }

  /// القارئ مالوش تسجيل للساعة دي → بنفتح اختيار القارئ بدل ما نختار من عندنا.
  void _openReaderSheet() =>
      showAgpeyaReaderSheet(context, onChanged: () => setState(() {}));

  AgpeyaPlayer get _p => AgpeyaPlayer.instance;

  String? _urlFor(String entry) => agpeyaUrlFor(_reader, entry);

  /// الصلاة اللي وقتها دلوقتي (نفس جدول الشاشة القديمة بالحرف).
  static const _hourOf = {
    'agpeya-night1': 0,
    'agpeya-prime': 6,
    'agpeya-terce': 9,
    'agpeya-sext': 12,
    'agpeya-none': 15,
    'agpeya-vespers': 18,
    'agpeya-compline': 21,
  };

  static String _nowHourId() {
    final h = DateTime.now().hour;
    var best = 'agpeya-night1';
    var bestHour = -1;
    _hourOf.forEach((id, hr) {
      if (hr <= h && hr > bestHour) {
        bestHour = hr;
        best = id;
      }
    });
    return best;
  }

  /// قايمة روابط الساعات للقارئ الحالي — نفس اللي الشاشة القديمة كانت بتظبطها.
  void _syncLinks() {
    _p.readerName = _reader;
    _p.links = {
      for (final id in _ids)
        if (_urlFor(id) != null) id: _urlFor(id)!,
    };
  }

  /// زرار «تشغيل الصلاة كاملة بصوت مسموع».
  Future<void> _play() async {
    _syncLinks();
    final id = _ids[_hour];
    final url = _urlFor(id);
    if (url == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('مفيش تسجيل للساعة دي بصوت $_reader — اختار قارئ تاني')));
      _openReaderSheet();
      return;
    }
    await AgpeyaTimings.load();
    await _p.toggle(link: url, entry: id, name: _labels[_hour]);
  }

  Future<void> _pause() async {
    if (_p.playing.value) await _p.audio.pause();
  }

  static String _mmss(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  @override
  Widget build(BuildContext context) {
    // الميني بلير بيتحرك مع المشغّل نفسه (نفس مصدر الصوت بتاع الشاشة القديمة).
    return AnimatedBuilder(
      animation: Listenable.merge(
          [_p.playing, _p.position, _p.duration, _p.entryId, _p.url]),
      builder: (context, _) {
        final mine = _p.entryId.value == _ids[_hour];
        final pos = mine ? _p.position.value : Duration.zero;
        final dur = mine ? _p.duration.value : Duration.zero;
        return V3Agpeya(
          hours: _labels,
          selectedHour: _hour,
          hourTitle: _agpeyaEntry(_ids[_hour])?.title ?? _labels[_hour],
          // سطر تحت العنوان: وصف العنصر نفسه، وإلا عدد الأجزاء الحقيقي.
          hourSub: _loading
              ? 'بيتحمّل…'
              : (_agpeyaEntry(_ids[_hour])?.subtitle ??
                  arCount(_rows.length, 'جزء واحد', 'جزءان', 'أجزاء', 'جزء')),
          fullDuration: dur.inMilliseconds > 0 ? ltr(_mmss(dur)) : '',
          hourBadges: [
            if (_ids[_hour] == _nowHourId()) 'دلوقتي',
            if (_ids[_hour] == (ContentStore.lastEntry('agpeya') ?? ''))
              'آخر ما فتحت',
          ],
          hourNote: kAgpeyaCombinedNote[_ids[_hour]] ?? '',
          reader: _reader,
          onReader: _openReaderSheet,
          extras: _extras,
          onExtra: _playExtra,
          rows: _rows,
          playing: mine && _p.playing.value,
          nowPos: _mmss(pos),
          totalPos: _mmss(dur),
          progress: dur.inMilliseconds == 0
              ? 0.0
              : (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0),
          onBack: () => Navigator.maybePop(context),
          onHour: (i) {
            setState(() => _hour = i);
            _load(i);
          },
          onPlay: _play,
          onPause: _pause,
          onRow: (i) => _openHour(_hour, section: i),
          // أزرار طريقة العرض في الأجبية (ماركو ٢٤/١٢) — الاختيار بيتحفظ.
          hourImages: _images,
          layout: AppState.agpeyaLayout.value,
          onLayout: (v) {
            AppState.setAgpeyaLayout(v);
            setState(() {});
          },
          // بحث الأجبية نفسه (مش بحث الكتاب المقدس) — زي الشاشة القديمة.
          onSearch: () => _push(
                context,
                V3AgpeyaSearchPage(
                    onOpen: (id, title, section) => _push(
                        context,
                        V3AgpeyaReadPage(
                            entryId: id, title: title, startSection: section))),
              ),
          onSettings: () => _push(context, const V3SettingsPage()),
          navActive: 2,
          onNav: (i) => V3NavRoute.open(context, i),
        );
      },
    );
  }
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
    final rows = <(String, String, bool)>[];
    for (final sv in d?.services ?? const <DailyService>[]) {
      for (final r in sv.readings) {
        rows.add((r.type, r.ref, r.hasText));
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
      // كل مدخلات اليوم، مش الأول بس (ماركو ٢٤/١٢).
      saints: syn.isEmpty ? const [('لا يوجد سنكسار لهذا اليوم', '')] : syn,
      readings: rows,
      onBack: () => Navigator.maybePop(context),
      onTab: (i) => setState(() => _tab = i),
      onSaint: () => _push(context, const V3SynaxariumPage()),
      onSearch: () => _push(context, const V3SearchPage()),
      onBookmarks: () => _push(context, const V3BookmarksPage()),
      onReading: (_) => _push(context, const V3KatamerosPage()),
      navActive: 3,
      onNav: (i) => V3NavRoute.open(context, i),
    );
  }
}

// ───────────────────────────────────────────── التنقل السفلي الموحّد
/// السنكسار: مدخلات اليوم من نفس مصدر القراءات، مع إمكانية فتح قديس واحد.
class V3SynaxariumPage extends StatefulWidget {
  const V3SynaxariumPage({super.key, this.only});

  /// عنوان قديس معيّن (من شاشة القراءات) — فاضي = كل سنكسار اليوم.
  final String? only;

  @override
  State<V3SynaxariumPage> createState() => _V3SynaxariumPageState();
}

class _V3SynaxariumPageState extends State<V3SynaxariumPage> {
  List<(String, String)> _entries = const [];
  String _datePill = '';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _datePill = '${now.day} ${_months[now.month - 1]}';
    DailyReadingsStore.forDate(now).then((d) {
      if (!mounted) return;
      final all = d?.synaxariumEntries ?? const <(String, String)>[];
      final only = widget.only;
      setState(() {
        _entries = only == null || only.isEmpty
            ? all
            : all.where((e) => e.$1.contains(only)).toList();
      });
    });
  }

  @override
  Widget build(BuildContext context) => V3Synaxarium(
        datePill: _datePill,
        entries: _entries,
        navActive: 4,
        onNav: (n) => V3NavRoute.open(context, n),
      );
}

/// التقويم القبطي بواجهة v3 — نفس حساب feasts.dart اللي الشاشة القديمة بتستخدمه.
class V3CalendarPage extends StatelessWidget {
  const V3CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final t = DateTime.utc(now.year, now.month, now.day);
    final c = gregToCoptic(t);
    final rows = <(String, String, String)>[
      for (final f in [...feastsOfYear(t.year), ...feastsOfYear(t.year + 1)]
          .where((f) => !f.g.isBefore(t))
          .take(14))
        (f.name, f.coptic, f.weekday),
    ];
    return V3Calendar(
      // أرقام لاتينية زي باقي الشاشات (ماركو ١٩/١٢).
      copticDate:
          '${western('${c.$1}')} ${FeastDay.copticMonths[c.$2 - 1]} ${western('${c.$3}')}',
      gregorianLine:
          '${FeastDay.weekdays[t.weekday % 7]}  ·  ${t.day} / ${t.month} / ${t.year}',
      feasts: rows,
      onBack: () => Navigator.maybePop(context),
      navActive: 4,
      onNav: (n) => V3NavRoute.open(context, n),
    );
  }
}

/// القطمارس بواجهة v3 — نفس بيانات DailyReadings اللي الشاشة القديمة بتقراها.
class V3KatamerosPage extends StatefulWidget {
  const V3KatamerosPage({super.key});

  @override
  State<V3KatamerosPage> createState() => _V3KatamerosPageState();
}

class _V3KatamerosPageState extends State<V3KatamerosPage> {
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
    final services = <(String, List<(String, String, String)>)>[];
    for (final sv in d?.services ?? const <DailyService>[]) {
      services.add((
        sv.name,
        [
          for (final r in sv.readings)
            (r.type, r.ref, r.hasText ? r.verses.map((v) => v.t).join(' ') : ''),
        ]
      ));
    }
    final now = DateTime.now();
    return V3Katameros(
      services: services,
      memorials: d?.synaxariumMemorials ?? const <String>[],
      sub: '${now.day} ${_months[now.month - 1]}',
      onReading: (ref) {
        final p = _parseRef(ref);
        if (p == null) return;
        _push(context,
            V3ReaderPage(bookIndex: p.$1, chapter: p.$2, startVerse: p.$3));
      },
      onBack: () => Navigator.maybePop(context),
      navActive: 3,
      onNav: (n) => V3NavRoute.open(context, n),
    );
  }

  /// «مزامير 23 : 1 - 6» → (فهرس السفر، الإصحاح، أول آية).
  /// المطابقة نفسها في Bible.parseRef (متسامحة مع الأرقام العربية والهمزات
  /// و«ال» والأسماء البديلة).
  (int, int, int)? _parseRef(String ref) => Bible.parseRef(ref);
}

class V3NavRoute {
  const V3NavRoute._();

  static void open(BuildContext context, int i) {
    final nav = Navigator.of(context);
    if (i == 0) {
      nav.popUntil((r) => r.isFirst);
      return;
    }
    final Widget screen = switch (i) {
      1 => const V3BooksPage(),
      2 => const V3AgpeyaPage(),
      3 => const V3ReadingsPage(),
      4 => const V3MangaliaPage(),
      _ => const V3MorePage(),
    };
    // التابات بتتراكم على بعض من غير نهاية لو عملنا push كل مرة، والرجوع
    // بيرجع لتاب مش للرئيسية. بنرجّع للأول وبعدين نفتح التاب المطلوب.
    final route = v3Route(context, screen);
    nav.popUntil((r) => r.isFirst);
    nav.push(route);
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

  /// فهرس كل سفر في [Bible.books] للتاب الحالي:
  /// 0 العهد القديم (٤٦ سفرًا: ٣٩ + الأسفار القانونية السبعة)، 1 العهد الجديد.
  /// فهارس أسفار التاب بترتيب الأقسام (مش بترتيب الملف)، عشان الأسفار
  /// القانونية السبعة تظهر جوه قسمها (تاريخية/شعرية/نبوية) مش في الآخر.
  List<int> _indexes(int tab) {
    final src = tab == 0 ? kBibleSectionsOT : kBibleSectionsNT;
    final out = <int>[];
    for (final g in src) {
      for (final n in g.$2) {
        final i = Bible.books.indexWhere((b) => b.name == n);
        if (i >= 0 && !out.contains(i)) out.add(i);
      }
    }
    // أمان: أي سفر مش مذكور في الأقسام يتضاف في الآخر بدل ما يختفي.
    for (var i = 0; i < Bible.books.length; i++) {
      final b = Bible.books[i];
      final kind = (b.deutero || b.ot) ? 0 : 1;
      if (kind == tab && !out.contains(i)) out.add(i);
    }
    return out;
  }

  /// أقسام التاب الحالي بترتيب ظهورها في القايمة، وبعدد أسفار كل قسم.
  List<(String, int)> _groupsFor(int tab) {
    final src = tab == 0 ? kBibleSectionsOT : kBibleSectionsNT;
    final idx = _indexes(tab);
    final out = <(String, int)>[];
    for (final g in src) {
      var n = 0;
      for (final name in g.$2) {
        final i = Bible.books.indexWhere((b) => b.name == name);
        if (i >= 0 && idx.contains(i)) n++;
      }
      if (n > 0) out.add((g.$1, n));
    }
    return out;
  }

  /// الأسفار من [Bible.books] نفسها: الاسم، عدد الأصحاحات، فيه صوت؟، صورة السفر.
  List<(String, int, bool, String)> _books(int tab) {
    final out = <(String, int, bool, String)>[];
    for (final i in _indexes(tab)) {
      final b = Bible.books[i];
      final hasAudio = tracks.any((t) => t.bookName == b.name);
      out.add((
        b.name,
        b.chapterCount,
        hasAudio,
        bookHeaderAsset(b.name) ?? 'assets/headers/hdr_bible.jpg',
      ));
    }
    return out;
  }

  /// تقدمك لكل سفر جوه القايمة: من [AppState.isRead] نفسها.
  Map<String, int> _read() {
    final map = <String, int>{};
    for (var i = 0; i < Bible.books.length; i++) {
      final b = Bible.books[i];
      var n = 0;
      for (var c = 1; c <= b.chapterCount; c++) {
        if (AppState.isRead(i, c)) n++;
      }
      if (n > 0) map[b.name] = n;
    }
    return map;
  }

  /// فتح السفر مباشرة (ماركو ٢٠/١٢: «شيل اختيار القاري لانك كده كده بتختاره
  /// بعد كده») — مفيش شيت قارئ قبل القراءة؛ القارئ بيتغيّر من جوه القارئ.
  void _openBook(int i) {
    final idx = _indexes(_tab);
    if (i < 0 || i >= idx.length) return;
    _push(context, V3ReaderPage(bookIndex: idx[i], chapter: 1));
  }

  @override
  Widget build(BuildContext context) {
    final books = _books(_tab);
    final count = books.length;
    final tabName = _tab == 0 ? 'العهد القديم' : 'العهد الجديد';
    // عرض الأسفار من الإعدادات (قائمة/شبكة) وبيتغيّر فورًا.
    return ValueListenableBuilder<String>(
      valueListenable: AppState.booksLayout,
      builder: (context, layout, _) => V3Books(
      layout: layout,
      onLayout: AppState.setBooksLayout,
      title: 'الكتاب المقدس',
      sub: "${arCount(count, 'سفر واحد', 'سفران', 'أسفار', 'سفرًا')} · $tabName",
      books: books,
      tab: _tab,
      groups: _groupsFor(_tab),
      read: _read(),
      progress: V3ReadProgress.fromAppState(),
      onBack: () => Navigator.maybePop(context),
      onTab: (i) => setState(() => _tab = i),
      onBook: _openBook,
      onSearch: () => _push(context, const V3SearchPage()),
      onBookmarks: () => _push(context, const V3BookmarksPage()),
      navActive: 1,
      onNav: (i) => V3NavRoute.open(context, i),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────── المكتبة (المنجلية)
class V3MangaliaPage extends StatelessWidget {
  const V3MangaliaPage({super.key});

  static ContentModule get _psalmody => ContentRegistry.byId('psalmody');

  static int _count(ContentModule m, Set<String> cats) =>
      m.entries.where((e) => cats.contains(e.category)).length;

  @override
  Widget build(BuildContext context) {
    // ٩ صفوف بالترتيب اللي ماركو حدده (١٩/١٢) — مفيش صف زيادة ومفيش ناقص.
    final annual = _count(_psalmody, {'annual', 'theotokia', 'doxology', 'arba3', 'epsalia'});
    final kiahk = _count(_psalmody, {'kiahk', 'dallal'});
    final rows = <(IconData, String, String, int, bool)>[
      (Icons.event_note_rounded, 'القطمارس', 'قراءات كل يوم', 0, true),
      (Icons.auto_stories_rounded, 'السنكسار اليومي', 'سير القديسين حسب اليوم', 0, true),
      (Icons.music_note_rounded, 'الإبصلمودية السنوية', 'التسبحة السنوية', annual, true),
      (Icons.nightlight_round, 'الإبصلمودية الكيهكية', 'تسبحة كيهك والدلال', kiahk, true),
      (Icons.dark_mode_rounded, 'دلل أسبوع الآلام', 'البصخة يوم بيوم', 0, true),
      (Icons.local_fire_department_rounded, 'صلاة القنديل', 'سر مسحة المرضى', 0, true),
      (Icons.water_drop_rounded, 'صلوات اللقان', 'اللقانات الثلاثة', 3, true),
      (Icons.self_improvement_rounded, 'صلاة السجدة', 'صلاة السجدة', 0, true),
      (Icons.church_rounded, 'صلوات القداس', 'رفع بخور باكر · الباسيلي · الغريغوري', 0, true),
    ];
    return V3Mangalia(
      rows: rows,
      onBack: () => Navigator.maybePop(context),
      onRow: (i) {
        final w = switch (i) {
          0 => const V3KatamerosPage(),
          1 => const V3SynaxariumPage(),
          2 => const _PsalmodyGroup(
              title: 'الإبصلمودية السنوية',
              cats: {'annual', 'theotokia', 'doxology', 'arba3', 'epsalia'}),
          3 => const _PsalmodyGroup(
              title: 'الإبصلمودية الكيهكية', cats: {'kiahk', 'dallal'}),
          // دلل أسبوع الآلام = الـ١٢ مدخل ps-44…55 من نفس مصدر التسبيحات
          // (مش دلل holy_week القديم اللي بيطلع إنجليزي/كوبتي).
          4 => const _PsalmodyGroup(
              title: 'دلل أسبوع الآلام', cats: {'week_alam'}),
          5 => V3DocListPage(
              title: 'صلاة القنديل',
              sub: 'سر مسحة المرضى',
              icon: Icons.local_fire_department_rounded,
              posKey: 'kh-qandil',
              load: () async => docFromContent(
                  await LocalContent.sections('khulagy', 'kh-qandil') ??
                      const []),
              onNav: (i) => V3NavRoute.open(context, i),
            ),
          6 => V3DocGroupPage(
              title: 'صلوات اللقان',
              sub: 'اللقانات الثلاثة',
              onNav: (i) => V3NavRoute.open(context, i),
              items: [
                (
                  'لقان عيد الرسل',
                  'اللقانات الثلاثة',
                  () async => docFromLiturgy(await LiturgyContent.sections(
                      LiturgyContent.lakan,
                      itemIndex: 0))
                ),
                (
                  'لقان خميس العهد',
                  'اللقانات الثلاثة',
                  () async => docFromLiturgy(await LiturgyContent.sections(
                      LiturgyContent.lakan,
                      itemIndex: 1))
                ),
                (
                  'لقان عيد الغطاس',
                  'اللقانات الثلاثة',
                  () async => docFromLiturgy(await LiturgyContent.sections(
                      LiturgyContent.lakan,
                      itemIndex: 2))
                ),
              ],
            ),
          7 => V3DocListPage(
              title: 'صلاة السجدة',
              sub: 'صلاة السجدة',
              icon: Icons.self_improvement_rounded,
              posKey: 'sagda',
              load: () async => docFromLiturgy(
                  await LiturgyContent.sections(LiturgyContent.sagda)),
              onNav: (i) => V3NavRoute.open(context, i),
            ),
          _ => V3DocGroupPage(
              title: 'صلوات القداس',
              sub: 'رفع بخور باكر · الباسيلي · الغريغوري',
              icon: Icons.church_rounded,
              cardNote: 'الأجزاء الخمسة من الخولاجي',
              unit: ('صلاة واحدة', 'صلاة وصلاة', 'صلوات', 'صلاة'),
              onNav: (i) => V3NavRoute.open(context, i),
              items: [
                for (final (label, id) in const [
                  ('رفع بخور باكر', 'kh-vespers'),
                  ('القداس الباسيلي', 'kh-basil'),
                  ('القداس الغريغوري', 'kh-gregory'),
                  ('القداس الكيرلسي', 'kh-cyril'),
                  ('القسمة', 'sv-kesma'),
                ])
                  (
                    label,
                    'الخولاجي',
                    () async => docFromContent(
                        await LocalContent.sections('khulagy', id) ??
                            const []),
                  ),
              ],
            ),
        };
        _push(context, w);
      },
      onSearch: () => _push(context, const V3SearchPage()),
      navActive: 4,
      onNav: (n) => V3NavRoute.open(context, n),
    );
  }
}

/// الإبصلمودية مقسومة سنوية/كيهكية: نفس شاشة الموديول بس بفئات محددة.
class _PsalmodyGroup extends StatelessWidget {
  const _PsalmodyGroup({required this.title, required this.cats});
  final String title;
  final Set<String> cats;

  @override
  Widget build(BuildContext context) {
    final m = ContentRegistry.byId('psalmody');
    final entries = [for (final e in m.entries) if (cats.contains(e.category)) e];
    return V3Module(
      title: title,
      sub: arCount(entries.length, 'لحن واحد', 'لحنان', 'ألحان', 'لحنًا'),
      icon: Icons.music_note_rounded,
      rows: [
        for (final e in entries)
          (e.title, e.subtitle ?? '', e.sections.isNotEmpty || e.localContent),
      ],
      onBack: () => Navigator.maybePop(context),
      // شكل القراءة المعتمد لماركو (٢٦/١٢): PsalmodyEntryScreen بالعمودين
      // والكارت الأبيض — هو نفسه اللي بيفتح من تاب التسبيحات.
      onItem: (i) => _push(
        context,
        PsalmodyEntryScreen(entry: entries[i]),
      ),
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
      onSearch: () => _push(context, const V3SearchPage()),
      navActive: 4,
      onNav: (i) => V3NavRoute.open(context, i),
    );
  }
}

/// التسبيحات = موديول «psalmody» من السجل نفسه.
class _PsalmodyModule extends StatelessWidget {
  const _PsalmodyModule();
  @override
  Widget build(BuildContext context) => const NxPsalmodyScreen();
}

/// الآيات الملونة = قائمة العلامات بلون الآيات (Highlights) المحفوظة فعلاً.
class _HighlightsModule extends StatelessWidget {
  const _HighlightsModule();

  /// مفتاح التلوين «سفر:إصحاح:آية» → (المرجع، نص الآية، اللون، السفر، الإصحاح، الآية).
  List<({String ref, String text, Color color, int book, int chapter, int verse})> _rows() {
    final out = <({String ref, String text, Color color, int book, int chapter, int verse})>[];
    for (final e in Highlights.map.value.entries) {
      final p = e.key.split(':');
      if (p.length != 3) continue;
      final b = int.tryParse(p[0]);
      final c = int.tryParse(p[1]);
      final v = int.tryParse(p[2]);
      final col = kHighlightColors[e.value];
      if (b == null || c == null || v == null || col == null) continue;
      if (b < 0 || b >= Bible.books.length) continue;
      final chs = Bible.books[b].chapters;
      if (c < 1 || c > chs.length) continue;
      final vs = chs[c - 1];
      if (v < 1 || v > vs.length) continue;
      // المرجع معزول LTR كوحدة، وإلا «8:1» بيتقلب «1:8» في العربي.
      out.add((
        ref: '${Bible.books[b].name} ${ltr('$c:${isolateDigits('$v')}')}',
        text: vs[v - 1],
        color: col,
        book: b,
        chapter: c,
        verse: v,
      ));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows();
    return V3Highlights(
        items: [for (final r in rows) (r.ref, r.text, r.color)],
        onItem: (i) => _push(
            context,
            V3ReaderPage(
                bookIndex: rows[i].book,
                chapter: rows[i].chapter,
                startVerse: rows[i].verse)),
        onBack: () => Navigator.maybePop(context),
        navActive: 4,
        onNav: (n) => V3NavRoute.open(context, n),
      );
  }
}

/// الآيات الملوّنة بالبيانات الحقيقية وبالرجوع والتنقل الشغّالين؛ بيفتحها شيت خيارات
/// القارئ (كان بيفتح V3Highlights() فاضية: من غير آيات ولا رجوع).
Widget v3HighlightsPage() => const _HighlightsModule();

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
        bookHeaderAsset(b.name) ?? 'assets/headers/hdr_bible.jpg',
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
class V3BookmarksPage extends StatefulWidget {
  const V3BookmarksPage({super.key});

  @override
  State<V3BookmarksPage> createState() => _V3BookmarksPageState();
}

class _V3BookmarksPageState extends State<V3BookmarksPage> {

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
      onOpenBible: () => V3NavRoute.open(context, 1),
      onBack: () => Navigator.maybePop(context),
      onItem: (i) {
        final p = _parse(AppState.bookmarks[i]);
        if (p == null) return;
        _push(context, V3ReaderPage(bookIndex: p.$1, chapter: p.$2));
      },
      // الحذف من جوه القايمة بس (٢٥/١٢).
      onDelete: (i) {
        if (i < 0 || i >= AppState.bookmarks.length) return;
        setState(() => AppState.toggleBookmark(AppState.bookmarks[i]));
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
    final now = DateTime.now();
    final week = [
      for (var i = 6; i >= 0; i--)
        ListenStats.minutesOn(now.subtract(Duration(days: i)))
    ];
    final tops = <(String, int)>[];
    var done = 0;
    for (var i = 0; i < Bible.books.length; i++) {
      final n = AppState.readCountInBook(i);
      if (n > 0) tops.add((Bible.books[i].name, n));
      if (n >= Bible.books[i].chapterCount) done++;
    }
    tops.sort((a, b) => b.$2.compareTo(a.$2));
    return V3Stats(
      todayMinutes: ListenStats.todayMinutes(),
      totalHours: ListenStats.totalHours(),
      streakDays: ListenStats.streakDays(),
      readChapters: read,
      totalChapters: total,
      weekMinutes: week,
      topBooks: tops,
      goalMinutes: ListenStats.goalMinutes,
      completedBooks: done,
      onBack: () => Navigator.maybePop(context),
      navActive: 4,
      onNav: (n) => V3NavRoute.open(context, n),
    );
  }
}

// ───────────────────────────────────────────────────────────── خطة القراءة
class V3PlanPage extends StatelessWidget {
  const V3PlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    Plans.build();
    final plans = Plans.all;
    return V3Plan(
      plans: [for (final p in plans) (p.title, p.subtitle, p.total)],
      onItem: (i) {
        if (i >= 0 && i < plans.length) _push(context, V3PlanDaysPage(plan: plans[i]));
      },
      onBack: () => Navigator.maybePop(context),
      navActive: 4,
      onNav: (n) => V3NavRoute.open(context, n),
    );
  }
}

/// قايمة أيام الخطة: يوم ١، يوم ٢… كل يوم بيفتح القارئ على أول إصحاح فيه،
/// واللي اتقرأ عليه علامة، وتقدر تعلمه أو تشيل العلامة.
class V3PlanDaysPage extends StatefulWidget {
  final ReadingPlan plan;
  const V3PlanDaysPage({super.key, required this.plan});

  @override
  State<V3PlanDaysPage> createState() => _V3PlanDaysPageState();
}

class _V3PlanDaysPageState extends State<V3PlanDaysPage> {
  late final List<bool> _done = [
    for (final d in widget.plan.days) AppState.isPlanDayDone(widget.plan.id, d.day)
  ];

  int? get _next {
    for (var i = 0; i < _done.length; i++) {
      if (!_done[i]) return i;
    }
    return null;
  }

  /// أرقام الواجهة لاتينية (زي باقي v3): «متى ١» تبقى «متى 1».
  String _western(String t) => t.replaceAllMapped(
      RegExp('[٠-٩]'), (m) => '${'٠١٢٣٤٥٦٧٨٩'.indexOf(m[0]!)}');

  void _open(int i) {
    final d = widget.plan.days[i];
    if (d.refs.isEmpty) return;
    _push(context, V3ReaderPage(bookIndex: d.refs.first.book, chapter: d.refs.first.chapter));
  }

  @override
  Widget build(BuildContext context) {
    final n = _done.where((x) => x).length;
    final next = _next;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(10)),
              child: Row(children: [
                V3IconBtn(Icons.chevron_left_rounded, onTap: () => Navigator.maybePop(context)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.plan.title, style: V3.ui(16, FontWeight.w800, V3.ink)),
                    Text('${widget.plan.total} يوم · $n اتقرأوا',
                        style: V3.ui(11, FontWeight.w500, V3.ink2)),
                  ]),
                ),
              ]),
            ),
            if (next != null)
              Padding(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(0), V3.h(18), V3.h(12)),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: V3Claude(
                    text: 'كمّل من يوم ${uiNum(widget.plan.days[next].day)}',
                    icon: Icons.play_arrow_rounded,
                    height: V3.h(36),
                    onTap: () => _open(next),
                  ),
                ),
              ),
            Expanded(
              child: ListView.separated(
                // آخر يوم في الخطة لازم يطلع فوق شريط التنقل
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(0), V3.h(18),
                    V3.h(24) + MediaQuery.viewPaddingOf(context).bottom),
                itemCount: widget.plan.days.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final d = widget.plan.days[i];
                  final done = _done[i];
                  return V3Enter(index: i, child: V3Pressable(
                    glass: false,
                    onTap: () => _open(i),
                    builder: (p) => V3ListRow(
                      pressed: p,
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Row(children: [
                        Text('يوم ${uiNum(d.day)}',
                            style: V3.ui(13, FontWeight.w800, done ? V3.cyan : V3.ink)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(_western(d.label),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: V3.ui(12, FontWeight.w500, V3.ink2)),
                        ),
                        const SizedBox(width: 8),
                        V3Pressable(
                          onTap: () {
                            setState(() => _done[i] = !_done[i]);
                            AppState.togglePlanDay(widget.plan.id, d.day);
                          },
                          builder: (q) => Icon(
                            done ? Icons.check_circle_rounded : Icons.circle_outlined,
                            size: 20,
                            color: done ? V3.cyan : V3.ink2,
                          ),
                        ),
                      ]),
                    ),
                  ));
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────── الإعدادات
class V3SettingsPage extends StatelessWidget {
  const V3SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // الشاشة بتقرا الحالة من AppState، فلازم تسمع للتغيير وإلا الزر بيفضل
    // زي ما هو بعد ما القيمة اتخزنت (ماركو ١٧/١٢).
    return AnimatedBuilder(
      animation: Listenable.merge([
        AppState.fontScale,
        AppState.fontFamily,
        AppState.tashkeel,
        AppState.focusMode,
        AppState.paraMode,
        AppState.displayMode,
        AppState.bgId,
        AppState.verseColor,
      ]),
      builder: (context, _) => _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final fs = AppState.fontScale.value;
    final bg = AppState.bgById(AppState.bgId.value);
    return V3Settings(
      fontStep: fs < 0.95 ? 0 : (fs > 1.05 ? 2 : 1),
      fontId: AppState.fontFamily.value,
      tashkeel: AppState.tashkeel.value,
      bgName: bg.label,
      onFontStep: (i) => AppState.setFontScale(
          i == 0 ? 0.9 : (i == 2 ? 1.15 : 1.0)),
      onFontFamily: AppState.setFontFamily,
      onToggle: (key, v) => switch (key) {
        'tashkeel' => AppState.setTashkeel(v),
        'focus' => AppState.setFocusMode(v),
        _ => AppState.setParaMode(v),
      },
      onAbout: () => _push(context, const V3AboutPage()),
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

  /// الموديولات دي مالهاش مدخلات في السجل (محتواها بيتحسب من اليوم)، فكانت
  /// بتفتح فاضية. بنوجّهها لشاشتها الحقيقية.
  static Widget? _realScreen(String id) => switch (id) {
        'calendar' => const V3CalendarPage(),
        'readings' => const V3ReadingsPage(tab: 0),
        'synaxarium' => const V3SynaxariumPage(),
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final real = _realScreen(module.id);
    if (real != null) return real;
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
      // مدخل الموديول بقى بيتفتح بواجهة v3 (نفس صفحة قراءة الأجبية) بدل
      // الشاشة القديمة.
      onItem: (i) {
        final e = module.entries[i];
        _push(
          context,
          V3AgpeyaReadPage(
              entryId: e.id, moduleId: module.id, title: e.title),
        );
      },
      navActive: 4,
      onNav: (n) => V3NavRoute.open(context, n),
    );
  }
}

// ───────────────────────────────────────────────────────────── القارئ
class V3ReaderPage extends StatefulWidget {
  const V3ReaderPage(
      {super.key,
      required this.bookIndex,
      required this.chapter,
      this.startVerse = 0,
      this.autoPlay = false,
      this.readerName});

  final int bookIndex;
  final int chapter;

  /// رقم الآية اللي الصفحة تفتح عليها وتبقى مختارة (١ = أول آية، 0 = مفيش).
  final int startVerse;

  /// يبدأ الصوت لوحده (زرار «استمع للآية» من الهوم).
  final bool autoPlay;

  /// القارئ المختار للسفر من قايمة الأسفار (زي ReaderPageScreen القديمة).
  final String? readerName;

  /// للرندرات بس: توقيتات جاهزة وموضع صوت ثابت من غير تشغيل حقيقي.
  static WordTimings? debugTimings;
  static int? debugPlayMs;

  @override
  State<V3ReaderPage> createState() => _V3ReaderPageState();
}

class _V3ReaderPageState extends State<V3ReaderPage> {
  late int _book = widget.bookIndex;
  late int _chapter = widget.chapter;

  // ── الصوت جوه نفس الصفحة ──
  ReaderAudio? _audio;
  Future<void>? _audioInit;
  int _audioInitGeneration = -1;
  int _audioGeneration = 0;
  Track? _track;
  // اشتراكات المشغّل: تتقفل قبل أي تحميل جديد وعند الخروج من الصفحة،
  // وإلا كل إصحاح يضيف مستمع جديد على نفس المشغّل (الصوت singleton).
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<void>? _completeSub;
  // حارس ضد انتقالين ورا بعض لو الحدث طلع أكتر من مرة.
  bool _advancing = false;
  bool _playing = false;
  /// توقيتات كلمة بكلمة للإصحاح الحالي (٢٥/١٢). null = مفيش، والتظليل
  /// بيرجع للطريقة القديمة بهدوء.
  WordTimings? _wt;

  Duration _pos = Duration.zero;
  Duration _dur = Duration.zero;

  /// المدة اللي بنحسب بيها التقدّم والتنقّل: مدة المشغّل لو رجّعها، وإلا
  /// الجدول المحلي assets/durations.json — Cloudflare Pages مابيدعمش Range
  /// فبيرجّع مدة ٠ للصوت المستضاف (٢٦/١٢، مزامير إبراهيم عياد).
  int get _effMs => AppState.effectiveMs(_dur.inMilliseconds, _track?.id);
  int _activeVerse = -1;
  bool _playerCollapsed = false;
  // سرعة التشغيل ومؤقت النوم (ماركو ١٨/١٢) — زي القارئ القديم بالظبط.
  static const _speedSteps = [0.75, 1.0, 1.25, 1.5, 2.0];
  double _speed = 1.0;
  Timer? _sleepTimer;
  /// مؤقت سؤال المدة: البث البعيد بيرجّع المدة متأخرة (أو مش بيرجّعها خالص
  /// في onDurationChanged)، فبنسأل كل شوية لحد ما تيجي (ماركو ٢٠/١٢).
  Timer? _durPoll;
  int? _sleepMinutes;

  void _cycleSpeed() {
    final i = _speedSteps.indexOf(_speed);
    final n = _speedSteps[(i + 1) % _speedSteps.length];
    _audio?.player.setPlaybackRate(n);
    setState(() => _speed = n);
  }

  void _cycleSleep() {
    const steps = <int?>[null, 15, 30, 45, 60];
    final n = steps[(steps.indexOf(_sleepMinutes) + 1) % steps.length];
    _sleepTimer?.cancel();
    _sleepTimer = null;
    setState(() => _sleepMinutes = n);
    if (n == null) return;
    _sleepTimer = Timer(Duration(minutes: n), () {
      _audio?.pause();
      if (!mounted) return;
      setState(() {
        _sleepMinutes = null;
        _playing = false;
      });
    });
  }

  String get _speedLabel =>
      '${_speed.toStringAsFixed(_speed == 1.25 || _speed == 0.75 ? 2 : 1)}x';
  List<int>? _estStarts;
  int _estKey = -1;

  /// الآية المختارة بالضغط في القارئ (رقمها من ١) — null = مفيش اختيار.
  int? _selVerse;

  /// لحد إمتى بنتجاهل تتبّع الموضع من الصوت بعد تنقّل يدوي بالآية.
  DateTime? _manualVerseUntil;

  /// مفاتيح الآيات + كونترولر السكرول: القفز لآية جاية من نتيجة بحث/مرجع.
  final Map<int, GlobalKey> _verseKeys = {};
  /// بداية نافذة «فقرة» لما المستخدم بيسحب بنفسه؛ null = تتبع الصوت.
  int? _paraManual;

  /// مفتاح ثابت لكل آية (بيتعمل مرة واحدة لكل رقم).
  Map<int, GlobalKey> get _verseKeysAll {
    for (var v = 1; v <= _verses.length; v++) {
      _verseKeys.putIfAbsent(v, () => GlobalKey());
    }
    return _verseKeys;
  }
  final ScrollController _readerScroll = ScrollController();

  /// فقرة واحدة في المرة: كونترولر وصفحة حالية (بتتعمل أول ما الوضع يتفتح).
  PageController? _paraCtl;
  int _paraPage = 0;

  /// تنزيل الأصحاح أوفلاين: محمّل على الجهاز؟ (null = لسه بيتفحص)
  bool? _offline;

  /// ألوان التلوين المحفوظة للإصحاح اللي على الشاشة.
  Map<int, String> get _highlightMap {
    final pre = '$_book:$_chapter:';
    final out = <int, String>{};
    for (final e in Highlights.map.value.entries) {
      if (e.key.startsWith(pre)) {
        final v = int.tryParse(e.key.substring(pre.length));
        if (v != null) out[v] = e.value;
      }
    }
    return out;
  }

  void _pickHighlight() {
    final v = _selVerse;
    if (v == null) return;
    showV3HighlightSheet(
      context,
      current: _highlightMap[v],
      onPick: (color) {
        Highlights.set([Highlights.key(_book, _chapter, v)], color);
        setState(() {});
      },
    );
  }

  void _copyVerse() {
    final v = _selVerse;
    if (v == null) return;
    final verses = _verses;
    if (v < 1 || v > verses.length) return;
    Clipboard.setData(ClipboardData(text: verses[v - 1]));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('اتنسخت الآية'), duration: Duration(seconds: 2)),
    );
  }

  List<String> get _verses {
    final ch = Bible.books[_book].chapters;
    if (_chapter - 1 < 0 || _chapter - 1 >= ch.length) return const [];
    return ch[_chapter - 1];
  }

  String get _ref => '${Bible.books[_book].name} $_chapter';

  @override
  void initState() {
    super.initState();
    // أي صوت شغال من شاشة تانية يتوقف: الصوت لازم يكون هو اللي على الشاشة.
    ReaderAudio.instance.stop();
    // التلوين المحفوظ يترجع في الذاكرة عشان يبان على الآيات فورًا.
    Highlights.load();
    _track = _trackFor(_book, _chapter);
    // الترجمة المعروضة تتبع القارئ الشغال (من غير رسالة عند الفتح).
    final wantT = translationForReader(_track?.subtitle ?? _effective ?? '');
    if (wantT != Bible.translation) {
      Bible.setTranslation(wantT);
      final maxCh = Bible.chapterCount(_book);
      if (_chapter > maxCh && maxCh > 0) _chapter = maxCh;
    }
    _loadTimings();
    _refreshOffline();
    // أي فتح للإصحاح (حتى من الفهرس من غير ما تغيّر رقمه) بيحفظ الموضع،
    // وإلا «تابع القراءة» في الهوم بيفضل على موضع قديم.
    AppState.savePosition(Bible.books[_book].name, _chapter);
    _markRead();
    // فتح على آية معيّنة (نتيجة بحث): تتعلّم عليها وتتظلل وتنزل لها.
    if (widget.startVerse > 0) {
      _selVerse = widget.startVerse;
      WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToVerse(widget.startVerse));
    }
    if (widget.autoPlay) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // «استمع للآية» لازم يبدأ من الآية نفسها مش من أول الأصحاح.
        if (widget.startVerse > 1) {
          _playFromVerse(widget.startVerse);
        } else {
          _toggle();
        }
      });
    }
  }

  /// رابط الصوت الحالي لو ينفع يتنزّل أوفلاين.
  String get _dlUrl {
    final u = _track?.audio ?? '';
    return OfflineStore.allowed(u) ? u : '';
  }

  Future<void> _refreshOffline() async {
    final url = _dlUrl;
    if (url.isEmpty) return;
    final f = await OfflineStore.existing(url);
    if (mounted) setState(() => _offline = f != null);
  }

  /// زر التنزيل: تحميل / مسح التحميل.
  Future<void> _toggleDownload() async {
    final url = _dlUrl;
    if (url.isEmpty) return;
    if (_offline == true) {
      await OfflineStore.delete(url);
      if (!mounted) return;
      setState(() => _offline = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('اتمسح التحميل')));
      return;
    }
    final ok = await OfflineStore.download(url);
    if (!mounted) return;
    setState(() => _offline = ok);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? 'اتحمّل للاستماع أوفلاين' : 'فشل التحميل، جرّب تاني')));
  }

  /// تسجيل إن الإصحاح ده اتقري (القارئ القديم كان بينادي markRead، v3 مكنش).
  void _markRead() {
    try {
      AppState.markRead(_book, _chapter);
    } catch (_) {}
  }

  /// بينزل للآية المطلوبة. الليستة بتبني الآيات اللي على الشاشة بس، فلو الآية
  /// لسه مش مبنية بننزل شاشة شاشة لحد ما تتبني وبعدها بنظبّطها في النص.
  void _jumpToVerse(int v, [int attempt = 0]) {
    if (!mounted) return;
    // وضع «فقرة فقرة»: نوديه صفحة الفقرة اللي فيها الآية بدل السكرول.
    if (AppState.paraMode.value) {
      final paras = v3Paragraphs(_verses);
      var page = 0;
      for (var i = 0; i < paras.length; i++) {
        if (paras[i].contains(v)) {
          page = i;
          break;
        }
      }
      setState(() => _paraPage = page);
      final ctl = _paraCtl;
      if (ctl != null && ctl.hasClients) ctl.jumpToPage(page);
      return;
    }
    final ctx = _verseKeys[v]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          alignment: 0.12,
          duration: Duration.zero);
      return;
    }
    if (attempt > 60 || !_readerScroll.hasClients) return;
    final pos = _readerScroll.position;
    final next = (pos.pixels + pos.viewportDimension * 0.9)
        .clamp(pos.minScrollExtent, pos.maxScrollExtent);
    if (next <= pos.pixels) return;
    _readerScroll.jumpTo(next);
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToVerse(v, attempt + 1));
  }

  @override
  void dispose() {
    // سايب الصفحة = الصوت يقف (مفيش تشغيل في الخلفية في الواجهة الجديدة).
    _readerScroll.dispose();
    _paraCtl?.dispose();
    _audioGeneration++;
    _durPoll?.cancel();
    _cancelSubs();
    _audio?.stop();
    _audio = null;
    super.dispose();
  }

  /// كل الأصوات المتاحة للإصحاح الحالي (قارئ واحد لكل صوت).
  List<String> _voicesFor(int book, int chapter) {
    final name = Bible.books[book].name;
    final seen = <String>[];
    for (final t in tracks) {
      if (t.chapter == chapter && (t.bookIndex == book || t.bookName == name)) {
        if (!seen.contains(t.subtitle)) seen.add(t.subtitle);
      }
    }
    return seen;
  }

  String? _voice; // اختيار المستخدم (بيفضل محفوظ)
  String? _effective; // الصوت اللي بيشتغل فعلاً للإصحاح الحالي
  bool _voiceFallback = false;

  /// تراك الإصحاح الحالي — بالصوت المختار لو موجود، وإلا أول صوت متاح.
  Track? _trackFor(int book, int chapter) {
    final name = Bible.books[book].name;
    final voices = _voicesFor(book, chapter);
    if (voices.isEmpty) return null;
    // الأولوية: اختيار المستخدم في الشاشة، وبعده الصوت المحفوظ، وبعده أول صوت.
    final saved = AppState.bibleVoice.value;
    final wanted = (_voice != null && _voice!.isNotEmpty) ? _voice : saved;
    final hasWanted = wanted != null && wanted.isNotEmpty && voices.contains(wanted);
    // الصوت المختار مش موجود للإصحاح ده → ONAV (أول صوت) مع تنبيه صغير.
    _voiceFallback = wanted != null && wanted.isNotEmpty && !hasWanted;
    // الافتراضي أول قارئ في ترتيب الشريط (ماركو ٢٢/١٢)، وإلا أول صوت متاح.
    String firstByOrder() {
      for (final n in kReaderOrder) {
        if (voices.contains(n)) return n;
      }
      return voices.first;
    }

    final want = hasWanted ? wanted : firstByOrder();
    // بنسيب _voice زي ما هو (اختيار المستخدم)، ونسجّل اللي شغال في _effective.
    _effective = want;
    for (final t in tracks) {
      if (t.chapter == chapter &&
          t.subtitle == want &&
          (t.bookIndex == book || t.bookName == name)) {
        return t;
      }
    }
    return null;
  }

  /// تبديل نص العرض لو القارئ بيقرا بترجمة تانية. الرسالة بتظهر مرة واحدة
  /// لكل ترجمة (٢٥/١٢)؛ بعد كده التبديل بيحصل على طول.
  Future<bool> _applyReaderTranslation(String reader) async {
    final target = translationForReader(reader);
    if (target == Bible.translation) return true;
    if (!AppState.noticeSeen(target)) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: V3.onLight ? Colors.white : const Color(0xFF12233B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('تبديل الترجمة',
              textDirection: TextDirection.rtl,
              style: V3.ui(15, FontWeight.w700, V3.onLight ? V3.ink : Colors.white)),
          content: Text(kTranslationSwitchNotice,
              textDirection: TextDirection.rtl,
              style: V3.ui(12.5, FontWeight.w500,
                  V3.onLight ? V3.ink2 : Colors.white.withValues(alpha: 0.86), h: 1.5)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text('إلغاء',
                  style: V3.ui(12.5, FontWeight.w600, V3.ink2)),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text('اختيار القارئ',
                  style: V3.ui(12.5, FontWeight.w700, V3.cyan)),
            ),
          ],
        ),
      );
      if (ok != true) return false;
      AppState.markNoticeSeen(target);
    }
    Bible.setTranslation(target);
    // لو الترجمة الجديدة مالهاش الإصحاح ده (مزمور ١٥١) نرجع لآخر إصحاح فيها.
    final maxCh = Bible.chapterCount(_book);
    if (_chapter > maxCh && maxCh > 0) _chapter = maxCh;
    return true;
  }

  /// تغيير القارئ: نوقف اللي شغال ونحمّل الصوت الجديد من نفس الموقف.
  Future<void> _pickVoice(String v) async {
    if (v == _voice) return;
    // قارئ المزامير متوقّت على نص فان دايك — التوقيتات متقاسة على كلماته،
    // فمينفعش النص يتغيّر لكتاب الحياة ولا تطلع رسالة التبديل (ماركو ٢٦/١٢).
    if (v == kReaderIbrahimMarkName) {
      if (Bible.translation != kTransVd) {
        Bible.setTranslation(kTransVd);
        setState(() {});
      }
    } else if (!await _applyReaderTranslation(v)) return;
    // اختيار ماركو يتحفظ ويبقى الافتراضي بعد كده.
    AppState.setBibleVoice(v);
    setState(() {
      _voice = v;
      _track = _trackFor(_book, _chapter);
      _pos = Duration.zero;
      _dur = Duration.zero;
      _playing = false;
      _activeVerse = -1;
      _estStarts = null;
      _estKey = -1;
      _wt = null;
    });
    _loadTimings();
    _audioGeneration++;
    _durPoll?.cancel();
    await _audio?.stop();
    _audio = null;
    await _ensureAudio();
  }

  /// بداية كل آية: التوقيتات الحقيقية لو موجودة، وإلا تقدير بنسبة طول النص
  /// (نفس طريقة الشاشة القديمة — تقريبي بس بيخلّي النص يمشي مع الصوت).
  List<int>? _startsFor(Track? t) {
    if (t == null) return null;
    final key = t.syncKey;
    // توقيتات الكلمات الحقيقية أدق من أي حاجة تانية.
    final wt = _wt;
    if (wt != null && wt.length == _verses.length && wt.starts.isNotEmpty) {
      return wt.starts;
    }
    if (key != null) {
      final real = AppState.timings[key];
      if (real != null && real.isNotEmpty && !real.any((v) => v < 0)) return real;
    }
    final durMs = _effMs;
    if (durMs <= 0) return null;
    final k = durMs * 3 + _chapter;
    if (_estStarts != null && _estKey == k) return _estStarts;
    final v = _verses;
    if (v.isEmpty) return null;
    final lens = [for (final x in v) x.length + 8];
    final total = lens.fold<int>(0, (a, b) => a + b);
    final out = <int>[];
    var acc = 0;
    for (final l in lens) {
      // تقدير مش توقيت حقيقي: بنأخّره شوية عشان التمييز مايسبقش الصوت.
      out.add((acc * durMs / total).round() + 350);
      acc += l;
    }
    _estStarts = out;
    _estKey = k;
    return out;
  }

  /// مفيش توقيتات حقيقية للمزمور ده (نصحي مثلاً): بنظلل المزمور كله بدل
  /// ما نخترع تزامن آية بآية.
  bool get _wholePsalmActive {
    if (!_playing || _book != 18) return false;
    final key = _track?.syncKey;
    if (key == null) return true;
    final real = AppState.timings[key];
    return real == null || real.isEmpty || real.any((v) => v < 0);
  }

  /// تقدّم الصوت جوه الآية الشغالة (0..1) — بيغذّي التظليل سطر/كلمة.
  double get _verseProgress {
    final starts = _startsFor(_track);
    if (starts == null || starts.isEmpty || _activeVerse < 0) return 0;
    final i = _activeVerse.clamp(0, starts.length - 1);
    final start = starts[i];
    final end = i + 1 < starts.length ? starts[i + 1] : _effMs;
    final span = end - start;
    if (span <= 0) return 0;
    return ((_pos.inMilliseconds - start) / span).clamp(0.0, 1.0);
  }


  /// تحميل توقيتات الإصحاح — بيسكت خالص لو الملف مش موجود أو النت وقع
  /// (ماركو ٢٥/١٢: مفيش رسالة خطأ للمستخدم).
  Future<void> _loadTimings() async {
    final t = _track;
    final bi = t?.bookIndex ?? _book;
    final ch = t?.chapter ?? _chapter;
    final voice = t?.subtitle ?? _effective ?? '';
    WordTimings? wt;
    if (V3ReaderPage.debugTimings != null) {
      wt = V3ReaderPage.debugTimings;
    } else if (voice.isNotEmpty) {
      wt = await WordTimingsStore.forChapter(
          voice: voice, bookIndex: bi, chapter: ch);
    }
    if (!mounted) return;
    setState(() {
      _wt = wt;
      final ms = V3ReaderPage.debugPlayMs;
      if (ms != null && wt != null) {
        _pos = Duration(milliseconds: ms);
        final v = wt.verseAt(ms);
        _activeVerse = v ?? -1;
      }
    });
  }

  /// فهرس الكلمة اللي الصوت واقف عليها جوه الآية الشغالة، أو null.
  int? get _activeWord {
    final wt = _wt;
    if (wt == null || _activeVerse < 0) return null;
    return wt.wordAt(_activeVerse, _pos.inMilliseconds);
  }

  void _verseFromPosition() {
    if (_wholePsalmActive) return;
    // بعد تنقّل يدوي (زرار آية) بنمنع تتبّع الموضع من الصوت يلغيه لحظتها.
    final until = _manualVerseUntil;
    if (until != null && DateTime.now().isBefore(until)) return;
    final starts = _startsFor(_track);
    if (starts == null) return;
    var idx = -1;
    for (var i = 0; i < starts.length; i++) {
      if (_pos.inMilliseconds >= starts[i]) idx = i;
    }
    if (idx != _activeVerse) {
      setState(() {
        _activeVerse = idx;
        _paraManual = null; // النافذة ترجع تتبع الصوت
      });
    }
  }

  Future<void> _ensureAudio() async {
    final t = _track;
    if (t == null || _audio != null || !mounted) return;

    // لو فيه تحميل شغال، نستناه بدل ما نبدأ تحميل تاني على نفس المشغّل.
    final pending = _audioInit;
    if (pending != null) {
      final pendingGeneration = _audioInitGeneration;
      await pending;
      if (!mounted || _audio != null || _track == null) return;
      // لو الإصحاح/القارئ اتغير أثناء التحميل، نبدأ تحميل الحالة الجديدة.
      if (_audioGeneration != pendingGeneration) return _ensureAudio();
      return;
    }

    final generation = _audioGeneration;
    final task = _initializeAudio(t, generation);
    _audioInitGeneration = generation;
    _audioInit = task;
    try {
      await task;
    } finally {
      if (identical(_audioInit, task)) _audioInit = null;
    }
  }

  bool _audioRequestIsCurrent(Track track, int generation) =>
      mounted && generation == _audioGeneration && identical(_track, track);

  Future<void> _initializeAudio(Track t, int generation) async {
    // صوت واحد في التطبيق: الأجبية تقف لو الإنجيل بدأ.
    await AgpeyaPlayer.instance.stopForOther();
    if (!_audioRequestIsCurrent(t, generation)) return;

    final a = ReaderAudio();
    await _cancelSubs();
    if (!_audioRequestIsCurrent(t, generation)) return;

    _posSub = a.player.onPositionChanged.listen((d) {
      if (!_audioRequestIsCurrent(t, generation)) return;
      setState(() => _pos = d);
      _verseFromPosition();
    });
    _durSub = a.player.onDurationChanged.listen((d) {
      if (d.inMilliseconds > 0) _durPoll?.cancel();
      if (_audioRequestIsCurrent(t, generation) && d.inMilliseconds > 0) {
        setState(() => _dur = d);
      }
    });
    _stateSub = a.player.onPlayerStateChanged.listen((st) {
      if (_audioRequestIsCurrent(t, generation)) {
        setState(() => _playing = st == PlayerState.playing);
      }
    });
    // الإصحاح خلص: نكمّل على اللي بعده لوحده (ماركو ٢٢/١٢).
    _completeSub = a.player.onPlayerComplete.listen((_) {
      if (_audioRequestIsCurrent(t, generation)) _onChapterComplete();
    });

    try {
      await a.load(t.audio);
    } catch (_) {
      await _cancelSubs();
      await a.dispose();
      if (_audioRequestIsCurrent(t, generation)) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('مش قادر أشغّل التسجيل ده')));
      }
      return;
    }

    // ممكن الصفحة أو الإصحاح يتغير أثناء تحميل البث؛ ما نسيبش صوت قديم شغال.
    if (!_audioRequestIsCurrent(t, generation)) {
      await _cancelSubs();
      await a.stop();
      return;
    }
    _audio = a;
    final d = await a.player.getDuration();
    if (!_audioRequestIsCurrent(t, generation)) {
      if (identical(_audio, a)) _audio = null;
      await a.stop();
      return;
    }
    if (d != null && d.inMilliseconds > 0) setState(() => _dur = d);
    _pollDuration();
  }

  Future<void> _cancelSubs() async {
    await _posSub?.cancel();
    await _durSub?.cancel();
    await _stateSub?.cancel();
    await _completeSub?.cancel();
    _posSub = null;
    _durSub = null;
    _stateSub = null;
    _completeSub = null;
  }

  /// الإصحاح خلص لآخره: ندخل على اللي بعده بنفس القارئ ونكمّل تشغيل.
  /// لو اللي بعده مش متسجل بالصوت المختار، [ _trackFor ] بيجيب أول صوت
  /// متاح لنفس الإصحاح والشريط بيقول «الصوت ده مش متاح للإصحاح ده».
  /// ولو مفيش تسجيل خالص: النص بيكمل والصوت بيقف بهدوء (مفيش تعليق).
  Future<void> _onChapterComplete() async {
    if (!mounted || _advancing) return;
    final book = Bible.books[_book];
    final next = _chapter + 1;
    if (next > book.chapterCount) {
      // آخر إصحاح في السفر: مفيش حاجة بعدها، بنقف عادي.
      setState(() => _playing = false);
      return;
    }
    _advancing = true;
    try {
      final nt = nextTrackFor(_book, _chapter, _effective ?? '');
      _go(next);
      if (nt == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('الإصحاح اللي بعده مش متسجل — كمّل قراءة')));
        }
        return;
      }
      await _ensureAudio();
      if (!mounted) return;
      final a = _audio;
      if (a == null) return;
      await a.play();
      if (mounted) setState(() => _playing = true);
    } finally {
      _advancing = false;
    }
  }

  /// المدة الكلية: البث البعيد بيرجّع صفر في أول تحميل، فبنسأل كل ٢ ثانية
  /// لحد ما ترجع، وبعدها بنقفل المؤقت. (كانت بتفضل 00:00 طول التشغيل.)
  void _pollDuration() {
    _durPoll?.cancel();
    if (_dur.inMilliseconds > 0) return;
    var tries = 0;
    _durPoll = Timer.periodic(const Duration(seconds: 2), (t) async {
      final a = _audio;
      if (a == null || !mounted || _dur.inMilliseconds > 0 || ++tries > 20) {
        t.cancel();
        return;
      }
      try {
        final d = await a.player.getDuration();
        if (d != null && d.inMilliseconds > 0 && mounted) {
          setState(() => _dur = d);
          t.cancel();
        }
      } catch (_) {
        t.cancel();
      }
    });
  }

  /// زرار الاستماع = toggle في نفس الصفحة (مفيش انتقال لشاشة تانية).
  Future<void> _toggle() async {
    final t = _track;
    if (t == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('مفيش تسجيل للإصحاح ده')));
      return;
    }
    await _ensureAudio();
    final a = _audio;
    if (a == null) return;
    if (_playing) {
      await a.pause();
    } else {
      await a.play();
    }
  }

  /// يشغّل الأصحاح ويقف على الآية المطلوبة (بعد ما توقيتات الآيات تبقى
  /// معروفة — التقدير محتاج مدة التسجيل).
  Future<void> _playFromVerse(int v) async {
    await _toggle();
    for (var i = 0; i < 60; i++) {
      if (!mounted) return;
      final starts = _startsFor(_track);
      if (starts != null && v >= 1 && v <= starts.length) {
        final a = _audio;
        if (a != null) {
          final target = Duration(milliseconds: starts[v - 1]);
          await a.seek(target);
          if (!mounted) return;
          setState(() => _pos = target);
          _verseFromPosition();
        }
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
  }

  Future<void> _seekTo(double fraction) async {
    final a = _audio;
    if (a == null || _effMs == 0) return;
    final target = Duration(
        milliseconds: (fraction * _effMs)
            .round()
            .clamp(0, _effMs));
    await a.seek(target);
    if (!mounted || !identical(_audio, a)) return;
    setState(() => _pos = target);
    _verseFromPosition();
  }

  void _go(int chapter) {
    if (chapter < 1 || chapter > Bible.books[_book].chapters.length) return;
    _audioGeneration++;
    _durPoll?.cancel();
    _audio?.stop();
    _audio = null;
    setState(() {
      _chapter = chapter;
      _selVerse = null;
      _pos = Duration.zero;
      _dur = Duration.zero;
      _playing = false;
      _activeVerse = -1;
      _estStarts = null;
      _estKey = -1;
      _track = _trackFor(_book, chapter);
      _wt = null;
    });
    _loadTimings();
    _refreshOffline();
    AppState.savePosition(Bible.books[_book].name, chapter);
    // التنقل جوه القارئ بيسجّل قراءة زي الفتح بالظبط.
    _markRead();
  }

  static String _mmss(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  /// ستايل نص الآيات من AppState — بيتقرا كل مرة الشاشة بتبني فيها.
  TextStyle get _verseStyle => TextStyle(
        fontFamily: AppState.verseFontFamily,
        fontSize: (kNxFontBase * AppState.fontScale.value).clamp(13.0, 34.0),
        fontWeight: AppState.verseWeight,
        height: 1.95,
        color: AppState.verseColor.value == null
            ? V3.ink
            : Color(AppState.verseColor.value!),
      );

  @override
  Widget build(BuildContext context) {
    // أي تغيير في حجم/عائلة/وزن الخط أو التشكيل بيعيد بناء النص فورًا.
    return ListenableBuilder(
      listenable: Listenable.merge([
        AppState.fontScale,
        AppState.fontFamily,
        AppState.fontWeightStep,
        AppState.verseWeightValue,
        AppState.tashkeel,
        AppState.focusMode,
        AppState.paraMode,
        AppState.displayMode,
        AppState.bgId,
        AppState.bgDim,
        AppState.bgTint,
        // لون التظليل ووضعه بيتغيّروا من الشيت، والقارئ لازم يرسم فورًا.
        AppState.syncColor,
        AppState.syncHighlight,
      ]),
      builder: (context, _) => _buildReader(context),
    );
  }

  Widget _buildReader(BuildContext context) {
    final book = Bible.books[_book];
    final marked = AppState.bookmarks.contains(_ref);
    final verses = AppState.tashkeel.value
        ? _verses
        : [for (final v in _verses) AppState.stripTashkeel(v)];
    final durMs = _effMs;
    final mode = AppState.displayMode.value;
    final paraOn = mode == 2;
    if (paraOn && _paraCtl == null) {
      _paraCtl = PageController(initialPage: _paraPage);
    }
    final dlUrl = _dlUrl;
    return ValueListenableBuilder<double?>(
      valueListenable: OfflineStore.progressOf(dlUrl),
      builder: (context, dlProg, _) => _reader(verses, book, marked, durMs,
          paraOn: paraOn, dlUrl: dlUrl, dlProg: dlProg),
    );
  }

  bool get _bgActive => AppState.bgById(AppState.bgId.value).id != AppState.defaultBg;

  /// الخلفية + طبقة التغميق اللي اختارها المستخدم (بدون/خفيف/متوسط/قوي،
  /// أسود أو كحلي). الخلفيات الفاتحة مش بتتغمّق زي الشاشة القديمة.
  Widget _bgLayer() =>
      V3Backdrop(bg: AppState.bgById(AppState.bgId.value));

  /// آية واحدة لقدام/لورا من المشغل (ماركو ١٨/١٢): بتنقل التظليل وبتنقل
  /// الصوت لبداية الآية كمان (بتوقيت الآيات الحقيقي أو التقدير لو مفيش تسجيل).
  /// هل التنقل بين الآيات تقريبي؟ (مفيش توقيتات مسجّلة للصوت ده)
  bool get _navApprox {
    final t = _track;
    if (t == null) return false;
    final key = t.syncKey;
    final real = key == null ? null : AppState.timings[key];
    return real == null || real.isEmpty || real.any((v) => v < 0);
  }

  bool _approxHinted = false;

  /// رسالة الشاشة القديمة اللي اتشالت: التنقل تقريبي لما مفيش توقيتات.
  void _hintApprox() {
    if (!_navApprox || _approxHinted || !mounted) return;
    _approxHinted = true;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
      content: Text('التنقل تقريبي في الإصحاح ده — مفيش توقيتات مسجّلة'),
      duration: Duration(seconds: 3),
    ));
  }

  /// ضغط مطوّل على آية: تتحدد وتفتح شريط الأدوات، **و**تتحرك الشاشة
  /// عشان الآية تفضل ظاهرة كاملة فوق الشريط (ماركو ١٩/١٢ — كانت بتختفي تحته).
  void _selectVerseLong(int v) {
    setState(() => _selVerse = v);
    final k = _verseKeysAll[v] ?? _verseKeys[v];
    final c = k?.currentContext;
    if (c != null) {
      Scrollable.ensureVisible(c,
          duration: Duration.zero,
          alignment: 0.12);
    }
  }

  /// تنقّل بالإصحاح من المشغّل: لو كان بيشغّل، بيكمّل تشغيل في الإصحاح الجديد.
  Future<void> _chapterStep(int d) async {
    final wasPlaying = _playing;
    _go(_chapter + d);
    if (!wasPlaying || !mounted) return;
    await _ensureAudio();
    if (!mounted) return;
    final a = _audio;
    if (a == null) return;
    await a.play();
    if (mounted) setState(() => _playing = true);
  }

  Future<void> _stepVerse(int d) async {
    final n = _verses.length;
    if (n == 0) return;
    final cur = _activeVerse < 0 ? 0 : _activeVerse;
    await _goToVerse((cur + d).clamp(0, n - 1));
  }

  /// تنقّل لآية بعينها (فهرس من ٠): تتظلّل، والصفحة تروح عليها، ولو الصوت
  /// موجود بيقفز لتوقيتها. بيستخدمها سهم التنقّل ودوسة رقم الآية في الشريط.
  Future<void> _goToVerse(int t) async {
    _hintApprox();
    final n = _verses.length;
    if (n == 0) return;
    t = t.clamp(0, n - 1);
    // قفل قصير: التتبّع التلقائي مايلغيش التنقّل اليدوي في نفس اللحظة.
    _manualVerseUntil = DateTime.now().add(const Duration(milliseconds: 900));
    setState(() => _activeVerse = t);
    // المدة على البث البعيد بتوصل متأخرة. لو لسه صفر بنسأل المشغّل نفسه بدل
    // ما الزرار يبقى ميّت (باج ماركو ٢٢/١٢: التنقّل شغال في الدرامي بس،
    // لأن الدرامي وحده عنده توقيتات حقيقية في assets/timings.json).
    if (_effMs == 0) {
      final a0 = _audio;
      if (a0 != null) {
        try {
          final d0 = await a0.player.getDuration();
          if (d0 != null && d0.inMilliseconds > 0 && mounted) {
            setState(() => _dur = d0);
          }
        } catch (_) {}
      }
    }
    final starts = _startsFor(_track);
    final durMs = _effMs;
    if (_audio != null && durMs > 0 && starts != null && t < starts.length) {
      final ms = starts[t].clamp(0, durMs);
      await _audio!.seek(Duration(milliseconds: ms));
      if (!mounted) return;
      setState(() => _pos = Duration(milliseconds: ms));
    }
    final k = _verseKeysAll[t + 1] ?? _verseKeysAll[t];
    final c = k?.currentContext;
    if (c != null) {
      Scrollable.ensureVisible(c,
          duration: Duration.zero,
          alignment: 0.5);
    }
  }

  Widget _reader(List<String> verses, Book book, bool marked, int durMs,
      {required bool paraOn, required String dlUrl, required double? dlProg}) {
    return V3Reader(
      book: book.name,
      onPickBook: (i) => Navigator.of(context).pushReplacement(
          v3Route<void>(context, V3ReaderPage(bookIndex: i, chapter: 1))),
      chapter: _chapter,
      chapters: book.chapterCount,
      verses: verses,
      verseStyle: _verseStyle,
      playing: _playing,
      nowPos: _mmss(_pos),
      // المدة الكلية على البث البعيد بتوصل متأخرة: لحد ما تيجي بنعرض
      // الوقت اللي فات بس، مش «00:00» ولا «--:--» (ماركو ٢٠/١٢).
      totalPos: durMs > 0 ? _mmss(Duration(milliseconds: durMs)) : '',
      progress: durMs == 0 ? 0.0 : (_pos.inMilliseconds / durMs).clamp(0.0, 1.0),
      activeVerse: _activeVerse,
      activeWord: _activeWord,
      verseProgress: _verseProgress,
      onSeek: _seekTo,
      bookmarked: marked,
      onBack: () => Navigator.maybePop(context),
      onChapter: _go,
      onBookmark: () {
        if (AppState.isBookmarked(_ref)) {
          Navigator.of(context).push(v3Route(context, const V3BookmarksPage()));
          return;
        }
        setState(() => AppState.toggleBookmark(_ref));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('اتحفظت في العلامات'),
            duration: Duration(seconds: 2)));
      },
      onListen: _toggle,
      voices: _voicesFor(_book, _chapter),
      voiceFallback: _voiceFallback,
      voice: _effective,
      onVoice: _pickVoice,
      // التفسير بقى بواجهة v3 جوه شيت، مش الشاشة القديمة.
      onCommentary: () => showV3CommentarySheet(context, bookIndex: _book, chapter: _chapter),
      // شيت الخط الجديد (حجم/عائلة/وزن/تشكيل) — بيغيّر النص وانت لسه فاتحه.
      // «الخط» فوق بيفتح نفس شيت الخيارات (حجم/وزن/خط/لون نص + أدوات
      // الأصحاح) عشان مفيش حاجة تبقى غير قابلة للوصول بعد ما زرار
      // «خيارات» اتشال من صف المشغل (ماركو ٢١/١٢).
      onFont: () => showV3OptionsSheet(context,
          bookIndex: _book, chapter: _chapter, verses: _verses),
      onSize: () => showV3SizeSheet(context),
      onAmbient: () => showV3AmbientSheet(context),
      onBackground: () => showV3BackgroundSheet(context),
      transparentBg: _bgActive,
      backdrop: _bgActive ? _bgLayer() : null,
      // اختيار آية بالضغط + شريط أدوات صغير (تلوين/تفسير/نسخ).
      selectedVerse: _selVerse,
      allVersesActive: _wholePsalmActive,
      verseKeys: _verseKeysAll,
      controller: _readerScroll,
      // الشريط (تلوين/تفسير/نسخ/مشاركة) مش بيظهر غير بالضغط المطوّل (ماركو ١٩/١٢).
      onVerseTap: (v) => setState(() => _selVerse = null),
      onPickVerse: (v) => _goToVerse(v - 1),
      // شريط الآية بيطلع بالضغط الطويل بس، وأي ضغطة بره بتقفله (ماركو ١٨/١٢).
      onVerseLongPress: _selectVerseLong,
      onClearVerse: () {
        if (_selVerse != null) setState(() => _selVerse = null);
      },
      highlights: _highlightMap,
      onHighlight: _pickHighlight,
      onCommentaryVerse: () =>
          showV3CommentarySheet(context, bookIndex: _book, chapter: _chapter, verse: _selVerse),
      onCopy: _copyVerse,
      onShare: () {
        final v = _selVerse;
        if (v == null) return;
        showV3VerseShareSheet(context,
            bookIndex: _book, chapter: _chapter, verse: v);
      },
      navActive: 1,
      onNav: (i) => V3NavRoute.open(context, i),
      // طريقة العرض من الإعدادات: نص كامل / تركيز / فقرة.
      mode: AppState.displayMode.value,
      paraStart: _paraManual,
      focus: AppState.focusMode.value,
      para: paraOn,
      paraCtl: _paraCtl,
      paraPage: _paraPage,
      onParaPage: (p) => setState(() {
        _paraPage = p;
        _paraManual = p;
      }),
      // تنزيل الأصحاح للاستماع أوفلاين (الصوت المستضاف بس).
      downloadProgress: dlUrl.isEmpty ? null : dlProg,
      offline: _offline == true,
      onDownload: dlUrl.isEmpty ? null : _toggleDownload,
      // صف التنقل في المشغل (ماركو ١٨/١٢): إصحاح/آية حوالين زرار التشغيل.
      hasPrevChapter: _chapter > 1,
      hasNextChapter: _chapter < book.chapterCount,
      // زرار الإصحاح في المشغّل: ينقل ويكمّل تشغيل لو كان شغّال (زي أي مشغّل)،
      // بدل ما يقف ويبان كإنه مش شغال (باج ماركو ٢٢/١٢).
      onPrevChapter: _chapter > 1 ? () => _chapterStep(-1) : null,
      onNextChapter:
          _chapter < book.chapterCount ? () => _chapterStep(1) : null,
      onPrevVerse: () => _stepVerse(-1),
      onNextVerse: () => _stepVerse(1),
      playerCollapsed: _playerCollapsed,
      onPlayerCollapsed: (c) => setState(() => _playerCollapsed = c),
      // مؤقت: نفس شيت الخط لحد ما لوحة «خيارات» (حجم/وزن/لون/خلفية) تخلص.
      onOptions: () => showV3OptionsSheet(context,
          bookIndex: _book, chapter: _chapter, verses: _verses),
      onSpeed: _cycleSpeed,
      onSleep: _cycleSleep,
      speedLabel: _speedLabel,
    );
  }
}
