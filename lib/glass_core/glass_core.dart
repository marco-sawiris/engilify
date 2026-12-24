// نواة الزجاج الجديدة. مصدرها الوحيد: glass-button.html (مرجع ماركو).
// مفيش أي اعتماد على أي كود زجاج قديم في التطبيق.
//
// خريطة CSS -> هنا (كل المقاسات بالـem = حجم خط العنصر):
//  .button-shadow::after  -> GlassPaint.shadowRing   (حلقة ٠٫١٢٥em متبلمة، تدرّج ٠٫٢→٠٫١)
//  button background      -> GlassPaint.body          (تدرّج -75° ٠٫٠٥/٠٫٢/٠٫٠٥)
//  button box-shadow      -> GlassPaint.outer + body  (٥ ظلال، و٧ في :active)
//  backdrop-filter        -> GlassSurface (BackdropFilter)
//  button::after          -> GlassPaint.rim           (conic + أبيض ٠٫٥ بقناع exclude)
//  span::after            -> GlassPaint.sheen         (لمعة screen بمقاس ٢٠٠٪)
//  :hover / :active       -> قيمتا hover و press (٠..١) متحركتين ٤٠٠ms
//  .button-wrap:active    -> rotate3d(1,0,0,25deg)
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';

/// كل أرقام المرجع في مكان واحد.
class GlassTokens {
  const GlassTokens._();

  /// قيم Glass & Motion المشتركة للتطبيق.
  /// أنصاف الأقطار حسب نوع السطح، بدل أرقام متفرقة بين المكونات.
  static const double buttonRadius = 8;
  static const double cardRadius = 28;
  static const double sheetRadius = 32;
  static const double imageCardRadius = 14;
  static const double rowRadius = 16;
  static const double circularRadius = 999;

  /// بلور موحد لكل الأسطح الزجاجية.
  static const double backdropBlur = 16;

  /// مقاييس الضغط الموحدة لعناصر التحكم.
  static const double pressScale = 0.94;
  static const double pressTiltDeg = 8;
  static const Duration pressDuration = Duration(milliseconds: 180);

  /// استثناء مقصود لكروت الرئيسية الكبيرة: نحافظ على ميلها الحالي كما هو.
  static const double homeHeroTiltDeg = 25;
  static const double homeHeroPressScale = 1.0;

  /// --anim--hover-time / --anim--hover-ease
  static const Duration time = Duration(milliseconds: 400);
  static const Curve ease = Cubic(0.25, 1, 0.5, 1);

  /// button:hover { transform: scale(0.975) }
  static const double hoverScale = 0.975;

  /// زاوية المرجع الأصلية، محفوظة للاستخدامات التي تطلبها صراحةً.
  static const double tiltDeg = homeHeroTiltDeg;

  /// منظور موحّد لحركة الضغط. strictReference وclearMotion يقدرا يبدّلاه
  /// وقت التشغيل لو احتجنا مقارنة حرفية بالمرجع أو حركة أخف.
  static double perspective = 0.001;

  /// على التاتش المرجع بيثبّت --angle-1 على -75° (media hover:none)، يعني
  /// مفيش حافة بتتحرك على الموبايل. ٠ = حرفي زي المرجع، ١ = الحافة بتلف مع
  /// الضغط بمدى الهوفر (٥٠°)، وأي قيمة بينهم بتخفّف المدى. قابلة للتعديل.
  static double touchRimSweep = 1.0;

  /// مطابقة الـHTML حرفيًا: حافة ثابتة على اللمس، وميل من غير perspective.
  static void strictReference() {
    touchRimSweep = 0.0;
    perspective = 0.0;
  }

  /// حركة أوضح على الموبايل: حافة بتلف مع الضغط + ميل بمنظور خفيف.
  static void clearMotion() {
    touchRimSweep = 1.0;
    perspective = 0.0008;
  }

