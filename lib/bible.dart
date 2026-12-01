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

class Bible {
  static List<Book> books = const [];
  static List<Book> booksEn = const [];
  static bool loaded = false;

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
    books.addAll(((json.decode(dRaw) as Map<String, dynamic>)['books'] as List).map(mk));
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

  static List<SearchHit> search(String query, {int limit = 300}) {
    final q = normalizeArabic(query);
    if (q.length < 2) return const [];
    final hits = <SearchHit>[];
    for (var b = 0; b < books.length; b++) {
      final book = books[b];
      for (var c = 0; c < book.chapters.length; c++) {
        final verses = book.chapters[c];
        for (var v = 0; v < verses.length; v++) {
          if (normalizeArabic(verses[v]).contains(q)) {
            hits.add(SearchHit(b, c + 1, v + 1, verses[v]));
            if (hits.length >= limit) return hits;
          }
        }
      }
    }
    return hits;
  }
}
