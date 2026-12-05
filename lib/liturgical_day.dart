/// اليوم الطقسي في الكنيسة القبطية بيبدأ بالعشية، مش بعد نص الليل.
/// بنعتبره بيقلب الساعة ٥ مساءً بتوقيت القاهرة، وبنحسبه في مكان واحد
/// عشان الإبصلمودية والقراءات والسنكسار ما يختلفوش على اليوم.
const int kLiturgicalDayStartHour = 17;

/// اليوم الطقسي الحالي. [now] للتجربة بس.
DateTime liturgicalToday([DateTime? now]) {
  final t = now ?? DateTime.now();
  return t.hour >= kLiturgicalDayStartHour ? t.add(const Duration(days: 1)) : t;
}

/// مفتاح اليوم زي ما هو في الإبصلمودية: sat / sun / mon / tue / wed / thu / fri.
String psalmodyDayId(DateTime d) {
  switch (d.weekday) {
    case DateTime.saturday:
      return 'sat';
    case DateTime.sunday:
      return 'sun';
    case DateTime.monday:
      return 'mon';
    case DateTime.tuesday:
      return 'tue';
    case DateTime.wednesday:
      return 'wed';
    case DateTime.thursday:
      return 'thu';
    default:
      return 'fri';
  }
}
