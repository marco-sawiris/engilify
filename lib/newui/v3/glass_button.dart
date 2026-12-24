import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../app_state.dart';

/// الثيم الفاتح: مفيش ظل أسود تحت أي عنصر (ماركو ٢٤/١٢).
bool get _lightTheme => AppState.bgById(AppState.bgId.value).light;

/// بورت ماركو الجاهز لزر الزجاج (glass-button.html) — الملف ده هو المرجع
/// اللي بيتحكم في الشكل (ماركو ٢٣/١٢)، وأي حاجة تتعارض معاه هو اللي يكسب.
///
/// فيه: بلور الخلفية، تعبئة زجاج متدرّجة، إضاءات inset، حافة conic، لمعة
/// screen متحركة، حلقة ظل خارجية، انتقال الهوفر، وميل ٣D وقت الضغط.
///
/// الإضافات اللي التطبيق محتاجها وبس: radius بدل الحبة الكاملة، مقاس أدنى،
/// محتوى (child) لكروت الأقسام، أيقونة، وتعبئة قابلة للتغيير (multiply).
class GlassButton extends StatefulWidget {
  const GlassButton({
    super.key,
    this.label,
    this.child,
    this.icon,
    this.iconColor,
    this.onPressed,
    this.fontSize = 48,
    this.textColor = const Color(0xFF323232),
    this.textStyle,
    this.letterSpacing,
    this.radius,
    this.padding,
    this.minHeight = 0,
    this.fillColors,
    this.rimAlpha = 0.45,
    this.sheen = 0,
    this.pressGlow = 0,
    this.shinePeak = 0.16,
    this.glossAbove = false,
    this.shine = true,
    this.pressTiltDeg = 25.0,
    this.pressScale = 1.0,
    this.blur = true,
    this.haptic = false,
    this.isButton = false,
    this.semanticLabel,
    this.hoverDuration = const Duration(milliseconds: 400),
    this.pressDuration = const Duration(milliseconds: 180),
  });

  /// للرندرات بس: تثبيت قيمة الضغط 0..1 عشان نصور إطار بإطار.
  static final ValueNotifier<double?> debugPress = ValueNotifier<double?>(null);

  final String? label;

  /// محتوى حر (كروت الأقسام). لو موجود بياخد مكان النص والأيقونة.
  final Widget? child;
  final IconData? icon;
  final Color? iconColor;
  final VoidCallback? onPressed;

  /// مكافئ `1em` في الـCSS (حجم خط نص الزر).
  final double fontSize;
  final Color textColor;

  /// ستايل النص بالكامل (خط التطبيق، الظل…). لو موجود بيتقدّم على الافتراضي.
  final TextStyle? textStyle;

  /// افتراضي الملف: -0.05em. العربي مش محتاج تقريب الحروف، فالتطبيق بيمرّر ٠.
  final double? letterSpacing;

  /// null = حبة كاملة (height / 2) زي الملف.
  final double? radius;
  final EdgeInsetsGeometry? padding;
  final double minHeight;

  /// تدرّج التعبئة. null = أبيض ٠٫٠٢ / ٠٫٠٧ / ٠٫٠٢ (ماركو ٢٤/١٢ —
  /// كان ٠٫٠٥ / ٠٫٢ / ٠٫٠٥ زي الملف وده اللي كان بيخلي الزجاج لبن).
  final List<Color>? fillColors;

  /// سطوع الحافة الرفيعة. الافتراضي بقى ٠٫٤٥ (ماركو ٢٤/١٢: «وريني كل
  /// الزرارير بس سيب الشادو» — حافة أنعم في كل حاجة).
  final double rimAlpha;

  /// الإضاءات الداخلية البيضا (شريط تحت + حلقة جوّه): ٠ = من غيرها خالص
  /// (ماركو ٢٤/١٢: «ملوّن أبيض كثير»). ١ = زي ملف ماركو الأصلي.
  final double sheen;

  /// الهالة البيضا اللي بتطلع حوالين الشكل وقت الضغط: ٠ = من غيرها
  /// (الهالة على كارت كبير بتبان كدهان أبيض). ١ = زي الملف.
  final double pressGlow;

  /// ذروة اللمعة (screen). الافتراضي ٠٫١٦ (أهدى من ٠٫٥/٠٫٢٢).
  final double? shinePeak;

