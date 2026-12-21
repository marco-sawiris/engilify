import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../newui/glass_button.dart';
import '../glass_core/glass_core.dart';
import '../newui/tokens.dart' show Nx;

/// شاشة تشخيص الفيديو: معزولة تمامًا، من غير بلور ولا زجاج ولا صوت محيطي.
class VideoDiagScreen extends StatefulWidget {
  const VideoDiagScreen({super.key});

  @override
  State<VideoDiagScreen> createState() => _VideoDiagScreenState();
}

class _VideoDiagScreenState extends State<VideoDiagScreen> {
  static const assets = ['assets/vid/fire.mp4', 'assets/vid/icon.mp4', 'assets/vid/nightrain.mp4'];
  String asset = assets[0];
  bool platformView = false;
  bool loop = true;
  VideoPlayerController? c;
  String status = 'not started';
  String? error;
  int ticks = 0;
  Duration lastPos = Duration.zero;
  Timer? timer;
  bool dot = false;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final v = c?.value;
      if (v != null && v.isInitialized && v.position != lastPos) {
        lastPos = v.position;
        ticks++;
        dot = !dot;
      }
      if (mounted) setState(() {});
    });
  }

  Future<void> _open() async {
    final old = c;
    c = null;
    await old?.dispose();
    setState(() {
      status = 'initializing...';
      error = null;
      ticks = 0;
      lastPos = Duration.zero;
    });
    final n = VideoPlayerController.asset(
      asset,
      viewType: platformView ? VideoViewType.platformView : VideoViewType.textureView,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    try {
      await n.initialize();
      await n.setLooping(loop);
      await n.setVolume(0);
      await n.play();
      c = n;
      status = 'initialized + play() called';
    } catch (e) {
      error = '$e';
      status = 'init FAILED';
      await n.dispose();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    timer?.cancel();
    c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GlassFrozen(child: _buildFrozen(context));

  Widget _buildFrozen(BuildContext context) {
    final v = c?.value;
    final err = error ?? (v != null && v.hasError ? v.errorDescription : null);
    const mono = TextStyle(color: Colors.white, fontSize: 12, height: 1.5, fontFamily: 'Cairo');
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, title: const Text('Video diagnostic', style: TextStyle(fontSize: 16))),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          AspectRatio(
            aspectRatio: 9 / 16,
            child: Container(
              color: const Color(0xFF222222),
              // نفس تأطير التطبيق: الارتفاع كامل والعرض بيتقص، عشان المعاينة هنا
              // تشبه اللي بيحصل في الشاشات فعلاً وميحصلش تمديد للفيديو.
              child: (c != null && v!.isInitialized)
                  ? FittedBox(
                      fit: BoxFit.fitHeight,
                      clipBehavior: Clip.hardEdge,
                      child: SizedBox(
                        width: v.size.width,
                        height: v.size.height,
                        child: VideoPlayer(c!),
                      ),
                    )
                  : const Center(child: Text('no video', style: mono)),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final a in assets)
              ChoiceChip(
                label: Text(a.split('/').last, style: const TextStyle(fontSize: 12)),
                selected: asset == a,
                onSelected: (_) => setState(() => asset = a),
              ),
          ]),
          SwitchListTile(
            dense: true,
            activeColor: Nx.cyan,
            activeTrackColor: Nx.cyan.withValues(alpha: 0.35),
            inactiveThumbColor: Colors.white70,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.12),
            value: platformView,
            onChanged: (x) => setState(() => platformView = x),
            title: Text(platformView ? 'view: PlatformView (SurfaceView)' : 'view: Texture (default)', style: mono),
          ),
          SwitchListTile(dense: true, activeColor: Nx.cyan, activeTrackColor: Nx.cyan.withValues(alpha: 0.35), inactiveThumbColor: Colors.white70, inactiveTrackColor: Colors.white.withValues(alpha: 0.12), value: loop, onChanged: (x) => setState(() => loop = x), title: const Text('looping', style: mono)),
          Row(children: [
            NxButton(label: 'Open + play', onTap: _open),
            const SizedBox(width: 8),
            NxButton(
              label: v?.isPlaying == true ? 'Pause' : 'Play',
              onTap: (v != null && v.isInitialized) ? () => v.isPlaying ? c!.pause() : c!.play() : null,
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Container(width: 16, height: 16, color: ticks == 0 ? Colors.grey : (dot ? Colors.greenAccent : Colors.green.shade900)),
            const SizedBox(width: 8),
            Text(ticks == 0 ? 'frames NOT advancing' : 'frames advancing ($ticks)', style: mono),
          ]),
          const SizedBox(height: 6),
          Text(
            'status: $status\n'
            'asset: $asset\n'
            'plugin: video_player 2.10.1 / android 2.9.5\n'
            'initialized: ${v?.isInitialized}  playing: ${v?.isPlaying}  buffering: ${v?.isBuffering}\n'
            'position: ${v?.position}\nduration: ${v?.duration}\nsize: ${v?.size}\n'
            'looping: ${v?.isLooping}',
            style: mono,
          ),
          if (err != null) Text('\nERROR: $err', style: mono.copyWith(color: Colors.redAccent)),
        ]),
      ),
    );
  }
}
