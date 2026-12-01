import 'dart:convert';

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

class Bible {
  static List<Book> books = const [];
  static bool loaded = false;

  /// Validates the canonical split used by the v0.9 local content pack.
  /// The first 66 book indexes and the following 7 indexes must not shift.
  static void validateBookCounts(int bibleCount, int deuteroCount) {
    if (bibleCount != 66 || deuteroCount != 7) {
      throw StateError(
        'Invalid local Bible pack: expected 66 + 7 books, got $bibleCount + $deuteroCount.',
      );
    }
  }

  static Future<void> load() async {
    if (loaded) return;
    late final Map<String, dynamic> map;
    try {
      final raw = await rootBundle.loadString('assets/bible.json');
      map = json.decode(raw) as Map<String, dynamic>;
    } catch (error) {
      throw StateError('Missing or invalid local asset assets/bible.json: $error');
    }
    Book mk(dynamic b) {
      final m = b as Map<String, dynamic>;
      final chs = (m['c'] as List).map((c) => (c as List).cast<String>()).toList();
      return Book(m['n'] as String, (m['e'] as String?) ?? '', (m['t'] as int) == 1, chs,
          deutero: m['d'] == 1);
    }

    final mainBooks = (map['books'] as List).map(mk).toList();
    // الأسفار القانونية الثانية تُضاف في آخر القائمة كي لا تتغير أرقام الأسفار المحفوظة.
    late final List<Book> deuteroBooks;
    try {
      final dRaw = await rootBundle.loadString('assets/deutero.json');
      final dMap = json.decode(dRaw) as Map<String, dynamic>;
      deuteroBooks = (dMap['books'] as List).map(mk).toList();
    } catch (error) {
      throw StateError('Missing or invalid local asset assets/deutero.json: $error');
    }

    validateBookCounts(mainBooks.length, deuteroBooks.length);
    if ([...mainBooks, ...deuteroBooks].any((book) =>
        book.chapters.isEmpty || book.chapters.any((chapter) => chapter.isEmpty))) {
      throw StateError('The local Bible pack contains an empty book or chapter.');
    }

    // Publish only after both files pass validation; never expose a partial book list.
    books = [...mainBooks, ...deuteroBooks];
    loaded = true;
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