  /// حالة «مختار»: مش في المرجع، فمتفصّلة بنفس هندسته (نفس الحلقة والجسم) وبلون
  /// سيان التطبيق بس.
  static const Color cyan = Color(0xFF20C7E8);

  /// --border-width: clamp(1px, 0.0625em, 4px)
  static double border(double em) => (0.0625 * em).clamp(1.0, 4.0);

  /// كل أسطح الزجاج تستخدم نفس قيمة البلور المعتمدة.
  static double blurSigma(double em, double hover) => backdropBlur;

  /// زاوية --angle-1: -75 ساكنة، -125 هوفر (ماوس)، -75 مضغوط. على التاتش
  /// ثابتة -75 في المرجع، فهنا بتلف بنسبة [touchRimSweep] مع الضغط.
  static double rimAngle(double press, double hover, bool fine) => fine
      ? -75 - 50 * hover * (1 - press)
      : -75 - 50 * touchRimSweep * press;
}

double _l(double a, double b, double t) => a + (b - a) * t;

RRect glassRRect(Rect r, double? radius) => RRect.fromRectAndRadius(
  r,
  Radius.circular(math.min(radius ?? GlassTokens.circularRadius, r.shortestSide / 2)),
);

/// linear-gradient(<deg>, ...) بنفس تعريف CSS (0° فوق، مع عقارب الساعة).
ui.Shader _cssLinear(
  Rect r,
  double deg,
  List<Color> colors,
  List<double> stops,
) {
  final a = deg * math.pi / 180;
  final d = Offset(math.sin(a), -math.cos(a));
  final half = (r.width * d.dx).abs() / 2 + (r.height * d.dy).abs() / 2;
  return ui.Gradient.linear(
    r.center - d * half,
    r.center + d * half,
    colors,
    stops,
  );
}

/// رسم طبقات المرجع. كلها دوال نقية بتاخد قيم الحالة (٠..١).
class GlassPaint {
  const GlassPaint._();

