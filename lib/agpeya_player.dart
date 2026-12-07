import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'audio.dart';
import 'hosted_audio.dart';
import 'offline.dart';
import 'media_bridge.dart';

/// مشغّل الأجبية المشترك: قايمة الصلوات وشاشة الصلاة بيتحكموا في نفس المشغّل،
/// فالصوت مابيتكررش والموضع اللي في شاشة الصلاة هو نفسه اللي في القايمة.
class AgpeyaPlayer {
  AgpeyaPlayer._();
  static final AgpeyaPlayer instance = AgpeyaPlayer._();

  final ReaderAudio audio = ReaderAudio();

  /// الرابط الشغال حاليًا (أو آخر حاجة اتحمّلت).
  final ValueNotifier<String?> url = ValueNotifier(null);

  /// صلاة الأجبية المرتبطة بالرابط (agpeya-prime…)، عشان شاشة الصلاة تعرف
  /// إن الصوت اللي شغال بتاعها هي.
  final ValueNotifier<String> entryId = ValueNotifier('');

  final ValueNotifier<String> title = ValueNotifier('');
  final ValueNotifier<bool> playing = ValueNotifier(false);
  final ValueNotifier<Duration> position = ValueNotifier(Duration.zero);
  final ValueNotifier<Duration> duration = ValueNotifier(Duration.zero);

  /// نسبة تنزيل الساعة قبل التشغيل (null لو مفيش تنزيل شغال).
  final ValueNotifier<double?> downloading = ValueNotifier(null);

  /// رابط التنزيل اللي فشل، عشان الشاشة تعرض رسالة وزرار «جرّب تاني».
  final ValueNotifier<String?> downloadError = ValueNotifier(null);

  /// الساعة الحالية بقت متخزّنة على الجهاز (جاهز أوفلاين).
  final ValueNotifier<bool> offlineReady = ValueNotifier(false);

  String? _lastLink;
  String? _lastEntry;
  String? _lastName;

  /// روابط الساعات للقارئ المختار: entryId -> url (بتتحدّث من قايمة الأجبية).
  Map<String, String> links = {};
  String readerName = '';

  bool _hooked = false;
  bool _lastPlaying = false;
  int _lastSaved = 0;

  /// مفتاح حفظ موضع كل صلاة على حدة.
  static String _posKey(String entry) => 'agpeya_pos_$entry';

  void _savePos() {
    final e = entryId.value;
    if (e.isEmpty) return;
    _lastSaved = position.value.inMilliseconds;
    AppState.prefs.setInt(_posKey(e), _lastSaved);
  }

  /// أوامر كارت الإشعار/شاشة القفل: بتوصل هنا مهما كانت الشاشة المفتوحة.
  void _onMediaCmd(String c) {
    if (url.value == null) return;
    if (c == 'pause' || c == 'stop') {
      if (playing.value) audio.pause();
    } else if (c == 'play') {
      if (!playing.value) audio.play();
    } else if (c.startsWith('seek:')) {
      final ms = int.tryParse(c.substring(5));
      if (ms != null) seekTo(Duration(milliseconds: ms));
    }
  }

  void _hook() {
    if (_hooked) return;
    _hooked = true;
    MediaBridge.addListener(_onMediaCmd);
    audio.player.onPositionChanged.listen((p) {
      position.value = p;
      // حفظ دوري كل ٥ ثواني عشان الموضع يفضل لو التطبيق اتقفل فجأة.
      if ((p.inMilliseconds - _lastSaved).abs() >= 5000) _savePos();
    });
    audio.player.onDurationChanged.listen((d) {
      if (d.inMilliseconds > 0) duration.value = d;
    });
    audio.player.onPlayerStateChanged.listen((s) {
      final on = s == PlayerState.playing;
      playing.value = on;
      if (!on) _savePos();
      if (on && !_lastPlaying) {
        // أول لحظة تشغيل حقيقية: هنا بس بنطلب من الخدمة تبدأ (وإلا التطبيق بيقفل).
        MediaBridge.start(
          title: title.value,
          subtitle: readerName.isEmpty ? 'الأجبية' : 'الأجبية · $readerName',
          playing: true,
          position: position.value.inMilliseconds,
          duration: duration.value.inMilliseconds,
        );
      } else {
        MediaBridge.update(
          title: title.value,
          subtitle: readerName.isEmpty ? 'الأجبية' : 'الأجبية · $readerName',
          playing: on,
          position: position.value.inMilliseconds,
          duration: duration.value.inMilliseconds,
        );
      }
      _lastPlaying = on;
    });
    audio.player.onPlayerComplete.listen((_) {
      playing.value = false;
      _lastPlaying = false;
      // خلصت الساعة: المرة الجاية تبدأ من أولها.
      final e = entryId.value;
      if (e.isNotEmpty) {
        _lastSaved = 0;
        AppState.prefs.setInt(_posKey(e), 0);
      }
    });
  }

