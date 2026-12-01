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

  static Future<void> load() async {
    if (loaded) return;
    try {
      final raw = await rootBundle.loadString('assets/bible.json');
      final map = json.decode(raw) as Map<String, dynamic>;
      Book mk(dynamic b) {
        final m = b as Map<String, dynamic>;
        final chs = (m['c'] as List).map((c) => (c as List).cast<String>()).toList();
        return Book(m['n'] as String, (m['e'] as String?) ?? '', (m['t'] as int) == 1, chs,
            deutero: m['d'] == 1);
      }

      books = (map['books'] as List).map(mk).toList();
      // الأسفار القانونية الثانية تُضاف في آخر القائمة كي لا تتغير أرقام الأسفار المحفوظة.
      final dRaw = await rootBundle.loadString('assets/deutero.json');
      books.addAll(((json.decode(dRaw) as Map<String, dynamic>)['books'] as List).map(mk));
    } catch (_) {
      // النسخة الحالية لا تحتوي بعد على ملفي الكتاب الكامل. نعرض العينة الموجودة
      // بدل تعطيل الإقلاع، مع عدم الادعاء بأنها الكتاب المقدس الكامل.
      final sampleRaw = await rootBundle.loadString('assets/vd_text.json');
      final sample = json.decode(sampleRaw) as Map<String, dynamic>;
      final mark = (sample['mark1'] as List?)?.cast<String>() ?? const <String>[];
      final psalm = (sample['psalm1'] as List?)?.cast<String>() ?? const <String>[];
      books = [
        if (mark.isNotEmpty) Book('مرقس', 'Mark', false, [mark]),
        if (psalm.isNotEmpty) Book('المزامير', 'Psalms', true, [psalm]),
      ];
    }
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
