import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

class Book {
  final String name;
  final String english;
  final bool ot;
  final bool deutero;
  final List<List<String>> chapters;

  Book(this.name, this.english, this.ot, this.chapters, {this.deutero = false});

  int get chapterCount => chapters.length;
}

class SearchHit {
  final int book;
  final int chapter;
  final int verse;
  final String text;

  SearchHit(this.book, this.chapter, this.verse, this.text);
}

const String _diacritics = 'ًٌٍَُِّْٰٟ';
final RegExp _diacriticRe = RegExp('[$_diacritics]');

String normalizeArabic(String s) {
  var out = s.replaceAll(_diacriticRe, '');
  out = out.replaceAll('أ', 'ا').replaceAll('إ', 'ا').replaceAll('آ', 'ا').replaceAll('ٱ', 'ا');
  out = out.replaceAll('ى', 'ي').replaceAll('ة', 'ه');
  out = out.replaceAll(RegExp(r'[«»\[\](){}.,:;،؛؟!?"]'), ' ');
  return out.replaceAll(RegExp(r'\s+'), ' ').trim();
}


/// يقرأ ملف محتوى محلي، مضغوط gzip أو عادي.
/// الضغط بيقلل حجم النسخة وما بيغيّرش النص اللي بيتعرض.
Future<String> _loadContentAsset(String path) async {
  try {
    final data = await rootBundle.load('$path.gz');
    return utf8.decode(gzip.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes)));
  } catch (_) {
    return rootBundle.loadString(path);
  }
}

/// الترجمتان: فان دايك (الافتراضي، وكل النصوص القديمة مبنية عليه) وكتاب الحياة
/// (نص صوت الدرامي والعربية الجديدة). نفس أرقام الأسفار والإصحاحات.
const String kTransVd = 'vd';
const String kTransOnav = 'onav';

class Bible {
  /// الأسفار المعروضة حاليًا (بتتغيّر مع الترجمة المختارة).
  static List<Book> books = const [];
  static List<Book> booksEn = const [];
  static bool loaded = false;

  /// الترجمة المعروضة دلوقتي: kTransVd أو kTransOnav.
  static String translation = kTransVd;

  static List<Book> _vdBooks = const [];
  static List<Book> _onavBooks = const [];

  static bool get hasOnav => _onavBooks.isNotEmpty;

  /// تغيير الترجمة المعروضة. كتاب الحياة ٦٦ سفر بس، فبنكمّل السبع أسفار
  /// القانونية من فان دايك عشان أرقام الأسفار ما تتغيّرش.
  static void setTranslation(String t) {
    translation = t == kTransOnav && _onavBooks.isNotEmpty ? kTransOnav : kTransVd;
    books = translation == kTransOnav ? _onavBooks : _vdBooks;
  }

  /// عدد إصحاحات سفر في الترجمة الحالية (مزمور ١٥١ موجود في فان دايك بس).
  static int chapterCount(int bookIndex) {
    if (bookIndex < 0 || bookIndex >= books.length) return 0;
    return books[bookIndex].chapters.length;
  }

  /// يتحقق إن تقسيمة الأسفار القانونية الأصلية (٦٦) والقانونية الثانية (٧)
  /// ما اتغيّرتش — أرقام الأسفار المحفوظة عند المستخدم مبنية على الترتيب ده.
  static void validateBookCounts(int bibleCount, int deuteroCount) {
    if (bibleCount != 66 || deuteroCount != 7) {
      throw StateError(
        'Invalid local Bible pack: expected 66 + 7 books, got $bibleCount + $deuteroCount.',
      );
    }
  }

  /// الأسفار الأصلية وبعدها القانونية الثانية، من غير ما يتغيّر أي ترتيب.
  static List<Book> composeCanonicalBooks(
    List<Book> mainBooks,
    List<Book> deuteroBooks,
  ) {
    validateBookCounts(mainBooks.length, deuteroBooks.length);
    return [...mainBooks, ...deuteroBooks];
  }

