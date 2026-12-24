// أزرار وزجاج الرئيسية: المقاسات والألوان بتاعة التطبيق فوق زر ماركو الجاهز
// (lib/newui/v3/glass_button.dart = بورت glass-button.html، وهو المرجع
// اللي بيتحكم في الشكل — ماركو ٢٣/١٢).
import 'package:flutter/material.dart';

import 'glass_button.dart';
import 'v3.dart';

/// مقاسات الرئيسية. المسافات مضاعفات ٤، والأيقونة دايمًا أصغر من النص.
class HomeTokens {
  const HomeTokens._();

  static const double compact = 44, standard = 48, large = 56;
  static const double touch = 44;

  static const double s1 = 4, s2 = 8, s3 = 12;

  // ١٣ بدل ١٤: خط أزرار كارت آية اليوم نزل درجة وبقى بولد (ماركو ٢٤/١٢).
  static const double buttonText = 13, buttonIcon = 12;

  /// لون أيقونات الأزرار: نفس سماوي التطبيق (V3.cyan) — مش أبيض
  /// (ماركو ٢٣/١٢).
  /// الفاتح: الأيقونات كحلي موحّد (ماركو ٢٤/١٢)، الغامق: تركواز زي ما هو.
  static Color get iconCyan =>
      V3.onLight ? const Color(0xFF071B3B) : const Color(0xFF20C7E8);
  static const double titleText = 15, sectionIcon = 14;
  static const double captionText = 11.5;
  static const double headerIcon = 22;

  // كرف ٨ لكل زرار في التطبيق (ماركو ٢٣/١٢)، والكروت ٢٠ زي ما هي.
  static const double rButton = 8, rCard = 20;

  static List<Shadow> get textShadow => V3.onLight
      ? const <Shadow>[]
      : const [
          Shadow(color: Color(0x99000000), blurRadius: 6),
          Shadow(color: Color(0x66000000), blurRadius: 2),
        ];

  static TextStyle text(double size, FontWeight weight) => TextStyle(
    fontFamily: 'Cairo',
    fontSize: size,
    fontWeight: weight,
    height: 1.35,
    // الفاتح: نص أبيض (ماركو ٢٤/١٢) + ظل خفيف تحته عشان يبان على الصورة.
    color: Colors.white,
    shadows: V3.onLight
        ? const <Shadow>[
            Shadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(0, 1)),
          ]
        : textShadow,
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
    this.glossAbove = false,
    this.isButton = false,
    this.semanticLabel,
  });

  /// زر بنص وأيقونة. الارتفاع ٤٤ مش ٤٨: ماركو عايز الأزرار التلاتة أقصر
  /// (٢٣/١٢) — لسه فوق الحد الأدنى للمس (٤٤).
  const HomeGlass.button({
    super.key,
    required String this.label,
    required IconData this.icon,
    this.onTap,
    this.minHeight = HomeTokens.compact,
    this.blur = true,
  }) : child = null,
       radius = HomeTokens.rButton,
       glossAbove = false,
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

  /// الزجاج فوق المحتوى: للحافة واللمعة والظل بس، من غير تعبئة — للكروت
  /// اللي صورتها بتملا للحافة (ماركو ٢٣/١٢).
  final bool glossAbove;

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
                style: HomeTokens.text(HomeTokens.buttonText, FontWeight.w700),
              ),
            ],
          ),
        ),
      );
    }

    final glass = GlassButton(
      onPressed: onTap,
      fontSize: em,
      textColor: V3.onLight ? V3.ink : Colors.white,
      letterSpacing: 0,
      radius: radius,
      // الكروت بتظبط حشوها بنفسها؛ حشو الملف الافتراضي (1.5em) للزر
      // النصي بس، فبنمرّر صفر لما مفيش حشو مطلوب.
      padding: padding ?? EdgeInsets.zero,
      minHeight: minHeight,
      blur: blur,
      glossAbove: glossAbove,
      // كارت الرئيسية في الثيم الفاتح: تعبئة بيضا عشان النص الغامق يبان
      // فوق صورة الهيرو الغامقة (ماركو ٢٤/١٢).
      fillColors: V3.onLight ? V3.glassFillLight : null,
      haptic: true,
      isButton: isButton,
      semanticLabel: semanticLabel,
      child: content,
    );

    // الثيم الفاتح: زجاج شفاف من غير أي سطح أبيض تحته (ماركو ٢٤/١٢).
    return glass;
  }
}
