import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';


import 'app_state.dart';
import 'listen_stats.dart';
import 'offline.dart';

/// Both the reader and the ambient bed use this context: no audio focus
/// requests, so the two players mix instead of pausing each other.
/// audioplayers' AssetSource already prefixes 'assets/', so a manifest path
/// like 'assets/ambient/rain.ogg' must be trimmed or the lookup silently fails.
String assetKey(String path) =>
    path.startsWith('assets/') ? path.substring('assets/'.length) : path;

/// مصدر الصوت: ملف جوه الـAPK، أو رابط مستضاف (Cloudflare) للأصوات اللي
/// مش بتتحمل مع التطبيق.
Source ambientSource(String asset) => asset.startsWith('http')
    ? UrlSource(asset)
    : AssetSource(assetKey(asset));

AudioContext mixingContext() => AudioContext(
      android: const AudioContextAndroid(
        isSpeakerphoneOn: true,
        audioMode: AndroidAudioMode.normal,
        stayAwake: false,
        contentType: AndroidContentType.music,
        usageType: AndroidUsageType.media,
        audioFocus: AndroidAudioFocus.none,
      ),
      iOS: AudioContextIOS(
        category: AVAudioSessionCategory.playback,
        options: const {AVAudioSessionOptions.mixWithOthers},
      ),
    );

class AmbientEngine {
  AmbientEngine._();
  static final AmbientEngine instance = AmbientEngine._();

  AudioPlayer? _player;
  String? currentId;
  AudioPlayer? _player2;
  String? currentId2;

  Future<AudioPlayer> _ensure() async {
    if (_player != null) return _player!;
    final p = AudioPlayer();
    await p.setAudioContext(mixingContext());
    await p.setReleaseMode(ReleaseMode.loop);
    _player = p;
    return p;
  }

  /// 8D: الرِبل بيلف حوالين ودنه.
  /// الأصوات اللي ليها نسخة 8D جاهزة (asset8d) بنشغّل النسخة دي، والباقي
  /// بنلف الميزان وقت التشغيل بموجة جيبية.
  bool eightD = false;
  Timer? _pan;
  double _phase = 0;
  static const double _panCycleSeconds = 14;

  bool _has8dFile(String? id) =>
      id != null && (AppState.ambientById(id)?.asset8d.isNotEmpty ?? false);

  /// لف الميزان للأصوات اللي مالهاش نسخة 8D جاهزة.
  void _startPan() {
    _pan?.cancel();
    _pan = null;
    if (currentId == null) return;
    _phase = 0;
    const step = Duration(milliseconds: 120);
    _pan = Timer.periodic(step, (_) {
      _phase += (2 * math.pi) * (step.inMilliseconds / 1000) / _panCycleSeconds;
      if (_phase > 2 * math.pi) _phase -= 2 * math.pi;
      _player?.setBalance(math.sin(_phase) * 0.85);
    });
  }

  /// تبديل 8D/ثابت لازم يغيّر الصوت اللي شغّال حالًا، مش اللي جاي بس:
  /// بنعيد تحميل نفس الصوت بالنسخة الصح (8D جاهزة أو الأصلية).
  void setEightD(bool on) {
    eightD = on;
    _pan?.cancel();
    _pan = null;
    _player?.setBalance(0);
    final reload = _has8dFile(currentId);
    if (!on || reload) {
      // «ثابت» بيرجع للأصل، و«8D» لصوت له نسخة جاهزة: نعيد التحميل.
      if (currentId != null) play(currentId!, force: true);
      if (currentId2 != null) playSecond(currentId2!, force: true);
      return;
    }
    // مفيش نسخة 8D للملف ده: نلف الميزان وقت التشغيل.
    _startPan();
  }

  Future<void> play(String id, {double? volume, bool force = false}) async {
    final a = AppState.ambientById(id);
    if (a == null) {
      await stop();
      return;
    }
    // الاختيار المحفوظ (8D/ثابت) هو اللي بيحكم على طول، حتى أول تشغيل
    // بعد فتح التطبيق.
    eightD = AppState.ambient8d.value;
    final p = await _ensure();
    await p.setVolume(volume ?? AppState.ambientVolume.value);
    if (!force && currentId == id && p.state == PlayerState.playing) return;
    currentId = id;
    await p.stop();
    // 8D: بنشغّل نسخة الـ8D الجاهزة (ستيريو بدوران مكاني)، و«ثابت» بيرجع
    // للأصل. لو الصوت مالوش نسخة 8D بنلف الميزان وقت التشغيل زي الأول.
    final use8d = eightD && a.asset8d.isNotEmpty;
    await p.setSource(ambientSource(use8d ? a.asset8d : a.asset));
    await p.resume();
    if (use8d) {
      _pan?.cancel();
      _pan = null;
      await p.setBalance(0);
    } else if (eightD) {
      _startPan();
    }
  }

  Future<AudioPlayer> _ensure2() async {
    if (_player2 != null) return _player2!;
    final p = AudioPlayer();
    await p.setAudioContext(mixingContext());
    await p.setReleaseMode(ReleaseMode.loop);
    _player2 = p;
    return p;
  }

  /// الصوت التاني: بيشتغل مع الأول في نفس الوقت، وله مستوى لوحده.
  Future<void> playSecond(String id, {double? volume, bool force = false}) async {
    final a = AppState.ambientById(id);
    if (a == null) {
      await stopSecond();
      return;
    }
    final p = await _ensure2();
    await p.setVolume(volume ?? AppState.ambientVolume2.value);
    if (!force && currentId2 == id && p.state == PlayerState.playing) return;
    currentId2 = id;
    await p.stop();
    // الصوت التاني بياخد نفس معالجة الأول: 8D = نسخة الـ8D.
    final use8d = eightD && a.asset8d.isNotEmpty;
    await p.setSource(ambientSource(use8d ? a.asset8d : a.asset));
    await p.resume();
  }

