import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'screens/video_diag_screen.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import 'app_state.dart';
import 'liquid_glass.dart';
import 'offline.dart';
import 'newui/widgets.dart' show NxGlassIconButton, NxGlassCard, NxPressable;

/// عدد بالعربي صح: 1 فقرة، فقرتان، 3-10 فقرات، 11+ فقرة.
/// المثنى بيلغي الرقم خالص: «مقطعان» مش «2 مقطعان».
/// الأرقام لاتينية في السطور الصغيرة لأن الهندي ٥ بيتقري ٠ في القاهرة.
String pluralCount(
  int n, {
  required String one,
  required String two,
  required String few,
  required String many,
}) {
  if (n == 1) return '1 $one';
  if (n == 2) return two;
  if (n >= 3 && n <= 10) return '$n $few';
  return '$n $many';
}

/// كارت زجاجي موحّد: بيفوّض لـNxGlassCard (مرجع CodePen: زجاج + حد Cyan/Blue).
/// الباراميترات strength/fill/edge/gloss محفوظة للتوافق مع الاستدعاءات الحالية
/// بس مش بتغيّر الشكل بعد التوحيد.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final double strength;
  final double fill;
  final Color? edge;
  final bool gloss;
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = RefGlass.radius,
    this.strength = 1,
    this.fill = 1.0,
    this.edge,
    this.gloss = false,
  });

  @override
  Widget build(BuildContext context) => NxGlassCard(
    padding: padding,
    radius: radius,
    strength: strength,
    fill: fill,
    child: child,
  );
}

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
    final r = BorderRadius.circular(height / 2);
    return NxPressable(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            height: height,
            width: width,
            padding: EdgeInsets.fromLTRB(height * 0.42, 0, 14, 0),
            decoration: BoxDecoration(
              borderRadius: r,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.24),
                  glassTint.withValues(alpha: 0.20),
                  Colors.white.withValues(alpha: 0.055),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.50),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
                BoxShadow(
                  color: cyan.withValues(alpha: 0.24),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                // لمعة عدسة أعلى الزرار
                Positioned(
                  top: 0,
                  left: height * 0.5,
                  right: height * 0.5,
                  child: Container(
                    height: height * 0.42,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(height / 2),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.42),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: height * 0.72,
                    height: height * 0.72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: midnight.withValues(alpha: 0.55),
                      border: Border.all(
                        color: cyan.withValues(alpha: 0.45),
                        width: 1,
                      ),
                    ),
                    child: Icon(icon, size: height * 0.36, color: Colors.white),
                  ),
                ),
              ],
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
  const BgBackdrop({
    super.key,
    required this.bg,
    required this.child,
    this.glow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (bg.video != null)
          VideoBackdrop(
            asset: bg.video!,
            poster: bg.asset,
            fallback: bg.color ?? deepNavy,
          )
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
                      Colors.white.withValues(alpha: 0.80 * bg.scrim),
                    ]
                  : [
                      // الفيديو كان متغطي بـ٠٫٨٤/٠٫٩٦ فماكانش بيبان خالص (شكوى
                      // ماركو ١١ ديسمبر). بقى قريب من الصور، والتغميق الزيادة
                      // بقه من اختيار المستخدم (تغميق الخلفية).
                      Colors.black.withValues(
                        alpha: (bg.video != null ? 0.45 : 0.46) * bg.scrim,
                      ),
                      Colors.black.withValues(
                        alpha: (bg.video != null ? 0.72 : 0.84) * bg.scrim,
                      ),
                    ],
            ),
          ),
        ),
        // تغميق إضافي من اختيار المستخدم (مش على الخلفيات الفاتحة لأن النص عليها غامق)
        if (!bg.light)
          ValueListenableBuilder<int>(
            valueListenable: AppState.bgDim,
            builder: (context, dim, _) => ValueListenableBuilder<int>(
              valueListenable: AppState.bgTint,
              builder: (context, tint, _) => IgnorePointer(
                child: Container(
                  color: (tint == 1 ? const Color(0xFF020B1F) : Colors.black)
                      .withValues(alpha: AppState.dimAlpha[dim.clamp(0, 3)]),
                ),
              ),
            ),
          ),
        if (glow)
          const CyanGlow(
            alignment: Alignment.topCenter,
            size: 460,
            opacity: 0.20,
          ),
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

