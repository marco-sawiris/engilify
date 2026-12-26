import 'bible.dart';
import 'hosted_audio.dart';

/// ONAV: Biblica Open New Arabic Version (CC BY-SA 4.0). صوت بس، بيتبث من موقع ebible.org الرسمي، مفيش استضافة عندنا.
const String kReaderOnav = 'العربية الجديدة';
// ONAV بث فقط: ممنوع تحميله أوفلاين (قرار مارك). أي تصميم تحميلات لازم يستثني القارئ ده.
const bool kOnavOfflineAllowed = false;
const String kOnavBase = 'https://ebible.org/arbnav/mp3/';
const String kOnavAttribution =
    'الترجمة العربية الجديدة المفتوحة (Biblica® Open New Arabic Version) © 1988, 1997, 2012 Biblica, Inc. '
    'مرخصة بموجب CC BY-SA 4.0 (creativecommons.org/licenses/by-sa/4.0). الصوت بيتبث من ebible.org/arbnav ولا نستضيفه. '
    'ترجمة مختلفة عن نص فان دايك المعروض في التطبيق.';

/// كودات ONAV بترتيب أسفار التطبيق (٦٦ سفر)، وعدد إصحاحات كل سفر زي ما في موقع ONAV.
const List<(String, int)> _onavBooks = [
  ('GEN', 50), ('EXO', 40), ('LEV', 27), ('NUM', 36), ('DEU', 34), ('JOS', 24), ('JDG', 21), ('RUT', 4),
  ('1SA', 31), ('2SA', 24), ('1KI', 22), ('2KI', 25), ('1CH', 29), ('2CH', 36), ('EZR', 10), ('NEH', 13),
  ('EST', 10), ('JOB', 42), ('PSA', 150), ('PRO', 31), ('ECC', 12), ('SNG', 8), ('ISA', 66), ('JER', 52),
  ('LAM', 5), ('EZK', 48), ('DAN', 12), ('HOS', 14), ('JOL', 3), ('AMO', 9), ('OBA', 1), ('JON', 4),
  ('MIC', 7), ('NAM', 3), ('HAB', 3), ('ZEP', 3), ('HAG', 2), ('ZEC', 14), ('MAL', 4), ('MAT', 28),
  ('MRK', 16), ('LUK', 24), ('JHN', 21), ('ACT', 28), ('ROM', 16), ('1CO', 16), ('2CO', 13), ('GAL', 6),
  ('EPH', 6), ('PHP', 4), ('COL', 4), ('1TH', 5), ('2TH', 3), ('1TI', 6), ('2TI', 4), ('TIT', 3),
  ('PHM', 1), ('HEB', 13), ('JAS', 5), ('1PE', 5), ('2PE', 3), ('1JN', 5), ('2JN', 1), ('3JN', 1),
  ('JUD', 1), ('REV', 22),
];

/// رابط ملف ONAV لإصحاح (فهرس السفر ٠-٦٥).
String onavUrl(int bookIndex, int chapter) =>
    '$kOnavBase${_onavBooks[bookIndex].$1}_${chapter.toString().padLeft(3, '0')}.mp3';

List<Track> onavTracks() {
  // أسماء الأسفار بتتحمل من نص الكتاب، فهنا بنحط الاسم بعد التحميل عبر onavBookNames.
  return [
    for (var b = 0; b < _onavBooks.length; b++)
      for (var c = 1; c <= _onavBooks[b].$2; c++)
        Track(
          id: 'onav-$b-$c',
          title: 'ONAV $b:$c',
          subtitle: kReaderOnav,
          audio: onavUrl(b, c),
          bookIndex: b,
          chapter: c,
          fallbacks: audioFallbacks(b, c),
        ),
  ];
}

bool trackIsBook(Track t, int bookIndex, String bookName) =>
    t.bookIndex != null ? t.bookIndex == bookIndex : t.bookName == bookName;

/// تراك الإصحاح اللي بعده لنفس القارئ، أو null لو مش متسجل (آخر إصحاح متاح).
/// بيستخدم نفس منطق اختيار التراك في شاشة القراءة.
Track? nextChapterTrack(int bookIndex, int chapter, String reader) {
  if (bookIndex < 0 || bookIndex >= Bible.books.length) return null;
  final name = Bible.books[bookIndex].name;
  for (final x in tracks) {
    if (trackIsBook(x, bookIndex, name) && x.chapter == chapter + 1 && x.subtitle == reader) return x;
  }
  return null;
}

/// الإصحاح اللي بعده: نفس القارئ الأول، وإلا أول قارئ متاح لنفس الإصحاح،
/// وإلا null (آخر إصحاح في السفر أو مفيش تسجيل خالص).
Track? nextTrackFor(int bookIndex, int chapter, String voice) =>
    nextChapterTrack(bookIndex, chapter, voice) ??
    anyChapterTrack(bookIndex, chapter + 1);