  /// الإصحاح بالإنجليزي لسفر/إصحاح معيّن، أو null لو مش متاح (الأسفار القانونية الثانية).
  static List<String>? englishChapter(int bookIndex, int chapter) {
    if (bookIndex < 0 || bookIndex >= booksEn.length) return null;
    final chs = booksEn[bookIndex].chapters;
    if (chapter < 1 || chapter > chs.length) return null;
    return chs[chapter - 1];
  }

  /// Validate saved numeric references without reindexing the corpus.
  static bool validReference(int book, int chapter, [int? verse]) {
    if (book < 0 || book >= books.length || chapter < 1 || chapter > books[book].chapters.length) return false;
    return verse == null || (verse > 0 && verse <= books[book].chapters[chapter - 1].length);
  }

  static Future<void> load() async {
    if (loaded) return;
    final raw = await _loadContentAsset('assets/bible.json');
    final map = json.decode(raw) as Map<String, dynamic>;
    Book mk(dynamic b) {
      final m = b as Map<String, dynamic>;
      final chs = (m['c'] as List).map((c) => (c as List).cast<String>()).toList();
      return Book(m['n'] as String, (m['e'] as String?) ?? '', (m['t'] as int) == 1, chs,
          deutero: m['d'] == 1);
    }

    books = (map['books'] as List).map(mk).toList();
    // الأسفار القانونية الثانية تُضاف في آخر القائمة كي لا تتغير أرقام الأسفار المحفوظة.
    final dRaw = await _loadContentAsset('assets/deutero.json');
    final deutero = ((json.decode(dRaw) as Map<String, dynamic>)['books'] as List).map(mk).toList();
    books.addAll(deutero);
    _vdBooks = books;
    // كتاب الحياة (Biblica Open New Arabic Version): نص صوت الدرامي والعربية
    // الجديدة. اختياري — لو الملف مش موجود التطبيق يكمل بفان دايك بس.
    try {
      final onavRaw = await _loadContentAsset('assets/bible_onav.json');
      final onav = (json.decode(onavRaw) as Map<String, dynamic>)['books'] as List;
      _onavBooks = [...onav.map(mk), ...deutero];
    } catch (_) {
      _onavBooks = const [];
    }
    translation = kTransVd;
    books = _vdBooks;
    loaded = true;
    // الكتاب المقدس بالإنجليزية (KJV، ملك عام) - ملف محلي اختياري.
    try {
      final enRaw = await _loadContentAsset('assets/local_content/bible_en.json');
      booksEn = ((json.decode(enRaw) as Map<String, dynamic>)['books'] as List).map(mk).toList();
    } catch (_) {
      booksEn = const [];
    }
  }

  static int indexOfBook(String name) => books.indexWhere((b) => b.name == name);

  /// أسماء بديلة للأسفار زي ما بتيجي في القطمارس والقراءات («اعمال» بدل
  /// «أعمال الرسل»، «عب» بدل «عبرانيين»…). المفتاح والمقصود بعد التطبيع.
  static const Map<String, String> _bookAliases = {
    'اعمال': 'اعمالالرسل',
    'اع': 'اعمالالرسل',
    'مزمور': 'مزامير',
    'مز': 'مزامير',
    'عب': 'عبرانيين',
    'روما': 'روميه',
    'رؤ': 'رؤيايوحنا',
    'رؤيا': 'رؤيايوحنا',
    'نشيد': 'نشيدالانشاد',
    'جا': 'الجامعه',
  };

  static const Map<String, String> _arDigits = {
    '٠': '0', '١': '1', '٢': '2', '٣': '3', '٤': '4',
    '٥': '5', '٦': '6', '٧': '7', '٨': '8', '٩': '9',
    '۰': '0', '۱': '1', '۲': '2', '۳': '3', '۴': '4',
    '۵': '5', '۶': '6', '۷': '7', '۸': '8', '۹': '9',
  };