  /// .button-shadow: حلقة سمكها ٠٫١٢٥em تحت الزر، تدرّج رأسي، متبلمة.
  static void shadowRing(
    Canvas c,
    Rect b,
    double? radius,
    double em,
    double p,
    double h,
  ) {
    final top = _l(_l(0.5, 0.125, h), 0.5, p) * em;
    final blur = _l(
      _l((0.125 * em).clamp(2.0, 12.0), (0.0625 * em).clamp(2.0, 6.0), h),
      (0.125 * em).clamp(2.0, 12.0),
      p,
    );
    final a = _l(1, 0.75, p);
    final ring = Rect.fromLTWH(
      b.left + 0.125 * em,
      b.top + top,
      math.max(0, b.width - 0.25 * em),
      math.max(0, b.height - 0.25 * em),
    );
    if (ring.isEmpty) return;
    c.drawRRect(
      glassRRect(ring, radius).deflate(0.0625 * em),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.125 * em
        ..shader = _cssLinear(
          ring,
          180,
          [Color.fromRGBO(0, 0, 0, 0.2 * a), Color.fromRGBO(0, 0, 0, 0.1 * a)],
          const [0, 1],
        )
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
  }

  /// الظلال الخارجية بس (بتتقص جوه الزر): drop + (في :active) الظل التاني
  /// وحافة الضوء الأبيض تحت.
  static void outer(Canvas c, RRect rr, double em, double p, double h) {
    final rect = rr.outerRect;
    c.save();
    c.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect.inflate(6 * em))
        ..addRRect(rr),
    );
    final dy = _l(_l(0.25, 0.15, h), 0.125, p) * em;
    final blur = _l(_l(0.125, 0.05, h), 0.125, p) * em;
    final spread = _l(_l(-0.125, -0.1, h), -0.125, p) * em;
    final alpha = _l(_l(0.2, 0.25, h), 0.2, p);
    c.drawRRect(
      rr.inflate(spread).shift(Offset(0, dy)),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2),
    );
    if (p > 0) {
      c.drawRRect(
        rr.shift(Offset(0, 0.225 * em)),
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, 0.05 * p)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.025 * em),
      );
      c.drawRRect(
        rr.shift(Offset(0, 0.25 * em)),
        Paint()..color = Color.fromRGBO(255, 255, 255, 0.75 * p),
      );
    }
    c.restore();
  }

  static void _inset(
    Canvas c,
    RRect rr,
    double dx,
    double dy,
    double blur,
    double spread,
    Color color,
  ) {
    if (color.a == 0) return;
    final hole = rr.deflate(spread).shift(Offset(dx, dy));
    c.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rr.outerRect.inflate(blur * 3 + spread + dx.abs() + dy.abs() + 4))
        ..addRRect(hole),
      Paint()
        ..color = color
        ..maskFilter = blur > 0
            ? MaskFilter.blur(BlurStyle.normal, blur / 2)
            : null,
    );
  }

  /// background -75° + ظلال الـinset الأربعة (والخامس في :active). [sel] بيضيف
  /// غسلة وتوهّج سيان.
  static void body(
    Canvas c,
    RRect rr,
    double em,
    double p,
    double h,
    double sel, {
    Color tint = GlassTokens.cyan,
    List<Color>? fill,
  }) {
    final rect = rr.outerRect;
    c.save();
    c.clipRRect(rr);
    c.drawRect(
      rect,
      Paint()
        ..shader = _cssLinear(
          rect,
          -75,
          fill ?? const [
            // تعبئة المرجع ٠٫٠٥/٠٫٢ مش باينة على خلفية كحلي غامقة،
            // فبقت أوضح شوية بنفس التدرّج (ماركو ٢٢/١٢).
            Color.fromRGBO(255, 255, 255, 0.10),
            Color.fromRGBO(255, 255, 255, 0.30),
            Color.fromRGBO(255, 255, 255, 0.10),
          ],
          const [0, 0.5, 1],
        ),
    );
    if (sel > 0) {
      c.drawRect(
        rect,
        Paint()..color = tint.withValues(alpha: 0.12 * sel),
      );
    }
    _inset(c, rr, 0, 0.125 * em, 0.125 * em, 0, const Color.fromRGBO(0, 0, 0, 0.05));
    _inset(c, rr, 0, -0.125 * em, 0.125 * em, 0, const Color.fromRGBO(255, 255, 255, 0.5));
    _inset(
      c,
      rr,
      0,
      0,
      _l(_l(0.1, 0.05, h), 0.1, p) * em,
      _l(_l(0.25, 0.1, h), 0.25, p) * em,
      Color.fromRGBO(255, 255, 255, _l(_l(0.2, 0.5, h), 0.2, p)),
    );
    if (p > 0) {
      _inset(c, rr, 0, 0.25 * em, 0.05 * em, 0, Color.fromRGBO(0, 0, 0, 0.15 * p));
    }
    if (sel > 0) {
      _inset(c, rr, 0, 0, 0.3 * em, 0.25 * em,
          tint.withValues(alpha: 0.38 * sel));
    }
    c.restore();
  }

  /// button::after: حلقة سمكها --border-width متمركزة على الحافة. قاعدة بيضا
  /// ٠٫٥ + conic أسود (exclude mask) + ظل inset أبيض ٠٫٥ على نصفها الخارجي.
  static void rim(
    Canvas c,
    RRect rr,
    double em,
    double angleDeg,
    double sel, {
    Color tint = GlassTokens.cyan,
  }) {
    final bw = GlassTokens.border(em);
    final rect = rr.outerRect;
    final base = sel > 0
        ? Color.lerp(
            const Color.fromRGBO(255, 255, 255, 0.5),
            tint.withValues(alpha: 0.95),
            sel,
          )!
        : const Color.fromRGBO(255, 255, 255, 0.5);
    Paint ring() => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = bw;
    c.drawRRect(rr, ring()..color = base);
    c.drawRRect(
      rr,
      ring()
        ..shader = SweepGradient(
          colors: const [
            Color.fromRGBO(0, 0, 0, 0.5),
            Color.fromRGBO(0, 0, 0, 0),
            Color.fromRGBO(0, 0, 0, 0),
            Color.fromRGBO(0, 0, 0, 0.5),
            Color.fromRGBO(0, 0, 0, 0),
            Color.fromRGBO(0, 0, 0, 0),
            Color.fromRGBO(0, 0, 0, 0.5),
          ],
          stops: const [0, 0.05, 0.40, 0.50, 0.60, 0.95, 1],
          transform: GradientRotation((angleDeg - 90) * math.pi / 180),
        ).createShader(rect),
    );
    c.drawRRect(
      rr.inflate(bw / 4),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = bw / 2
        ..color = sel > 0 ? base : const Color.fromRGBO(255, 255, 255, 0.5),
    );
  }

  /// span::after: لمعة بيضا ٠٫٥ بمزج screen، مقاسها ٢٠٠٪، مكانها
  /// (٠٪,٥٠٪) -> هوفر (٢٥٪,٥٠٪) -> ضغط (٥٠٪,١٥٪) والزاوية -45° -> -15°.
  static void sheen(
    Canvas c,
    RRect rr,
    double em,
    double p,
    double h,
    bool fine,
  ) {
    final bw = GlassTokens.border(em);
    final inner = rr.deflate(bw / 2);
    if (inner.width <= 0 || inner.height <= 0) return;
    final r = inner.outerRect;
    final posX = _l(0.25 * h, 0.5, p);
    final posY = _l(0.5, 0.15, p);
    // --angle-2: -45° ساكنة → -15° على :active. المرجع بيثبّتها -45 على
    // التاتش في media query، لكن ماركو عايز الزاوية والمكان يتغيّروا مع
    // الضغط (٢٣/١٢)، فالزاوية بتلف دايمًا.
    final angle = -45.0 + 30 * p;
    final img = Rect.fromLTWH(
      r.left - posX * r.width,
      r.top - posY * r.height,
      r.width * 2,
      r.height * 2,
    );
    c.saveLayer(r.inflate(2), Paint()..blendMode = BlendMode.screen);
    c.clipRRect(inner);
    c.drawRect(
      img,
      Paint()
        ..shader = _cssLinear(
          img,
          angle,
          const [
            Color.fromRGBO(255, 255, 255, 0),
            Color.fromRGBO(255, 255, 255, 0.5),
            Color.fromRGBO(255, 255, 255, 0.5),
            Color.fromRGBO(255, 255, 255, 0),
            Color.fromRGBO(255, 255, 255, 0),
          ],
          const [0, 0.40, 0.50, 0.55, 1],
        ),
    );
    c.restore();
  }

  static void focus(Canvas c, RRect rr) => c.drawRRect(
    rr.inflate(3),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = GlassTokens.cyan,
  );
}