/// أول تراك متاح للإصحاح ده بأي قارئ — بيستخدم لما الصوت المختار
/// مش متسجل للإصحاح اللي بعده، عشان التشغيل مايقفش على الفاضي.
Track? anyChapterTrack(int bookIndex, int chapter) {
  if (bookIndex < 0 || bookIndex >= Bible.books.length) return null;
  final name = Bible.books[bookIndex].name;
  for (final x in tracks) {
    if (trackIsBook(x, bookIndex, name) && x.chapter == chapter) return x;
  }
  return null;
}

class Track {
  final String id;
  final String title;
  final String subtitle;
  final String audio;
  final String? image;
  final String? bookName;
  final int? chapter;
  final String? syncKey;
  final int? bookIndex;

  /// بدائل بالترتيب (كوبتك فيديوز ثم سانت تكلا) لو البث الأساسي فشل.
  final List<String> fallbacks;

  const Track({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.audio,
    this.image,
    this.bookName,
    this.chapter,
    this.syncKey,
    this.bookIndex,
    this.fallbacks = const [],
  });
}

const String kReaderBarsoumName = 'برسوم ق. إسحق';
const String kReaderNosshyName = 'د. عادل نصحي';
const String kReaderDramaName = 'صوت درامي';
/// إنجيل مرقس باللحن — المعلم إبراهيم عياد (٢٤/١٢).
const String kReaderIbrahimMarkName = 'المعلم إبراهيم عياد';

/// ترتيب القراء في شريط الأصوات جوه الإصحاح (ماركو ٢٢/١٢: «عايزها كده»):
/// برسوم، عادل، الدرامي، الترجمة العربية الجديدة.
const List<String> kReaderOrder = [
  kReaderDramaName,
  kReaderBarsoumName,
  kReaderOnav,
  kReaderNosshyName,
  // القارئ الجديد آخر الترتيب لحد ما ماركو يقول مكانه (٢٤/١٢).
  kReaderIbrahimMarkName,
];

Iterable<int> _chapterRange(String spec) sync* {
  for (final part in spec.split(',')) {
    final ab = part.split('-');
    final a = int.parse(ab[0]);
    final b = ab.length > 1 ? int.parse(ab[1]) : a;
    for (var c = a; c <= b; c++) {
      yield c;
    }
  }
}

/// اسم السفر الإنجليزي جوه مفاتيح assets/timings.json (بالترتيب القانوني).
const List<String> _timingBases = ['genesis', 'exodus', 'leviticus', 'numbers', 'deuteronomy', 'joshua', 'judges', 'ruth', '1samuel', '2samuel', '1kings', '2kings', '1chronicles', '2chronicles', 'ezra', 'nehemiah', 'esther', 'job', 'psalms', 'proverbs', 'ecclesiastes', 'songofsolomon', 'isaiah', 'jeremiah', 'lamentations', 'ezekiel', 'daniel', 'hosea', 'joel', 'amos', 'obadiah', 'jonah', 'micah', 'nahum', 'habakkuk', 'zephaniah', 'haggai', 'zechariah', 'malachi', 'matthew', 'mark', 'luke', 'john', 'acts', 'romans', '1corinthians', '2corinthians', 'galatians', 'ephesians', 'philippians', 'colossians', '1thessalonians', '2thessalonians', '1timothy', '2timothy', 'titus', 'philemon', 'hebrews', 'james', '1peter', '2peter', '1john', '2john', '3john', 'jude', 'revelation'];

/// مفتاح التوقيت لإصحاح: `<قارئ>-<اسم السفر الإنجليزي><رقم>`، زي `nasshi-acts1`
/// أو `barsoum-psalms52`. صوت نصحي مخزّن بمفاتيح `nasshi` (مش `nosshy`).
String? _syncKeyFor(String prefix, int? bookIndex, int chapter) {
  if (bookIndex == null || bookIndex >= _timingBases.length) return null;
  final reader = prefix == 'nosshy' ? 'nasshi' : prefix;
  return '$reader-${_timingBases[bookIndex]}$chapter';
}

/// روابط بديلة لإصحاحات معيّنة على مشروع Pages منفصل، من غير ما نلمس بقية السفر.
/// المفتاح بنفس شكل معرّف التراك: `<القارئ>-<رمز السفر>-<الإصحاح>`.
const Map<String, String> _audioOverrides = {
  // مزامير ٧١ (نصحي): التسجيل الكامل ٢٢١ ثانية، مرفوع لوحده على engilify-fixes.
  'nosshy-PSA-71': 'https://engilify-fixes.pages.dev/PSA/PSA_071.opus',
};

/// تراكات الصوت المستضاف (Cloudflare Pages): بث أو تحميل أوفلاين.
/// تراكات الأناجيل الملحنة الأربعة (المعلم إبراهيم عياد) من copticvideos.org.
List<Track> _mol7anTracks() {
  final out = <Track>[];
  for (final b in kMol7anBooks) {
    final entries = b.chapters.entries.toList()
      ..sort((x, y) => x.key.compareTo(y.key));
    for (final e in entries) {
      out.add(Track(
        id: 'ibrahimmark-${b.code}-${e.key}',
        title: '${b.name} ${e.key}',
        subtitle: kReaderIbrahimMarkName,
        audio: mol7anUrl(b, e.value),
        bookIndex: b.bookIndex,
        bookName: b.name,
        chapter: e.key,
        fallbacks: audioFallbacks(b.bookIndex, e.key),
      ));
    }
  }
  return out;
}

