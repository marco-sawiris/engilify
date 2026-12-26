
import 'dart:convert' show jsonDecode;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart';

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

  /// المشغّل الحقيقي بيتعمل أول ما حد يشغّل صوت — مش مع مجرد فتح الشاشة
  /// (الشاشات بتقرا الـnotifiers بس، والرندر مايلمسش الصوت).
  late final ReaderAudio audio = ReaderAudio();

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

  /// الساعات المتخزّنة على الجهاز (جاهز أوفلاين).
  final ValueNotifier<Set<String>> localLinks = ValueNotifier(<String>{});

  /// عدّاد بيزيد كل ما تسجيل ساعة يخلص — شاشة القراءة بتسمعه وتنقل
  /// للساعة اللي بعدها وتكمّل لوحدها (ماركو ٢١/١٢: «يكمّل لنهاية الصلاة»).
  final ValueNotifier<int> finished = ValueNotifier<int>(0);

  /// الساعة اللي بتتشغّل بث مباشر دلوقتي (من غير تحميل).
  final ValueNotifier<String?> streamingLink = ValueNotifier(null);

  /// بيتحرك لما فحص الساعة يخلص، عشان الشاشة تعرض الحجم والاختيار.
  final ValueNotifier<int> probeTick = ValueNotifier(0);

  String? _lastLink;
  String? _lastEntry;
  String? _lastName;

  /// روابط الساعات للقارئ المختار: entryId -> url (بتتحدّث من قايمة الأجبية).
  Map<String, String> links = {};
  String readerName = '';

  /// لو المستخدم فتح جزء معيّن قبل التشغيل: التشغيل يبدأ من الجزء ده مش من
  /// آخر موضع محفوظ. بيتصفّر بعد أول استخدام.
  int? startAtMs;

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
      finished.value = finished.value + 1;
    });
  }

  /// يشغّل ساعة: بتنزيل (مرة واحدة وتشتغل أوفلاين) أو بث مباشر من غير تحميل.
  /// مفيش تنزيل بيبدأ لوحده: المستخدم هو اللي بيدوس.
  Future<void> _start({
    required String link,
    required String entry,
    required String name,
    required bool download,
  }) async {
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
    streamingLink.value = null;
    if (download && link.startsWith('http') && OfflineStore.allowed(link)) {
      var have = await OfflineStore.existing(link);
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
        have = await OfflineStore.existing(link);
      }
      if (have != null) {
        _markLocal(link);
        OfflineStore.totalOf(link).value = await have.length();
        // سطر «بتتنزّل مرة واحدة» بيتعرض أول مرة بس.
        AppState.prefs.setBool('agpeya_dl_note_seen', true);
      }
    } else if (link.startsWith('http')) {
      // بث مباشر: السيرفر مابيدعمش Range، فمفيش مدة ولا تمرير في البث.
      streamingLink.value = link;
    }
    await audio.load(link, fallbacks: agpeyaFallbacks(link));
    final d = await audio.player.getDuration();
    if (d != null && d.inMilliseconds > 0) duration.value = d;
    // نرجع لآخر موضع اتوقفنا فيه، أو لبداية الساعة لو الملف فيه أكتر من صلاة.
    // ولو المستخدم فتح جزء معيّن قبل التشغيل، بنبدأ من أول الجزء ده.
    final off = kAgpeyaStartOffsets[link] ?? 0;
    final saved = AppState.prefs.getInt(_posKey(entry)) ?? 0;
    final total = d?.inMilliseconds ?? 0;
    final req = startAtMs;
    startAtMs = null;
    final target = agpeyaPlayTarget(
      saved: saved,
      offset: off,
      total: total,
      requested: req,
    );
    if (target > 0) {
      await audio.seek(Duration(milliseconds: target));
      position.value = Duration(milliseconds: target);
      _lastSaved = target;
    }
    await audio.play();
  }

  void _markLocal(String link) {
    if (!localLinks.value.contains(link)) {
      localLinks.value = {...localLinks.value, link};
    }
  }

  /// فحص ساعة قبل ما تتشغّل: متخزنة على الجهاز ولا لأ، وحجمها لو معروف.
  Future<void> probe(String link) async {
    if (!link.startsWith('http') || !OfflineStore.allowed(link)) return;
    final have = await OfflineStore.existing(link);
    if (have != null) {
      _markLocal(link);
      if (OfflineStore.totalOf(link).value == null) {
        OfflineStore.totalOf(link).value = await have.length();
      }
    } else {
      await OfflineStore.probeSize(link);
    }
    probeTick.value++;
  }

  /// زرار التشغيل العادي: الساعة المتخزّنة بتشتغل من الجهاز، وغيرها بث مباشر.
  Future<void> toggle({required String link, required String entry, required String name}) =>
      _start(link: link, entry: entry, name: name, download: localLinks.value.contains(link));

  /// «نزّل الساعة»: تنزيل بدوس المستخدم، وبعدين تشغيل من الجهاز.
  Future<void> downloadAndPlay({required String link, required String entry, required String name}) =>
      _start(link: link, entry: entry, name: name, download: true);

  /// «اسمع من غير تحميل»: بث مباشر فورًا من غير تنزيل.
  Future<void> playStreaming({required String link, required String entry, required String name}) =>
      _start(link: link, entry: entry, name: name, download: false);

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
    await downloadAndPlay(link: l, entry: e, name: n);
  }

  /// مصدر صوت واحد للتطبيق: أول ما الإنجيل يبدأ، صوت الأجبية يقف فورًا.
  Future<void> stopForOther() async {
    if (playing.value) await audio.pause();
  }

  bool isThis(String entry) => url.value != null && entryId.value == entry;

  /// تبديل القارئ من جوه الصلاة: نفس الصلاة، ونفس الموضع اللي واقف فيه.
  Future<void> switchReader(String name) async {
    final entry = entryId.value;
    // قبل أول تشغيل مفيش عنصر شغال: بنحفظ اختيار القارئ بس، والتشغيل الجاي
    // بيستخدمه. قبل كده كان بيرجع ويسيب الاختيار على القارئ القديم.
    if (entry.isEmpty) {
      readerName = name;
      return;
    }
    final next = agpeyaUrlFor(name, entry);
    if (next == null) return;
    final wasPlaying = playing.value;
    final keep = position.value;
    final wasStreaming = streamingLink.value != null;
    readerName = name;
    await _start(
      link: next,
      entry: entry,
      name: title.value,
      download: !wasStreaming || localLinks.value.contains(next),
    );
    if (keep > Duration.zero) await seekTo(keep);
    if (!wasPlaying) await audio.pause();
  }
}

