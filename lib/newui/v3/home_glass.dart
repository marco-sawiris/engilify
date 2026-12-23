// نظام أزرار وزجاج الرئيسية: Tokens + سطح واحد فوق رسامي GlassPaint
// (نفس نواة lib/glass_core المبنية على glass-button.html).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../glass_core/glass_core.dart';

/// مقاسات الرئيسية. المسافات مضاعفات ٤، والأيقونة دايمًا أصغر من النص.
class HomeTokens {
  const HomeTokens._();

  static const double compact = 44, standard = 48, large = 56;
  static const double touch = 44;

  static const double s1 = 4, s2 = 8, s3 = 12;

  static const double buttonText = 14, buttonIcon = 12;

  /// لون أيقونات الأزرار: نفس سماوي التطبيق (V3.cyan) — مش أبيض
  /// (ماركو ٢٣/١٢).
  static const Color iconCyan = Color(0xFF20C7E8);
  static const double titleText = 15, sectionIcon = 14;
  static const double captionText = 11.5;
  static const double headerIcon = 22;

  static const double rButton = 16, rCard = 20;

  /// بلور المرجع: clamp(1px, 0.125em, 4px) — خفيف جدًا عشان الخلفية تبان
  /// من جوه الزرار، مش متوسط غامق.
  static const double blur = 2;

  /// تعبئة شفافة بتدرّج المرجع (طرف / وسط / طرف).
  static const List<Color> tint = [
    Color(0x0DFFFFFF),
    Color(0x33FFFFFF),
    Color(0x0DFFFFFF),
  ];

  /// لون الضرب (multiply) — نفس زجاج ماركو ٢٣/١٢: السطح بيلوّن اللي وراه
  /// بدل ما يحط أبيض فوقه، فمايبقاش «دهان أبيض».
  static const Color multiplyTint = Color(0x59E3EBF5);

  /// ميل الضغط: ٢٥° للزر (المرجع)، وأهدى للكروت العريضة.
  static const double buttonTilt = 25, cardTilt = 6;

  static const List<Shadow> textShadow = [
    Shadow(color: Color(0x99000000), blurRadius: 6),
  ];

  static TextStyle text(double size, FontWeight weight) => TextStyle(
    fontFamily: 'Cairo',
    fontSize: size,
    fontWeight: weight,
    height: 1.35,
    color: Colors.white,
    shadows: textShadow,
  );
}

/// سطح الزجاج الوحيد للرئيسية: زر (label) أو كارت (child).
class HomeGlass extends StatefulWidget {
  /// للرندرات بس: تثبيت قيمة الضغط 0..1 عشان نصور أنيميشن الضغط إطار
  /// بإطار (ماركو ٢٣/١٢). null = السلوك العادي.
  static final ValueNotifier<double?> debugPress = ValueNotifier<double?>(null);

  const HomeGlass({
    super.key,
    this.child,
    this.label,
    this.icon,
    this.onTap,
    this.radius = HomeTokens.rButton,
    this.padding,
    this.minHeight = 0,
    this.blur = true,
    this.isButton = false,
    this.multiply = false,
    this.semanticLabel,
  });

  /// زر بنص وأيقونة.
  const HomeGlass.button({
    super.key,
    required String this.label,
    required IconData this.icon,
    this.onTap,
    this.minHeight = HomeTokens.standard,
    this.blur = true,
    this.multiply = false,
  }) : child = null,
       radius = HomeTokens.rButton,
       padding = const EdgeInsets.symmetric(
         horizontal: HomeTokens.s2,
         vertical: HomeTokens.s2,
       ),
       isButton = true,
       semanticLabel = null;

  final Widget? child;
  final String? label;
  final IconData? icon;
  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double minHeight;

  /// false للعنصر اللي جوه كارت بيعمل بلور أصلًا (مفيش BackdropFilter متداخل).
  final bool blur;

  /// true = تعبئة بضرب (multiply) بدل التعبئة البيضا (ماركو ٢٣/١٢).
  final bool multiply;
  final bool isButton;
  final String? semanticLabel;

  @override
  State<HomeGlass> createState() => _HomeGlassState();
}

/// ميل الضغط مع تعويض القصر: ٢٥° حوالين X، وعرض الحجم ثابت.
Matrix4 _pressTransform(double deg) {
  final th = deg * math.pi / 180;
  return Matrix4.identity()
    ..setEntry(3, 2, 0.0025)
    ..multiply(Matrix4.diagonal3Values(1, 1 / math.cos(th), 1))
    ..rotateX(th);
}

