import 'package:flutter/material.dart';

/// رموز اللغة الجديدة (مواصفات ماركو/شات جي بي تي):
/// كحلي وسماوي بس، Cairo للواجهة، Amiri للنص، هوامش 18، أزرار 48،
/// radius 16 للأزرار و18-24 للكروت، زجاج هادي، والأرقام دايمًا LTR.
class Nx {
  /// قيمة الزجاج الوحيدة المعتمدة من ماركو: بلور 12، بدون تشبّع.
  static const double glassBlur = 12;
  const Nx._();

  // ألوان
  static const Color navy = Color(0xFF071B3B);
  static const Color navyDeep = Color(0xFF04122A);
  static const Color navyCard = Color(0xFF0B2247);
  static const Color cyan = Color(0xFF20C7E8);
  static const Color ink = Color(0xF2FFFFFF);
  static const Color ink70 = Color(0xB3FFFFFF);
  static const Color ink45 = Color(0x73FFFFFF);
  static const Color ink25 = Color(0x40FFFFFF);
  static const Color hair = Color(0x1AFFFFFF);

  // قياسات
  static const double gutter = 18;
  static const double btn = 48;
  static const double rBtn = 16;
  static const double rCard = 20;
  static const double rCardBig = 24;

  // خطوط
  static const TextStyle ui = TextStyle(fontFamily: 'Cairo', color: ink, fontSize: 14, height: 1.35);
  static const TextStyle uiSmall = TextStyle(fontFamily: 'Cairo', color: ink45, fontSize: 11.5, height: 1.3);
  static const TextStyle h1 = TextStyle(fontFamily: 'Cairo', color: ink, fontSize: 30, fontWeight: FontWeight.w800, height: 1.1);
  static const TextStyle h2 = TextStyle(fontFamily: 'Cairo', color: ink, fontSize: 19, fontWeight: FontWeight.w800, height: 1.2);
  static const TextStyle label = TextStyle(fontFamily: 'Cairo', color: cyan, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.3);
  static const TextStyle body = TextStyle(fontFamily: 'Amiri', color: ink, fontSize: 19, height: 1.95);

  static TextStyle scripture({double size = 20, double height = 2.0, Color color = ink}) =>
      TextStyle(fontFamily: 'Amiri', color: color, fontSize: size, height: height);

  // خلفية الشاشة: كحلي متدرّج باتجاه واحد، من غير أضواء أو دواير.
  static const BoxDecoration screen = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF0A2450), navy, navyDeep],
      stops: [0.0, 0.45, 1.0],
    ),
  );

  /// زجاج هادي: تدرّج شفاف + حد رفيع واحد. الكارت هو الإطار، فممنوع إطار جواه.
  /// مادة الزجاج المعتمدة من ماركو: تعبئة أبيض 0.20 → 0.05، حد 1px أبيض 0.42،
  /// وظل 0.10 — مع بلور [glassBlur] في السطح الزجاجي نفسه. مفيش تشبّع.
  static BoxDecoration glass({double radius = rCard, double alpha = 0.20, double alphaEnd = 0.05}) => BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white.withValues(alpha: alpha), Colors.white.withValues(alpha: alphaEnd)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.42), width: 1),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.10),
              blurRadius: 6,
              offset: const Offset(0, 4)),
        ],
      );

  static BoxDecoration solid({double radius = rCard, Color color = navyCard}) =>
      BoxDecoration(borderRadius: BorderRadius.circular(radius), color: color);

  /// الأرقام العربية تتقلب حوالين العلامات في سياق RTL، فكل رقم بيتكتب
  /// كـText لوحده جوه Row باتجاه ltr.
  static Widget digits(String text, {TextStyle? style, Color? color}) => Directionality(
        textDirection: TextDirection.ltr,
        child: Text(text, style: (style ?? uiSmall).copyWith(color: color)),
      );

  /// أرقام الواجهة كلها لاتينية (23 مش ٢٣) — قاعدة ماركو: «١» كان بيتبان زي «٦».
  /// الأرقام العربية بتفضل بس جوه نص الآيات نفسه، والنص جاي جاهز من البيانات.
  static String ar(int n) => '$n';

  static String arPad(int n, int width) => '$n'.padLeft(width, '0');

  static String arDigits(String s) => s;
}
