import 'package:flutter/material.dart';

import '../app_state.dart';

/// رموز اللغة الجديدة (مواصفات ماركو/شات جي بي تي):
/// كحلي وسماوي بس، Cairo للواجهة، Amiri للنص، هوامش 18، أزرار 48،
/// radius 16 للأزرار و18-24 للكروت، زجاج هادي، والأرقام دايمًا LTR.
class Nx {
  /// مادة الزجاج المعتمدة من وصفة البحث (ماركو: «شوف في الويب سات وارجعلي باوبشن»):
  /// backdrop blur 20px + saturate 1.35 (إضاءة 1.0، من غير تغمييق)، تعبئة أربع محطات
  /// (أبيض 0.06 → 0.02 → 0.008 → 0.03)، rim من طبقتين، لمعة inset 1px 0.22،
  /// وظل 0 10 30 أسود 0.35. البلور لوحده مش بيبان على الكحلي السادة — التدرّج
  /// والـrim والإضاءة الأقل من 1 هما اللي بيعملوا إحساس الزجاج.
  static const double glassBlur = 20;
  static const double glassSat = 1.35;
  static const double glassBright = 1.0;
  static const Color glassRimCool = Color(0xFF4EA8FF);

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
  static const TextStyle ui = TextStyle(
    fontFamily: 'Cairo',
    color: ink,
    fontSize: 14,
    height: 1.35,
  );
  static const TextStyle uiSmall = TextStyle(
    fontFamily: 'Cairo',
    color: ink45,
    fontSize: 11.5,
    height: 1.3,
  );
  static const TextStyle h1 = TextStyle(
    fontFamily: 'Cairo',
    color: ink,
    fontSize: 30,
    fontWeight: FontWeight.w800,
    height: 1.1,
  );
  static const TextStyle h2 = TextStyle(
    fontFamily: 'Cairo',
    color: ink,
    fontSize: 19,
    fontWeight: FontWeight.w800,
    height: 1.2,
  );
  static const TextStyle label = TextStyle(
    fontFamily: 'Cairo',
    color: cyan,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.3,
  );
  static const TextStyle body = TextStyle(
    fontFamily: 'Amiri',
    color: ink,
    fontSize: 19,
    height: 1.95,
  );

  /// نص كتابي: بياخد عيلة الخط المختارة ووزنها من الإعدادات، وواجهة التطبيق
  /// تفضل Cairo. التغيير على النص الكتابي بس.
  static TextStyle scripture({
    double size = 20,
    double height = 2.0,
    Color color = ink,
    String? family,
    FontWeight? weight,
  }) => TextStyle(
    fontFamily: family ?? AppState.verseFontFamily,
    color: color,
    fontSize: size,
    height: height,
    fontWeight: weight ?? AppState.verseWeight,
  );

  // خلفية الشاشة: كحلي متدرّج باتجاه واحد، من غير أضواء أو دواير.
  static const BoxDecoration screen = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF0A2450), navy, navyDeep],
      stops: [0.0, 0.45, 1.0],
    ),
  );

  /// اتجاه CSS 160deg: من فوق شوية يمين لتحت شوية شمال.
  static const LinearGradient glassFill = LinearGradient(
    begin: Alignment(0.36, -1),
    end: Alignment(-0.36, 1),
    colors: [
      Color(0x0FFFFFFF),
      Color(0x05FFFFFF),
      Color(0x02FFFFFF),
      Color(0x08FFFFFF),
    ],
    stops: [0.0, 0.45, 0.75, 1.0],
  );

  static List<BoxShadow> get glassShadow => [
    BoxShadow(
      color: const Color(0xFF000000).withValues(alpha: 0.35),
      blurRadius: 30,
      offset: const Offset(0, 10),
    ),
  ];

  /// الزجاج = تعبئة + ظل. الحد بيتـرسم بـ[NxGlassRim] عشان يتلاشى.
  /// [alpha]/[alphaEnd] للتعبئة الخفيفة اللي جوه الحقول بس.
  static BoxDecoration glass({
    double radius = rCard,
    double? alpha,
    double? alphaEnd,
  }) => BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    gradient: alpha == null
        ? glassFill
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: alpha),
              Colors.white.withValues(alpha: alphaEnd ?? alpha / 2),
            ],
          ),
    boxShadow: glassShadow,
  );

  /// مصفوفة saturate × brightness لـBackdropFilter — Flutter مفيهوش saturate.
  static List<double> glassColorMatrix([
    double sat = glassSat,
    double bright = glassBright,
  ]) {
    const lr = 0.2126, lg = 0.7152, lb = 0.0722;
    final sr = (1 - sat) * lr, sg = (1 - sat) * lg, sb = (1 - sat) * lb;
    return <double>[
      (sr + sat) * bright,
      sg * bright,
      sb * bright,
      0,
      0,
      sr * bright,
      (sg + sat) * bright,
      sb * bright,
      0,
      0,
      sr * bright,
      sg * bright,
      (sb + sat) * bright,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  /// نسخة أغمق من خلفية الشاشة بدرجتين واضحتين (طلب ماركو للتجربة).
  static const BoxDecoration screenDarker = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF061634), Color(0xFF041027), Color(0xFF01081A)],
      stops: [0.0, 0.45, 1.0],
    ),
  );

  static BoxDecoration solid({double radius = rCard, Color color = navyCard}) =>
      BoxDecoration(borderRadius: BorderRadius.circular(radius), color: color);

  /// الأرقام العربية تتقلب حوالين العلامات في سياق RTL، فكل رقم بيتكتب
  /// كـText لوحده جوه Row باتجاه ltr.
  static Widget digits(String text, {TextStyle? style, Color? color}) =>
      Directionality(
        textDirection: TextDirection.ltr,
        child: Text(text, style: (style ?? uiSmall).copyWith(color: color)),
      );

  /// أرقام الواجهة كلها لاتينية (23 مش ٢٣) — قاعدة ماركو: «١» كان بيتبان زي «٦».
  /// الأرقام العربية بتفضل بس جوه نص الآيات نفسه، والنص جاي جاهز من البيانات.
  static String ar(int n) => '$n';

  static String arPad(int n, int width) => '$n'.padLeft(width, '0');

  static String arDigits(String s) => s;
}

/// rim الزجاج (وصفة codepen jkantner): خط 1px أبيض 0.55 بيتلاشى عند 50% من
/// أعلى الشمال، وخط 1px #4EA8FF 0.35 بيتلاشى من تحت اليمين، ولمعة inset
/// 1px أبيض 0.22 على الحرف العلوي.
class NxGlassRim extends CustomPainter {
  const NxGlassRim({this.radius = Nx.rCard});
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.5),
      Radius.circular(radius),
    );
    final white = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.55),
          Colors.white.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.5],
      ).createShader(rect);
    canvas.drawRRect(rrect, white);
    final cool = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.bottomRight,
        end: Alignment.topLeft,
        colors: [
          Nx.glassRimCool.withValues(alpha: 0.35),
          Nx.glassRimCool.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.5],
      ).createShader(rect);
    canvas.drawRRect(rrect, cool);
    final inset = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(radius * 0.55, 0.5),
      Offset(size.width - radius * 0.55, 0.5),
      inset,
    );
  }

  @override
  bool shouldRepaint(NxGlassRim old) => old.radius != radius;
}
