import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/hosted_audio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the measured Sixth Hour table applies to the barsoum recording only', () async {
    await AgpeyaTimings.load();

    // الرابط اللي المشغّل بيستخدمه فعلًا لقارئ برسوم في الساعة السادسة.
    final barsoum = agpeyaUrlFor('برسوم القمص إسحق', 'agpeya-sext');
    expect(barsoum, isNotNull);
    expect(barsoum, 'https://engilify-agpeya.pages.dev/barsoum/03.opus');

    final sext = AgpeyaTimings.blockStartsFor('agpeya-sext', barsoum!);
    expect(sext, isNotNull, reason: 'التوقيتات لازم تتطبق على تسجيل برسوم');
    expect(sext!.length, 285, reason: 'عنصر لكل جملة معروضة');
    expect(sext.where((e) => e >= 0).length, 156);

    // التصاعدية للقيم المتاحة
    final timed = sext.where((e) => e >= 0).toList();
    for (var i = 1; i < timed.length; i++) {
      expect(timed[i] >= timed[i - 1], isTrue, reason: 'الترتيب لازم يكون تصاعدي');
    }

    // أي قارئ تاني: مفيش توقيتات خالص.
    for (final reader in [
      'بولس ملاك',
      'عادل ماهر',
      'فريق الشهيد العظيم أبو فام',
      'جرجس فلتاؤس',
      'ساتر ميخائيل',
    ]) {
      final url = agpeyaUrlFor(reader, 'agpeya-sext');
      if (url == null) continue;
      expect(AgpeyaTimings.blockStartsFor('agpeya-sext', url), isNull,
          reason: 'توقيتات برسوم ممنوع تتطبق على $reader');
    }

    // الشكل المختصر «reader/file» كمان بيتطابق.
    expect(AgpeyaTimings.blockStartsFor('agpeya-sext', 'barsoum/03.opus')?.length, 285);

    // الساعات اللي لسه من غير جدول جمل: القايمة العامة (أجزاء) بترجع زي ما هي،
    // وبعدين شرط الطول في الشاشة بيرفضها لأنها مش 285.
    final terce = AgpeyaTimings.blockStartsFor('agpeya-terce', barsoum);
    expect(terce?.length, 24);
    expect(AgpeyaTimings.hasAudioMap('agpeya-sext'), isTrue);
    expect(AgpeyaTimings.hasAudioMap('agpeya-terce'), isFalse);
  });
}
