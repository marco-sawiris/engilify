import 'package:flutter/services.dart';

/// جسر الميديا سشن: بيخلي مشغّل الصوت يظهر في كارت الكنترول سنتر وعلى شاشة القفل،
/// والصوت يفضل شغال والشاشة مقفولة (foreground service من نوع mediaPlayback).
/// الأوامر الراجعة من الأزرار بتوصل عبر onCommand: play / pause / next / prev / seek:<ms>
class MediaBridge {
  MediaBridge._();

  static const MethodChannel _ch = MethodChannel('engilify/media');
  static bool _ready = false;
  static int _gen = 0;

  /// بيتظبط من شاشة القراءة.
  static void Function(String cmd)? onCommand;

  static void _ensure() {
    if (_ready) return;
    _ready = true;
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'cmd') {
        final c = (call.arguments as String?) ?? '';
        if (c.isNotEmpty) onCommand?.call(c);
      }
      return null;
    });
  }

  static Future<void> start({
    required String title,
    required String subtitle,
    required bool playing,
    int position = 0,
    int duration = 0,
    String? art,
  }) async {
    _ensure();
    _gen++;
    try {
      await _ch.invokeMethod('start', {
        'title': title,
        'subtitle': subtitle,
        'playing': playing,
        'position': position,
        'duration': duration,
        if (art != null) 'art': art,
      });
    } catch (_) {}
  }

  static Future<void> update({
    required String title,
    required String subtitle,
    required bool playing,
    int position = 0,
    int duration = 0,
  }) async {
    _ensure();
    try {
      await _ch.invokeMethod('update', {
        'title': title,
        'subtitle': subtitle,
        'playing': playing,
        'position': position,
        'duration': duration,
      });
    } catch (_) {}
  }

  /// بيستنى لحظة قبل الإيقاف: لو اتفتح إصحاح جديد في النَفَس ده منكملش نوقف.
  static Future<void> stop() async {
    final g = _gen;
    await Future.delayed(const Duration(milliseconds: 1400));
    if (g != _gen) return;
    try {
      await _ch.invokeMethod('stop');
    } catch (_) {}
  }
}