Color subtleOn(BgTheme bg) => bg.light
    ? const Color(0xFF0B1220).withValues(alpha: 0.65)
    : lbni.withValues(alpha: 0.72);

class TopBar extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  final Color color;
  const TopBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    // مسافة فوق البار: كان لازق في شريط الحالة (ماركو ١٥ ديسمبر: «فوق مافيش جاب»).
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Row(
        children: [
          NxGlassIconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: color, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          // مسافة بين العنوان ودايرة الرجوع — نفس قيمة NxTopBar في الواجهة الجديدة.
          const SizedBox(width: 12),
          // العنوان بيتصغّر لو المساحة ضاقت بدل ما يتقصّ («التكو…»).
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                title,
                maxLines: 1,
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ...actions,
        ],
      ),
    );
  }
}

/// Frosted sheet used by every bottom picker, so the photo behind stays visible.
class GlassSheet extends StatelessWidget {
  final Widget child;

  /// على الخلفيات الفاتحة: تعبئة بيضاء أكتر عشان النص الغامق يتقري فوق الصفحة المموهة.
  final bool light;
  const GlassSheet({super.key, required this.child, this.light = false});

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
                Colors.white.withValues(alpha: light ? 0.88 : 0.20),
                Colors.white.withValues(alpha: light ? 0.80 : 0.09),
              ],
            ),
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Looping, silent, cropped video background. Falls back to its poster still
/// while the first frame decodes and if the platform refuses to play.
/// الفيديو بنسبته الأصلية: ارتفاعه = ارتفاع الشاشة كله، والعرض الزايد بيتقص من
/// الجنبين (من النص) من غير ما يتمط أو يتضغط. مفيش fit تاني.
class VideoFill extends StatelessWidget {
  final double width;
  final double height;
  final Widget child;
  const VideoFill({
    super.key,
    required this.width,
    required this.height,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: FittedBox(
        // cover مش fitHeight: الفيديوهات الطولية كانت بتسيب فراغ على الجنبين.
        fit: BoxFit.cover,
        alignment: Alignment.center,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(width: width, height: height, child: child),
      ),
    );
  }
}

class VideoBackdrop extends StatefulWidget {
  /// مسار أصلي من الحزمة (assets/...) أو رابط https مستضاف.
  final String asset;
  final String? poster;

  /// اللون اللي بيتعرض لو الفيديو ما اشتغلش وأصلًا مفيش بوستر:
  /// عشان مايبقاش فيه شاشة سودة لو النت قطع أو الرابط وقع.
  final Color fallback;

  /// شريط تشخيص الفيديو بيظهر في وضع التطوير بس. الرندرات بتقفله
  /// عشان الصورة تطلع زي ما المستخدم شايفها في النسخة اللي بتتبعت.
  static bool showDiagnostics = true;

  const VideoBackdrop({
    super.key,
    required this.asset,
    this.poster,
    this.fallback = deepNavy,
  });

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

  /// كام ويدجت شغال على كل فيديو دلوقتي. من غير العدّ ده المتحكمات كانت
  /// بتفضل مفتوحة للأبد، وأندرويد عنده عدد محدود من ڤيديو ديكودرز: أول
  /// فيديو يشتغل والباقي تهيئته بتفشل ويقعد على البوستر (شكوى ماركو
  /// ١٣ ديسمبر عن المشاهد المرئية).
  static final Map<String, int> _refs = {};

  static void retain(String asset) =>
      _refs[asset] = (_refs[asset] ?? 0) + 1;

  static void release(String asset) {
    final n = (_refs[asset] ?? 1) - 1;
    if (n > 0) {
      _refs[asset] = n;
      return;
    }
    _refs.remove(asset);
    _pending.remove(asset);
    final c = _map.remove(asset);
    if (c != null) {
      try {
        c.pause();
        c.dispose();
      } catch (_) {}
    }
  }

  static Future<VideoPlayerController?> get(String asset) {
    final ok = _map[asset];
    if (ok != null && ok.value.isInitialized && !ok.value.hasError)
      return Future.value(ok);
    return _pending[asset] ??= _open(asset);
  }

