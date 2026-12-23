// أزرار وزجاج الرئيسية: المقاسات والألوان بتاعة التطبيق فوق زر ماركو الجاهز
// (lib/newui/v3/glass_button.dart = بورت glass-button.html، وهو المرجع
// اللي بيتحكم في الشكل — ماركو ٢٣/١٢).
import 'package:flutter/material.dart';

import 'glass_button.dart';

/// مقاسات الرئيسية. المسافات مضاعفات ٤، والأيقونة دايمًا أصغر من النص.
class HomeTokens {
  const HomeTokens._();

  static const double compact = 44, standard = 48, large = 56;
  static const double touch = 44;

  static const double s1 = 4, s2 = 8, s3 = 12;

  static const double buttonText = 14, buttonIcon = 12;

  /// لون أيقونات الأزرار: نفس سماوي التطبيق (V3.cyan) — مش أبيض
  /// (ماركو ٢٣/١٢).
  static const Color iconCyan = Color(0xFF20C7E8);
  static const double titleText = 15, sectionIcon = 14;
  static const double captionText = 11.5;
  static const double headerIcon = 22;

  static const double rButton = 16, rCard = 20;

  /// بلور المرجع: clamp(1px, 0.125em, 4px).
  static const double blur = 2;

  /// تعبئة شفافة بتدرّج المرجع (طرف / وسط / طرف).
  static const List<Color> tint = [
    Color(0x0DFFFFFF),
    Color(0x33FFFFFF),
    Color(0x0DFFFFFF),
  ];

  /// تعبئة «الضرب»: مفيش أبيض خالص — السطح بيلوّن اللي وراه
  /// (ماركو ٢٣/١٢).
  static const List<Color> bare = [
    Color(0x00000000),
    Color(0x00000000),
    Color(0x00000000),
  ];

  static const List<Shadow> textShadow = [
    Shadow(color: Color(0x99000000), blurRadius: 6),
  ];

  static TextStyle text(double size, FontWeight weight) => TextStyle(
    fontFamily: 'Cairo',
    fontSize: size,
    fontWeight: weight,
    height: 1.35,
    color: Colors.white,
    shadows: textShadow,
  );
}

/// سطح الزجاج الوحيد للرئيسية: زر (label) أو كارت (child).
class HomeGlass extends StatelessWidget {
  /// للرندرات بس: تثبيت قيمة الضغط 0..1 عشان نصور أنيميشن الضغط إطار
  /// بإطار (ماركو ٢٣/١٢). null = السلوك العادي.
  static ValueNotifier<double?> get debugPress => GlassButton.debugPress;

  const HomeGlass({
    super.key,
    this.child,
    this.label,
    this.icon,
    this.onTap,
    this.radius = HomeTokens.rButton,
    this.padding,
    this.minHeight = 0,
    this.blur = true,
    this.isButton = false,
    this.multiply = false,
    this.semanticLabel,
  });

  /// زر بنص وأيقونة.
  const HomeGlass.button({
    super.key,
    required String this.label,
    required IconData this.icon,
    this.onTap,
    this.minHeight = HomeTokens.standard,
    this.blur = true,
    this.multiply = false,
  }) : child = null,
       radius = HomeTokens.rButton,
       padding = const EdgeInsets.symmetric(
         horizontal: HomeTokens.s2,
         vertical: HomeTokens.s2,
       ),
       isButton = true,
       semanticLabel = null;

  final Widget? child;
  final String? label;
  final IconData? icon;
  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double minHeight;

  /// false للعنصر اللي جوه كارت بيعمل بلور أصلًا (مفيش BackdropFilter متداخل).
  final bool blur;

  /// true = تعبئة من غير أبيض (السطح بيلوّن اللي وراه) — ماركو ٢٣/١٢.
  final bool multiply;
  final bool isButton;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final em = isButton ? HomeTokens.buttonText : 16.0;

    Widget? content = child;
    if (content == null && label != null) {
      content = Center(
        heightFactor: 1,
        // آخر حل بس: لو تكبير خط الجهاز خلّى الكلمة أعرض من الزر، تصغر
        // من غير ما تتقص. في المقاس العادي مفيش أي تصغير.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: HomeTokens.buttonIcon,
                color: HomeTokens.iconCyan,
              ),
              const SizedBox(width: HomeTokens.s1),
              Text(
                label!,
                textAlign: TextAlign.center,
                style: HomeTokens.text(HomeTokens.buttonText, FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    }

    return GlassButton(
      onPressed: onTap,
      fontSize: em,
      textColor: Colors.white,
      letterSpacing: 0,
      radius: radius,
      padding: padding,
      minHeight: minHeight,
      fillColors: multiply ? HomeTokens.bare : HomeTokens.tint,
      blur: blur,
      haptic: true,
      isButton: isButton,
      semanticLabel: semanticLabel,
      child: content,
    );
  }
}