  /// الزجاج فوق المحتوى بدل تحته: الحافة واللمعة والظل بيتورسوا فوق الصورة
  /// من غير تعبئة (التعبئة كانت هتغسل الصورة) — للكروت اللي صورتها بتملا
  /// للحافة (ماركو ٢٣/١٢).
  final bool glossAbove;
  final bool blur;
  final bool haptic;
  final bool isButton;
  final String? semanticLabel;
  final Duration hoverDuration;
  final Duration pressDuration;

  /// false = من غير لمعة (شاين) خالص: لا ستاتيك ولا وقت الضغط — زجاج نضيف
  /// بحافة رفيعة بس (ماركو ٢٣/١٢).
  final bool shine;

  /// ميل الضغط بالدرجات (افتراضي الملف ٢٥°).
  final double pressTiltDeg;

  /// تصغير الزر وقت الضغط (١ = من غير تصغير).
  final double pressScale;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> with TickerProviderStateMixin {
  late final AnimationController _hover = AnimationController(
    vsync: this,
    duration: widget.hoverDuration,
  );
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: widget.pressDuration,
  );

  // cubic-bezier(0.25, 1, 0.5, 1)
  static const Curve _ease = Cubic(0.25, 1, 0.5, 1);

  @override
  void dispose() {
    _hover.dispose();
    _press.dispose();
    super.dispose();
  }

  Widget _label(TextStyle? style) {
    if (widget.child != null) return widget.child!;
    final em = widget.fontSize;
    final text = Text(
      widget.label ?? '',
      textAlign: TextAlign.center,
      style: style ??
          TextStyle(
            fontFamily: 'Inter',
            fontSize: em,
            fontWeight: FontWeight.w500,
            letterSpacing: widget.letterSpacing ?? -0.05 * em,
            color: widget.textColor,
          ),
    );
    if (widget.icon == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          widget.icon,
          size: em,
          color: widget.iconColor ?? widget.textColor,
        ),
        const SizedBox(width: 4),
        Flexible(child: text),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final em = widget.fontSize;

    final built = AnimatedBuilder(
      animation: Listenable.merge([_hover, _press, GlassButton.debugPress]),
      builder: (context, _) {
        final dbg = GlassButton.debugPress.value;
        final h = dbg != null ? 0.0 : _ease.transform(_hover.value);
        final p = dbg ?? Curves.easeOut.transform(_press.value);

        // backdrop-filter: blur(clamp(1px, 0.125em, 4px)) -> blur(0.01em)
        final backdropBlur = _lerp(_clamp(0.125 * em, 1, 4), 0.01 * em, h);

        final content = ConstrainedBox(
          constraints: BoxConstraints(minHeight: widget.minHeight),
          child: Padding(
            padding: widget.padding ??
                EdgeInsets.symmetric(
                  horizontal: 1.5 * em,
                  vertical: 0.875 * em,
                ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: _label(_textStyle(em, h, p)),
            ),
          ),
        );

        final glassLayer = Positioned.fill(
          child: CustomPaint(
            painter: _GlassPainter(
              em: em,
              hover: h,
              press: p,
              radius: widget.radius,
              fillColors: widget.fillColors,
              rimAlpha: widget.rimAlpha,
              sheen: widget.sheen,
              pressGlow: widget.pressGlow,
              shinePeak: widget.shinePeak,
              glossAbove: widget.glossAbove,
              shine: widget.shine,
            ),
          ),
        );

        final button = Stack(
          alignment: Alignment.center,
          children: [
            if (widget.blur)
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(widget.radius ?? 9999),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(
                      sigmaX: backdropBlur,
                      sigmaY: backdropBlur,
                    ),
                    child: const ColoredBox(color: Colors.transparent),
                  ),
                ),
              ),
            if (!widget.glossAbove) glassLayer,
            content,
            if (widget.glossAbove) glassLayer,
          ],
        );

