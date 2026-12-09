import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'screens/video_diag_screen.dart';


import 'app_state.dart';

/// Image surface shared by portraits, thumbnails and artwork throughout the app.
class GlassImageFrame extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final double radius;
  final bool circular;
  final bool selected;

  const GlassImageFrame({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.radius = 20,
    this.circular = false,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final shape = BoxShape.rectangle;
    final decoration = BoxDecoration(
      shape: circular ? BoxShape.circle : shape,
      borderRadius: circular ? null : BorderRadius.circular(radius),
      border: Border.all(
        color: selected ? cyan.withValues(alpha: 0.88) : glassEdge.withValues(alpha: 0.48),
        width: selected ? 1.8 : 1,
      ),
      gradient: LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          Colors.white.withValues(alpha: 0.10),
          Colors.white.withValues(alpha: 0.015),
          cyan.withValues(alpha: selected ? 0.07 : 0.025),
        ],
      ),
      boxShadow: selected
          ? [BoxShadow(color: cyan.withValues(alpha: 0.18), blurRadius: 16, spreadRadius: 1)]
          : null,
    );

    final surface = Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: circular ? BoxShape.circle : BoxShape.rectangle,
                borderRadius: circular ? null : BorderRadius.circular(radius),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [
                    Colors.white.withValues(alpha: 0.13),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(child: DecoratedBox(decoration: decoration)),
        ),
      ],
    );

    return SizedBox(
      width: width,
      height: height,
      child: circular
          ? ClipOval(child: surface)
          : ClipRRect(borderRadius: BorderRadius.circular(radius), child: surface),
    );
  }
}

/// Compact glass icon control with a fine highlight and restrained cyan edge.
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final String? tooltip;

  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 44,
    this.iconSize = 20,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.34);
    final control = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: onTap == null ? 0.045 : 0.14),
                    navy.withValues(alpha: 0.48),
                    Colors.white.withValues(alpha: 0.035),
                  ],
                ),
                border: Border.all(
                  color: onTap == null ? glassBorder : glassBorderHi,
                ),
                boxShadow: [
                  BoxShadow(
                    color: cyan.withValues(alpha: onTap == null ? 0.0 : 0.055),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: onTap == null ? Colors.white38 : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? control : Tooltip(message: tooltip!, child: control);
  }
}

/// Animated Coptic-reading mark used while the local library is prepared.
class SplashLoader extends StatefulWidget {
  final double size;
  const SplashLoader({super.key, this.size = 76});

  @override
  State<SplashLoader> createState() => _SplashLoaderState();
}

class _SplashLoaderState extends State<SplashLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1850),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Transform.rotate(
        angle: _controller.value * math.pi * 2,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _SplashRingPainter(_controller.value),
            child: Center(
              child: Transform.rotate(
                angle: -_controller.value * math.pi * 2,
                child: Icon(Icons.auto_stories_rounded, size: widget.size * 0.42, color: cyan),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashRingPainter extends CustomPainter {
  final double progress;
  const _SplashRingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 3;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Colors.white.withValues(alpha: 0.13);
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = cyan.withValues(alpha: 0.92);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 1.22, false, arc);

    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.22);
    canvas.drawCircle(center, radius - 7, inner);
  }

  @override
  bool shouldRepaint(_SplashRingPainter oldDelegate) => oldDelegate.progress != progress;
}

/// Progress track shared by reading plans and reading statistics.
class GlassProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Color color;

  const GlassProgressBar({
    super.key,
    required this.value,
    this.height = 6,
    this.color = cyan,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: Colors.white.withValues(alpha: 0.12)),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: value.clamp(0.0, 1.0).toDouble(),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(height),
                    boxShadow: [
                      BoxShadow(color: color.withValues(alpha: 0.22), blurRadius: 8),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final double strength;
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 28,
    this.strength = 1,
  });

  @override
  Widget build(BuildContext context) {
    final t = strength.clamp(0.0, 1.5);
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: midnight.withValues(alpha: 0.34),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 9 * t, sigmaY: 9 * t),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: r,
                    color: glassFill,
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        Colors.white.withValues(alpha: 0.075),
                        glassFill.withValues(alpha: 0.72),
                        midnight.withValues(alpha: 0.34),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 1,
                right: 1,
                top: 1,
                height: radius * 0.9,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.085),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: r,
                      border: Border.all(color: glassBorder, width: 1),
                    ),
                  ),
                ),
              ),
              Container(padding: padding, child: child),
            ],
          ),
        ),
      ),
    );
  }
}


