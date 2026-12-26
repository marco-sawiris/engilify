import 'package:flutter/material.dart';

/// حركة التطبيق من مكان واحد (٢٥/١٢): المدد والمنحنيات كلها من هنا،
/// ومفيش أرقام حركة مكتوبة في الشاشات.
///
/// القاعدة: مفيش Bounce ولا Elastic ولا نبض مستمر في شاشات الصلاة —
/// الحركة كلها ناعمة ومحدودة (easeInOutCubic / easeOutCubic).
class Motion {
  const Motion._();

  /// ضغطة زرار / تغيير لون.
  static const Duration fast = Duration(milliseconds: 120);
  static const pressHold = Duration(milliseconds: 150);
  static const pressScale = 0.97;
  static const stagger = Duration(milliseconds: 40);
  static const lastStagger = 8;
  static const pageRise = 10.0;
  static const itemRise = 12.0;

  /// تغيير حالة صغير (أيقونة، لون تاب).
  static const Duration normal = Duration(milliseconds: 200);

  /// انتقال شاشة / مؤشر بار.
  static const Duration medium = Duration(milliseconds: 300);

  /// دخول عناصر الشاشة.
  static const Duration entrance = Duration(milliseconds: 400);

  /// تظليل الكلمة مع الصوت.
  static const Duration word = Duration(milliseconds: 180);

  /// مؤشر البار السفلي.
  static const Duration indicator = Duration(milliseconds: 250);

  /// Play/Pause.
  static const Duration playPause = Duration(milliseconds: 180);

  /// Hero من المشغل الصغير للكامل.
  static const Duration playerHero = Duration(milliseconds: 350);

  static const Curve ease = Curves.easeInOutCubic;
  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOut;

  /// احترام «تقليل الحركة» من إعدادات النظام.
  static bool reduce(BuildContext context) {
    final mq = MediaQuery.maybeOf(context);
    if (mq == null) return false;
    return mq.disableAnimations || mq.accessibleNavigation;
  }

  /// المدة بعد احترام تقليل الحركة (صفر = من غير حركة).
  static Duration of(BuildContext context, Duration d) =>
      reduce(context) ? Duration.zero : d;
}