  Future<void> stopSecond() async {
    currentId2 = null;
    await _player2?.stop();
  }

  Future<void> setVolume(double v) async {
    await _player?.setVolume(v);
  }

  Future<void> setVolume2(double v) async {
    await _player2?.setVolume(v);
  }

  Future<void> stop() async {
    currentId = null;
    currentId2 = null;
    _pan?.cancel();
    _pan = null;
    _player?.setBalance(0);
    await _player?.stop();
    await _player2?.stop();
  }

  Future<void> pause() async {
    await _player?.pause();
    await _player2?.pause();
  }
}

class ReaderAudio {
  // مشغّل واحد لكل التطبيق: أي تحميل جديد بيوقف اللي قبله، فمستحيل يشتغل
  // صوتين مع بعض (باج ماركو ١٦ ديسمبر: متى + لوقا شغالين في نفس الوقت).
  ReaderAudio._();
  static final ReaderAudio instance = ReaderAudio._();
  factory ReaderAudio() => instance;

  final AudioPlayer player = AudioPlayer();
  bool _statsAttached = false;
  String? _loaded;
  /// هل المصدر المحمّل حاليًا ملف على الجهاز (مش بث)؟ عشان نفس الرابط
  /// يتعاد تحميله بعد ما المستخدم ينزّله (ماركو ٢١/١٢: التحميل ماكانش
  /// بيشتغل غير بعد إعادة تشغيل).
  bool _loadedLocal = false;
  bool ready = false;

  /// بدائل بالترتيب (كوبتك فيديوز ثم سانت تكلا) بتتجرّب لو الأساسي فشل أو
  /// عدّى ٦ ثواني من غير ما يبدأ — قرار ماركو ٢٦/١٢.
  List<String> _fallbacks = const [];
  int _fallbackIndex = 0;
  bool _onFallback = false;
  Timer? _watchdog;
  static const Duration _startTimeout = Duration(seconds: 6);

  /// عدد مرات التحويل للبديل في الجلسة، وفي اللوج عشان نعرف لو بقى كتير.
  static int fallbackCount = 0;

  Future<void> load(String asset, {List<String> fallbacks = const []}) async {
    if (!_statsAttached) {
      _statsAttached = true;
      ListenStats.attach(player);
    }
    // نفس الرابط مش معناه نفس المصدر: بعد التنزيل لازم نعيد التحميل من
    // الملف المحلي بدل ما نفضل على البث القديم.
    final wantLocal =
        asset.startsWith('http') ? await OfflineStore.existing(asset) != null : false;
    if (ready && _loaded == asset && _loadedLocal == wantLocal) return;
    ready = false;
    // أوقف أي حاجة شغالة قبل ما نحمّل ملف جديد.
    try {
      await player.stop();
    } catch (_) {}
    await player.setAudioContext(mixingContext());
    await player.setReleaseMode(ReleaseMode.stop);
    _watchdog?.cancel();
    _fallbacks = fallbacks;
    _fallbackIndex = 0;
    _onFallback = false;
    final local = asset.startsWith('http') ? await OfflineStore.existing(asset) : null;
    final src = local != null
        ? DeviceFileSource(local.path) as Source
        : asset.startsWith('http')
            ? UrlSource(asset) as Source
            : AssetSource(assetKey(asset)) as Source;
    try {
      await player.setSource(src).timeout(_startTimeout);
    } catch (e) {
      // فشل التحميل الأساسي (شبكة/٤٠٤/٥٠٠/مهلة): جرّب البديل فورًا.
      if (!await _useFallback('$e')) rethrow;
    }
    _loaded = asset;
    _loadedLocal = local != null;
    ready = true;
  }

  /// يحوّل للتشغيل من لينك سانت تكلا ويسجّل الحدث. بيرجع true لو نجح.
  Future<bool> _useFallback(String reason) async {
    while (_fallbackIndex < _fallbacks.length) {
      final url = _fallbacks[_fallbackIndex++];
      fallbackCount++;
      debugPrint(
          '[audio] primary failed ($reason) → fallback #$_fallbackIndex: $url');
      try {
        await player.stop();
      } catch (_) {}
      try {
        await player.setSource(UrlSource(url)).timeout(_startTimeout);
        _loaded = url;
        _loadedLocal = false;
        ready = true;
        await player.resume();
        return true;
      } catch (e) {
        debugPrint('[audio] fallback #$_fallbackIndex failed: $e');
      }
    }
    _onFallback = true;
    return false;
  }

  Future<void> play() async {
    await player.resume();
    // لو الصوت ما بدأش خلال ٦ ثواني (سيرفر واقف أو بطيء)، حوّل للبديل.
    _watchdog?.cancel();
    if (_fallbacks.isEmpty || _onFallback) return;
    _watchdog = Timer(_startTimeout, () async {
      if (player.state == PlayerState.playing) return;
      final pos = await player.getCurrentPosition();
      if (pos != null && pos > const Duration(milliseconds: 300)) return;
      await _useFallback('no playback after 6s');
    });
  }

  Future<void> pause() async => player.pause();

  Future<void> seek(Duration d) async => player.seek(d);

  /// إيقاف فوري (بيستخدم لما المستخدم يسيب شاشة القراءة).
  Future<void> stop() async {
    _watchdog?.cancel();
    try {
      await player.stop();
    } catch (_) {}
    ready = false;
    _loaded = null;
    _loadedLocal = false;
  }

  Future<void> dispose() async => stop();
}
