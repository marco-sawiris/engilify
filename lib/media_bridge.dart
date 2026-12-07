import 'package:flutter/services.dart';

/// جسر الميديا سشن: بيخلي مشغّل الصوت يظهر في كارت الكنترول سنتر وعلى شاشة القفل،
/// والصوت يفضل شغال والشاشة مقفولة (foreground service من نوع mediaPlayback).
/// الأوامر الراجعة من الأزرار بتوصل عبر onCommand: play / pause / next / prev / seek:<ms>
class MediaBridge {
  MediaBridge._();

  static const MethodChannel _ch = MethodChannel('engilify/media');
  static bool _ready = false;
  static int _gen = 0;
  /// هل الخدمة شغالة فعلاً؟ الخدمة بتقفل نفسها لحظة الإيقاف، فأي «update»
  /// بحالة إيقاف واحنا مش شغالين ممنوع تتبعت — بدء فورجراوند سيرفس من غير
  /// startForeground في ٥ ثواني بيقفل التطبيق (كراش 0.1.9).
  static bool _started = false;

  /// هل الخدمة شغالة (من ناحية الدارت)؟
  static bool get started => _started;

  /// بيتظبط من شاشة القراءة.
  static void Function(String cmd)? onCommand;

  /// مستمعين دائمين (زي مشغّل الأجبية) بيوصلهم الأمر مهما كانت الشاشة المفتوحة.
  static final List<void Function(String)> listeners = <void Function(String)>[];
  static void addListener(void Function(String) f) {
    if (!listeners.contains(f)) listeners.add(f);
  }
  static void removeListener(void Function(String) f) => listeners.remove(f);

  static void _ensure() {
    if (_ready) return;
    _ready = true;
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'cmd') {
        final c = (call.arguments as String?) ?? '';
        if (c.isNotEmpty) {
          onCommand?.call(c);
          for (final f in List.of(listeners)) {
            f(c);
          }
        }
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
      _started = true;
    } catch (_) {}
  }

  static Future<void> update({
    required String title,
    required String subtitle,
    required bool playing,
    int position = 0,
    int duration = 0,
    String? art,
  }) async {
    _ensure();
    // مفيش خدمة شغالة ومفيش تشغيل: مبنبعتش حاجة عشان ما نبدأش الخدمة بالغلط.
    if (!playing && !_started) return;
    try {
      await _ch.invokeMethod('update', {
        'title': title,
        'subtitle': subtitle,
        'playing': playing,
        'position': position,
        'duration': duration,
        if (art != null) 'art': art,
      });
      _started = playing;
    } catch (_) {}
  }

  /// بيستنى لحظة قبل الإيقاف: لو اتفتح إصحاح جديد في النَفَس ده منكملش نوقف.
  static Future<void> stop() async {
    final g = _gen;
    await Future.delayed(const Duration(milliseconds: 1400));
    if (g != _gen) return;
    try {
      await _ch.invokeMethod('stop');
      _started = false;
    } catch (_) {}
  }
}
