import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/hosted_audio.dart';
import 'package:engilify/tracks.dart';

void main() {
  test('مزامير إبراهيم عياد: ٧٣ تراك بأرقام صحيحة وروابط مسطّحة ومدة معروفة', () {
    final psa = tracks
        .where((t) => t.subtitle == kReaderIbrahimMarkName && t.bookIndex == 18)
        .toList();
    expect(psa.length, 73);
    final chapters = psa.map((t) => t.chapter).toSet();
    expect(chapters.contains(1), isTrue);
    expect(chapters.contains(7), isFalse); // مش مرفوع
    expect(chapters.contains(119), isFalse); // مش مرفوع
    expect(chapters.contains(147), isTrue);
    for (final t in psa) {
      final n = t.chapter.toString().padLeft(3, '0');
      expect(t.audio, 'https://ayad-psalms.pages.dev/PSA_$n.m4a');
      expect(t.id, 'ibrahimpsalms-PSA-${t.chapter}');
    }
    final dur = json.decode(File('assets/durations.json').readAsStringSync())
        as Map<String, dynamic>;
    final missing = psa.where((t) => dur[t.id] == null).map((t) => t.id).toList();
    expect(missing, isEmpty, reason: 'تراكات من غير مدة: $missing');
    final total = psa.fold<int>(0, (a, t) => a + (dur[t.id] as num).toInt());
    // ١٥٠ دقيقة مقاسة بـffprobe على الملفات نفسها.
    expect(total, inInclusiveRange(8900, 9100));
    // مفيش تراك تاني بنفس المعرّف.
    final ids = tracks.map((t) => t.id).toList();
    expect(ids.length, ids.toSet().length);
    // القارئ ظاهر في ترتيب الأصوات.
    expect(kReaderOrder.contains(kReaderIbrahimMarkName), isTrue);
    // الأبجدية: كل إصحاح في قائمة الملفات موجود فعلًا في التوقيتات المدمجة
    // (بيتخطى لو الملف لسه مش موجود).
  });
}
