import 'package:flutter/material.dart';

import 'glass_core/glass_core.dart';

/// مرجع liquid glass اللي ماركو بعته بالكود، والقيم دي هي المرجع الوحيد
/// لأي كارت أو شيت في التطبيق. ممنوع أي رقم يتكتب بره المكان ده.
///
/// ```css
/// background: rgba(255, 255, 255, 0.1);
/// backdrop-filter: blur(4px);
/// border: 2px solid rgba(255, 255, 255, 0.2);
/// border-radius: 25px;
/// ```
class RefGlass {
  /// rgba(255,255,255,0.10)
  static const double fillAlpha = 0.10;

  /// blur(4px) في CSS. Flutter بياخد sigma، وعلاقة الـ CSS بـ sigma ≈ ×2،
  /// فالـ 4px بتساوي sigma 2.
  static const double cssBlurPx = 4;
  static const double blurSigma = GlassTokens.backdropBlur;

  /// 2px solid rgba(255,255,255,0.20)
  static const double borderWidth = 2;
  static const double borderAlpha = 0.20;

  /// border-radius: 25px
  static const double radius = GlassTokens.cardRadius;

  /// مرجع ١٠ ديسمبر (CodePen: Frosted Glass Card / Jon Kantner، MIT):
  /// الحافة مش خط أبيض مسطّح، لكن شريطين 1px فوق بعض، كل واحد مقصوص
  /// بتدرّج قطري: الأول أبيض بيلمع عند أعلى اليسار وبيتلاشى عند 50%،
  /// والتاني ملوّن وبيبدأ من 50% لحد أسفل اليمين. التعبئة نفسها تدرّج قطري
  /// من 0.10 لـ 0.05 بدل لون مسطّح.
  static const double rimWidth = 1;
  static const double rimLightAlpha = 0.55;
  static const double rimTintAlpha = 0.22;

  /// لون الشريط التاني. نفس سيان التطبيق (Nx.cyan) — مكرر هنا عشان
  /// الملف ده ما يعتمدش على tokens (tokens هو اللي بيعتمد عليه).
  static const Color rimTint = Color(0xFF20C7E8);

  /// الشريط التاني بيتدرّج من السيان للأزرق — مزيج هادئ مش لون واحد.
  static const Color rimBlue = Color(0xFF267AFF);

  /// حركة الضغط (مرجع glass-button.html): scale 0.975 · tilt 25° ·
  /// conic + sheen متحركين · ظل خارجي ناعم. المنحنى ده بيعطي حركة هادئة.
  static const double pressScale = GlassTokens.pressScale;
  static const double pressTiltDeg = GlassTokens.pressTiltDeg;

  /// perspective خفيف عشان الميل يبان 3D مش squash مسطّح (0.0012 ≈ منظور موبايل).
  static double pressPerspective = GlassTokens.perspective;
  static const Duration pressDuration = GlassTokens.pressDuration;
  static const Curve pressCurve = GlassTokens.ease;

  /// تدرّج نص الكارت (مرجع CodePen: background-clip:text). أبيض ← سيان فاتح.
  static const List<Color> textColors = [Colors.white, rimTint];

  static const double fillAlphaEnd = 0.05;

  /// سكرم صور الأسفار: بنضرب الصورة في كحلي (multiply) عشان تغمق،
  /// بدل طبقة كحلي شفافة كانت بتعمل إحساس ضباب فاتح فوق الرسم.
  static const Color scrimMultiply = Color(0xFF7C8DB0);
  static const Color scrimMultiplyStrong = Color(0xFF54658A);

  static Color get fill => Colors.white.withValues(alpha: fillAlpha);
  static Color get border => Colors.white.withValues(alpha: borderAlpha);
  static BorderRadius get borderRadius => BorderRadius.circular(radius);

  /// تدرّج نص الكارت: ShaderMask بيلوّن النص بيه (مرجع background-clip:text).
  static LinearGradient get textGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: textColors,
  );

  /// تعبئة الكارت: تدرّج قطري أبيض 0.10 → 0.05.
  /// سطح زجاجي لأي كارت محتوى: نفس تعبئة RefGlass وحد أبيض خفيف.
  /// نفس سطح glassSurface لكن دائري (أيقونات).
  static BoxDecoration glassCircle({Color? edge}) => BoxDecoration(
    shape: BoxShape.circle,
    gradient: fillGradient(),
    border: Border.all(color: edge ?? border, width: 1),
  );

  static BoxDecoration glassSurface(double radius, {Color? edge}) =>
      BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: fillGradient(),
        border: Border.all(color: edge ?? border, width: 1),
      );

  static LinearGradient fillGradient({double scale = 1}) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.white.withValues(alpha: fillAlpha * scale),
      Colors.white.withValues(alpha: fillAlphaEnd * scale),
    ],
  );

  static BoxDecoration fillDecoration(double radius, {double scale = 1}) =>
      BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: fillGradient(scale: scale),
      );
}

/// حافة الزجاج: شريطين 1px، كل واحد بتدرّج قطري معاكس للتاني.
class RefGlassRimPainter extends CustomPainter {
  const RefGlassRimPainter({
    required this.radius,
    this.tint = RefGlass.rimTint,
    this.tintEnd = RefGlass.rimBlue,
  });

  final double radius;
  final Color tint;
  final Color tintEnd;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final w = RefGlass.rimWidth;
    final outer = RRect.fromRectAndRadius(
      rect.deflate(w / 2),
      Radius.circular(radius),
    );
    final inner = RRect.fromRectAndRadius(
      rect.deflate(w * 1.5),
      Radius.circular((radius - w).clamp(0.0, radius)),
    );

    final light = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: RefGlass.rimLightAlpha),
        Colors.white.withValues(alpha: 0),
      ],
      stops: const [0.0, 0.5],
    ).createShader(rect);
    final tinted = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        tint.withValues(alpha: 0),
        tint.withValues(alpha: RefGlass.rimTintAlpha),
        tintEnd.withValues(alpha: RefGlass.rimTintAlpha),
      ],
      stops: const [0.5, 0.75, 1.0],
    ).createShader(rect);

    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..shader = light,
    );
    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..shader = tinted,
    );
  }

  @override
  bool shouldRepaint(RefGlassRimPainter old) =>
      old.radius != radius || old.tint != tint || old.tintEnd != tintEnd;
}

/// سكرم فوق صورة: تدرّج من لون كحلي عند ناحية الكتابة لحد أبيض (مالوش تأثير
/// في multiply) عند الناحية التانية. النتيجة إن الصورة تغمق مش تبيّض.
class RefGlassScrimPainter extends CustomPainter {
  const RefGlassScrimPainter({
    this.color = RefGlass.scrimMultiply,
    this.stop = 0.68,
  });

  final Color color;
  final double stop;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..blendMode = BlendMode.multiply
      ..shader = LinearGradient(
        begin: Alignment.centerRight,
        end: Alignment.centerLeft,
        colors: [color, Colors.white],
        stops: [0.0, stop],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(RefGlassScrimPainter old) =>
      old.color != color || old.stop != stop;
}