List<Track> _hostedTracks(String reader, String prefix, List<HostedBook> books, Set<String> skip) {
  final out = <Track>[];
  for (final b in books) {
    for (final c in _chapterRange(b.chapters)) {
      final key = '${b.bookIndex ?? b.bookName}:$c';
      if (skip.contains('$reader|$key')) continue;
      final sub = b.sub.isEmpty ? '' : '${b.sub}/';
      out.add(Track(
        id: '$prefix-${b.id}-$c',
        title: '${b.bookName ?? b.id} $c',
        subtitle: reader,
        // whole: السفر كله في ملف واحد، فالرابط ثابت على 001 لكل إصحاح.
        // flat: الملفات في جذر المشروع مش في مجلد باسم السفر.
        audio: _audioOverrides['$prefix-${b.id}-$c'] ??
            '${b.base}$sub${b.flat ? '' : '${b.id}/'}${b.id}_${(b.whole ? 1 : c).toString().padLeft(3, '0')}.${b.ext}',
        bookIndex: b.bookIndex,
        bookName: b.bookName,
        chapter: c,
        // مزامنة الآيات: بنسجّل مفتاح التوقيت لكل إصحاح، والقارئ بيرجع للتقدير
        // لو المفتاح مش موجود في assets/timings.json (شوف _realStarts في reader_screen).
        syncKey: _syncKeyFor(prefix, b.bookIndex, c),
        fallbacks: audioFallbacks(b.bookIndex, c),
      ));
    }
  }
  return out;
}

// فصول ليها تراك محلي (مع مزامنة الآيات) بنسيبها كما هي بدل الرابط.
const Set<String> _localChapters = {
  '$kReaderBarsoumName|40:1',
  '$kReaderNosshyName|40:1',
  '$kReaderNosshyName|40:2',
};

final List<Track> tracks = [
  ...onavTracks(),
  ..._hostedTracks(kReaderNosshyName, 'nosshy', kHostedNosshy, _localChapters),
  ..._hostedTracks(kReaderBarsoumName, 'barsoum', kHostedBarsoum, _localChapters),
  ..._hostedTracks(kReaderDramaName, 'drama', kHostedDrama, _localChapters),
  // الأناجيل الأربعة الملحنة من copticvideos.org مباشرة (٢٦/١٢). نفس
  // معرّفات مرقس القديمة ('ibrahimmark-MRK-<n>') عشان التحميلات الأوفلاين
  // اللي عند المستخدمين تفضل شغالة، بس الرابط بقى من السيرفر بتاعهم.
  ..._mol7anTracks(),
  // مزامير المعلم إبراهيم عياد (٢٦/١٢) — نفس القارئ، سفر المزامير بس.
  ..._hostedTracks(kReaderIbrahimMarkName, 'ibrahimpsalms',
      kHostedIbrahimPsalms, _localChapters),
  Track(
    id: 'barsoum-mark1',
    title: 'إنجيل مرقس - الإصحاح الأول',
    subtitle: 'برسوم القمص إسحق',
    audio: 'audio/barsoum-mark1.ogg',
    image: 'assets/img/barsoum.jpg',
    bookName: 'مرقس',
    chapter: 1,
    syncKey: 'barsoum-mark1',
  ),
  Track(
    id: 'nasshi-mark1',
    title: 'إنجيل مرقس - الإصحاح الأول',
    subtitle: 'د. عادل نصحي',
    audio: 'audio/nasshi-mark1.ogg',
    image: 'assets/img/nasshi.jpg',
    bookName: 'مرقس',
    chapter: 1,
    syncKey: 'nasshi-mark1',
  ),
  Track(
    id: 'nasshi-mark2',
    title: 'إنجيل مرقس - الإصحاح الثاني',
    subtitle: 'د. عادل نصحي',
    audio: 'audio/nasshi-mark2.ogg',
    image: 'assets/img/nasshi.jpg',
    bookName: 'مرقس',
    chapter: 2,
  ),
  Track(
    id: 'agpeya-bakr-psalm1',
    title: 'مزمور باكر (مزمور ١)',
    subtitle: 'من صلاة باكر - الأجبية',
    audio: 'audio/agpeya-bakr-psalm1.ogg',
    bookName: 'المزامير',
    chapter: 1,
    syncKey: 'agpeya-bakr-psalm1',
  ),
  Track(
    id: 'agpeya-bakr-part1',
    title: 'من صلاة باكر',
    subtitle: 'الأجبية',
    audio: 'audio/agpeya-bakr-part1.ogg',
  ),
];