/// توقيتات أجزاء الأجبية داخل ملف الساعة (بداية كل جزء بالمللي ثانية).
/// الملف assets/agpeya_timings.json فيه أرقام لبعض الساعات، لكنها مش متقاسة
/// لكل قارئ وطلعت مش مطابقة للتسجيلات، فالشاشة مش بتعتمد عليها دلوقتي
/// وبتستخدم التقدير من طول نص كل جزء (زي وضع التقدير في شاشة القراءة).
/// من فين يبدأ التشغيل: الجزء اللي المستخدم فتحه لو موجود، وإلا آخر موضع
/// محفوظ، وإلا بداية الساعة. (فنكشن نقي عشان يتختبر من غير صوت.)
int agpeyaPlayTarget({
  required int saved,
  required int offset,
  required int total,
  int? requested,
}) {
  if (requested != null && requested > 0 && (total <= 0 || requested < total - 3000)) {
    return requested;
  }
  var target = saved > offset ? saved : offset;
  if (total > 0 && target >= total - 3000) target = offset;
  return target;
}

/// قايمة بدايات البلوكات (فقرة لكل عنصر) لساعة، أو null لو مفيش قايمة
/// مطابقة لعدد الفقرات المعروضة. الأولوية للتوقيتات المقاسة للتسجيل الشغال،
/// وبعدها القايمة العامة في الملف. الطول لازم يطابق بالظبط — أي قايمة بطول
/// تاني بترفض، مفيش قص ولا تمديد ولا تقدير.
List<int>? agpeyaBlockStarts({
  required int paragraphCount,
  List<int>? byAudio,
  List<int>? fromFile,
}) {
  if (paragraphCount <= 0) return null;
  if (byAudio != null && byAudio.length == paragraphCount) return byAudio;
  if (fromFile != null && fromFile.length == paragraphCount) return fromFile;
  return null;
}

class AgpeyaTimings {
  AgpeyaTimings._();

  /// تقدير بداية كل جزء من غير توقيتات متقاسة: كل جزء بياخد من مدة الملف
  /// بنسبة طول نصه. بيرجع null لو المدة مش معروفة (بث مباشر من غير مدة).
  static List<int>? estimateStarts(List<int> weights, int totalMs) {
    if (totalMs <= 0 || weights.isEmpty) return null;
    var total = 0;
    for (final w in weights) {
      total += w > 0 ? w : 1;
    }
    if (total <= 0) return null;
    final out = <int>[];
    var acc = 0;
    for (final w in weights) {
      out.add((acc / total * totalMs).round());
      acc += w > 0 ? w : 1;
    }
    return out;
  }

  static Map<String, dynamic>? _raw;