  static Future<VideoPlayerController?> _open(String asset) async {
    // محاولة واحدة بس: إعادة المحاولة كانت بتفتح متحكمات كتير على نت بطيء.
    for (var i = 0; i < 1; i++) {
      final opts = VideoPlayerOptions(mixWithOthers: true);
      final hosted = asset.startsWith('http');
      final local = hosted ? await OfflineStore.existing(asset) : null;
      final c = local != null
          ? VideoPlayerController.file(local, videoPlayerOptions: opts)
          : hosted
          ? VideoPlayerController.networkUrl(
              Uri.parse(asset),
              videoPlayerOptions: opts,
            )
          : VideoPlayerController.asset(asset, videoPlayerOptions: opts);
      // التهيئة بتتفتح مرة واحدة ونتيجتها محفوظة: لو المهلة عدّت بنستنى التهيئة
      // تخلص لوحدها وبعدها بنقفل، لأن dispose على متحكم لسه بيتهيّأ مسار كراش نيتف.
      final init = c.initialize();
      try {
        // مهلة التهيئة: أي تعليق صامت يتحول لخطأ ظاهر بدل صورة ثابتة من غير تفسير.
        // الفيديوهات المستضافة بتتنزّل من النت، فبتاخد وقت أطول من الأصلية.
        await init.timeout(Duration(seconds: hosted ? 15 : 8));
        await c.setLooping(true);
        await c.setVolume(0);
        await c.play();
        // لو الويدجت ساب الفيديو ده وهو بيتهيّأ، نقفله فورًا بدل ما يفضل
        // ماسك ديكودر من غير لازمة.
        if (!_refs.containsKey(asset)) {
          try {
            await c.pause();
            await c.dispose();
          } catch (_) {}
          _pending.remove(asset);
          return null;
        }
        _map[asset] = c;
        _pending.remove(asset);
        error.value = null;
        Future<void>.delayed(const Duration(seconds: 4), () {
          if (c.value.isInitialized && c.value.position == Duration.zero) {
            error.value =
                'video initialized but not advancing: playing=${c.value.isPlaying} size=${c.value.size}';
          }
        });
        c.addListener(() {
          if (c.value.hasError)
            error.value = 'video error: ${c.value.errorDescription}';
        });
        return c;
      } catch (e) {
        error.value = 'video init [vp 2.10.1/android 2.9.5] $asset: $e';
        debugPrint('video init failed ($asset): $e');
        // بنقفل المتحكم بعد ما التهيئة تخلص (نجحت أو فشلت)، مش وهي شغالة.
        init.then<void>((_) => c.dispose(), onError: (Object _) => c.dispose());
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

class _VideoBackdropState extends State<VideoBackdrop>
    with WidgetsBindingObserver {
  VideoPlayerController? _c;

  /// المسار اللي الويدجت ماسك مرجع عليه دلوقتي.
  String? _held;

  void _hold(String asset) {
    _SharedVideo.retain(asset);
    _held = asset;
  }

  void _dropHeld() {
    final a = _held;
    if (a == null) return;
    _held = null;
    _SharedVideo.release(a);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _hold(widget.asset);
    _start();
  }

  void _detach() {
    _c?.removeListener(_onPlayback);
    _c = null;
  }

  Future<void> _start() async {
    final asset = widget.asset;
    // بنستنى أول فريم يترسم قبل ما نفتح مشغل الفيديو: إقلاع التطبيق مايستناش
    // ميديا نيتف على جهاز بطيء، والبوستر بيفضل ظاهر في الوقت ده.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted || asset != widget.asset) return;
    try {
      final c = await _SharedVideo.get(asset);
      if (!mounted || asset != widget.asset) return;
      if (c != null) {
        if (!c.value.isPlaying) c.play();
        c.addListener(_onPlayback);
        setState(() => _c = c);
      }
    } catch (e) {
      // أي فشل هنا بيسيب البوستر أو اللون مكانهم، ومش بيوقف التطبيق.
      debugPrint('video backdrop failed: $e');
    }
  }

  /// لو الفيديو وقع في النص، نرجع للبوستر/اللون بدل صورة واقفة أو سودة.
  void _onPlayback() {
    final c = _c;
    if (c != null && c.value.hasError && mounted) {
      _detach();
      // بنقفل المتحكم البايظ عشان المحاولة الجاية تفتح واحد جديد.
      _dropHeld();
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(VideoBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) {
      _detach();
      // الفيديو القديم بيتقفل فورًا: كل فيديو مفتوح بيمسك ديكودر على الجهاز.
      _dropHeld();
      _hold(widget.asset);
      _start();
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
    _detach();
    _dropHeld();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    return Stack(
      fit: StackFit.expand,
      children: [
        // لون ثابت تحت كل حاجة: لو الفيديو المستضاف ما نزلش، الشاشة تفضل
        // بلون الخلفية بدل ما تبقى سودة.
        ColoredBox(color: widget.fallback),
        // البوستر بنفس تأطير الفيديو (الارتفاع كامل والعرض بيتقص) عشان التبديل
        // بين الصورة والفيديو مايعملش قفزة في التكوين.
        // تكبير كادر الفيديو (قرار ماركو): الوهج في الفيديو تحت، فالتكبير حوالين
        // الحرف السفلي بيطلّعه ورا الكروت اللي في أعلى الشاشة كمان. البوستر
        // بيتكبّر بنفس المقدار عشان التبديل بينهم مايعملش قفزة.
        ClipRect(
          child: Transform.scale(
            scale: kBgVideoZoom,
            alignment: Alignment.bottomCenter,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (widget.poster != null)
                  Image.asset(widget.poster!, fit: BoxFit.cover),
                if (c != null && c.value.isInitialized)
                  VideoFill(
                    width: c.value.size.width,
                    height: c.value.size.height,
                    child: VideoPlayer(c),
                  ),
              ],
            ),
          ),
        ),
        ValueListenableBuilder<String?>(
          valueListenable: _SharedVideo.error,
          builder: (context, e, _) =>
              (e == null || !kDebugMode || !VideoBackdrop.showDiagnostics)
              ? const SizedBox.shrink()
              : Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                    child: NxPressable(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const VideoDiagScreen(),
                        ),
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        padding: const EdgeInsets.all(8),
                        color: Colors.black87,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'تعذر تشغيل الخلفية المتحركة، اتستخدمت الصورة الثابتة بدالها. اضغط للتفاصيل.',
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                decoration: TextDecoration.none,
                                fontFamily: 'Cairo',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              e,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 9,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ],
                        ),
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
    // دواير بس: صورة القارئ والاسم تحتها، من غير كارت.
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Wrap(
        spacing: 6,
        runSpacing: 14,
        children: List.generate(names.length, (i) {
          final on = i == selected;
          final img = images[i];
          return NxPressable(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(i),
            child: SizedBox(
              width: 84,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: navy.withValues(alpha: 0.72),
                          border: Border.all(
                            color: on ? cyan : Colors.white24,
                            width: on ? 3 : 2,
                          ),
                        ),
                        child: ClipOval(
                          child: img == null
                              ? const Icon(
                                  Icons.record_voice_over,
                                  color: Colors.white70,
                                  size: 28,
                                )
                              : Image.asset(
                                  img,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.person,
                                    color: Colors.white70,
                                    size: 30,
                                  ),
                                ),
                        ),
                      ),
                      if (on)
                        const Positioned(
                          right: -2,
                          bottom: -2,
                          child: CircleAvatar(
                            radius: 11,
                            backgroundColor: cyan,
                            child: Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: Color(0xFF030711),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    names[i],
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    style: TextStyle(
                      color: on ? Colors.white : Colors.white70,
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// إضاءة سيان ثابتة (بدون حركة) في ركن الشاشة.
class CyanGlow extends StatelessWidget {
  final Alignment alignment;
  final double size;
  final double opacity;
  const CyanGlow({
    super.key,
    this.alignment = Alignment.topRight,
    this.size = 380,
    this.opacity = 0.22,
  });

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
              gradient: RadialGradient(
                colors: [
                  cyan.withValues(alpha: opacity),
                  cyan.withValues(alpha: 0),
                ],
              ),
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
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -1.5708,
      6.2832 * value.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(ProgressRingPainter old) => old.value != value;
}

/// تدرج الخلفية للشاشات اللي فيها دواير القراء: غامق فوق وبيفتح لتحت.
class PickerGradient extends StatelessWidget {
  final Widget child;
  const PickerGradient({super.key, required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.background,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withValues(alpha: 0.72),
          Colors.black.withValues(alpha: 0.05),
        ],
      ),
    ),
    child: child,
  );
}

/// عدسة زجاج سائل (تجربة من مرجع ماركو): بلور قوي + انعكاسان متقابلان +
/// حافة مضيئة (caustic) ولمعة داخلية. للعرض على زرارين فقط قبل التعميم.
class LiquidGlass extends StatelessWidget {
  final Widget child;
  final double radius;
  const LiquidGlass({super.key, required this.child, this.radius = 999});

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF04101F).withValues(alpha: 0.45),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Stack(
            children: [
              child,
              // تعبئة العدسة فوق المحتوى: مركز أفتح قليلاً (إحساس السماكة)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.35),
                        radius: 1.15,
                        colors: [
                          Colors.white.withValues(alpha: 0.10),
                          royal.withValues(alpha: 0.16),
                          Colors.black.withValues(alpha: 0.10),
                        ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
              // لمعة داخلية حادة أعلى-اليمين (inset highlight)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.92, -0.92),
                        radius: 0.55,
                        colors: [
                          Colors.white.withValues(alpha: 0.5),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // لمعة مقابلة أسفل-الشمال (dual opposing)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(-0.92, 0.92),
                        radius: 0.6,
                        colors: [
                          Colors.white.withValues(alpha: 0.3),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // انعكاس سينمائي واسع أعلى-الشمال (حجم العدسة)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(-0.75, -0.85),
                        radius: 0.85,
                        colors: [
                          Colors.white.withValues(alpha: 0.16),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // حافة العدسة المضيئة
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: r,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.38),
                        width: 1.0,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// مرجع ماركو التاني: زجاج مصنفر + إطار ضوئي conic بيلف حوالين الزرار.
/// للعرض على زرارين فقط قبل التعميم.
/// للرندر بس: بيئة الاختبار مفيهاش مشغل فيديو فالتهيئة بتفشل عمدًا
/// وشريط الخطأ بيلوث الرندر. بيمسحه بعد ما تجارب التهيئة تخلص.
@visibleForTesting
void debugClearVideoError() => _SharedVideo.error.value = null;

class LiquidGlassConic extends StatefulWidget {
  final Widget child;
  final double radius;
  final EdgeInsets padding;

  /// الإطار الضوئي اللافّ. ماركو شاله من كروت الرئيسية: rim: false هناك.
  final bool rim;
  const LiquidGlassConic({
    super.key,
    required this.child,
    this.radius = 999,
    this.padding = EdgeInsets.zero,
    this.rim = true,
  });

  @override
  State<LiquidGlassConic> createState() => _LiquidGlassConicState();
}

class _LiquidGlassConicState extends State<LiquidGlassConic>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
    if (widget.rim) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(widget.radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        // من غير الإطار اللافّ: حد ساكن خفيف عشان حرف الزجاج يفضل مقروء
        border: widget.rim
            ? null
            : Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF04101F).withValues(alpha: 0.42),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Stack(
            children: [
              // عمق مصنفر: فتحة علوية هادية لغمقان سفلي خفيف
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.14),
                        royal.withValues(alpha: 0.10),
                        Colors.black.withValues(alpha: 0.14),
                      ],
                    ),
                  ),
                ),
              ),
              // الإطار الضوئي اللافّ (conic rim)
              if (widget.rim)
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) => CustomPaint(
                      painter: _ConicRimPainter(_c.value, widget.radius),
                    ),
                  ),
                ),
              Padding(padding: widget.padding, child: widget.child),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConicRimPainter extends CustomPainter {
  final double t;
  final double radius;
  _ConicRimPainter(this.t, this.radius);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..shader = SweepGradient(
        transform: GradientRotation(t * 2 * 3.14159265),
        colors: [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.85),
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.0),
          const Color(0xFF8FD8FF).withValues(alpha: 0.45),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.10, 0.26, 0.52, 0.62, 0.78],
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.deflate(1.3),
        Radius.circular(radius >= 999 ? size.height / 2 : radius),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ConicRimPainter old) => old.t != t;
}

/// سطح مسطح ساكن لصفوف القوائم (مكان الزجاج): بدون blur ولا ظل ولا إطار متحرك،
/// خط سفلي رفيع من نظام تصميم ماركو (--bd). نفس شكل صفوف الرئيسية.
/// مقارنة (تجربة للمراجعة، مقفولة): الجلاس على صفوف المنجلية وخطة القراءة.
bool kGlassRowsDemo = false;

/// مقارنة (تجربة للمراجعة، مقفولة): تلاشي آخر سطر في القارئ قبل زر «خيارات القراءة».
bool kReaderBottomFade = false;

class FlatSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  /// صف بلوح زجاج واحد (GlassLens) بدل الخط السفلي — ماركو وافق عليه في
  /// المنجلية وخطة القراءة (٤ ديسمبر). مش مفعّل افتراضيًا لباقي الشاشات.
  final bool glass;
  const FlatSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    double radius = 0,
    this.glass = false,
  });

  @override
  Widget build(BuildContext context) {
    if (glass || kGlassRowsDemo) {
      return GlassLens(
        radius: BorderRadius.circular(20),
        padding: padding,
        caustic: false,
        innerRim: false,
        sheen: false,
        highlights: false,
        rimAlpha: 0.22,
        child: child,
      );
    }
    return Container(
      padding: padding,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x3D267AFF))),
      ),
      child: child,
    );
  }
}

