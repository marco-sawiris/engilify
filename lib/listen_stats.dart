import 'package:audioplayers/audioplayers.dart';

import 'app_state.dart';

/// عداد سمع حقيقي لكلمة الله: كل ثانية تشغيل فعلية (إصحاح أو صلاة أجبية)
/// بتتسجل تحت مفتاح يومها، والجملة بتتجمع. مفيش رقم بيتكتب من غير سمع فعلي.
/// الأصوات المحيطة (مطر ورياح) مش سمع لكلمة الله فمش بتتحسب.
class ListenStats {
  ListenStats._();

  /// قانون السمع اليومي: ٣٠ دقيقة.
  static const goalMinutes = 30;

  static String _dayKey(DateTime d) =>
      'listen_${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static void _tick(Duration delta) {
    final secs = delta.inMicroseconds / Duration.microsecondsPerSecond;
    if (secs <= 0) return;
    final k = _dayKey(DateTime.now());
    AppState.prefs.setDouble(k, (AppState.prefs.getDouble(k) ?? 0) + secs);
    AppState.prefs.setDouble('listen_total', (AppState.prefs.getDouble('listen_total') ?? 0) + secs);
  }

  /// يركب مرة واحدة على مشغل القراءة: بيجمع فرق المواضع أثناء التشغيل بس،
  /// وبيتجاهل القفزات (seek) عشان الرقم يفضل سمع فعلي.
  static void attach(AudioPlayer p) {
    Duration? last;
    var playing = false;
    p.onPlayerStateChanged.listen((st) {
      playing = st == PlayerState.playing;
      if (!playing) last = null;
    });
    p.onPositionChanged.listen((pos) {
      if (!playing) {
        last = pos;
        return;
      }
      final prev = last;
      if (prev != null) {
        final d = pos - prev;
        if (d > Duration.zero && d < const Duration(seconds: 3)) _tick(d);
      }
      last = pos;
    });
  }

  static double _daySecs(DateTime d) => AppState.prefs.getDouble(_dayKey(d)) ?? 0;

  /// دقايق النهاردة.
  static int todayMinutes() => (_daySecs(DateTime.now()) / 60).floor();

  /// دقايق السمع في يوم معيّن (لرسم آخر ٧ أيام).
  static int minutesOn(DateTime d) => (_daySecs(d) / 60).floor();

  /// جملة السمع بالساعات، رقم عشري واحد.
  static double totalHours() => ((AppState.prefs.getDouble('listen_total') ?? 0) / 3600 * 10).round() / 10;

  /// الأيام المتوالية: بيمشي ورا من النهاردة، وأول يوم بصفر بيقف.
  static int streakDays() {
    var n = 0;
    var d = DateTime.now();
    while (_daySecs(d) > 0 && n < 10000) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }
}