  /// تحميل توقيتات الأجبية المقاسة (assets/agpeya_timings.json).
  /// الشكل: `agpeya-<hour>` قايمة عامة، و`agpeya-<hour>__by_audio` خريطة
  /// مفتاحها مسار التسجيل (barsoum/01.opus) وقيمتها نفس القايمة متقاسة
  /// للتسجيل ده. القيمة -1 معناها «الجزء ده ملوش توقيت».
  /// أي فشل في القراءة بيسيب الماب فاضي، والتطبيق بيرجع للتقدير من طول النص.
  static Future<void> load() async {
    if (_raw != null) return;
    try {
      final raw = await rootBundle.loadString('assets/agpeya_timings.json');
      final map = jsonDecode(raw);
      _raw = map is Map<String, dynamic> ? map : <String, dynamic>{};
    } catch (_) {
      _raw = <String, dynamic>{};
    }
  }

  /// مفتاح التسجيل من رابطه: آخر جزئين من المسار (barsoum/01.opus).
  static String? audioKeyOf(String url) {
    if (url.isEmpty) return null;
    final path = Uri.tryParse(url)?.path ?? url;
    final segs = path.split('/').where((s) => s.isNotEmpty).toList();
    if (segs.isEmpty) return null;
    if (segs.length == 1) return segs.first;
    return '${segs[segs.length - 2]}/${segs.last}';
  }

  /// قايمة أرقام من JSON، أو null لو الشكل مش سليم (عنصر مش رقم).
  /// ضمان إن التوقيت مايرجعش لورا: أي قيمة أقل من اللي قبلها بتترفع ليه
  /// (في ملف night3/boles ظهرت قيمتين متعاكستين بفارق ١٫٤ ثانية من القياس).
  static List<int>? _ints(Object? v) {
    if (v is! List) return null;
    final out = <int>[];
    var last = -1;
    for (final e in v) {
      if (e is! num) return null;
      var t = e.toInt();
      if (t >= 0 && t < last) t = last;
      if (t >= 0) last = t;
      out.add(t);
    }
    return out;
  }

  /// فيه خريطة توقيتات مربوطة بتسجيل معيّن للساعة دي؟
  static bool hasAudioMap(String entry) {
    final m = _raw?['${entry}__by_audio'];
    return m is Map && m.isNotEmpty;
  }

  /// توقيتات ساعة معيّنة للتسجيل اللي شغال.
  ///
  /// لو الملف فيه خريطة `__by_audio`، التوقيتات بترجع فقط لما التسجيل الشغال
  /// يكون هو نفسه اللي اتقاس — غير كده null، ومفيش أي توقيتات تتطبق على
  /// تسجيل تاني. ولو مفيش خريطة (الساعات القديمة) بترجع القايمة العامة.
  static List<int>? blockStartsFor(String entry, String url) {
    final raw = _raw;
    if (raw == null) return null;
    final byAudio = raw['${entry}__by_audio'];
    if (byAudio is Map) {
      if (byAudio.isEmpty) return _ints(raw[entry]);
      final key = audioKeyOf(url);
      if (key == null) return null;
      return _ints(byAudio[key]);
    }
    return _ints(raw[entry]);
  }

  /// مفاتيح التسجيلات المقاسة للساعة دي (barsoum/01.opus ...)، فاضية لو مفيش.
  static List<String> audioKeysFor(String entry) {
    final m = _raw?['${entry}__by_audio'];
    if (m is! Map) return const [];
    return m.keys.map((k) => k.toString()).toList();
  }

  /// بدايات الأجزاء لصلاة معيّنة (القايمة العامة)، أو null لو لسه مفيش توقيتات.
  static List<int>? startsFor(String entry) {
    final raw = _raw;
    if (raw == null) return null;
    return _ints(raw[entry]);
  }

  /// رقم الجزء اللي الصوت واقف فيه، أو -1 لو مفيش توقيتات.
  /// القيمة -1 في الملف معناها «الجزء ده ملوش توقيت» — بنتخطاها خالص،
  /// عشان منعلّمش جزء غلط ومنقفزش عليه.
  static int indexAt(String entry, Duration pos) {
    final s = startsFor(entry);
    if (s == null || s.isEmpty) return -1;
    return indexIn(s, pos.inMilliseconds);
  }

  /// رقم الجزء اللي الموضع ده واقف فيه داخل قايمة بدايات. القيم السالبة
  /// (-1 = الجزء ملوش توقيت) بتتخطى خالص، عشان التظليل ما يعلقش على آخر جزء.
  static int indexIn(List<int> s, int ms) {
    if (s.isEmpty) return -1;
    var i = -1;
    for (var k = 0; k < s.length; k++) {
      if (s[k] < 0) continue;
      if (ms >= s[k]) i = k;
    }
    return i;
  }
}
