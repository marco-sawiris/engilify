import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/content/daily_readings.dart';

const _day = {
  'gregorian': '2026-12-02',
  'coptic': '23 هاتور 1743',
  'source': 'test',
  'synaxariumMemorials': ['تذكار القديس كرنليوس قائد المائة'],
  'services': [
    {
      'name': 'العشية',
      'readings': [
        {
          'type': 'مزمور العشية',
          'ref': 'مزامير 89 : 19 - 21',
          'verses': [
            {'n': 19, 't': 'حينئذ تكلمت'},
            {'n': 20, 't': ' '},
          ],
        },
      ],
    },
    {
      'name': 'باكر',
      'readings': [
        {'type': 'إنجيل باكر', 'ref': '', 'verses': []},
      ],
    },
  ],
};

void main() {
  test('parses a stored day with verse text', () {
    final d = DailyReadings.fromJson(Map<String, dynamic>.from(_day))!;
    expect(d.gregorian, '2026-12-02');
    expect(d.coptic, '23 هاتور 1743');
    expect(d.services.length, 2);
    expect(d.hasText, true);
    final psalm = d.services.first.readings.first;
    expect(psalm.ref, 'مزامير 89 : 19 - 21');
    expect(psalm.verses.length, 1, reason: 'blank verse text is dropped, not shown as content');
    expect(psalm.verses.first.n, 19);
    expect(d.services[1].hasText, false);
    expect(d.synaxariumMemorials.single, contains('كرنليوس'));
  });

  test('a day without a valid date is rejected', () {
    expect(DailyReadings.fromJson({'services': []}), isNull);
  });

  test('stored file parses when present and never throws when absent', () async {
    final map = await DailyReadingsStore.all();
    // الملف محلي واختياري: إما فاضي أو فيه أيام مقروءة فعلًا.
    for (final e in map.entries) {
      expect(e.key, matches(r'^\d{4}-\d{2}-\d{2}$'));
      expect(e.value.gregorian, e.key);
    }
    expect(json.encode(map.keys.toList()), isNotEmpty);
  });
}