        // .button-wrap:has(button:active) { transform: rotate3d(1,0,0,25deg) }
        Widget child = Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(widget.pressTiltDeg * math.pi / 180 * p),
          alignment: Alignment.center,
          child: button,
        );

        // button:hover { transform: scale(0.975) }
        child = Transform.scale(scale: 1 - 0.025 * h, child: child);
        // ضغط: تصغير إضافي لو مطلوب (أزرار شاشة الأسفار ٠٫٩٤).
        if (widget.pressScale != 1) {
          child = Transform.scale(
            scale: _lerp(1, widget.pressScale, p),
            child: child,
          );
        }
        return child;
      },
    );

    final interactive = widget.onPressed != null || widget.isButton;
    if (!interactive && widget.semanticLabel == null) return built;
    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: interactive ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => _hover.forward(),
        onExit: (_) {
          _hover.reverse();
          _press.reverse();
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.onPressed == null
              ? null
              : (_) {
                  if (widget.haptic) HapticFeedback.selectionClick();
                  _press.forward();
                },
          onTapUp: widget.onPressed == null ? null : (_) => _press.reverse(),
          onTapCancel: widget.onPressed == null ? null : () => _press.reverse(),
          onTap: widget.onPressed,
          child: built,
        ),
      ),
    );
  }

  /// ظل النص زي الملف، أو ستايل التطبيق لو اتمرّر.
  TextStyle? _textStyle(double em, double h, double p) {
    if (widget.textStyle != null) return widget.textStyle;
    return TextStyle(
      fontFamily: 'Inter',
      fontSize: em,
      fontWeight: FontWeight.w500,
      letterSpacing: widget.letterSpacing ?? -0.05 * em,
      color: widget.textColor,
      shadows: _lightTheme ? const <Shadow>[] : [
        Shadow(
          offset: Offset(
            _lerp(_lerp(0, 0.025 * em, h), 0.025 * em, p),
            _lerp(_lerp(0.25 * em, 0.025 * em, h), 0.25 * em, p),
          ),
          blurRadius: _lerp(_lerp(0.05 * em, 0.025 * em, h), 0.05 * em, p),
          color: _black(_lerp(_lerp(0.10, 0.12, h), 0.12, p)),
        ),
      ],
    );
  }
}

class _GlassPainter extends CustomPainter {
  _GlassPainter({
    required this.em,
    required this.hover,
    required this.press,
    this.radius,
    this.fillColors,
    this.rimAlpha = 0.45,
    this.sheen = 0,
    this.pressGlow = 0,
    this.shinePeak = 0.16,
    this.glossAbove = false,
    this.shine = true,
  });

  final double em;
  final double hover;
  final double press;
  final double? radius;
  final List<Color>? fillColors;
  final double rimAlpha;
  final double sheen;
  final double pressGlow;
  final double? shinePeak;
  final bool glossAbove;
  final bool shine;

  double _r(Size size) =>
      math.min(radius ?? size.height / 2, size.height / 2);