  /// مفتاح مقارنة لاسم سفر: من غير حركات ولا همزات ولا «ال» ولا مسافات.
  static String refKey(String s) {
    var out = normalizeArabic(s).replaceAll(' ', '');
    if (out.startsWith('ال')) out = out.substring(2);
    return out;
  }

  static final List<String> _bookKeys = [for (final b in books) refKey(b.name)];

  /// فهرس السفر من اسم مكتوب في مرجع — مطابقة متسامحة (تطبيع + أسماء بديلة
  /// + بادئة/احتواء). بترجع -1 لو مفيش تطابق.
  static int bookIndexForRef(String raw) {
    var k = refKey(raw);
    if (k.isEmpty) return -1;
    k = _bookAliases[k] ?? k;
    for (var i = 0; i < _bookKeys.length; i++) {
      if (_bookKeys[i] == k) return i;
    }
    var hits = <int>[
      for (var i = 0; i < _bookKeys.length; i++)
        if (_bookKeys[i].startsWith(k) || k.startsWith(_bookKeys[i])) i
    ];
    if (hits.length == 1) return hits.first;
    hits = [
      for (var i = 0; i < _bookKeys.length; i++)
        if (_bookKeys[i].contains(k)) i
    ];
    if (hits.length == 1) return hits.first;
    return -1;
  }

  /// مرجع قطمارس → (فهرس السفر، الإصحاح، الآية).
  ///
  /// بيتعامل مع: الأرقام العربية-الهندية («٧١٤»)، الهمزات والتاء المربوطة،
  /// «ال» التعريف، الأسماء البديلة، والمراجع المكتوبة من غير نقطتين
  /// («مزامير ٧١٤» = مزامير ٧١: ٤، «اعمال ٢٨٩» = أعمال ٢٨: ٩).
  static (int, int, int)? parseRef(String ref) {
    var r = ref;
    for (final e in _arDigits.entries) {
      r = r.replaceAll(e.key, e.value);
    }
    final m = RegExp(r'^\s*(.+?)\s+(\d+)\s*(?::\s*(\d+))?').firstMatch(r);
    if (m == null) return null;
    final bi = bookIndexForRef(m.group(1)!);
    if (bi < 0) return null;
    final n = int.parse(m.group(2)!);
    final vRaw = m.group(3);
    final chapters = books[bi].chapters;
    int ch;
    int vs;
    if (vRaw != null) {
      ch = n;
      vs = int.parse(vRaw);
    } else if (n >= 1 && n <= chapters.length) {
      ch = n;
      vs = 1;
    } else {
      // رقم واحد من غير نقطتين: خانة الآية هي الأخيرة.
      ch = n ~/ 10;
      vs = n % 10;
    }
    if (ch < 1 || ch > chapters.length) return null;
    if (vs < 1 || vs > chapters[ch - 1].length) vs = 1;
    return (bi, ch, vs);
  }

  /// بحث مع فلتر جوّه المحرك: الفلتر بيتطبق **قبل** سقف [limit]، والعدد
  /// بيرجع على كل النتايج المطابقة مش على أول [limit] بس (ماركو ١٩/١٢).
  static ({List<SearchHit> hits, int total}) searchPage(
    String query, {
    int limit = 300,
    bool Function(SearchHit)? where,
  }) {
    final q = normalizeArabic(query);
    if (q.isEmpty) return (hits: const <SearchHit>[], total: 0);
    final hits = <SearchHit>[];
    var total = 0;
    for (var b = 0; b < books.length; b++) {
      final book = books[b];
      for (var c = 0; c < book.chapters.length; c++) {
        final verses = book.chapters[c];
        for (var v = 0; v < verses.length; v++) {
          if (!normalizeArabic(verses[v]).contains(q)) continue;
          final h = SearchHit(b, c + 1, v + 1, verses[v]);
          if (where != null && !where(h)) continue;
          total++;
          if (hits.length < limit) hits.add(h);
        }
      }
    }
    return (hits: hits, total: total);
  }

  static List<SearchHit> search(String query, {int limit = 300}) =>
      searchPage(query, limit: limit).hits;
}