/// قيمة الضغط المتحركة لتحت: أي سطح زجاجي جوه عنصر مضغوط (بلاطة، صف) بياخدها.
class GlassPressScope extends InheritedWidget {
  const GlassPressScope({
    super.key,
    required this.press,
    required this.fine,
    required super.child,
  });

  final Animation<double> press;
  final bool fine;

  static GlassPressScope? maybeOf(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<GlassPressScope>();

  @override
  bool updateShouldNotify(GlassPressScope old) =>
      old.press != press || old.fine != fine;
}

/// حالة الضغط/الهوفر المتحركة + الميل. بتتشارك بين [GlassSurface] و V3Pressable.
mixin GlassInteractionState<T extends StatefulWidget>
    on State<T>, TickerProviderStateMixin<T> {
  late final AnimationController pressC = AnimationController(
    vsync: this,
    duration: GlassTokens.pressDuration,
    reverseDuration: GlassTokens.pressDuration,
  );
  late final AnimationController hoverC = AnimationController(
    vsync: this,
    duration: GlassTokens.time,
    reverseDuration: GlassTokens.time,
  );

  /// CSS بيطبّق نفس الـease ناحية الهدف في الاتجاهين، فالرجوع بالمنحنى المقلوب.
  late final Animation<double> press = CurvedAnimation(
    parent: pressC,
    curve: GlassTokens.ease,
    reverseCurve: GlassTokens.ease.flipped,
  );
  late final Animation<double> hover = CurvedAnimation(
    parent: hoverC,
    curve: GlassTokens.ease,
    reverseCurve: GlassTokens.ease.flipped,
  );

  /// آخر مؤشر كان ماوس؟ (على التاتش المرجع بيثبّت الحافة واللمعة).
  bool fine = false;

  void setPressed(bool v) => v ? pressC.forward() : pressC.reverse();
  void setHover(bool v) => v ? hoverC.forward() : hoverC.reverse();

  void disposeInteraction() {
    pressC.dispose();
    hoverC.dispose();
  }

  /// حركة الضغط القياسية: ميل ٨° وتصغير ٠٫٩٤ من GlassTokens.
  /// كروت الرئيسية الكبيرة لا تستخدم GlassSurface؛ استثناؤها محفوظ في HomeGlass.
  Matrix4 tilt(double p, double h) {
    final scale = 1 - (1 - GlassTokens.pressScale) * p;
    return Matrix4.identity()
      ..setEntry(3, 2, GlassTokens.perspective)
      ..rotateX(GlassTokens.pressTiltDeg * math.pi / 180 * p)
      ..scaleByDouble(scale, scale, scale, 1);
  }
}

/// السطح التفاعلي الموحّد. أي حاجة بتتضغط أو بتتحدد في التطبيق بتتبني منه.
class GlassSurface extends StatefulWidget {
  const GlassSurface({
    super.key,
    this.child,
    this.label,
    this.icon,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.selected = false,
    this.loading = false,
    this.em = 16,
    this.radius,
    this.ink,
    this.overlay = false,
    this.clipChild = false,
    this.expand = false,
    this.inset = true,
    this.selectedTint = GlassTokens.cyan,
    this.quiet = false,
    this.topAlpha = 1.0,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// بادنج بسمك الحافة حوالين المحتوى. أوقفه لما المحتوى ليه مقاس ثابت.
  final bool inset;

  /// لون حالة «مختار» (سيان افتراضيًا؛ أبيض للتابات اللي ماركو مش عايزها زرقا).
  final Color selectedTint;

  /// الحافة واللمعة مخفيّتين في الراحة وبتظهر مع الضغط/الهوفر/الاختيار بس.
  final bool quiet;

  /// شفافية طبقة الحافة+اللمعة لما العنصر مش quiet (١ = زي المرجع).
  /// الرئيسية بتستخدم أقل من ١ عشان اللمعة تفضل على مستوى الفرع (ماركو ٢٠/١٢).
  final double topAlpha;
  final Widget? child;
  final String? label;
  final IconData? icon;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool enabled;

  /// حالة باقية (سيان)، مختلفة عن الضغط اللي هو ميل ولمعة بتزحف.
  final bool selected;
  final bool loading;
  final double em;

  /// فاضي = pill (٩٩٩vw زي المرجع)، ودايرة لو العنصر مربع.
  final double? radius;
  final Color? ink;

  /// للعناصر اللي ليها تعبئة وبلور خاصين (كارت): حافة ولمعة وميل بس.
  final bool overlay;
  final bool clipChild;

  /// يحافظ على قيود الأب بدل ما يتلف حوالين المحتوى.
  final bool expand;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<GlassSurface> createState() => _GlassSurfaceState();
}

class _GlassSurfaceState extends State<GlassSurface>
    with TickerProviderStateMixin, GlassInteractionState<GlassSurface> {
  bool _focus = false;

  bool get _on =>
      widget.enabled &&
      !widget.loading &&
      (widget.onTap != null || widget.onLongPress != null);

  @override
  void didUpdateWidget(covariant GlassSurface old) {
    super.didUpdateWidget(old);
    if (!_on && pressC.value > 0) pressC.reverse();
  }

  @override
  void dispose() {
    disposeInteraction();
    super.dispose();
  }

  Widget _content(double em) {
    final ink = (widget.ink ?? (widget.selected ? GlassTokens.cyan : Colors.white))
        .withValues(alpha: widget.enabled ? 1 : 0.35);
    Widget c =
        widget.child ??
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 1.5 * em, vertical: 0.875 * em),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.rtl,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: em * 1.15, color: ink),
                SizedBox(width: 0.45 * em),
              ],
              Text(
                widget.label ?? '',
                maxLines: 1,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: em,
                  height: 1.25,
                  fontWeight: FontWeight.w500,
                  color: ink,
                  shadows: [
                    Shadow(
                      color: const Color.fromRGBO(0, 0, 0, 0.1),
                      blurRadius: 0.05 * em,
                      offset: Offset(0, 0.25 * em),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
    if (widget.loading) {
      c = Stack(
        alignment: Alignment.center,
        children: [
          Opacity(opacity: 0.35, child: c),
          SizedBox(
            width: em * 1.2,
            height: em * 1.2,
            child: CircularProgressIndicator(strokeWidth: 2, color: ink),
          ),
        ],
      );
    }
    if (widget.clipChild && widget.child != null) {
      final bw = GlassTokens.border(em);
      c = ClipRRect(
        borderRadius: BorderRadius.circular(
          math.max(0, (widget.radius ?? GlassTokens.circularRadius) - (widget.overlay ? 0 : bw)),
        ),
        child: c,
      );
    }
    return Padding(
      padding: EdgeInsets.all(
        (widget.overlay || !widget.inset) ? 0 : GlassTokens.border(em),
      ),
      child: c,
    );
  }

  @override
  Widget build(BuildContext context) {
    final on = _on;
    final em = widget.em;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    // الليبل المرئي (Text جوه المحتوى) بيتقرا لوحده، فبنحط ليبل على الـSemantics
    // بس لما يكون فيه child مخصّص (مفيش نص مرئي) أو ليبل صريح — وإلا قارئ الشاشة
    // كان بيقول الاسم مرتين («تجربة / تجربة»).
    return Semantics(
      button: true,
      enabled: widget.enabled,
      selected: widget.selected,
      label: widget.semanticLabel ??
          (widget.child != null ? widget.label : null),
      child: FocusableActionDetector(
        enabled: on,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: on ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (v) {
          fine = true;
          setHover(v);
        },
        onShowFocusHighlight: (v) => setState(() => _focus = v),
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
            onTapDown: on ? (_) => setPressed(true) : null,
            onTapUp: on ? (_) => setPressed(false) : null,
            onTapCancel: on ? () => setPressed(false) : null,
            onTap: on ? widget.onTap : null,
            onLongPress: on ? widget.onLongPress : null,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: widget.selected ? 1.0 : 0.0),
              duration: GlassTokens.time,
              curve: GlassTokens.ease,
              builder: (context, sel, _) => AnimatedBuilder(
                animation: Listenable.merge([press, hover]),
                builder: (context, _) {
                  final p = press.value, h = hover.value;
                  final radius = widget.radius;
                  return Transform(
                    alignment: Alignment.center,
                    // تقليل الحركة: من غير ميل ولا scale، والمادة تفضل.
                    transform: reduce ? Matrix4.identity() : tilt(p, h),
                    child: Stack(
                      fit: widget.expand ? StackFit.passthrough : StackFit.loose,
                      clipBehavior: Clip.none,
                      children: [
                        // مسطح (ماركو ٢١/١٢): مفيش زجاج ولا لمعة ولا حافة —
                        // تعبئة سماوية خفيفة للنشط وتظليل خفيف وقت الضغط بس.
                        if (!widget.overlay)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius:
                                      BorderRadius.circular(radius ?? GlassTokens.circularRadius),
                                  color: sel > 0.5
                                      ? widget.selectedTint
                                          .withValues(alpha: 0.12)
                                      : p > 0.01
                                          ? Colors.white
                                              .withValues(alpha: 0.05 * p)
                                          : Colors.transparent,
                                ),
                              ),
                            ),
                          ),
                        _content(em),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _Layer { outer, body, top }

class _GlassLayerPainter extends CustomPainter {
  _GlassLayerPainter(
    this.layer,
    this.em,
    this.radius,
    this.p,
    this.h,
    this.sel,
    this.fine,
    this.focused,
    this.tint,
    this.alpha,
  );

  final _Layer layer;
  final double em;
  final double? radius;
  final double p, h, sel;
  final bool fine, focused;
  final Color tint;
  final double alpha;

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    final rr = glassRRect(rect, radius);
    switch (layer) {
      case _Layer.outer:
        GlassPaint.shadowRing(canvas, rect, radius, em, p, h);
        GlassPaint.outer(canvas, rr, em, p, h);
      case _Layer.body:
        GlassPaint.body(canvas, rr, em, p, h, sel, tint: tint);
      case _Layer.top:
        if (alpha < 1) {
          canvas.saveLayer(
            rect.inflate(8),
            Paint()..color = Color.fromRGBO(255, 255, 255, alpha),
          );
        }
        GlassPaint.rim(canvas, rr, em, GlassTokens.rimAngle(p, h, fine), sel,
            tint: tint);
        GlassPaint.sheen(canvas, rr, em, p, h, fine);
        if (alpha < 1) canvas.restore();
        if (focused) GlassPaint.focus(canvas, rr);
    }
  }

  @override
  bool shouldRepaint(_GlassLayerPainter o) =>
      o.layer != layer ||
      o.em != em ||
      o.radius != radius ||
      o.p != p ||
      o.h != h ||
      o.sel != sel ||
      o.fine != fine ||
      o.tint != tint ||
      o.alpha != alpha ||
      o.focused != focused;
}

/// بديل ListTile على [GlassSurface]: نفس الباراميترات اللي بيستخدمها التطبيق
/// (leading/title/subtitle/trailing/onTap/dense/contentPadding)، وكل صف بيبقى
/// سطح زجاجي بنفس حافة المرجع المتحركة.
class GlassListTile extends StatelessWidget {
  const GlassListTile({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.dense = false,
    this.contentPadding,
    this.shape,
    this.selected = false,
    this.enabled = true,
  });

  final Widget? leading;
  final Widget? title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool dense;
  final EdgeInsetsGeometry? contentPadding;

  /// محفوظة للتوافق مع ListTile؛ الشكل من السطح الزجاجي.
  final ShapeBorder? shape;
  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) => GlassSurface(
    radius: 16,
    em: 14,
    expand: true,
    selected: selected,
    enabled: enabled,
    onTap: onTap,
    child: Padding(
      padding:
          contentPadding ??
          EdgeInsets.symmetric(horizontal: 16, vertical: dense ? 8 : 12),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                fontFamily: 'Cairo',
                color: Colors.white,
                fontSize: 15,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [?title, ?subtitle],
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    ),
  );
}

/// بيشيل تعبئة وحافة وظل الديكور القديم ويسيب الشكل (دايرة/radius) والصورة بس،
/// عشان السطح الزجاجي هو اللي يرسم المادة. بيتحط حوالين decoration القديم
/// جوه عناصر NxPressable/PressScale اللي بتستخدم `glass: true`.
BoxDecoration glassStrip(Decoration? d) {
  if (d is BoxDecoration) {
    return BoxDecoration(
      shape: d.shape,
      borderRadius: d.shape == BoxShape.circle ? null : d.borderRadius,
      image: d.image,
    );
  }
  return const BoxDecoration();
}