  /// يشغّل رابط ساعة معيّنة، أو يوقف/يكمّل لو نفس الرابط شغال.
  Future<void> toggle({required String link, required String entry, required String name}) async {
    _hook();
    if (url.value == link) {
      if (playing.value) {
        await audio.pause();
      } else {
        await audio.play();
      }
      return;
    }
    _lastLink = link;
    _lastEntry = entry;
    _lastName = name;
    audio.ready = false;
    position.value = Duration.zero;
    duration.value = Duration.zero;
    url.value = link;
    entryId.value = entry;
    title.value = name;
    downloadError.value = null;
    offlineReady.value = false;
    // السيرفر مابيدعمش Range، فالمدة بترجع ٠ والتمرير جوه البث مش ممكن.
    // بننزّل الساعة مرة واحدة (بتتخزن) ونشغّلها من الجهاز، فالمدة والتمرير يشتغلوا.
    if (link.startsWith('http') && OfflineStore.allowed(link)) {
      final have = await OfflineStore.existing(link);
      offlineReady.value = have != null;
      if (have != null) OfflineStore.totalOf(link).value = await have.length();
      if (have == null) {
        final prog = OfflineStore.progressOf(link);
        void onProg() => downloading.value = prog.value;
        prog.addListener(onProg);
        downloading.value = 0;
        var ok = false;
        try {
          ok = await OfflineStore.download(link);
        } finally {
          prog.removeListener(onProg);
          downloading.value = null;
        }
        if (!ok) {
          // مفيش تشغيل من غير الملف: من غير التنزيل مفيش مدة ولا تمرير.
          downloadError.value = link;
          url.value = null;
          return;
        }
        offlineReady.value = true;
        // سطر «بتتنزّل مرة واحدة» يتعرض أول مرة بس.
        AppState.prefs.setBool('agpeya_dl_note_seen', true);
      }
    }
    await audio.load(link);
    final d = await audio.player.getDuration();
    if (d != null && d.inMilliseconds > 0) duration.value = d;
    // نرجع لآخر موضع اتوقفنا فيه، أو لبداية الساعة لو الملف فيه أكتر من صلاة.
    final off = kAgpeyaStartOffsets[link] ?? 0;
    final saved = AppState.prefs.getInt(_posKey(entry)) ?? 0;
    final total = d?.inMilliseconds ?? 0;
    var target = saved > off ? saved : off;
    if (total > 0 && target >= total - 3000) target = off;
    if (target > 0) {
      await audio.seek(Duration(milliseconds: target));
      position.value = Duration(milliseconds: target);
      _lastSaved = target;
    }
    await audio.play();
  }

  Future<void> seekTo(Duration d) async {
    _hook();
    await audio.seek(d);
    position.value = d;
  }

  /// «جرّب تاني» بعد تنزيل فشل: نفس الصلاة ونفس القارئ من الأول.
  Future<void> retryDownload() async {
    final l = _lastLink, e = _lastEntry, n = _lastName;
    if (l == null || e == null || n == null) return;
    url.value = null;
    await toggle(link: l, entry: e, name: n);
  }

  /// مصدر صوت واحد للتطبيق: أول ما الإنجيل يبدأ، صوت الأجبية يقف فورًا.
  Future<void> stopForOther() async {
    if (playing.value) await audio.pause();
  }

  bool isThis(String entry) => url.value != null && entryId.value == entry;

  /// تبديل القارئ من جوه الصلاة: نفس الصلاة، ونفس الموضع اللي واقف فيه.
  Future<void> switchReader(String name) async {
    final entry = entryId.value;
    if (entry.isEmpty) return;
    final next = agpeyaUrlFor(name, entry);
    if (next == null) return;
    final wasPlaying = playing.value;
    final keep = position.value;
    readerName = name;
    await toggle(link: next, entry: entry, name: title.value);
    if (keep > Duration.zero) await seekTo(keep);
    if (!wasPlaying) await audio.pause();
  }
}

/// توقيتات أجزاء الأجبية داخل ملف الساعة (بداية كل جزء بالمللي ثانية).
/// الملف assets/agpeya_timings.json لسه فاضي؛ أول ما تتوفر التوقيتات
/// (نفس طريقة مزامنة النص مع الصوت) بيتحط هنا والشاشة بتعلّم الجزء الشغال.
class AgpeyaTimings {
  AgpeyaTimings._();
  static Map<String, List<int>>? _cache;

  static Future<void> load() async {
    if (_cache != null) return;
    try {
      final raw = await rootBundle.loadString('assets/agpeya_timings.json');
      final map = json.decode(raw) as Map<String, dynamic>;
      _cache = map.map((k, v) => MapEntry(k, (v as List).cast<int>()));
    } catch (_) {
      _cache = {};
    }
  }

  /// بدايات الأجزاء لصلاة معيّنة، أو null لو لسه مفيش توقيتات.
  static List<int>? startsFor(String entry) => _cache?[entry];

  /// رقم الجزء اللي الصوت واقف فيه، أو -1 لو مفيش توقيتات.
  static int indexAt(String entry, Duration pos) {
    final s = startsFor(entry);
    if (s == null || s.isEmpty) return -1;
    final ms = pos.inMilliseconds;
    var i = 0;
    for (var k = 0; k < s.length; k++) {
      if (ms >= s[k]) i = k;
    }
    return i;
  }
}