/// عدسة الزجاج السائل بتاعة ماركو (مرجع: زر Liquid Glass Lens — ٣ ديسمبر):
/// بلور خفيف + تعبئة شفافة + حد رفيع + كاوستك داخلي غامق مبلور + مسحة قطرية
/// مبلورة + لمعة حواف متقابلة + إطار داخلي + ظل خارجي ناعم.
/// المحتوى (أيقونة/نص) بيفضل حاد فوق الطبقات.
class GlassLens extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double? height;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;

  /// الكاوستك الغامق والإطار الداخلي التاني بيتقفلوا في الكروت المصورة (صورة معتمة
  /// جواها إطار خاص بيها)، عشان العدسة تبقي إطار واحد مش إطارين متداخلين.
  final bool caustic;
  final bool innerRim;

  /// المسحة القطرية واللمعات الحادة بتترسم فوق الصورة فتبان كإطار تاني؛
  /// في الكروت المصورة بتتقفل عشان يفضل إطار واحد بس (الحد الرفيع).
  final bool sheen;
  final bool highlights;

  /// شفافية الحد الخارجي (الإطار الوحيد في الكروت المصورة بيبقي أوضح شوية).
  final double rimAlpha;
  const GlassLens({
    super.key,
    required this.child,
    this.onTap,
    this.height,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.radius = const BorderRadius.all(Radius.circular(100)),
    this.caustic = true,
    this.innerRim = true,
    this.sheen = true,
    this.highlights = true,
    this.rimAlpha = 0.10,
  });

  @override
  Widget build(BuildContext context) {
    final inner = BorderRadius.all(
      Radius.circular(radius.topLeft.x > 8 ? radius.topLeft.x - 8 : 0),
    );
    return Material(
      color: Colors.transparent,
      child: NxPressable(
        borderRadius: radius,
        onTap: onTap,
        noSplash: true,
        highlightColor: Colors.white.withValues(alpha: 0.06),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            borderRadius: radius,
            // الظل الخارجي الناعم 0 4px 8px rgba(0,0,0,.2)
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
              child: Container(
                padding: padding,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  // تعبئة القاعدة + الحد الرفيع
                  color: Colors.white.withValues(alpha: 0.03),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: rimAlpha),
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // :before — الكاوستك الداخلي الغامق (إطار أسود مبلور داخلي)
                    if (caustic)
                      Positioned.fill(
                        child: ImageFiltered(
                          imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                          child: Padding(
                            padding: const EdgeInsets.all(7),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: inner,
                                border: Border.all(
                                  color: Colors.black.withValues(alpha: 0.9),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    // :after — المسحة القطرية المبلورة (أبيض عند الطرفين)
                    if (sheen)
                      Positioned.fill(
                        child: ImageFiltered(
                          imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: radius,
                              gradient: LinearGradient(
                                begin: Alignment.bottomLeft,
                                end: Alignment.topRight,
                                colors: [
                                  Colors.white.withValues(alpha: 0.14),
                                  Colors.transparent,
                                  Colors.transparent,
                                  Colors.white.withValues(alpha: 0.14),
                                ],
                                stops: const [0.0, 0.15, 0.85, 1.0],
                              ),
                            ),
                          ),
                        ),
                      ),
                    // اللمعة الحادة: حافة علوية + حافة سفلية أضعف (inset highlights المتقابلة)
                    if (highlights)
                      Positioned(
                        top: 0,
                        left: 12,
                        right: 12,
                        height: 1.5,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.white.withValues(alpha: 0.55),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (highlights)
                      Positioned(
                        bottom: 0,
                        left: 12,
                        right: 12,
                        height: 1.5,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.white.withValues(alpha: 0.30),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    // circle-overlay — الإطار الداخلي الرفيع المبلور قليلاً
                    if (innerRim)
                      Positioned.fill(
                        child: ImageFiltered(
                          imageFilter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
                          child: Padding(
                            padding: const EdgeInsets.all(3.5),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: inner,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.20),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    // المحتوى الحاد فوق الزجاج
                    child,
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

/// خلفية صورة لشاشات الأقسام: تغطية كاملة بالطول (نسبة الصورة محفوظة، القص من
/// الجنبين بس، مفيش مط)، وفوقها تغميق قوي عشان القوايم والنصوص تتقرا.
/// تكبير كادر فيديو الخلفية (معتمد من ماركو على كل التطبيق).
const double kBgVideoZoom = 2.0;

const String kAgpeyaSectionBg = 'assets/bg/section_agpeya.jpg';
const String kBibleSectionBg = 'assets/bg/section_bible.jpg';

class SectionBackdrop extends StatelessWidget {
  final String asset;
  final Alignment align;

  /// بلور خفيف للصورة لما تكون واضحة أوي ورا قايمة نص.
  final double blur;

  /// طبقة تغميق زيادة فوق التدرّج (شفافة افتراضيًا).
  final Color veil;

  /// تدرّج التغميق؛ الافتراضي هو القوي بتاع شاشات القوايم.
  final List<Color>? scrim;
  final Widget child;
  const SectionBackdrop({
    super.key,
    required this.asset,
    this.align = Alignment.center,
    this.blur = 0,
    this.veil = const Color(0x00000000),
    this.scrim,
    required this.child,
  });

  /// مضاعف دقة فكّ الصورة. الافتراضي زي ما هو؛ الرندرات بتنزّله عشان
  /// الصور الكبيرة + البلور ما يعلّقوش في بيئة الاختبار.
  static double cacheFactor = 1.5;

  @override
  Widget build(BuildContext context) {
    // الصورة بتتكبّر لتغطية الطول، فبنفكّها بعرض أكبر من الشاشة.
    final px =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context) *
                SectionBackdrop.cacheFactor)
            .round();
    Widget img = Image.asset(
      asset,
      fit: BoxFit.cover,
      alignment: align,
      cacheWidth: px,
      filterQuality: FilterQuality.high,
    );
    if (blur > 0) {
      img = ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: blur,
          sigmaY: blur,
          tileMode: TileMode.clamp,
        ),
        child: img,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        img,
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors:
                  scrim ??
                  [
                    Color(0xF0030711),
                    Color(0xD9030711),
                    Color(0xE0030711),
                    Color(0xF5030711),
                  ],
              stops: [0.0, 0.10, 0.62, 1.0],
            ),
          ),
        ),
        ColoredBox(color: veil),
        child,
      ],
    );
  }
}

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
        color: selected
            ? cyan.withValues(alpha: 0.88)
            : glassEdge.withValues(alpha: 0.48),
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
          ? [
              BoxShadow(
                color: cyan.withValues(alpha: 0.18),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ]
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
          : ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: surface,
            ),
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
          child: NxPressable(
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
                    Colors.white.withValues(
                      alpha: onTap == null ? 0.045 : 0.14,
                    ),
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
    return tooltip == null
        ? control
        : Tooltip(message: tooltip!, child: control);
  }
}

/// Animated Coptic-reading mark used while the local library is prepared.
class SplashLoader extends StatefulWidget {
  final double size;
  const SplashLoader({super.key, this.size = 76});

  @override
  State<SplashLoader> createState() => _SplashLoaderState();
}

class _SplashLoaderState extends State<SplashLoader>
    with SingleTickerProviderStateMixin {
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
                child: Icon(
                  Icons.auto_stories_rounded,
                  size: widget.size * 0.42,
                  color: cyan,
                ),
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
  bool shouldRepaint(_SplashRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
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
                      BoxShadow(
                        color: color.withValues(alpha: 0.22),
                        blurRadius: 8,
                      ),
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
