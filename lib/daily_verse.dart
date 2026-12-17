/// آية اليوم: قايمة واحدة يستخدمها الهوم الجديد والقديم، عشان مايبقاش فيه
/// رقم ثابت (كان الهوم الجديد بيعرض يوحنا ٨:١٢ ويفتح يوحنا ٨ دايمًا).
library;

const List<List<Object>> kDailyVerses = [
  ['يوحنا', 3, 16],
  ['المزامير', 23, 1],
  ['متى', 11, 28],
  ['فيلبي', 4, 13],
  ['رومية', 8, 28],
  ['إشعياء', 41, 10],
  ['الأمثال', 3, 5],
  ['يوحنا', 14, 27],
];

/// آية اليوم المحسوبة من التاريخ (نفس حساب الشاشة القديمة: يوم السنة % عدد الآيات).
({String book, int chapter, int verse}) dailyVerseRef([DateTime? now]) {
  final d = now ?? DateTime.now();
  final day = d.difference(DateTime(d.year)).inDays;
  final r = kDailyVerses[day % kDailyVerses.length];
  return (book: r[0] as String, chapter: r[1] as int, verse: r[2] as int);
}
