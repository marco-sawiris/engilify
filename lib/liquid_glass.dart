import 'package:flutter/material.dart';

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
  static const double blurSigma = cssBlurPx / 2;

  /// 2px solid rgba(255,255,255,0.20)
  static const double borderWidth = 2;
  static const double borderAlpha = 0.20;

  /// border-radius: 25px
  static const double radius = 25;

  static Color get fill => Colors.white.withValues(alpha: fillAlpha);
  static Color get border => Colors.white.withValues(alpha: borderAlpha);
  static BorderRadius get borderRadius => BorderRadius.circular(radius);
}
