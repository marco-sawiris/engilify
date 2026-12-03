// حساب أعياد الكنيسة القبطية 2016-2030 — حساب مستقل داخل التطبيق.
// تحويل قبطي↔ميلادي بمعادلة JDN، والفصح بالـ computus الإسكندري (يولياني + 13 يوم).
// عيد الميلاد مثبت 7 يناير دائمًا (لا يتأثر بالسنة الكبيسة).

class FeastDay {
  final DateTime g; // التاريخ الميلادي
  final String name;
  const FeastDay(this.g, this.name);

  static const copticMonths = [
    'توت','بابة','هاتور','كيهك','طوبة','أمشير','برمهات','بشنس','بؤونة','أبيب','مسرى','النسيء'
  ];
  static const _copticMonthsFull = [
    'توت','بابة','هاتور','كيهك','طوبة','أمشير','برمهات','برمودة','بشنس','بؤونة','أبيب','مسرى','النسيء'
  ];
  static const weekdays = ['الاحد','الاثنين','الثلاثاء','الأربعاء','الخميس','الجمعة','السبت'];

  String get coptic {
    final c = gregToCoptic(g);
    return '${c.$1} ${_copticMonthsFull[c.$2 - 1]} ${c.$3}';
  }

  String get weekday => weekdays[g.weekday % 7]; // DateTime: Mon=1..Sun=7
}

int _copticToJdn(int cd, int cm, int cy) =>
    (cy - 1) * 365 + cy ~/ 4 + (cm - 1) * 30 + cd + 1825029;

DateTime _jdnToGreg(int j) {
  int l = j + 68569;
  final n = (4 * l) ~/ 146097;
  l -= (146097 * n + 3) ~/ 4;
  final i = (4000 * (l + 1)) ~/ 1461001;
  l -= (1461 * i) ~/ 4 - 31;
  final jj = (80 * l) ~/ 2447;
  final d = l - (2447 * jj) ~/ 80;
  l = jj ~/ 11;
  return DateTime.utc(100 * (n - 49) + i + l, jj + 2 - 12 * l, d);
}

int _gregToJdn(DateTime g) {
  final a = (14 - g.month) ~/ 12;
  final y = g.year + 4800 - a;
  final m = g.month + 12 * a - 3;
  return g.day + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - y ~/ 100 + y ~/ 400 - 32045;
}

DateTime copticToGreg(int cd, int cm, int cy) => _jdnToGreg(_copticToJdn(cd, cm, cy));

(int, int, int) gregToCoptic(DateTime g) {
  final j = _gregToJdn(g);
  final cy = (4 * (j - 1825029) + 1463) ~/ 1461;
  final cm = (j - _copticToJdn(1, 1, cy)) ~/ 30 + 1;
  final cd = j - _copticToJdn(1, cm, cy) + 1;
  return (cd, cm, cy);
}

/// الفصح الأرثوذكسي (الإسكندري) لسنة ميلادية — صالح 1900-2099.
DateTime orthodoxEaster(int y) {
  final a = y % 4, b = y % 7, c = y % 19;
  final d = (19 * c + 15) % 30;
  final e = (2 * a + 4 * b - d + 34) % 7;
  final jDay = ((d + e + 114) % 31) + 1;
  final jMon = (d + e + 114) ~/ 31;
  return DateTime.utc(y, jMon, jDay).add(const Duration(days: 13));
}

/// أعياد وصيامات سنة ميلادية [y]، مرتبة زمنيًا.
List<FeastDay> feastsOfYear(int y) {
  final easter = orthodoxEaster(y);
  final lent = easter.subtract(const Duration(days: 55));
  final jonah = lent.subtract(const Duration(days: 14));
  final c0 = y - 284, c1 = y - 283;
  final f = <FeastDay>[
    FeastDay(DateTime.utc(y, 1, 7), 'عيد الميلاد المجيد'),
    FeastDay(copticToGreg(6, 5, c0), 'عيد الختان'),
    FeastDay(copticToGreg(11, 5, c0), 'عيد الغطاس'),
    FeastDay(copticToGreg(13, 5, c0), 'عرس قانا الجليل'),
    FeastDay(copticToGreg(8, 6, c0), 'دخول السيد المسيح الهيكل'),
    FeastDay(jonah, 'بدء صوم يونان'),
    FeastDay(jonah.add(const Duration(days: 3)), 'فصح يونان'),
    FeastDay(lent, 'بدء الصوم الأربعيني المقدس'),
    FeastDay(copticToGreg(10, 7, c0), 'عيد ظهور الصليب المقدس'),
    FeastDay(copticToGreg(29, 7, c0), 'عيد البشارة المجيد'),
    FeastDay(easter.subtract(const Duration(days: 9)), 'ختام الصوم الأربعيني المقدس'),
    FeastDay(easter.subtract(const Duration(days: 8)), 'سبت لعازر'),
    FeastDay(easter.subtract(const Duration(days: 7)), 'أحد الشعانين'),
    FeastDay(easter.subtract(const Duration(days: 3)), 'خميس العهد'),
    FeastDay(easter.subtract(const Duration(days: 2)), 'الجمعة العظيمة'),
    FeastDay(easter.subtract(const Duration(days: 1)), 'سبت الفرح'),
    FeastDay(easter, 'عيد القيامة المجيد'),
    FeastDay(easter.add(const Duration(days: 1)), 'شم النسيم'),
    FeastDay(easter.add(const Duration(days: 7)), 'أحد توما'),
    FeastDay(copticToGreg(24, 9, c0), 'عيد دخول السيد المسيح أرض مصر'),
    FeastDay(easter.add(const Duration(days: 39)), 'عيد الصعود المجيد'),
    FeastDay(easter.add(const Duration(days: 49)), 'عيد حلول الروح القدس (عيد العنصرة)'),
    FeastDay(easter.add(const Duration(days: 50)), 'بدء صوم الرسل'),
    FeastDay(copticToGreg(5, 11, c0), 'عيد استشهاد القديسين بطرس وبولس (عيد الرسل)'),
    FeastDay(copticToGreg(1, 12, c0), 'بدء صوم السيدة العذراء مريم'),
    FeastDay(copticToGreg(16, 12, c0), 'عيد إظهار صعود جسد السيدة العذراء'),
    FeastDay(copticToGreg(13, 12, c0), 'عيد التجلي المجيد'),
    FeastDay(copticToGreg(1, 1, c1), 'عيد النيروز (رأس السنة القبطية)'),
    FeastDay(copticToGreg(17, 1, c1), 'عيد الصليب المجيد'),
    FeastDay(copticToGreg(16, 3, c1), 'بدء صوم الميلاد'),
  ];
  f.sort((a, b) => a.g.compareTo(b.g));
  return f;
}
