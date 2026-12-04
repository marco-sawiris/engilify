import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../app_state.dart';
import '../audio.dart';
import '../reading_plan.dart' show arNum;
import '../widgets.dart';

/// «تراتيل»: ٥١ مزمور بصوت القمص برسوم إسحق، بتتبث من الاستضافة (مش مضمّنة في التطبيق).
const String kTaratilBase = 'https://engilify-psalms.pages.dev/hymns/';
const int kTaratilCount = 51;
String taratilUrl(int n) => '$kTaratilBase${n.toString().padLeft(3, '0')}.mp3';

class TaratilScreen extends StatefulWidget {
  const TaratilScreen({super.key});

  @override
  State<TaratilScreen> createState() => _TaratilScreenState();
}

class _TaratilScreenState extends State<TaratilScreen> {
  final ReaderAudio _a = ReaderAudio();
  final List<StreamSubscription> _subs = [];
  int? _cur;
  bool _playing = false;
  bool _loading = false;
  bool _failed = false;
  Duration _pos = Duration.zero, _dur = Duration.zero;

  @override
  void initState() {
    super.initState();
    _subs.add(_a.player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _playing = s == PlayerState.playing);
    }));
    _subs.add(_a.player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _pos = p);
    }));
    _subs.add(_a.player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _dur = d);
    }));
    _subs.add(_a.player.onPlayerComplete.listen((_) {
      final c = _cur;
      if (c != null && c < kTaratilCount) _play(c + 1);
    }));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _a.dispose();
    super.dispose();
  }

  Future<void> _play(int n) async {
    if (_cur == n && _a.ready && !_failed) {
      _playing ? await _a.pause() : await _a.play();
      return;
    }
    setState(() {
      _cur = n;
      _loading = true;
      _failed = false;
      _pos = Duration.zero;
      _dur = Duration.zero;
    });
    try {
      await _a.load(taratilUrl(n));
      await _a.play();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
    if (mounted) setState(() => _loading = false);
  }

  String _fmt(Duration d) {
    final m = d.inMinutes, s = d.inSeconds % 60;
    return '${arNum(m)}:${arNum(s).padLeft(2, '٠')}';
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        glow: true,
        child: SafeArea(
          child: Column(children: [
            TopBar(title: 'تراتيل', color: fg),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
              child: Text('٥١ مزمور بصوت القمص برسوم إسحق. بتتبث من الإنترنت.',
                  style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 12.5)),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: kTaratilCount,
                itemBuilder: (_, i) {
                  final n = i + 1;
                  final on = _cur == n;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _play(n),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: on ? cyan.withValues(alpha: 0.14) : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: on ? cyan.withValues(alpha: 0.6) : Colors.white.withValues(alpha: 0.10)),
                        ),
                        child: Row(children: [
                          Icon(on && _playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: cyan, size: 26),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text('المزمور ${arNum(n)}',
                                style: TextStyle(color: fg, fontSize: 15.5, fontWeight: on ? FontWeight.w800 : FontWeight.w600)),
                          ),
                          if (on && _loading) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                          if (on && _failed) Text('تعذّر التشغيل', style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 12)),
                        ]),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_cur != null)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                color: Colors.black.withValues(alpha: 0.35),
                child: Row(children: [
                  Text(_fmt(_pos), style: TextStyle(color: fg, fontSize: 12)),
                  Expanded(
                    child: Slider(
                      value: _dur.inMilliseconds == 0 ? 0 : _pos.inMilliseconds.clamp(0, _dur.inMilliseconds).toDouble(),
                      max: _dur.inMilliseconds == 0 ? 1 : _dur.inMilliseconds.toDouble(),
                      activeColor: cyan,
                      onChanged: (v) => _a.seek(Duration(milliseconds: v.round())),
                    ),
                  ),
                  Text(_fmt(_dur), style: TextStyle(color: fg, fontSize: 12)),
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}