/// زرار "عدسة زجاج سائلة": تعبئة شفافة + لمعة علوية + حلقة قوية + بادج دائري.
/// Primary liquid-glass action used for prominent navigation and actions.
class GlassButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final double height;
  final double width;

  const GlassButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.height = appButtonHeight,
    this.width = 172,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Container(
                width: width,
                height: height,
                padding: EdgeInsetsDirectional.only(start: height * 0.92, end: 14),
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.11),
                      glassFill.withValues(alpha: 0.92),
                      midnight.withValues(alpha: 0.24),
                    ],
                  ),
                  border: Border.all(color: glassBorderHi),
                  boxShadow: [
                    BoxShadow(
                      color: cyan.withValues(alpha: 0.075),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PositionedDirectional(
                      start: 0,
                      child: Container(
                        width: height * 0.72,
                        height: height * 0.72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: midnight.withValues(alpha: 0.58),
                          border: Border.all(color: cyan.withValues(alpha: 0.42)),
                        ),
                        child: Icon(icon, size: height * 0.36, color: Colors.white),
                      ),
                    ),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: height * 0.6,
                      right: height * 0.6,
                      child: Container(
                        height: height * 0.28,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(height / 2)),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.28),
                              Colors.white.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BgBackdrop extends StatelessWidget {
  final BgTheme bg;
  final Widget child;
  final bool glow;
  const BgBackdrop({super.key, required this.bg, required this.child, this.glow = false});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (bg.video != null)
          VideoBackdrop(asset: bg.video!, poster: bg.asset)
        else if (bg.asset != null)
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: Image.asset(bg.asset!, fit: BoxFit.cover),
          )
        else
          Container(color: bg.color ?? deepNavy),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: bg.light
                  ? [
                      Colors.white.withValues(alpha: 0.42 * bg.scrim),
                      Colors.white.withValues(alpha: 0.80 * bg.scrim)
                    ]
                  : [
                      Colors.black.withValues(alpha: (bg.video != null ? 0.74 : 0.46) * bg.scrim),
                      Colors.black.withValues(alpha: (bg.video != null ? 0.92 : 0.84) * bg.scrim)
                    ],
            ),
          ),
        ),
        if (glow) const CyanGlow(alignment: Alignment.topCenter, size: 460, opacity: 0.20),
        child,
      ],
    );
  }
}

/// Accent colour for the current background: gold only where it contrasts.
/// Warm golden scenes (candles, fire, bokeh) get a neutral near-white instead.
Color accentOn(BgTheme bg) => bg.warm ? const Color(0xFFEDEFF2) : cyan;

Color accentNow() => accentOn(AppState.bgById(AppState.bgId.value));

Color textOn(BgTheme bg, {double alpha = 1}) =>
    (bg.light ? const Color(0xFF0B1220) : lbni).withValues(alpha: alpha);

Color subtleOn(BgTheme bg) => bg.light ? const Color(0xFF0B1220).withValues(alpha: 0.65) : lbni.withValues(alpha: 0.72);

class TopBar extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  final Color color;
  const TopBar({super.key, required this.title, this.actions = const [], this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GlassIconButton(
          icon: Icons.arrow_back_ios_new,
          onTap: () => Navigator.pop(context),
          size: 42,
          iconSize: 18,
          tooltip: 'رجوع',
        ),
        Expanded(
          child: Text(title,
              style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right),
        ),
        ...actions,
      ],
    );
  }
}

/// Frosted sheet used by every bottom picker, so the photo behind stays visible.
class GlassSheet extends StatelessWidget {
  final Widget child;
  const GlassSheet({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.20),
                Colors.white.withValues(alpha: 0.09),
              ],
            ),
            border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.28))),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Looping, silent, cropped video background. Falls back to its poster still
/// while the first frame decodes and if the platform refuses to play.
class VideoBackdrop extends StatefulWidget {
  final String asset;
  final String? poster;
  const VideoBackdrop({super.key, required this.asset, this.poster});

  @override
  State<VideoBackdrop> createState() => _VideoBackdropState();
}

/// متحكم واحد مشترك لكل شاشات التطبيق: بيتفتح مرة واحدة ويفضل شغال،
/// فمفيش وميض أو رجوع للصورة الثابتة مع كل تنقل بين الشاشات.
class _SharedVideo {
  /// آخر خطأ تشغيل (بيظهر على الشاشة عشان نعرف السبب على الجهاز).
  static final ValueNotifier<String?> error = ValueNotifier(null);

  static final Map<String, VideoPlayerController> _map = {};
  static final Map<String, Future<VideoPlayerController?>> _pending = {};

  static Future<VideoPlayerController?> get(String asset) {
    final ok = _map[asset];
    if (ok != null && ok.value.isInitialized && !ok.value.hasError) return Future.value(ok);
    return _pending[asset] ??= _open(asset);
  }

