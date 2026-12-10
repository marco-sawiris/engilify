import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/agpeya_player.dart';

void main() {
  test('opening a part wins over the saved position', () {
    // محفوظ في آخر المزمور اللي قبله، والمستخدم فتح المزمور التاني
    expect(
      agpeyaPlayTarget(saved: 900000, offset: 0, total: 2700000, requested: 631000),
      631000,
    );
  });

  test('no request: back to the saved position', () {
    expect(
      agpeyaPlayTarget(saved: 900000, offset: 0, total: 2700000),
      900000,
    );
  });

  test('no request and nothing saved: start of the hour', () {
    expect(agpeyaPlayTarget(saved: 0, offset: 12000, total: 2700000), 12000);
  });

  test('saved at the very end: back to the hour start', () {
    expect(
      agpeyaPlayTarget(saved: 2698000, offset: 12000, total: 2700000),
      12000,
    );
  });

  test('requested at/after the end is ignored', () {
    expect(
      agpeyaPlayTarget(saved: 500000, offset: 0, total: 2700000, requested: 2699000),
      500000,
    );
  });

  test('indexAt skips -1 blocks', () {
    final list = [0, 1000, -1, 3000, -1];
    // position inside the untimed block: stays on the last timed one (index 1)
    expect(AgpeyaTimings.indexIn([0, 1000, -1, 3000, -1], 2000), 1);
    expect(AgpeyaTimings.indexIn(list, 3500), 3);
    expect(AgpeyaTimings.indexIn(list, 9999), 3); // never the trailing -1
  });

  test('block starts: only a list matching the paragraph count is accepted', () {
    // الساعة السادسة: ٦٣ فقرة معروضة. قايمة الأجزاء القديمة (٢٣) بترفض.
    expect(agpeyaBlockStarts(paragraphCount: 63, fromFile: List.filled(23, 0)), isNull);
    expect(agpeyaBlockStarts(paragraphCount: 63, fromFile: List.filled(63, 0))?.length, 63);
    // المقاس للتسجيل الشغال بيغلب قايمة الملف.
    final byAudio = List<int>.generate(63, (i) => i * 1000);
    expect(
      agpeyaBlockStarts(paragraphCount: 63, byAudio: byAudio, fromFile: List.filled(63, 0)),
      byAudio,
    );
    // مقاس بطول غلط بيتجاهل، وبيرجع لقايمة الملف لو هي المطابقة.
    expect(
      agpeyaBlockStarts(paragraphCount: 63, byAudio: List.filled(62, 0), fromFile: List.filled(63, 7))?.first,
      7,
    );
    expect(agpeyaBlockStarts(paragraphCount: 0, fromFile: List.filled(0, 0)), isNull);
  });
}
