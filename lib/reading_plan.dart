import 'bible.dart';
import 'book_abbr.dart';

const String _arDigits = '٠١٢٣٤٥٦٧٨٩';

/// يحوّل الأرقام لأرقام عربية-هندية.
String arNum(int n) => n.toString().split('').map((d) {
      final i = int.tryParse(d);
      return i == null ? d : _arDigits[i];
    }).join();

/// رقم واقف لوحده في الواجهة (شبكة إصحاحات، عدّاد، إحصائية): أرقام لاتينية.
/// أرقام الآيات جوه النص العربي بتفضل arNum زي ما هي.
String uiNum(int n) => '$n';

class ChapterRef {
  final int book;
  final int chapter;
  const ChapterRef(this.book, this.chapter);

  String get ref => '${bookLabel(Bible.books[book].name)} ${arNum(chapter)}';
}

class PlanDay {
  final int day;
  final List<ChapterRef> refs;
  const PlanDay(this.day, this.refs);

  /// "متى ١–٣، ٥" — يجمع الإصحاحات المتتالية في نفس السفر.
  String get label {
    final parts = <String>[];
    var i = 0;
    while (i < refs.length) {
      final book = refs[i].book;
      var j = i;
      while (j + 1 < refs.length && refs[j + 1].book == book && refs[j + 1].chapter == refs[j].chapter + 1) {
        j++;
      }
      final name = bookLabel(Bible.books[book].name);
      if (j == i) {
        parts.add('$name ${arNum(refs[i].chapter)}');
      } else {
        parts.add('$name ${arNum(refs[i].chapter)}–${arNum(refs[j].chapter)}');
      }
      i = j + 1;
    }
    return parts.join('، ');
  }
}

class ReadingPlan {
  final String id;
  final String title;
  final String subtitle;
  final List<PlanDay> days;
  const ReadingPlan({required this.id, required this.title, required this.subtitle, required this.days});

  int get total => days.length;
}

class Plans {
  static List<ReadingPlan> all = const [];
  static bool built = false;

  static void build() {
    if (built || Bible.books.length < 66) return;
    all = [_gospels(), _wholeBible()];
    built = true;
  }

  static ReadingPlan _gospels() {
    final days = <PlanDay>[];
    var day = 1;
    for (var b = 39; b <= 42; b++) {
      final count = Bible.books[b].chapters.length;
      for (var c = 1; c <= count; c++) {
        days.add(PlanDay(day++, [ChapterRef(b, c)]));
      }
    }
    return ReadingPlan(
      id: 'gospels',
      title: 'الإنجيل في ${arNum(days.length)} يوم',
      subtitle: 'إصحاح واحد كل يوم من الأناجيل الأربعة',
      days: days,
    );
  }

  static ReadingPlan _wholeBible() {
    final all = <ChapterRef>[];
    for (var b = 0; b < Bible.books.length; b++) {
      if (Bible.books[b].deutero) continue;
      for (var c = 1; c <= Bible.books[b].chapters.length; c++) {
        all.add(ChapterRef(b, c));
      }
    }
    const dayCount = 365;
    final per = all.length / dayCount;
    final days = <PlanDay>[];
    for (var d = 0; d < dayCount; d++) {
      final start = (d * per).round();
      final end = ((d + 1) * per).round();
      if (end <= start) continue;
      days.add(PlanDay(days.length + 1, all.sublist(start, end)));
    }
    return ReadingPlan(
      id: 'year',
      title: 'الكتاب المقدس في سنة',
      subtitle: '${arNum(days.length)} يوم، حوالي ٣ إصحاحات في اليوم',
      days: days,
    );
  }

  static ReadingPlan? byId(String id) {
    for (final p in all) {
      if (p.id == id) return p;
    }
    return null;
  }
}

/// يحوّل كل الأرقام اللاتينية جوه نص لأرقام عربية-هندية.
String arDigitsIn(String s) => s.replaceAllMapped(RegExp(r'[0-9]'), (m) => _arDigits[int.parse(m[0]!)]);
