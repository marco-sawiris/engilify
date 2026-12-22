import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';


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

  /// 8D: الرِبل بيلف حوالين ودنه — بنحرّك الميزان يمين/شمال بموجة جيبية.
  /// ده في المشغّل مش في الملف: نفس الملف الصوتي، مفيش نسخة تانية منه.
  bool eightD = false;
  Timer? _pan;
  double _phase = 0;
  static const double _panCycleSeconds = 14;

  void setEightD(bool on) {
    eightD = on;
    _pan?.cancel();
    _pan = null;
    if (!on) {
      _player?.setBalance(0);
      return;
    }
    if (currentId == null) return;
    // الصوت ده ليه نسخة 8D جاهزة؟ يبقى الدوران متسجّل في الملف نفسه،
    // ولف الميزان هنا هيبقى لف مرتين — فبنوقف اللف.
    final a = AppState.ambientById(currentId!);
    if (a != null && a.asset8d.isNotEmpty) {
      _player?.setBalance(0);
      return;
    }
    _phase = 0;
    const step = Duration(milliseconds: 120);
    _pan = Timer.periodic(step, (_) {
      _phase += (2 * math.pi) * (step.inMilliseconds / 1000) / _panCycleSeconds;
      if (_phase > 2 * math.pi) _phase -= 2 * math.pi;
      _player?.setBalance(math.sin(_phase) * 0.85);
    });
  }

  Future<void> play(String id, {double? volume}) async {
    final a = AppState.ambientById(id);
    if (a == null) {
      await stop();
      return;
    }
    final p = await _ensure();
    await p.setVolume(volume ?? AppState.ambientVolume.value);
    if (currentId == id && p.state == PlayerState.playing) return;
    currentId = id;
    await p.stop();
    // 8D: بنشغّل نسخة الـ8D الجاهزة (ستيريو بدوران مكاني)، و«ثابت» بيرجع
    // للأصل. لو الصوت مالوش نسخة 8D بنلف الميزان وقت التشغيل زي الأول.
    final use8d = eightD && a.asset8d.isNotEmpty;
    await p.setSource(ambientSource(use8d ? a.asset8d : a.asset));
    await p.resume();
    if (eightD) setEightD(true);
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
  Future<void> playSecond(String id, {double? volume}) async {
    final a = AppState.ambientById(id);
    if (a == null) {
      await stopSecond();
      return;
    }
    final p = await _ensure2();
    await p.setVolume(volume ?? AppState.ambientVolume2.value);
    if (currentId2 == id && p.state == PlayerState.playing) return;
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

  Future<void> load(String asset) async {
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
    final local = asset.startsWith('http') ? await OfflineStore.existing(asset) : null;
    await player.setSource(local != null
        ? DeviceFileSource(local.path)
        : asset.startsWith('http')
            ? UrlSource(asset)
            : AssetSource(assetKey(asset)));
    _loaded = asset;
    _loadedLocal = local != null;
    ready = true;
  }

  Future<void> play() async {
    await player.resume();
  }

  Future<void> pause() async => player.pause();

  Future<void> seek(Duration d) async => player.seek(d);

  /// إيقاف فوري (بيستخدم لما المستخدم يسيب شاشة القراءة).
  Future<void> stop() async {
    try {
      await player.stop();
    } catch (_) {}
    ready = false;
    _loaded = null;
    _loadedLocal = false;
  }

  Future<void> dispose() async => stop();
}