class _HomeGlassState extends State<HomeGlass>
    with TickerProviderStateMixin, GlassInteractionState<HomeGlass> {
  bool _focused = false;

  bool get _on => widget.onTap != null;

  @override
  void didUpdateWidget(covariant HomeGlass old) {
    super.didUpdateWidget(old);
    if (!_on && pressC.value > 0) pressC.reverse();
  }

  @override
  void dispose() {
    disposeInteraction();
    super.dispose();
  }

  /// اللمسة السريعة لازم تبان برضه: نكمّل لنص الضغط على الأقل وبعدين نرجع.
  void _release() {
    if (pressC.value < 0.6) {
      pressC.animateTo(0.6, duration: const Duration(milliseconds: 90)).then((
        _,
      ) {
        if (mounted) pressC.reverse();
      });
    } else {
      pressC.reverse();
    }
  }

  Widget _content() {
    var c = widget.child ?? const SizedBox.shrink();
    if (widget.label != null && widget.child == null) {
      c = Center(
        heightFactor: 1,
        // آخر حل بس: لو تكبير خط الجهاز خلّى الكلمة أعرض من الزر، تصغر
        // من غير ما تتقص. في المقاس العادي مفيش أي تصغير.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.icon,
                size: HomeTokens.buttonIcon,
                color: HomeTokens.iconCyan,
              ),
              const SizedBox(width: HomeTokens.s1),
              Text(
                widget.label!,
                style: HomeTokens.text(HomeTokens.buttonText, FontWeight.w600),
              ),
            ],
          ),
        ),
      );
      if (!_on) c = Opacity(opacity: 0.4, child: c);
    }
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: widget.minHeight),
      child: Padding(padding: widget.padding ?? EdgeInsets.zero, child: c),
    );
  }

  @override
  Widget build(BuildContext context) {
    final interactive = _on || widget.isButton;
    final em = widget.isButton ? HomeTokens.buttonText : 16.0;
    final tilt = widget.isButton ? HomeTokens.buttonTilt : HomeTokens.cardTilt;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final radius = BorderRadius.circular(widget.radius);
    final content = _content();

    final surface = AnimatedBuilder(
      animation: Listenable.merge([press, hover, HomeGlass.debugPress]),
      child: content,
      builder: (context, child) {
        final p = HomeGlass.debugPress.value ?? press.value, h = hover.value;
        Widget body = CustomPaint(
          painter: _Body(em, widget.radius, p, h, widget.multiply),
          child: child,
        );
        if (widget.blur) {
          // الضغط بيقلّل البلور: السطح بيقرّب من اللي وراه.
          final sigma = HomeTokens.blur * (1 - 0.5 * p);
          body = BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: body,
          );
        }
        return Transform(
          alignment: Alignment.center,
          // الضغط = ميل ٣D حقيقي ٢٥° حوالين المحور الأفقي (زي
          // `.button-wrap:has(button:active) { rotate3d(1,0,0,25deg) }` في
          // glass-button.html) — مش تصغير. الـscale(0.975) في المرجع للهوفر
          // بس، فاتشال من الضغط (ماركو ٢٣/١٢).
          // الضغط = ميل ٣D ٢٥° بس، من غير أي تصغير: الدوران حوالين
          // المحور الأفقي بيقصّر الارتفاع المرئي بـcos(θ)، فبنعوّضه بنفس
          // النسبة عشان الزرار مايصغرش — بيميل وخلاص (ماركو ٢٣/١٢).
          transform: reduce
              ? Matrix4.identity()
              : _pressTransform(tilt * p),
          child: CustomPaint(
            painter: _Shadow(em, widget.radius, p, h),
            foregroundPainter: _Top(em, widget.radius, p, h, fine, _focused),
            child: ClipRRect(borderRadius: radius, child: body),
          ),
        );
      },
    );

    if (!interactive) return RepaintBoundary(child: surface);
    return Semantics(
      button: true,
      enabled: _on,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: _on,
        mouseCursor: _on ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (v) {
          fine = true;
          setHover(v);
        },
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: Listener(
          onPointerDown: (e) => fine = e.kind == PointerDeviceKind.mouse,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _on
                ? (_) {
                    HapticFeedback.selectionClick();
                    setPressed(true);
                  }
                : null,
            onTapUp: _on ? (_) => _release() : null,
            onTapCancel: _on ? () => setPressed(false) : null,
            onTap: widget.onTap,
            child: RepaintBoundary(child: surface),
          ),
        ),
      ),
    );
  }
}

abstract class _Layer extends CustomPainter {
  _Layer(this.em, this.radius, this.p, this.h);
  final double em, radius, p, h;

  @override
  bool shouldRepaint(covariant _Layer o) =>
      o.em != em || o.radius != radius || o.p != p || o.h != h;
}

class _Shadow extends _Layer {
  _Shadow(super.em, super.radius, super.p, super.h);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    GlassPaint.shadowRing(canvas, r, radius, em, p, h);
    GlassPaint.outer(canvas, glassRRect(r, radius), em, p, h);
  }
}

class _Body extends _Layer {
  _Body(super.em, super.radius, super.p, super.h, this.multiply);
  final bool multiply;

  @override
  void paint(Canvas canvas, Size size) => GlassPaint.body(
    canvas,
    glassRRect(Offset.zero & size, radius),
    em,
    p,
    h,
    0,
    // مع الضرب مفيش تعبئة بيضا خالص — الحافة واللمعة بس.
    fill: multiply
        ? const [Color(0x00000000), Color(0x00000000), Color(0x00000000)]
        : HomeTokens.tint,
  );

  @override
  bool shouldRepaint(covariant _Body o) =>
      super.shouldRepaint(o) || o.multiply != multiply;
}

class _Top extends _Layer {
  _Top(super.em, super.radius, super.p, super.h, this.fine, this.focused);
  final bool fine, focused;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = glassRRect(Offset.zero & size, radius);
    // على اللمس الحافة ثابتة عند -75° زي المرجع.
    final angle = fine ? GlassTokens.rimAngle(p, h, true) : -75.0;
    GlassPaint.rim(canvas, rr, em, angle, 0);
    GlassPaint.sheen(canvas, rr, em, p, h, fine);
    if (focused) GlassPaint.focus(canvas, rr);
  }

  @override
  bool shouldRepaint(covariant _Top o) =>
      super.shouldRepaint(o) || o.fine != fine || o.focused != focused;
}