  static Future<VideoPlayerController?> _open(String asset) async {
    for (var i = 0; i < 3; i++) {
      final c = VideoPlayerController.asset(asset,
          videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true));
      try {
        await c.initialize();
        await c.setLooping(true);
        await c.setVolume(0);
        await c.play();
        _map[asset] = c;
        _pending.remove(asset);
        error.value = null;
        Future<void>.delayed(const Duration(seconds: 4), () {
          if (c.value.isInitialized && c.value.position == Duration.zero) {
            error.value = 'video initialized but not advancing: playing=${c.value.isPlaying} size=${c.value.size}';
          }
        });
        c.addListener(() {
          if (c.value.hasError) error.value = 'video error: ${c.value.errorDescription}';
        });
        return c;
      } catch (e) {
        error.value = 'video init [vp 2.10.1/android 2.9.5] $asset: $e';
        debugPrint('video init failed ($asset): $e');
        await c.dispose();
        await Future<void>.delayed(const Duration(milliseconds: 700));
      }
    }
    _pending.remove(asset);
    return null;
  }

  static void resumeAll() {
    for (final c in _map.values) {
      if (c.value.isInitialized) c.play();
    }
  }

  static void pauseAll() {
    for (final c in _map.values) {
      if (c.value.isInitialized) c.pause();
    }
  }
}

class _VideoBackdropState extends State<VideoBackdrop> with WidgetsBindingObserver {
  VideoPlayerController? _c;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  Future<void> _start() async {
    final c = await _SharedVideo.get(widget.asset);
    if (mounted && c != null) {
      if (!c.value.isPlaying) c.play();
      setState(() => _c = c);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _SharedVideo.resumeAll();
    } else if (state == AppLifecycleState.paused) {
      _SharedVideo.pauseAll();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.poster != null) Image.asset(widget.poster!, fit: BoxFit.cover),
        if (c != null && c.value.isInitialized)
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: c.value.size.width,
              height: c.value.size.height,
              child: VideoPlayer(c),
            ),
          ),
        ValueListenableBuilder<String?>(
          valueListenable: _SharedVideo.error,
          builder: (context, e, _) => e == null
              ? const SizedBox.shrink()
              : Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                    child: GestureDetector(
                     onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const VideoDiagScreen())),
                     child: Container(
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.all(8),
                      color: Colors.black87,
                      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                        const Text('تعذر تشغيل الخلفية المتحركة، اتستخدمت الصورة الثابتة بدالها. اضغط للتفاصيل.',
                            textDirection: TextDirection.rtl,
                            style: TextStyle(color: Colors.white, fontSize: 12, decoration: TextDecoration.none, fontFamily: 'Cairo')),
                        const SizedBox(height: 4),
                        Text(e,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(color: Colors.white54, fontSize: 9, decoration: TextDecoration.none)),
                      ]),
                    ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}


/// بتلات القراء: كل قارئ بتلة (صورة دايرية + اسم)، المختار بيتوهج.
class ReaderPetals extends StatelessWidget {
  final List<String> names;
  final List<String?> images;
  final int selected;
  final ValueChanged<int> onSelect;
  final Color fg;
  const ReaderPetals({
    super.key,
    required this.names,
    required this.images,
    required this.selected,
    required this.onSelect,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: List.generate(names.length, (i) {
        final on = i == selected;
        final img = images[i];
        return GestureDetector(
          onTap: () => onSelect(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 98,
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
            decoration: BoxDecoration(
              color: on ? cyan.withValues(alpha: 0.14) : glassFill,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(34),
                bottomRight: Radius.circular(34),
                topRight: Radius.circular(10),
                bottomLeft: Radius.circular(10),
              ),
              border: Border.all(color: on ? cyan : glassBorder, width: on ? 1.6 : 1),
              boxShadow: on
                  ? [BoxShadow(color: cyan.withValues(alpha: 0.22), blurRadius: 16)]
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlassImageFrame(
                  width: 46,
                  height: 46,
                  circular: true,
                  selected: on,
                  child: img == null
                      ? const Icon(Icons.record_voice_over, color: Colors.white70, size: 22)
                      : Image.asset(
                          img,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.person, color: Colors.white70, size: 22),
                        ),
                ),
                const SizedBox(height: 6),
                Text(names[i],
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                        color: on ? Colors.white : Colors.white70,
                        fontSize: 11,
                        height: 1.3,
                        fontWeight: on ? FontWeight.w800 : FontWeight.w600)),
              ],
            ),
          ),
        );
      }),
    );
  }
}


/// إضاءة سيان ثابتة (بدون حركة) في ركن الشاشة.
class CyanGlow extends StatelessWidget {
  final Alignment alignment;
  final double size;
  final double opacity;
  const CyanGlow({super.key, this.alignment = Alignment.topRight, this.size = 380, this.opacity = 0.22});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: alignment,
        child: Transform.translate(
          offset: Offset(alignment.x * size * 0.35, alignment.y * size * 0.35),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                cyan.withValues(alpha: opacity),
                cyan.withValues(alpha: 0),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// حلقة تقدم دائرية حوالين زر التشغيل.
class ProgressRingPainter extends CustomPainter {
  final double value;
  ProgressRingPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 3;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = Colors.white.withValues(alpha: 0.14);
    canvas.drawCircle(c, r, track);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: -1.5708,
        endAngle: 4.7124,
        colors: [cyan.withValues(alpha: 0.55), cyan],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), -1.5708, 6.2832 * value.clamp(0.0, 1.0), false, arc);
  }

  @override
  bool shouldRepaint(ProgressRingPainter old) => old.value != value;
}