  /// Converts a CSS linear-gradient angle (0deg = up, clockwise) into
  /// begin/end points inside [rect].
  static ({Offset begin, Offset end}) _cssAxis(double angleDeg, Rect rect) {
    final rad = angleDeg * math.pi / 180;
    final dx = math.sin(rad);
    final dy = -math.cos(rad);
    final half = (rect.width * dx.abs() + rect.height * dy.abs()) / 2;
    return (
      begin: rect.center - Offset(dx, dy) * half,
      end: rect.center + Offset(dx, dy) * half,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bw = _clamp(0.0625 * em, 1, 4);
    final rr = _r(size);
    final pill = RRect.fromRectAndRadius(rect, Radius.circular(rr));
    final pillPath = Path()..addRRect(pill);

    final innerRect = Rect.fromLTWH(
      bw / 2,
      bw / 2,
      size.width - bw,
      size.height - bw,
    );
    final innerPill = RRect.fromRectAndRadius(
      innerRect,
      Radius.circular(math.max(0, rr - bw / 2)),
    );
    final ringPath = Path.combine(
      PathOperation.difference,
      pillPath,
      Path()..addRRect(innerPill),
    );

    _paintOuterShadow(canvas, rect, bw, rr);
    _paintButtonShadows(canvas, rect, rr);
    // على الكروت اللي صورتها بتملا للحافة مفيش تعبئة: التعبئة كانت هتغسل
    // الصورة. الحافة واللمعة والظل بس اللي بيتورسوا فوقها.
    if (!glossAbove) _paintGlassFill(canvas, rect, pill, innerPill);
    _paintBorder(canvas, rect, ringPath, innerPill, bw);
    if (shine) _paintShine(canvas, innerRect, innerPill);
  }

  /// .button-shadow::after — blurred dark capsule ring behind the button.
  void _paintOuterShadow(Canvas canvas, Rect rect, double bw, double rr) {
    if (_lightTheme) return; // مفيش ظل أسود في الفاتح (ماركو ٢٤/١٢)
    final blur = _lerp(
      _lerp(_clamp(0.125 * em, 2, 12), _clamp(0.0625 * em, 2, 6), hover),
      _clamp(0.125 * em, 2, 12),
      press,
    );
    final dx = 0.125 * em;
    final dy = _lerp(_lerp(0.5 * em, 0.125 * em, hover), 0.5 * em, press);
    final opacity = _lerp(1, 0.75, press);

    final sr = Rect.fromLTWH(
      dx,
      dy,
      rect.width - 0.25 * em,
      rect.height - 0.25 * em,
    );
    final srRadius = math.min(rr, sr.height / 2);
    final outer = Path()
      ..addRRect(RRect.fromRectAndRadius(sr, Radius.circular(srRadius)));
    final inset = sr.deflate(bw + 2);
    final inner = Path()
      ..addRRect(RRect.fromRectAndRadius(
        inset,
        Radius.circular(math.max(0, srRadius - bw - 2)),
      ));
    final ring = Path.combine(PathOperation.difference, outer, inner);
    final axis = _cssAxis(180, sr);

    canvas.drawPath(
      ring,
      Paint()
        ..shader = ui.Gradient.linear(
          axis.begin,
          axis.end,
          [_black(0.2 * opacity), _black(0.1 * opacity)],
        )
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
  }

  /// button box-shadow outer layers (normal / hover / active).
  ///
  /// في الـCSS الظل الخارجي بيتقص على برة الـborder-box، فمابيبانش تحت
  /// التعبئة الشفافة. من غير القص ده الزر كله بيغمق (الظل بيبان من جوه).
  void _paintButtonShadows(Canvas canvas, Rect rect, double rr) {
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect.inflate(2 * em))
        ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(rr))),
    );
    final dy = _lerp(0.25 * em, 0.15 * em, hover);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.shift(Offset(0, dy)),
        Radius.circular(rr),
      ),
      Paint()
        ..color = _black(_lerp(0.16, 0.20, hover))
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          math.max(1, _lerp(0.125 * em, 0.05 * em, hover)),
        ),
    );

    if (press > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.shift(Offset(0, 0.225 * em)),
          Radius.circular(rr),
        ),
        Paint()
          ..color = _black(0.05 * press)
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            math.max(1, 0.05 * em),
          ),
      );
      if (pressGlow > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect.shift(Offset(0, 0.25 * em)),
            Radius.circular(rr),
          ),
          Paint()
            ..color = _white(0.75 * press * pressGlow)
            ..maskFilter = MaskFilter.blur(
              BlurStyle.normal,
              math.max(1, 0.02 * em),
            ),
        );
      }
    }
    canvas.restore();
  }

  /// button background + inset shadows.
  void _paintGlassFill(Canvas canvas, Rect rect, RRect pill, RRect innerPill) {
    canvas.save();
    canvas.clipRRect(pill);

    // linear-gradient(-75deg, white .05, white .2, white .05)
    final axis = _cssAxis(-75, rect);
    final fill = fillColors ?? [_white(0.02), _white(0.07), _white(0.02)];
    canvas.drawRRect(
      pill,
      Paint()
        ..shader = ui.Gradient.linear(
          axis.begin,
          axis.end,
          fill,
          fill.length == 2 ? null : const [0, 0.5, 1],
        ),
    );

    // inset 0 0.125em 0.125em rgba(0,0,0,.05)
    final band = 0.25 * em;
    final top = Rect.fromLTWH(0, 0, rect.width, band);
    canvas.drawRect(
      top,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_black(0.05), _black(0)],
        ).createShader(top),
    );

    // inset 0 -0.125em 0.125em rgba(255,255,255,.5)
    if (sheen > 0) {
      final bottom = Rect.fromLTWH(0, rect.height - band, rect.width, band);
      canvas.drawRect(
        bottom,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [_white(0.5 * sheen), _white(0)],
          ).createShader(bottom),
      );

      // 0 0 0.1em 0.25em inset rgba(255,255,255,.2) -> .5 on hover
      canvas.drawRRect(
        innerPill,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.25 * em
          ..color = _white(_lerp(0.2, 0.5, hover) * sheen)
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            math.max(0.5, _lerp(0.1 * em, 0.05 * em, hover)),
          ),
      );
    }

    // active: inset 0 0.25em 0.05em 0 rgba(0,0,0,.15)
    if (press > 0) {
      final topPress = Rect.fromLTWH(0, 0, rect.width, 0.3 * em);
      canvas.drawRect(
        topPress,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_black(0.15 * press), _black(0)],
          ).createShader(topPress),
      );
    }

    canvas.restore();
  }

  /// button::after — conic-gradient border + inner white hairline.
  void _paintBorder(
    Canvas canvas,
    Rect rect,
    Path ringPath,
    RRect innerPill,
    double bw,
  ) {
    // --angle-1: -75deg -> -125deg on hover -> -75deg on active
    final angle1 = _lerp(_lerp(-75, -125, hover), -75, press);
    final start = (angle1 - 90) * math.pi / 180;

    final conic = ui.Gradient.sweep(
      rect.center,
      [
        _black(0.5),
        _black(0),
        _black(0),
        _black(0.5),
        _black(0),
        _black(0),
        _black(0.5),
      ],
      const [0, 0.05, 0.40, 0.50, 0.60, 0.95, 1.0],
      TileMode.clamp,
      start,
      start + 2 * math.pi,
    );

    canvas.drawPath(ringPath, Paint()..color = _white(0.5 * rimAlpha));
    canvas.drawPath(ringPath, Paint()..shader = conic);

    // box-shadow: inset 0 0 0 calc(var(--border-width)/2) rgba(255,255,255,.5)
    canvas.drawRRect(
      innerPill,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = bw / 2
        ..color = _white(0.5 * rimAlpha),
    );
  }

  /// button span::after — animated screen-blended specular shine.
  void _paintShine(Canvas canvas, Rect innerRect, RRect innerPill) {
    // الكروت اللي صورتها بتملا للحافة (glossAbove): اللمعة أضيق وأخف،
    // لأن اللمعة الكاملة بتغسل ركن الصورة على مقاس كارت كبير (ماركو ٢٣/١٢).
    final card = glossAbove;
    final angle2 =
        card ? _lerp(-62, -40, press) : _lerp(-45, -15, press);
    final posX = _lerp(_lerp(0.0, 0.25, hover), 0.50, press);
    final posY = _lerp(0.50, 0.15, press);

    // background-size: 200% 200%; background-position: posX posY
    final bg = Rect.fromLTWH(
      innerRect.left - posX * innerRect.width,
      innerRect.top - posY * innerRect.height,
      innerRect.width * 2,
      innerRect.height * 2,
    );
    final axis = _cssAxis(angle2, bg);
    final peak = shinePeak ?? (card ? 0.22 : 0.5);

    canvas.save();
    canvas.clipRRect(innerPill);
    canvas.drawRect(
      innerRect,
      Paint()
        ..shader = ui.Gradient.linear(
          axis.begin,
          axis.end,
          [_white(0), _white(peak), _white(peak), _white(0)],
          card
              ? const [0, 0.44, 0.50, 0.54]
              : const [0, 0.40, 0.50, 0.55],
        )
        ..blendMode = BlendMode.screen,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GlassPainter old) =>
      old.em != em ||
      old.hover != hover ||
      old.press != press ||
      old.radius != radius ||
      old.fillColors != fillColors ||
      old.rimAlpha != rimAlpha ||
      old.sheen != sheen ||
      old.pressGlow != pressGlow ||
      old.shinePeak != shinePeak ||
      old.glossAbove != glossAbove ||
      old.shine != shine;
}

Color _white(double a) => Color.fromRGBO(255, 255, 255, _clamp(a, 0, 1));
Color _black(double a) => Color.fromRGBO(0, 0, 0, _clamp(a, 0, 1));
double _clamp(double v, double min, double max) =>
    v < min ? min : (v > max ? max : v);
double _lerp(double a, double b, double t) => a + (b - a) * t;
