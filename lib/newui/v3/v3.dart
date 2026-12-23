import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';

import '../../app_state.dart';
import '../../liquid_glass.dart';
import '../glass_button.dart';
import '../glass_css.dart';
import '../../glass_core/glass_core.dart';
import '../../widgets.dart' show BgBackdrop;
import 'mini_player_v3.dart';
import 'home_glass.dart';

/// نسخة التطبيق بتتولّد من `pubspec.yaml` في `version.g.dart`،
/// وبيتحقّق منها اختبار `version_matches_pubspec` فمستحيل تفضل قديمة.
export 'version.g.dart';

/// الاتجاه البصري الجديد (من صور ماركو المرجعية، ١٦ ديسمبر):
/// كحلي غامق جدًا كأرضية، كروت كحلية أفتح بحدود سماوية خفيفة، أكسنت سماوي،
/// Cairo للواجهة، وخط نسخي (Naskh) للنص الكتابي.
/// عزل الأرقام والرموز في سطر عربي (LRI…PDI) عشان الترتيب ما ينقلبش.
const String kAppName = 'إنجليفاي';

/// مسافة واحدة موحّدة بين مستطيلات الرئيسية (ماركو ٢٠/١٢).
const double _kHomeGap = 12;


String isolateDigits(String s) => s.replaceAllMapped(
      // أرقام بس (ومعاها : . ٫ %) من غير أي مسافات — المسافات تفضل بره العزل
      // عشان الترتيب الطبيعي للكلام العربي ما يتلخبطش.
      RegExp(r'[0-9\u0660-\u0669]+(?:\s*[:.,\u060c\-\u2013+]\s*[0-9\u0660-\u0669]+)*%?'),
      (m) => '\u2066${m.group(0)!}\u2069',
    );

/// أرقام غربية دايمًا: أي نص جاي من بيانات التطبيق بأرقام هندية بيتحوّل قبل العرض.
String western(String s) => s.replaceAllMapped(
      RegExp(r'[\u0660-\u0669]'),
      (m) => '${m.group(0)!.codeUnitAt(0) - 0x0660}',
    );

/// تنظيف طبقة العرض: مفيش مسافة قبل فاصلة/نقطة/قوس، ومفيش مسافة بعد قوس فاتح.
/// تظليل النص مع الصوت (ماركو ٢٢/١٢): الكلمة اللي بتتنطق بلون سماوي ووهج
/// ناعم — مفيش مستطيل ولا حدود. [mode]: 1 = سطر (٥ كلمات)، 2 = كلمة-كلمة.
/// [progress] نسبة اللي اتقرا من الوحدة (0..1).
TextSpan syncGlowSpan(String text, double progress, TextStyle style, int mode) {
  final tint = AppState.syncColor.value;
  if (mode <= 0 || tint == null) return TextSpan(text: text, style: style);
  // ماركو ٢٢/١٢: التلوين يبقى للآية كلها اللي بتتقرأ، مش جزء جزء —
  // فمفيش تقسيم بالكلمات ولا تقدّم: طول ما الآية هي الشغّالة بتتلوّن كلها.
  final words = text.split(' ');
  if (words.length < 2) return TextSpan(text: text, style: style);
  final cut = words.length;
  final c = Color(tint);
  final onStyle = style.copyWith(
    color: c,
    fontWeight: FontWeight.w600,
    shadows: [
      Shadow(color: c.withValues(alpha: 0.55), blurRadius: 14),
      Shadow(color: c.withValues(alpha: 0.25), blurRadius: 26),
    ],
  );
  final spans = <InlineSpan>[];
  for (var i = 0; i < words.length; i++) {
    spans.add(TextSpan(text: words[i], style: i < cut ? onStyle : style));
    if (i != words.length - 1) spans.add(const TextSpan(text: ' '));
  }
  return TextSpan(style: style, children: spans);
}

String tidyPunct(String s) => s
    .replaceAllMapped(RegExp(r'\s+([،؛:.!؟\)\]])'), (m) => m.group(1)!)
    .replaceAllMapped(RegExp(r'([\(\[])\s+'), (m) => m.group(1)!);

/// سطر لاتيني جوه نص عربي: بيتعزل LTR كوحدة واحدة عشان ما يتقلبش.
String ltr(String s) => '\u2066$s\u2069';

/// مرجع قراءة بشكل موحّد للعرض: «مزامير 6: 11-32».
///
/// الداتا محفوظة بصيغة «السفر إصحاح : آيات» بمسافات حوالين النقطتين والشرطة
/// (مثال "مزامير 6 : 11 - 32" و"مزامير 92 : 10 , 14 , 15"). الإصلاح في طبقة
/// العرض بس: بنقسم على أول ":"، بننضّف الآيات (الشرطة بدون مسافات، والفواصل
/// عربية)، وبنعزل «الإصحاح: الآيات» كوحدة LTR عشان الترتيب مايتقلبش جوه سطر
/// عربي. المصدر ما بيتلمسش.
String formatRef(String raw) {
  final s = western(raw).trim();
  if (s.isEmpty) return s;
  final i = s.indexOf(':');
  if (i < 0) return s.replaceAll(RegExp(r'\s+'), ' ');
  final head = s.substring(0, i).replaceAll(RegExp(r'\s+'), ' ').trim();
  final tail = s
      .substring(i + 1)
      .replaceAll(RegExp(r'\s*,\s*'), '\u060c ')
      .replaceAll(RegExp(r'\s*-\s*'), '-')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (tail.isEmpty) return head;
  final m = RegExp(r'^(.*?)\s*([0-9]+)$').firstMatch(head);
  final book = (m?.group(1) ?? '').trim();
  final chapter = m?.group(2);
  if (chapter == null || book.isEmpty) return '$head: $tail';
  return '$book ${ltr('$chapter: $tail')}';
}

/// شكل الوحدة حسب العدد (من غير الرقم): 0/1 مفرد، 2 مثنى، 3-10 جمع، 11+ مفرد.
String unitOf(int n, String one, String two, String few) {
  if (n == 2) return two;
  if (n >= 3 && n <= 10) return few;
  return one;
}

/// عدّ عربي سليم: 1 مفرد، 2 مثنى، 3-10 جمع قلة، 11+ تمييز مفرد منصوب.
String arCount(int n, String one, String two, String few, String many) {
  if (n == 1) return one;
  if (n == 2) return two;
  if (n >= 3 && n <= 10) return isolateDigits('$n') + ' ' + few;
  return isolateDigits('$n') + ' ' + many;
}

class V3 {
  const V3._();

  static const ground = Color(0xFF040A17);

  /// أرضية الشاشة: لو المستخدم مختار خلفية، بتبقى شفافة عشان الخلفية تبان
  /// من ورا كل الشاشات (قرار ماركو ١٨/١٢: الخلفية على التطبيق كله).
  // شفاف دايمًا: الصورة اللي ورا التطبيق هي الخلفية (ماركو ١٩/١٢).
  static Color get pageBg => const Color(0x00000000);
  static const cardTop = Color(0xFF0B1D38);
  static const cardBottom = Color(0xFF081428);
  static const cardLine = Color(0xFF17395F);
  static const chip = Color(0xFF12233F);
  static const cyan = Color(0xFF20C7E8);
  static const cyanDeep = Color(0xFF123FCE);
  /// النص: أبيض على الخلفيات الغامقة، غامق على الثيم الفاتح (ماركو ١٩/١٢).
  static Color get ink => _onLight ? const Color(0xFF0B1220) : const Color(0xFFFFFFFF);
  static bool get _onLight => AppState.bgById(AppState.bgId.value).light;
  static Color get ink2 => _onLight
      ? const Color(0xFF243044)
      : const Color(0xFFFFFFFF);
  static Color get ink3 => _onLight
      ? const Color(0xFF3B4859)
      : const Color(0xFFFFFFFF);

  /// أبيض شفاف بيتقلب أسود بنفس الشفافية على الثيم الفاتح: الحدود والشيبس
  /// والحالات المختارة لازم تبان على الخلفية الفاتحة كمان (ماركو ١٩/١٢).
  static Color veil(double a) =>
      (_onLight ? Colors.black : Colors.white).withValues(alpha: a);

  static const rCard = 20.0;
  static const rSmall = 16.0;

  /// مقياس الواجهة كله من مكان واحد (ماركو ١٩/١٢: الخطوط والزراير والكروت
  /// كبيرة). 1 = الحجم القديم، 0.85 = أصغر ١٥٪. غيّر الرقم ده وكل حاجة تصغر
  /// أو تكبر مع بعضها من غير ما الهيراركية تتغير.
  static const double kScale = 0.80;

  /// الصناديق (الارتفاع والعرض والبادنج) بتصغر أكتر من الخط شوية، عشان
  /// الزرار مايبقاش صندوق ضخم ونص صغير جواه (ماركو ١٩/١٢).
  static const double kBox = 0.72;

  /// مقاس بيدخل في مقياس الصناديق (للارتفاعات والعرض والبادنج).
  static double h(double v) => v * kBox;

  static TextStyle ui(double s, FontWeight w, Color c, {double h = 1.35}) {
    // النصوص الصغيرة (تحت العنوان والكابشن) بتصغر أقل من الكبيرة، عشان
    // تفضل مقروءة والنص يبان هو البطل مش الصندوق.
    final k = s <= 11 ? 0.88 : kScale;
    return TextStyle(
        fontFamily: 'Cairo',
        fontSize: s * k,
        fontWeight: w,
        color: c,
        height: h,
        shadows: _kTxtShadow);
  }

  static TextStyle get scripture => TextStyle(
    fontFamily: 'Naskh',
    fontSize: 21,
    height: 1.95,
    color: ink,
  );

  static BoxDecoration card({double radius = rCard, bool strong = false}) =>
      V3Claude.shell(radius: radius);
}

/// صليب بسيط مرسوم (زي الهيدر في الصورة).
class V3Cross extends StatelessWidget {
  final double size;
  final Color color;
  const V3Cross({super.key, this.size = 22, this.color = V3.cyan});
  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size(size, size),
        painter: _CrossPainter(color),
      );
}

/// صليب قبطي: عمود وذراعين قصيرين وثلاث نقط على الأطراف الحرة.
class _CrossPainter extends CustomPainter {
  final Color color;
  _CrossPainter(this.color);
  @override
  void paint(Canvas c, Size s) {
    final w = s.width;
    final t = w * 0.15;
    final p = Paint()..color = color;
    final r = t * 0.62;
    final armY = s.height * 0.30;
    // العمود
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w / 2 - t / 2, s.height * 0.13, t, s.height * 0.87),
            Radius.circular(t / 2)),
        p);
    // الذراعين
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.25, armY - t / 2, w * 0.5, t), Radius.circular(t / 2)),
        p);
    // النقط
    c.drawCircle(Offset(w / 2, s.height * 0.06), r, p);
    c.drawCircle(Offset(w * 0.14, armY), r, p);
    c.drawCircle(Offset(w * 0.86, armY), r, p);
  }

  @override
  bool shouldRepaint(covariant _CrossPainter old) => old.color != color;
}

/// أي عنصر قابل للضغط: scale ٠.٩٧ عند الضغط + الحافة تنوّر
/// (نفس إحساس الأزاز المرجعي). كل الأزرار والشيبس بتلف في الـwidget ده.
class V3Pressable extends StatefulWidget {
  final Widget Function(bool pressed) builder;
  final VoidCallback? onTap;
  /// ضغط طويل (بيستخدمه شريط الآية في القارئ).
  final VoidCallback? onLongPress;
  /// للاختبارات بس: يجبر حالة الضغط عشان نقدر نصوّر الفرق.
  static bool debugForcePressed = false;

  /// يجبر الضغط على العنصر ده لوحده (للرندرات: زرار مضغوط جنب زرار عادي).
  final bool forcePressed;

  /// نصف قطر حواف العنصر — الإطار والوهج بيرسموا بنفس الحواف.
  final double radius;
  const V3Pressable(
      {super.key,
      required this.builder,
      this.onTap,
      this.onLongPress,
      this.forcePressed = false,
      this.radius = 20});

  @override
  State<V3Pressable> createState() => _V3PressableState();
}

/// rotate3d(1, 0, 0, 25deg) من مرجع الزر: ميل لجوه حوالين المحور الأفقي،
/// بأنيميشن ١٢٠ms زي باقي حالات الزر.
class AnimatedRotation3d extends StatelessWidget {
  final bool pressed;
  final Duration duration;
  final Widget child;
  const AnimatedRotation3d(
      {super.key,
      required this.pressed,
      required this.child,
      this.duration = const Duration(milliseconds: 120)});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: pressed ? 25 * 3.1415926535 / 180 : 0.0),
      duration: duration,
      curve: Curves.easeOut,
      builder: (context, angle, _) => Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0015)
          ..rotateX(angle),
        child: child,
      ),
    );
  }
}

class _V3PressableState extends State<V3Pressable>
    with TickerProviderStateMixin, GlassInteractionState<V3Pressable> {
  bool _down = false;

  bool get _on => widget.onTap != null || widget.onLongPress != null;
  bool get _forced => widget.forcePressed || V3Pressable.debugForcePressed;

  @override
  void initState() {
    super.initState();
    if (_forced) pressC.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant V3Pressable old) {
    super.didUpdateWidget(old);
    if (_forced) {
      pressC.value = 1.0;
    } else if ((!_on || old.forcePressed) && !_down && pressC.value > 0) {
      pressC.reverse();
    }
  }

  @override
  void dispose() {
    disposeInteraction();
    super.dispose();
  }

  void _set(bool v) {
    if (!_on || _down == v) return;
    if (v) HapticFeedback.selectionClick();
    setState(() => _down = v);
    if (!_forced) setPressed(v);
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _down || _forced;
    // ديكورات الزجاج اللي بتتبني مباشرة جوه الـbuilder بتلتقط الضغط من هنا،
    // والباقي (بلاطات، صفوف) بياخده من GlassPressScope.
    final prev = V3ClaudeDeco.activeLive;
    V3ClaudeDeco.activeLive = press;
    final Widget built;
    try {
      built = widget.builder(pressed);
    } finally {
      V3ClaudeDeco.activeLive = prev;
    }
    return GlassPressScope(
      press: press,
      fine: fine,
      child: Listener(
        onPointerDown: (e) => fine = e.kind == PointerDeviceKind.mouse,
        child: MouseRegion(
          onEnter: (_) {
            fine = true;
            setHover(true);
          },
          onExit: (_) => setHover(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _on ? (_) => _set(true) : null,
            onTapUp: _on ? (_) => _set(false) : null,
            onTapCancel: _on ? () => _set(false) : null,
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            child: AnimatedBuilder(
              animation: Listenable.merge([press, hover]),
              child: built,
              builder: (context, child) => Transform(
                alignment: Alignment.center,
                transform: tilt(press.value, hover.value),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class V3Chip extends StatelessWidget {
  final String text;
  final bool audio;
  const V3Chip(this.text, {super.key, this.audio = false});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: V3.cyan.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (audio) ...[
            const Icon(Icons.graphic_eq_rounded, size: 12, color: V3.cyan),
            const SizedBox(width: 4),
          ],
          Text(text, style: V3.ui(10.5, FontWeight.w600, V3.cyan)),
        ]),
      );
}

/// شيب اختيار (مرجع ماركو ١٦/١٢): أسود، حدود رفيعة فاتحة، نص أبيض.
class V3SelectChip extends StatelessWidget {
  final String text;
  final bool on;
  final VoidCallback? onTap;

  /// نسخة مضغوطة للشرائط اللي لازم تدخل كلها في الشاشة (زي شريط السواعي).
  final bool dense;
  const V3SelectChip(this.text,
      {super.key, this.on = false, this.onTap, this.dense = false});
  @override
  Widget build(BuildContext context) => V3ClaudeButton(
        text,
        em: dense ? 10 : 11.5,
        on: on,
        onTap: onTap,
        padding: dense
            ? const EdgeInsets.symmetric(horizontal: 8, vertical: 6)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      );
}

/// زر كلود المرجعي — صورة ماركو (١٦/١٢) و`glass-button-ce119b35.html`.
///
/// الكود مش مكتوب هنا: `NxPressSurface`/`NxGlassPill` في
/// `lib/newui/glass_button.dart` هو البورت الحرفي للمصدر (نفس الحافة الكونيك،
/// نفس جسم -75deg، نفس شريط اللمعة، نفس الظل، نفس الميل ٢٥°). الكلاس ده بس
/// بيثبّت الاختيارات اللي الصورة بتاعته بتفرضها: جسم multiply (بيل أسود على
/// الغامق وشفاف على الصور)، لمعة كاملة، ونص أبيض.
///
/// أي زر أو كارت تفاعلي في v3 لازم يعدّي من هنا — مفيش نسخة تانية.
class V3ClaudeButton extends StatelessWidget {
  final String label;
  final double em;
  final bool on;
  final double? radius;
  final EdgeInsets? padding;
  final Widget? child;
  final VoidCallback? onTap;
  const V3ClaudeButton(
    this.label, {
    super.key,
    this.em = 12.5,
    this.on = false,
    this.radius,
    this.padding,
    this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => NxPressSurface(
        label: label,
        em: em,
        onTap: onTap,
        selected: on,
        mode: NxGlassMode.multiply,
        gloss: NxGloss.full,
        glossOnLabel: true,
        glossAlpha: 0.0,
        rimTopWeight: 1.0,
        radius: radius,
        child: child ??
            (padding == null
                ? null
                : Padding(
                    padding: padding!,
                    child: Text(label,
                        textDirection: TextDirection.rtl,
                        maxLines: 1,
                        style: V3.ui(em, on ? FontWeight.w700 : FontWeight.w600,
                            on ? V3.cyan : V3.ink2)),
                  )),
      );
}

/// زر كلود (مرجع ماركو المعتمد ١٦/١٢): تعبئة شبه سودا، حافة فاتحة رفيعة، نص أبيض.
/// ده الشكل الافتراضي لأي عنصر تفاعلي في التطبيق.
/// مادة كلود كنوع مخصّص، عشان الجردة تقدر تتعرف عليها من الشجرة.
/// أنهي طبقة من الزجاج يرسمها الديكور: الكل، الظل بس (تحت المحتوى)، أو
/// الجسم والحافة واللمعة (فوق المحتوى عشان تبان على الصور).
enum V3GlossLayer { all, shadow, rim }

/// مادة الزجاج المورفيزم — كروت الشاشات كلها، مأخوذة من ملف ماركو
/// glass-button.html: تدرّج تعبئة أبيض ٠٫٠٥ → ٠٫٢٠ → ٠٫٠٥، حافة بيضا
/// رفيعة، لمعة على الحد العلوي، وهج أبيض من جوه تحت، ولمعة قطرية screen.
/// الألوان من التطبيق (كحلي/لبني)، والنص يفضل مقروء.
class V3GlassPanel extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const V3GlassPanel({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final inner = ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color(0x0DFFFFFF),
                Color(0x33FFFFFF),
                Color(0x0DFFFFFF),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
            border: Border.all(
                color: Colors.white.withValues(alpha: 0.22), width: 1),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 18,
                  offset: const Offset(0, 8)),
            ],
          ),
          child: Stack(children: [
            Padding(padding: padding ?? EdgeInsets.zero, child: child),
            // لمعة الحد العلوي.
            Positioned(
              top: 0,
              left: radius * 0.5,
              right: radius * 0.5,
              child: IgnorePointer(
                child: Container(
                  height: 1.3,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Colors.white.withValues(alpha: 0.0),
                      Colors.white.withValues(alpha: 0.55),
                      Colors.white.withValues(alpha: 0.0),
                    ]),
                  ),
                ),
              ),
            ),
            // وهج أبيض من جوه على الحد السفلي (inset في المرجع).
            Positioned(
              bottom: 0,
              left: radius * 0.5,
              right: radius * 0.5,
              child: IgnorePointer(
                child: Container(
                  height: 1.6,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Colors.white.withValues(alpha: 0.0),
                      Colors.white.withValues(alpha: 0.30),
                      Colors.white.withValues(alpha: 0.0),
                    ]),
                  ),
                ),
              ),
            ),
            // لمعة قطرية (mix-blend screen في المرجع).
            Positioned.fill(
              child: IgnorePointer(
                child: ClipRRect(
                  borderRadius: r,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: const Alignment(-1.0, -1.0),
                        end: const Alignment(0.35, 0.25),
                        colors: [
                          Colors.white.withValues(alpha: 0.0),
                          Colors.white.withValues(alpha: 0.10),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                        stops: const [0.35, 0.5, 0.62],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
    if (onTap == null) return inner;
    return GestureDetector(
        behavior: HitTestBehavior.opaque, onTap: onTap, child: inner);
  }
}

class V3ClaudeDeco extends BoxDecoration {
  /// ضغط متحرك بيلتقطه الديكور وقت بنائه جوه builder بتاع V3Pressable.
  static ValueListenable<double>? activeLive;

  /// em بتاع الـCSS: كل مقاسات المادة (الحافة، اللمعة، الظل) نسبتها منه.
  final double em;

  /// حالة الضغط 0..1 — بتحرّك اللمعة والظل.
  final double press;

  /// هوفر الماوس 0..1 (مفيش على التاتش).
  final double hover;

  /// المختار: بيتلوّن سماوي خفيف تحت الزجاج.
  final bool on;

  /// true = مادة glass-button.html (زجاج + حافة conic + لمعة متحركة).
  /// false = المادة القديمة (سطح غامق + حلقة داخلية + قوس لمعة) للأسطح الكبيرة
  /// زي شريط التابات، عشان التباين مايضعفش.
  final bool css;

  /// حلقة داخلية رفيعة (٠٫١em) — حافة بيضا خفيفة حوالين العنصر.
  final double ringAlpha;
  final double ringWidth;

  /// قوس اللمعة فوق: تدرّج أبيض ٠ → [arcAlpha] → ٠ بيتقوّس مع الحافة العلوية.
  final double arcAlpha;
  final double arcWidth;

  /// ضغط متحرك (٠..١): لو موجود العنصر تفاعلي، فياخد مادة الزجاج بأي حجم.
  final ValueListenable<double>? live;
  final V3GlossLayer layer;

  /// آخر مؤشر ماوس (الحافة واللمعة بتتصرف زي الهوفر في المرجع).
  final bool fine;

  V3ClaudeDeco({
    required BorderRadius borderRadius,
    required Gradient gradient,
    required List<BoxShadow> boxShadow,
    this.em = 14,
    this.press = 0,
    this.hover = 0,
    this.css = true,
    this.on = false,
    this.ringAlpha = 0.82,
    this.ringWidth = 0.4,
    this.arcAlpha = 0.0,
    this.arcWidth = 0.0,
    ValueListenable<double>? live,
    this.layer = V3GlossLayer.all,
    this.fine = false,
  }) : live = live ?? activeLive,
       super(
          borderRadius: borderRadius,
          gradient: gradient,
          boxShadow: boxShadow,
        );

  V3ClaudeDeco copyGlass({
    ValueListenable<double>? live,
    V3GlossLayer? layer,
    bool? fine,
  }) =>
      V3ClaudeDeco(
        borderRadius: borderRadius as BorderRadius,
        gradient: gradient!,
        boxShadow: boxShadow ?? const <BoxShadow>[],
        em: em,
        press: press,
        hover: hover,
        css: css,
        on: on,
        ringAlpha: ringAlpha,
        ringWidth: ringWidth,
        arcAlpha: arcAlpha,
        arcWidth: arcWidth,
        live: live ?? this.live,
        layer: layer ?? this.layer,
        fine: fine ?? this.fine,
      );

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _V3GlossPainter(this, super.createBoxPainter(onChanged), onChanged);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is V3ClaudeDeco &&
        super == other &&
        other.em == em &&
        other.press == press &&
        other.hover == hover &&
        other.css == css &&
        other.on == on &&
        other.ringAlpha == ringAlpha &&
        other.ringWidth == ringWidth &&
        other.arcAlpha == arcAlpha &&
        other.arcWidth == arcWidth &&
        other.live == live &&
        other.layer == layer &&
        other.fine == fine;
  }

  @override
  int get hashCode => Object.hash(super.hashCode, em, press, hover, css, on,
      ringAlpha, ringWidth, arcAlpha, arcWidth, live, layer, fine);
}

/// بيرسم التعبئة والظلال زي أي BoxDecoration، وبعدين:
/// ١) حلقة داخلية رفيعة بيضا، ٢) قوس لمعة فوق بيتقوّس مع الحافة العلوية
/// وبيخف على الجناب ويختفي تحت (زي span::after في 1.html).
class _V3GlossPainter extends BoxPainter {
  _V3GlossPainter(this.deco, this.inner, VoidCallback? onChanged)
      : super(onChanged) {
    deco.live?.addListener(_tick);
  }
  final V3ClaudeDeco deco;
  final BoxPainter inner;

  void _tick() => onChanged?.call();

  @override
  void dispose() {
    deco.live?.removeListener(_tick);
    inner.dispose();
    super.dispose();
  }

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null || size.isEmpty) {
      inner.paint(canvas, offset, configuration);
      return;
    }
    final br = deco.borderRadius?.resolve(configuration.textDirection) ??
        BorderRadius.zero;
    final rect = offset & size;
    final rrect = br.toRRect(rect);
    final e = deco.em;
    // مادة الزجاج: للعناصر الصغيرة (≤٣٫٢em)، ولأي عنصر تفاعلي بأي حجم.
    // الأسطح الكبيرة الساكنة بتفضل على المادة القديمة عشان التباين.
    final small = rect.height <= 3.2 * e;
    final live = deco.live;
    if (!(deco.css && (small || live != null))) {
      inner.paint(canvas, offset, configuration);
      _legacy(canvas, rect, rrect, size);
      return;
    }
    final p = live?.value ?? deco.press;
    final sel = deco.on ? 1.0 : 0.0;
    if (deco.layer != V3GlossLayer.rim) {
      if (small) GlassPaint.shadowRing(canvas, rect, null, e, p, deco.hover);
      GlassPaint.outer(canvas, rrect, e, p, deco.hover);
    }
    if (deco.layer == V3GlossLayer.shadow) return;
    GlassPaint.body(canvas, rrect, e, p, deco.hover, sel);
    GlassPaint.rim(
        canvas, rrect, e, GlassTokens.rimAngle(p, deco.hover, deco.fine), sel);
    GlassPaint.sheen(canvas, rrect, e, p, deco.hover, deco.fine);
  }

  /// المادة القديمة: حلقة داخلية بيضا بتخفت لتحت + قوس لمعة فوق.
  void _legacy(Canvas canvas, Rect rect, RRect rrect, Size size) {
    if (deco.ringAlpha > 0 && deco.ringWidth > 0) {
      final ringShader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          V3.veil(deco.ringAlpha),
          V3.veil(deco.ringAlpha * 0.45),
          V3.veil(0.10),
        ],
        stops: const [0.0, 0.45, 0.72],
      ).createShader(rect);
      canvas.drawRRect(
        rrect.deflate(deco.ringWidth / 2),
        Paint()
          ..shader = ringShader
          ..style = PaintingStyle.stroke
          ..strokeWidth = deco.ringWidth,
      );
    }
    if (deco.arcAlpha > 0 && deco.arcWidth > 0) {
      canvas.save();
      canvas.clipRect(
          Rect.fromLTWH(rect.left, rect.top, rect.width, size.height * 0.46));
      final shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          V3.veil(0),
          V3.veil(deco.arcAlpha),
          V3.veil(0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect);
      canvas.drawRRect(
        rrect.deflate(deco.arcWidth / 2),
        Paint()
          ..shader = shader
          ..style = PaintingStyle.stroke
          ..strokeWidth = deco.arcWidth,
      );
      canvas.restore();
    }
  }
}

/// طبقة الخلفية في v3: الصورة/الفيديو + تغميق المستخدم فوقها (بدون/خفيف/
/// متوسط/قوي، أسود أو كحلي). الخلفيات الفاتحة مش بتتغمّق.
class V3Backdrop extends StatelessWidget {
  final BgTheme bg;
  final Widget? child;
  const V3Backdrop({super.key, required this.bg, this.child});

  @override
  Widget build(BuildContext context) {
    final dim = AppState.bgDim.value.clamp(0, 3);
    final tint = AppState.bgTint.value;
    return Stack(fit: StackFit.expand, children: [
      BgBackdrop(bg: bg, child: child ?? const SizedBox.expand()),
      if (dim > 0 && !bg.light)
        IgnorePointer(
          child: ColoredBox(
            color: (tint == 1 ? const Color(0xFF071226) : Colors.black)
                .withValues(alpha: AppState.dimAlpha[dim]),
          ),
        ),
    ]);
  }
}

/// شبكة أنماط الخط: ٣ أزرار في السطر × سطرين (ماركو ٢٢/١٢: «زرارير كل ٣
/// في سطر واحد»)، بنفس زرار النمط في كل الأماكن.
class V3StyleGrid extends StatelessWidget {
  const V3StyleGrid({
    super.key,
    required this.items,
    required this.selected,
    required this.onPick,
  });

  /// (الاسم الظاهر، عائلة الخط، معرّف النمط)
  final List<(String, String, String)> items;
  final String selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    const gap = 8.0;
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 3) {
      final end = i + 3 > items.length ? items.length : i + 3;
      final row = items.sublist(i, end);
      final cells = <Widget>[
        for (var k = 0; k < row.length; k++) ...[
          if (k > 0) const SizedBox(width: gap),
          Expanded(
            child: V3StyleButton(
              label: row[k].$1,
              fontFamily: row[k].$2,
              on: row[k].$3 == selected,
              onTap: () => onPick(row[k].$3),
            ),
          ),
        ],
        for (var k = row.length; k < 3; k++) ...[
          const SizedBox(width: gap),
          const Expanded(child: SizedBox.shrink()),
        ],
      ];
      rows.add(Row(children: cells));
      if (end < items.length) rows.add(const SizedBox(height: gap));
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

/// زرار نمط خط كامل العرض (ماركو ٢٢/١٢: «خلي كل نمط في زر»): زرار واحد
/// لكل نمط، الاسم مكتوب بخط النمط نفسه، والمختار لبني. نفس الشكل في شيت
/// الخيارات وشيت الخط وشاشة الإعدادات.
class V3StyleButton extends StatelessWidget {
  const V3StyleButton({
    super.key,
    required this.label,
    required this.fontFamily,
    required this.on,
    required this.onTap,
  });

  final String label;
  final String fontFamily;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => V3Pressable(
        radius: 14,
        onTap: onTap,
        builder: (pressed) => Container(
          height: V3.h(46),
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: on
                ? V3.cyan.withValues(alpha: pressed ? 0.26 : 0.16)
                : Colors.white.withValues(alpha: pressed ? 0.12 : 0.07),
            border: Border.all(
              color: on
                  ? V3.cyan.withValues(alpha: 0.9)
                  : Colors.white.withValues(alpha: 0.10),
              width: on ? 1.4 : 1,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: on ? V3.cyan : V3.ink,
                ),
              ),
            ),
          ),
        ),
      );
}

class V3Claude extends StatelessWidget {
  final String text;
  final IconData? icon;
  final bool on;
  final double height;
  final double fontSize;
  final EdgeInsets padding;
  final bool fill;
  final VoidCallback? onTap;
  /// للرندرات بس: يجبر حالة الضغط على الزرار ده لوحده.
  final bool forcePressed;
  const V3Claude({
    super.key,
    this.text = '',
    this.icon,
    this.on = false,
    this.height = 40,
    this.fontSize = 12.5,
    this.padding = const EdgeInsets.symmetric(horizontal: 22),
    this.fill = false,
    this.onTap,
    this.forcePressed = false,
  });

  /// الزرار المرجعي — صورة ماركو + 1.html (١٨/١٢):
  /// تعبئة سودا شبه مصمتة، حلقة داخلية بيضا ٠٫٢٨، قوس لمعة فوق بيتقوّس مع
  /// الحافة العلوية، غامق داخلي من فوق وإضاءة داخلية من تحت، وظل خارجي تحت.
  static BoxDecoration shell(
      {double radius = 22,
      bool on = false,
      bool pressed = false,
      bool css = true}) {
    // مسطح (ماركو ٢١/١٢: «آخر جولة»): مفيش زجاج ولا لمعة ولا حافة بيضا في
    // التطبيق كله. الحالة النشطة تعبئة سماوية خفيفة، والضغط تظليل خفيف.
    // زجاج شفاف (ماركو ٢٢/١٢: «دي قولنا قزاز شفاف»): الخلفية تبان من
    // ورا السطح، والتحديد يبقى في العنصر نفسه — تعبئة خفيفة + حد رفيع.
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      color: on
          ? V3.cyan.withValues(alpha: 0.12)
          : pressed
              ? Colors.white.withValues(alpha: 0.09)
              : Colors.white.withValues(alpha: 0.055),
      border: Border.all(
        color: on
            ? V3.cyan.withValues(alpha: 0.85)
            : Colors.white.withValues(alpha: 0.15),
        width: on ? 1.3 : 1,
      ),
    );
  }

  /// نفس المادة (الاسم قديم وبيستخدم في كل الشاشات).
  static Widget frosted({
    required Widget child,
    required double radius,
    bool on = false,
    bool pressed = false,
  }) =>
      V3Glass(
        radius: radius,
        on: on,
        pressed: pressed,
        child: child,
      );

  /// نفس مادة الزجاج القديمة — محفوظة للشريط العلوي بس (كبسولة العنوان).
  /// كل حاجة تانية بقت مسطحة (ماركو ٢١/١٢).
  static BoxDecoration glassShell(
      {double radius = 22,
      bool on = false,
      bool pressed = false,
      bool css = true}) {
    return V3ClaudeDeco(
      borderRadius: BorderRadius.circular(radius),
      em: 14,
      press: pressed ? 1.0 : 0.0,
      css: css,
      on: on,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: on
            ? const [Color(0x1FFFFFFF), Color(0x33FFFFFF), Color(0x1FFFFFFF)]
            : (pressed
                ? const [Color(0x2EFFFFFF), Color(0x40FFFFFF), Color(0x2EFFFFFF)]
                : const [Color(0x14FFFFFF), Color(0x1FFFFFFF), Color(0x14FFFFFF)]),
        stops: const [0.0, 0.5, 1.0],
      ),
      ringAlpha: pressed ? 0.70 : (on ? 0.62 : 0.48),
      ringWidth: 0.7,
      arcAlpha: 0.0,
      arcWidth: 0.0,
      boxShadow: const <BoxShadow>[],
    );
  }

  /// نفس إحساس الزر لكن للصفوف التفاعلية والأرقام.
  /// صف/كارت مسطّح — مش زجاج (ماركو ٢١/١٢: «متخليش كل حاجة ازاز كده»).
  ///
  /// الزجاج بقى للزرار الحقيقي والشريط العلوي بس. الصفوف والكروت: سطح شفاف،
  /// خط فاصل رفيع تحت، وتظليل خفيف وقت الضغط بس، من غير حافة بيضا ولا لمعة.
  static BoxDecoration row({double radius = 16, bool on = false, bool pressed = false}) =>
      BoxDecoration(
        color: on
            ? V3.cyan.withValues(alpha: 0.10)
            : pressed
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.transparent,
        border: Border(
          bottom: BorderSide(
              color: Colors.white.withValues(alpha: 0.07), width: 0.8),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final fg = on ? V3.cyan : V3.ink;
    return V3Pressable(
      onTap: onTap,
      forcePressed: forcePressed,
      // مسطح: مفيش زجاج ولا لمعة ولا حافة بيضا (ماركو ٢١/١٢). النشط بس
      // تعبئة سماوية خفيفة، والضغط تظليل خفيف.
      builder: (pressed) => Container(
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          color: on
              ? V3.cyan.withValues(alpha: 0.12)
              : pressed
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.transparent,
        ),
          child: Row(
            mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: fontSize + 5, color: fg),
                if (text.isNotEmpty) const SizedBox(width: 7),
              ],
              if (text.isNotEmpty)
                Flexible(
                  child: Text(text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: V3.ui(fontSize, FontWeight.w600, fg).copyWith(
                          shadows: pressed
                              ? const [
                                  Shadow(
                                      color: Color(0x66000000),
                                      offset: Offset(0, 1.5),
                                      blurRadius: 2)
                                ]
                              : null)),
                ),
            ],
          ),
        ),
    );
  }
}

/// سطح زجاج حقيقي: بيبلور اللي وراه فعلاً (BackdropFilter) وبعدين بيرسم
/// مادة [V3ClaudeDeco] فوقه. ده اللي بيخلي الزرار ياخد لون الخلفية زي
/// مرجع ماركو على صورة البحر.
class V3Glass extends StatelessWidget {
  final Widget child;
  final double radius;
  final bool on;
  final bool pressed;
  final double? height;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final AlignmentGeometry? alignment;
  const V3Glass({
    super.key,
    required this.child,
    required this.radius,
    this.on = false,
    this.pressed = false,
    this.height,
    this.width,
    this.padding,
    this.margin,
    this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    const em = 14.0;
    final sigma = GlassTokens.blurSigma(em, 0);
    var deco = V3Claude.shell(radius: radius, on: on, pressed: pressed);
    final scope = GlassPressScope.maybeOf(context);
    if (deco is V3ClaudeDeco && deco.live == null && scope != null) {
      deco = deco.copyGlass(live: scope.press, fine: scope.fine);
    }
    return Container(
      height: height,
      width: width,
      margin: margin,
      alignment: alignment,
      decoration: deco,
      padding: padding,
      child: child,
    );
  }
}

/// دايرة كلود: نفس التعبئة والحافة، للأيقونة لوحدها (تشغيل/سهم/قفل).
class V3ClaudeRound extends StatelessWidget {
  final IconData icon;
  final double size;
  final bool on;
  final VoidCallback? onTap;
  const V3ClaudeRound(this.icon, {super.key, this.size = 40, this.on = false, this.onTap});
  @override
  Widget build(BuildContext context) => V3Pressable(
        onTap: onTap,
        builder: (pressed) => V3Claude.frosted(
          radius: size / 2,
          on: on,
          pressed: pressed,
          child: SizedBox(
            width: V3.h(size),
            height: V3.h(size),
            child: Icon(icon,
                size: V3.h(size) * 0.46, color: on ? V3.cyan : V3.ink),
          ),
        ),
      );
}

/// شيب صغير بشكل كلود (بدل الشيب السماوي القديم).
class V3ClaudeChip extends StatelessWidget {
  final String text;
  final IconData? icon;
  final bool on;
  const V3ClaudeChip(this.text, {super.key, this.icon, this.on = false});
  @override
  Widget build(BuildContext context) => V3GlassBox(
        padding:
            EdgeInsets.symmetric(horizontal: V3.h(12), vertical: V3.h(4)),
        decoration: V3Claude.shell(radius: 20, on: on),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: V3.h(12), color: on ? V3.cyan : V3.ink2),
            const SizedBox(width: 5),
          ],
          Text(text, style: V3.ui(10.5, FontWeight.w600, on ? V3.cyan : V3.ink)),
        ]),
      );
}

/// سيجمنت بشكل كلود: إطار واحد، والمختار بيل أسود بحافة أفتح.
class V3ClaudeSeg extends StatelessWidget {
  final List<String> items;
  final int active;
  final ValueChanged<int>? onPick;
  const V3ClaudeSeg({super.key, required this.items, this.active = 0, this.onPick});
  @override
  Widget build(BuildContext context) => V3GlassBox(
        padding: const EdgeInsets.all(3),
        decoration: V3Claude.shell(radius: 24),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: V3Pressable(
                  onTap: onPick == null ? null : () => onPick!(i),
                  builder: (pressed) => Container(
                    height: V3.h(34),
                    alignment: Alignment.center,
                    decoration: i == active
                        ? V3Claude.shell(radius: 18, on: true, pressed: pressed)
                        : null,
                    // الليبل الطويل (زي «الأسفار القانونية الثانية») بيصغّر
                    // بدل ما يتقطع في سيجمنت من تلاتة.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(items[i],
                          maxLines: 1,
                          softWrap: false,
                          style: V3.ui(12, i == active ? FontWeight.w700 : FontWeight.w500,
                              i == active ? V3.cyan : V3.ink2)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

/// بار التنقل السفلي: ٥ تابات، النشِط سماوي بخط فوقه.
class V3Nav extends StatelessWidget {
  final int active;
  final ValueChanged<int>? onPick;
  /// المشغل الصغير فوق البار. بيتقفل في صفحة الأجبية نفسها لأن فيها مشغّل
  /// الصفحة الكامل، وإلا يبقى فيه بارين تحت بعض (ماركو ٢١/١٢).
  final bool showMini;
  final bool home;
  const V3Nav({
    super.key,
    this.active = 0,
    this.onPick,
    this.showMini = true,
    this.home = false,
  });

  // الأجبية كتاب صلوات مش كاس (ماركو ١٩/١٢): null = أيقونة الكتاب والصليب.
  static const _items = <(IconData?, String)>[
    (Icons.home_rounded, 'الرئيسية'),
    (Icons.menu_book_rounded, 'الكتاب المقدس'),
    (null, 'الأجبية'),
    (Icons.auto_stories_rounded, 'القراءات'),
    (Icons.more_horiz_rounded, 'المزيد'),
  ];

  @override
  Widget build(BuildContext context) {
    // البار السفلي بيتحط فوق شريط التنقل في كل الشاشات: صفحات v3 كلها
    // بتستخدم SafeArea(bottom: false) والمسافة بتتاخد هنا مرة واحدة.
    // مساحة شريط التنقل الحقيقية (٣ أزرار على تليفون ماركو، أو شريط
    // الإيماءة) بتتاخد كاملة من viewPadding — padding بتقل لما الكيبورد
    // يفتح، وviewPadding بتفضل ثابتة. مفيش أي رقم ثابت هنا (ماركو ٢٠/١٢:
    // أسماء التابات كانت بتتقص تحت شريط التنقل).
    final navInset = MediaQuery.viewPaddingOf(context).bottom;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      // المشغل الصغير فوق شريط التنقل: بيبان لوحده لما يكون فيه صوت شغال.
      if (showMini) V3MiniPlayer(home: home),
      Padding(
      padding: EdgeInsets.only(bottom: navInset + 4),
      child: Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 2),
      child: _PureGlass(
        radius: 26,
        height: V3.h(80),
        child: Stack(children: [
        // سبوت لايت: نور بينزل من فوق على التاب النشط وبيتلاشى عند الليبل،
        // من غير أي إطار أو صندوق حوالين التاب (ماركو ٢٠/١٢).
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: AlignmentDirectional(
                  _items.length <= 1 ? 0 : -1 + 2 * active / (_items.length - 1),
                  0),
              child: FractionallySizedBox(
                widthFactor: 1 / _items.length,
                // ShaderMask بيدوّب الجناب يمين وشمال عشان مايبقاش فيه
                // خط رأسي حاد على حافة العمود.
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: [
                      Colors.transparent,
                      V3.veil(1),
                      V3.veil(1),
                      Colors.transparent
                    ],
                    stops: const [0.0, 0.28, 0.72, 1.0],
                  ).createShader(r),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -1),
                        radius: 1.15,
                        colors: [
                          V3.cyan.withValues(alpha: 0.30),
                          V3.cyan.withValues(alpha: 0.08),
                          V3.cyan.withValues(alpha: 0.0),
                        ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // شرطة التاب المختار بترجع، بس بعيدة عن الأيقونة بمسافة باينة
        // (ماركو ٢٠/١٢: كانت لامسة الأيقونة).
        Positioned(
          top: 3.5,
          left: 4,
          right: 4,
          child: IgnorePointer(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: AlignmentDirectional(
                  _items.length <= 1 ? 0 : -1 + 2 * active / (_items.length - 1),
                  -1),
              child: FractionallySizedBox(
                widthFactor: 1 / _items.length,
                child: Center(
                  child: Container(
                    width: 18,
                    height: 2.5,
                    decoration: BoxDecoration(
                      color: V3.cyan,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // ٤dp جوه البار من الجناب: بLOB التاب المختار ما يلمسش الحرف
        // المدوّر بتاع البار فيتقص (ماركو ٢٠/١٢).
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: GlassSurface(
                  overlay: true,
                  quiet: true,
                  expand: true,
                  inset: false,
                  em: 12,
                  radius: 20,
                  // مفيش أي إطار أو تعبئة للتاب النشط: البار ليه حافة واحدة
                  // بس، والاختيار بيتعرف من الشرطة السماوية فوق (ماركو ٢٠/١٢:
                  // «سبوت من جوه زر» و«خليها تبان لاين»).
                  selected: false,
                  selectedTint: Colors.white,
                  semanticLabel: _items[i].$2,
                  onTap: onPick == null ? null : () => onPick!(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // مسافة بين شرطة المؤشر والأيقونة (ماركو ٢٠/١٢).
                      const SizedBox(height: 13),
                      // التاب النشط أبيض مش أزرق (ماركو ١٧/١٢: مش بيحب
                      // التلوين الأزرق عند الاختيار). المؤشر فوق بيفضل سماوي.
                      if (_items[i].$1 == null)
                        V3PrayerBook(
                            size: 21, color: i == active ? V3.cyan : V3.ink)
                      else
                        Icon(_items[i].$1!,
                            size: 21, color: i == active ? V3.cyan : V3.ink),
                      const SizedBox(height: 3),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(_items[i].$2,
                              maxLines: 1,
                              textAlign: TextAlign.center,
                              style: V3.ui(
                                  8.5,
                                  i == active ? FontWeight.w700 : FontWeight.w500,
                                  i == active ? V3.cyan : V3.ink)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          ),
        ),
        ]),
      ),
      ),
      ),
    ]);
  }
}

/// هيدر دائري صغير (pill) في وسط الشاشات الداخلية.
class V3PillHead extends StatelessWidget {
  final String title;
  final String? sub;
  final bool sound;

  /// true = العنوان والسطر التحتي في سطر واحد (ماركو ٢٣/١٢).
  final bool inline;

  /// لو اتبعتت، العنوان نفسه بيبقى زرار (ماركو ٢١/١٢: عنوان الصلاة فوق
  /// بيفتح قايمة الصلوات).
  final VoidCallback? onTap;
  const V3PillHead(
      {super.key,
      required this.title,
      this.sub,
      this.sound = false,
      this.inline = false,
      this.onTap});
  @override
  Widget build(BuildContext context) {
    if (onTap == null) return _body(false);
    return V3Pressable(
      radius: 24,
      onTap: onTap,
      builder: (pressed) => _body(pressed),
    );
  }

  Widget _body(bool pressed) => V3GlassBox(
        // الحبة أكبر شوية ومساحة اللمس أوضح (ماركو ٢٢/١٢).
        // من غير سطر تحتي بتصغر فعلاً: حشو رأسي 6 مش 10 (ماركو ٢٣/١٢).
        padding: sub == null
            ? EdgeInsets.fromLTRB(V3.h(14), V3.h(6), V3.h(14), V3.h(6))
            : EdgeInsets.fromLTRB(V3.h(16), V3.h(10), V3.h(16), V3.h(10)),
        // مفيش زجاج خلاص في التطبيق غير زرار كلود الحقيقي (ماركو ٢١/١٢).
        decoration: V3Claude.shell(radius: 24, pressed: pressed),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            // 15pt مش 13.5: «صلوات» كانت بتتقري «ملوات» في الحجم الصغير.
            Flexible(
              child: Text(title,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: V3.ui(sub == null ? 15.5 : 17, FontWeight.w700,
                      V3.cyan, h: 1.45)),
            ),
            // سطر واحد: العنوان وبعده السطر التحتي في نفس السطر (ماركو ٢٣/١٢).
            if (inline && sub != null) ...[
              const SizedBox(width: 6),
              if (sound) ...[
                const Icon(Icons.graphic_eq_rounded, size: 11, color: V3.cyan),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(sub!,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: V3.ui(12.5, FontWeight.w600, V3.cyan, h: 1.45)),
              ),
            ],
            const SizedBox(width: 6),
            Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: V3.cyan),
          ]),
          if (sub != null && !inline) ...[
            const SizedBox(height: 2),
            Row(mainAxisSize: MainAxisSize.min, children: [
              if (sound) ...[
                const Icon(Icons.graphic_eq_rounded, size: 11, color: V3.cyan),
                const SizedBox(width: 4),
              ],
              Text(sub!,
                  style: V3.ui(12.5, FontWeight.w600, V3.cyan, h: 2.0),
                  maxLines: 1,
                  overflow: TextOverflow.visible),
            ]),
          ],
        ]),
      );
}

/// زر دائري/مسطح للسماوي.
class V3Round extends StatelessWidget {
  final IconData icon;
  final double size;
  final double iconSize;
  final bool filled;
  const V3Round(this.icon, {super.key, this.size = 38, this.iconSize = 18, this.filled = true});
  @override
  Widget build(BuildContext context) => V3Claude.frosted(
        radius: size / 2,
        on: filled,
        child: SizedBox(
          width: V3.h(size),
          height: V3.h(size),
          child: Icon(icon, size: V3.h(iconSize), color: V3.cyan),
        ),
      );
}

/// الشاشة الرئيسية.
/// شفافية الحافة واللمعة على الرئيسية: أقل من ١ عشان اللمعة تفضل على مستوى
/// الفرع الحالي، مش لمعة المرجع الكاملة (ماركو ٢٠/١٢: «الزر هو هو واللمعة
/// زيادة فيه أوي»).
const double kHomeGlassTop = 0.55;

/// عنصر الرئيسية القابل للضغط بمادة الزجاج الجديدة (glass_core) — نفس كود زر
/// كلود، مستخدم على الرئيسية بس.
class V3HomeGlass extends StatelessWidget {
  final Widget? child;
  final String? label;
  final IconData? icon;
  final VoidCallback? onTap;
  final double radius;
  final bool overlay;
  final double em;
  const V3HomeGlass({
    super.key,
    this.child,
    this.label,
    this.icon,
    this.onTap,
    this.radius = 22,
    this.overlay = false,
    this.em = 14,
  });

  @override
  Widget build(BuildContext context) => GlassSurface(
        label: label,
        icon: icon,
        onTap: onTap,
        radius: radius,
        em: em,
        overlay: overlay,
        inset: !overlay,
        topAlpha: kHomeGlassTop,
        child: child,
      );
}

/// تدرّج التغميق اللي ماركو بعته (٢٠/١٢) — بيتضرب على صورة الرئيسية بس
/// بـBlendMode.multiply: غامق (٢٤٫٣٤٫٤٤) فوق، أبيض بين ٢٥٪ و٣٥٪ من الطول،
/// وغامق (٩٫١٩٫٢٩) تحت. القيم متقاسة من صورته كل ٥٪ عشان النتيجة تطابقها.
const LinearGradient kHomeScrimGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [
    Color(0xFF18222C),
    Color(0xFF252E37),
    Color(0xFF39424C),
    Color(0xFF798088),
    Color(0xFFE2E3E6),
    Color(0xFFFFFFFF),
    Color(0xFFFFFFFF),
    Color(0xFFFDFDFD),
    Color(0xFFF1F2F3),
    Color(0xFFCCCED2),
    Color(0xFF9499A0),
    Color(0xFF626A73),
    Color(0xFF424C56),
    Color(0xFF323C45),
    Color(0xFF29313C),
    Color(0xFF212B35),
    Color(0xFF1B252F),
    Color(0xFF161E29),
    Color(0xFF101A24),
    Color(0xFF0C1620),
    Color(0xFF09131D),
  ],
  stops: [
    0.00, 0.05, 0.10, 0.15, 0.20, 0.25, 0.30, 0.35, 0.40, 0.45, 0.50,
    0.55, 0.60, 0.65, 0.70, 0.75, 0.80, 0.85, 0.90, 0.95, 1.00,
  ],
);

/// ارتفاع البار العلوي الثابت (بيكسل منطقي): ٦ + ٤٨ صف الأيقونات +
/// ٦ + ٣٤ شريحة اليوم + ١٠ تدرّج تحت.
const double _kHomeHeaderH = 104;

/// البار العلوي الثابت في الرئيسية (صليب/اسم/جرس/بحث + شريحة اليوم).
/// بره V3Home عشان نسخ الرئيسية التلاتة تتشاركه.
class V3HomeTopBar extends StatelessWidget {
  final String datePill;
  final VoidCallback? onSearch;
  const V3HomeTopBar({super.key, required this.datePill, this.onSearch});

  @override
  Widget build(BuildContext context) => V3Enter(
                      index: 0,
                      // صف واحد: اسم التطبيق والتاريخ جنبه، والأيقونات على
                      // الطرف التاني. الصليب اللي كان على اليمين اتشال،
                      // وشريحة التاريخ اللي كانت تحت اتحولت لسطر جنب الاسم
                      // (ماركو ٢٣/١٢).
                      child: SizedBox(
                        height: 44,
                        // الاسم والتاريخ في نص الهيدر بالظبط (ماركو ٢٣/١٢):
                        // التوسيط على عرض الهيدر كله، والأيقونات على الشمال
                        // فوقه. الحشو الجانبي متساوي فمايحرّكش المركز.
                        child: Stack(children: [
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 72),
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(kAppName,
                                        style: V3.ui(26, FontWeight.w800,
                                                V3.ink, h: 1.5)
                                            .copyWith(fontSize: 18)),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(isolateDigits(datePill),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: V3.ui(13, FontWeight.w600,
                                                  V3.ink)
                                              .copyWith(fontSize: 10.5)),
                                    ),
                                  ]),
                            ),
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // الجرس مش زرار، فمساحته بالعرض على قد
                                  // الأيقونة — عشان سطر الاسم والتاريخ ياخد
                                  // عرضه كامل في النص (ماركو ٢٣/١٢).
                                  const SizedBox(
                                    width: 28,
                                    height: HomeTokens.touch,
                                    child: Icon(
                                        Icons.notifications_none_rounded,
                                        size: HomeTokens.headerIcon,
                                        color: V3.cyan),
                                  ),
                                  Semantics(
                                    button: true,
                                    label: 'بحث',
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: onSearch,
                                      child: const SizedBox.square(
                                        dimension: HomeTokens.touch,
                                        child: Icon(Icons.search_rounded,
                                            size: HomeTokens.headerIcon,
                                            color: V3.cyan),
                                      ),
                                    ),
                                  ),
                                ]),
                          ),
                        ]),
                      ),
                    );
}

class V3Home extends StatelessWidget {
  final String datePill;
  final String verse;
  final String verseRef;
  final String continueTitle;
  final String continueMeta;
  final double continueProgress;

  /// الأفعال. أي واحد فاضي = العنصر بيتعرض زي ما هو ومش بيتضغط.
  final VoidCallback? onSearch;
  final ValueChanged<int>? onSection;
  final VoidCallback? onContinue;
  final VoidCallback? onListenVerse;
  /// آية اليوم: مشاركة الآية كصورة، وحفظها في العلامات.
  final VoidCallback? onShareVerse;
  final VoidCallback? onSaveVerse;
  final bool verseSaved;
  final int navActive;
  final ValueChanged<int>? onNav;
  const V3Home({
    super.key,
    this.datePill = '24 كيهك — 3 يناير',
    this.verse = '«أَنَا هُوَ نُورُ الْعَالَمِ. مَنْ يَتْبَعُنِي فَلَا يَمْشِي فِي الظُّلْمَةِ بَلْ يَكُونُ لَهُ نُورُ الْحَيَاةِ»',
    this.verseRef = 'يوحنا 8:12',
    this.continueTitle = 'إنجيل يوحنا — الأصحاح 1',
    this.continueMeta = 'آية 14 من 51 · 45%',
    this.continueProgress = 0.45,
    this.onSearch,
    this.onSection,
    this.onContinue,
    this.onListenVerse,
    this.onShareVerse,
    this.onSaveVerse,
    this.verseSaved = false,
    this.navActive = 0,
    this.onNav,
  });

  // الرئيسية ٣ مداخل بس (ماركو ١٩/١٢): الكتاب المقدس، الأجبية، والمنجلية —
  // والمنجلية هي اللي جواها القطمارس والسنكسار وباقي كتب الكنيسة.
  static const _sections = <(IconData?, String, String, bool, bool)>[
    // (أيقونة، العنوان، السطر التحتي، كتاب صلوات، السطر جنب العنوان)
    // ماركو ٢٣/١٢: «العهدين» جنب «الكتاب المقدس» في سطر واحد، وشال السطر
    // التحتي من الأجبية والمنجلية — الكروت زي ما هي في المقاس.
    (Icons.menu_book_rounded, 'الكتاب المقدس', 'العهدين', true, true),
    // الأجبية كتاب صلوات مش كاس (ماركو ١٩/١٢): null = أيقونة الكتاب والصليب.
    (null, 'الأجبية', '', true, false),
    (Icons.library_books_rounded, 'المنجلية', '', false, false),
  ];

  /// البار العلوي الثابت (البحث/الجرس/شريحة اليوم) — ماركو ٢٠/١٢.
  Widget _homeHeader(BuildContext context) =>
      V3HomeTopBar(datePill: datePill, onSearch: onSearch);

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final h = MediaQuery.sizeOf(context).height;
    // كل الشاشة في شاشة واحدة من غير تمرير (ماركو ٢٠/١٢): مساحة الصورة
    // فوق الكروت نسبة من ارتفاع الشاشة الفعلي، والباقي بيتوزّع على الكروت.
    // لو فيه كارت «تابع» بناخد مساحته من مساحة الصورة عشان الكل يفضل
    // في شاشة واحدة.
    final contH = continueTitle.isEmpty ? 0.0 : 68.0;
    final lead = (h * 0.415) - contH;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF071B3B),
        // الخلفية بتمتد ورا شريط التنقل، والبار السفلي في مكانه بالظبط
        // (SafeArea تحت لسه شايلة مسافة الشريط) — ماركو ٢٠/١٢.
        extendBody: true,
        body: Stack(children: [
          // الصورة خلفية كاملة من أول بكسل لآخر بكسل. طبقة التغميق بتتضرب
          // على الصورة نفسها بـmultiply (ماركو ٢٠/١٢) — مش على أي حاجة تانية.
          // الصورة من أول بكسل لآخر بكسل — ورا شريط الحالة وشريط التنقل
          // والبار السفلي. المحتوى بس هو اللي جوه SafeArea (ماركو ٢٠/١٢).
          Positioned.fill(
            child: ShaderMask(
              blendMode: BlendMode.multiply,
              shaderCallback: (r) => kHomeScrimGradient.createShader(r),
              child: Image.asset('assets/home/hero_home.jpg',
                  fit: BoxFit.cover, alignment: Alignment.topCenter),
            ),
          ),
          // تدرّج كحلي واسع من تحت لفوق (٦٤% من الشاشة)، كحلي رايح على ما فيش.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: h * 0.64,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Color(0x85071B3B),
                      Color(0x5C071B3B),
                      Color(0x29071B3B),
                      Color(0x00071B3B),
                    ],
                    stops: [0.0, 0.30, 0.62, 1.0],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: true,
            bottom: false,
            child: Column(children: [
              Expanded(
                // clipBehavior.none عشان تدرّج البار العلوي يقدر يمتد لفوق
                // جوّه منطقة شريط الحالة (ماركو ٢٠/١٢).
                child: Stack(clipBehavior: Clip.none, children: [
                  // مفيش تمرير: مساحة الصورة فوق بتاخد الفاضي كله (Expanded)،
                  // والكروت بتقعد تحتها بالظبط لحد البار السفلي (ماركو ٢٠/١٢).
                  Padding(
                  // الكروت قريبة من البار السفلي بس مش لازقة فيه (ماركو
                  // ٢٠/١٢: ٢ على الجهاز طلعت لازقة، فبقت ١٠ — مسافة باينة
                  // ومش بعيدة).
                  padding: EdgeInsets.fromLTRB(
                      V3.h(18), _kHomeHeaderH + 4, V3.h(18), 10),
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                    // كارت آية اليوم — زجاج صافي ببلور، مفيش تعبئة تحته.
                    V3Enter(
                      index: 1,
                      child: HomeGlass(
                        radius: HomeTokens.rCard,
                        padding: const EdgeInsets.all(HomeTokens.s2),
                        multiply: true,
                        child: Column(children: [
                          Row(children: [
                            // مفيش شارة «مسموع» على الكارت (ماركو ٢٠/١٢).
                            const Spacer(),
                            const Icon(Icons.wb_sunny_rounded, size: 14, color: V3.cyan),
                            const SizedBox(width: 5),
                            Text('آية اليوم', style: V3.ui(14, FontWeight.w700, V3.ink)),
                          ]),
                          const SizedBox(height: 4),
                          // الآية والشاهد على سطر واحد: الشاهد مكمّل في آخر
                          // الآية، مش سطر لوحده (ماركو ٢٠/١٢).
                          Text.rich(
                            TextSpan(children: [
                              TextSpan(
                                  text: verse,
                                  style: V3.scripture.copyWith(
                                      fontSize: 15.5, height: 1.52)),
                              TextSpan(
                                  text: '  ' +
                                      isolateDigits(verseRef)
                                          .replaceAll(' ', '\u00A0'),
                                  style: V3.ui(11, FontWeight.w600, V3.ink)
                                      .copyWith(
                                          fontSize: 11,
                                          height: 1.52,
                                          color: V3.ink.withValues(alpha: 0.55))),
                            ]),
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                          ),
                        ]),
                      ),
                    ),
                    // الأزرار بره كارت الآية، على الخلفية كأزرار لوحدها
                    // (ماركو ٢٣/١٢): الكارت بقى فيه الآية والشاهد بس.
                    const SizedBox(height: HomeTokens.s2),
                    V3Enter(
                      index: 1,
                      child: Row(children: [
                        Expanded(
                          child: HomeGlass.button(
                            label: 'استمع',
                            icon: Icons.play_arrow_rounded,
                            multiply: true,
                            onTap: onListenVerse,
                          ),
                        ),
                        const SizedBox(width: HomeTokens.s2),
                        Expanded(
                          child: HomeGlass.button(
                            label: 'شارك الآية',
                            icon: Icons.ios_share_rounded,
                            multiply: true,
                            onTap: onShareVerse,
                          ),
                        ),
                        const SizedBox(width: HomeTokens.s2),
                        Expanded(
                          child: HomeGlass.button(
                            label: verseSaved ? 'محفوظة' : 'حفظ',
                            icon: verseSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            multiply: true,
                            onTap: onSaveVerse,
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: _kHomeGap),
                    V3Enter(
                        index: 2,
                        child: Text('أقسام التطبيق الرئيسية',
                            style: V3.ui(15, FontWeight.w700, V3.ink)
                                .copyWith(shadows: _kTxtShadow))),
                    const SizedBox(height: 6),
                    V3Enter(
                      index: 3,
                      child: HomeGlass(
                        radius: HomeTokens.rCard,
                        multiply: true,
                        onTap: onSection == null ? null : () => onSection!(0),
                        child: _SectionCard(_sections[0], wide: true, pressed: false),
                      ),
                    ),
                    const SizedBox(height: _kHomeGap),
                    V3Enter(
                      index: 4,
                      child: IntrinsicHeight(
                        child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                        for (var c = 1; c <= 2; c++) ...[
                          Expanded(
                            child: HomeGlass(
                              radius: HomeTokens.rCard,
                              multiply: true,
                              onTap: onSection == null ? null : () => onSection!(c),
                              child: _SectionCard(_sections[c], pressed: false),
                            ),
                          ),
                          if (c == 1) const SizedBox(width: HomeTokens.s3),
                        ],
                      ]),
                      ),
                    ),
                    // كارت «تابع» بيتعرض بس لما فيه قراءة سابقة فعلية
                    // (ماركو ٢٠/١٢).
                    if (continueTitle.isNotEmpty) ...[
                    const SizedBox(height: _kHomeGap),
                    V3Enter(
                        index: 5,
                        child: Text('تابع الاستماع والقراءة',
                            style: V3.ui(15, FontWeight.w700, V3.ink)
                                .copyWith(shadows: _kTxtShadow))),
                    const SizedBox(height: 6),
                    V3Enter(
                      index: 6,
                      child: HomeGlass(
                        radius: HomeTokens.rCard,
                        onTap: onContinue,
                        padding: const EdgeInsets.all(HomeTokens.s3),
                        child: Row(children: [
                            SizedBox.square(
                              dimension: HomeTokens.touch,
                              child: HomeGlass(
                                radius: HomeTokens.touch / 2,
                                blur: false,
                                semanticLabel: 'تابع',
                                onTap: onContinue,
                                child: const SizedBox.square(
                                  dimension: HomeTokens.touch,
                                  child: Icon(Icons.play_arrow_rounded,
                                      size: HomeTokens.sectionIcon,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(continueTitle,
                                        style: HomeTokens.text(
                                            HomeTokens.titleText, FontWeight.w700)),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(3),
                                      child: LinearProgressIndicator(
                                        value: continueProgress,
                                        minHeight: 4,
                                        backgroundColor: V3.veil(0.18),
                                        valueColor:
                                            const AlwaysStoppedAnimation(V3.cyan),
                                      ),
                                    ),
                                    // سطر «الأصحاح ٨ من ٢١» اتشال: بقى جوه
                                    // العنوان في سطر واحد (ماركو ٢٣/١٢).
                                  ]),
                            ),
                          ]),
                      ),
                    ),
                    ],
                  ],
                  ),
                  ),
                  ),
                  ),
                  ),
                  // البار العلوي ثابت فوق المحتوى (ماركو ٢٠/١٢): البحث والجرس
                  // وشريحة اليوم مايغيبوش، والمحتوى بيتزحلق تحته. الخلفية
                  // تدرّج خفيف شفاف مش زجاج معتم — الصورة تفضل باينة.
                  Positioned(
                    // التدرّج بيبدأ من أول بكسل في الشاشة (فوق شريط الحالة)
                    // مش من جوّه الـSafeArea (ماركو ٢٠/١٢: «التغميق مش واصل
                    // من أول بكسل لآخر بكسل»). المحتوى بس هو اللي بيتزح
                    // بمقدار شريط الحالة.
                    top: -insets.top,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.fromLTRB(V3.h(18),
                          insets.top + V3.h(6), V3.h(18), V3.h(10)),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xC4071B3B), Color(0x00071B3B)],
                        ),
                      ),
                      child: _homeHeader(context),
                    ),
                  ),
                ]),
              ),
              V3Nav(active: navActive, onPick: onNav, home: true),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// وصف صغير جوه كارت: نص رمادي عادي مش شيبس بشكل زرار (ماركو ١٩/١٢).
class V3PlainTag extends StatelessWidget {
  final String text;
  final IconData? icon;
  const V3PlainTag(this.text, {super.key, this.icon});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: V3.h(11), color: V3.ink),
          SizedBox(width: V3.h(3)),
        ],
        Text(text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: V3.ui(10, FontWeight.w500, V3.ink)),
      ]);
}

/// انتقال شاشة بأنيميشن: fade + انزلاق خفيف (ماركو ١٩/١٢).
Route<T> v3Route<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) {
        final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: c,
          child: SlideTransition(
            position: Tween(begin: const Offset(0.05, 0), end: Offset.zero)
                .animate(c),
            child: child,
          ),
        );
      },
    );

/// دخول متتالي لعنصر: fade + انزلاق لفوق ١٠px، ٢١٠ms، ease-out،
/// والتأخير بيتزود ٤٥ms لكل عنصر بعده (بحد أقصى ٨ عناصر).
class V3Enter extends StatefulWidget {
  final Widget child;
  final int index;
  const V3Enter({super.key, required this.child, this.index = 0});
  @override
  State<V3Enter> createState() => _V3EnterState();
}

class _V3EnterState extends State<V3Enter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 210));
  late final Animation<double> _a =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    final delay = widget.index.clamp(0, 8) * 45;
    Future<void>.delayed(Duration(milliseconds: delay), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        builder: (_, child) => Opacity(
          opacity: _a.value,
          child: Transform.translate(
              offset: Offset(0, (1 - _a.value) * 10), child: child),
        ),
        child: widget.child,
      );
}

/// يلف قايمة عناصر بدخول متتالي.
List<Widget> v3Stagger(List<Widget> items, {int start = 0}) =>
    [for (var i = 0; i < items.length; i++) V3Enter(index: start + i, child: items[i])];

/// أيقونة من غير دايرة وراها (ماركو ١٩/١٢): الأيقونة نفسها هي الشكل الوحيد،
/// والمساحة اللي كانت للدايرة بتفضل محفوظة عشان الصفوف ما تتزحلقش.
class V3BareIcon extends StatelessWidget {
  final Widget child;
  final double box;
  const V3BareIcon({super.key, required this.child, this.box = 34});
  @override
  Widget build(BuildContext context) =>
      SizedBox(width: box, height: V3.h(box), child: Center(child: child));
}

/// أيقونة الأجبية: كتاب صلوات مقفول وعليه صليب (ماركو ١٩/١٢) — مش كاس،
/// ومختلفة عن أيقونة الكتاب المقدس (كتاب مفتوح).
class V3PrayerBook extends StatelessWidget {
  final double size;
  final Color color;
  const V3PrayerBook({super.key, this.size = 24, this.color = V3.cyan});
  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _PrayerBookPainter(color),
      );
}

class _PrayerBookPainter extends CustomPainter {
  final Color color;
  const _PrayerBookPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final fill = Paint()..color = color;
    final cut = Paint()..blendMode = BlendMode.clear;
    RRect r(double l, double t, double rr, double b, double rad) =>
        RRect.fromRectAndRadius(
            Rect.fromLTRB(s * l, s * t, s * rr, s * b), Radius.circular(s * rad));
    canvas.saveLayer(Rect.fromLTWH(0, 0, s, s), Paint());
    // الغلاف
    canvas.drawRRect(r(0.17, 0.05, 0.83, 0.95, 0.09), fill);
    // فاصل الكعب على اليمين
    canvas.drawRRect(r(0.735, 0.10, 0.775, 0.90, 0.02), cut);
    // الصليب على الغلاف
    canvas.drawRRect(r(0.405, 0.20, 0.495, 0.80, 0.03), cut);
    canvas.drawRRect(r(0.30, 0.34, 0.60, 0.43, 0.03), cut);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PrayerBookPainter old) => old.color != color;
}

class _SectionCard extends StatelessWidget {
  final (IconData?, String, String, bool, bool) s;
  final bool wide;
  final bool pressed;
  const _SectionCard(this.s, {this.wide = false, this.pressed = false});

  Widget _glyph(double size) => s.$1 == null
      ? V3PrayerBook(size: size, color: V3.cyan)
      : Icon(s.$1!, size: size, color: V3.cyan);

  @override
  Widget build(BuildContext context) {
    // التلاتة كروت بنفس الارتفاع ونفس الحشو الرأسي ونفس الخطوط (ماركو ١٩/١٢)،
    // والفرق بس في العرض. في الكارت العريض الشيب بيقعد على الطرف الشمال
    // عشان الصف مايبقاش فاضي من ناحية الشمال.
    return ConstrainedBox(
      // الكارت بيصغر على قد محتواه (ماركو ٢٣/١٢)، والحد الأدنى مساحة
      // لمس مريحة 44 مش 56.
      constraints: const BoxConstraints(minHeight: HomeTokens.touch),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            vertical: HomeTokens.s2, horizontal: HomeTokens.s3),
        child: Row(children: [
          _glyph(HomeTokens.sectionIcon),
          const SizedBox(width: HomeTokens.s2),
          Expanded(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (s.$5)
                    // السطر جنب العنوان في نفس السطر (ماركو ٢٣/١٢).
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(western(s.$2),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HomeTokens.text(
                                  HomeTokens.titleText, FontWeight.w700)),
                        ),
                        const SizedBox(width: 6),
                        Text(western(s.$3),
                            style: HomeTokens.text(
                                HomeTokens.captionText, FontWeight.w500)),
                      ],
                    )
                  else
                    // كارت بسطر واحد: مفيش سطر فاضي بيحفظ الارتفاع القديم
                    // (ماركو ٢٣/١٢ — الكروت تبقى أقصر).
                    Text(western(s.$2),
                        style: HomeTokens.text(
                            HomeTokens.titleText, FontWeight.w700)),
                ]),
          ),
        ]),
      ),
    );
  }
}


/// زرار أيقونة بمادة كلود: ٣٦×٣٦، تعبئة داكنة + حافة ١px + ظل، وscale 0.97 عند الضغط.
class V3IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double iconSize;

  /// قياس الصندوق الزجاجي (افتراضي ٣٦).
  final double box;

  /// true = القياسات بالبكسل المنطقي زي ما هي، من غير تصغير V3.h.
  final bool raw;

  /// فاضي = لون النص الحالي (أبيض في الثيم الغامق، غامق في الفاتح).
  final Color? color;
  const V3IconBtn(this.icon,
      {super.key,
      this.onTap,
      this.iconSize = 22,
      this.box = 42,
      this.raw = false,
      this.color});

  @override
  Widget build(BuildContext context) {
    return V3Pressable(
      onTap: onTap,
      builder: (p) => V3GlassBox(
        width: raw ? box : V3.h(box),
        height: raw ? box : V3.h(box),
        alignment: Alignment.center,
        decoration: V3Claude.shell(radius: 12, pressed: p),
        // أيقونات الشريط العلوي بلون التطبيق اللبني، مش أبيض باهت
        // (ماركو ٢١/١٢).
        child: Icon(icon,
            size: raw ? iconSize : V3.h(iconSize), color: color ?? V3.cyan),
      ),
    );
  }
}


/// مفتاح تشغيل/قفل بمادة كلود: مسار ٤٤×٢٦، مقبض دائري بيتحرك.
class V3Switch extends StatelessWidget {
  final bool on;
  final VoidCallback? onTap;
  const V3Switch({super.key, required this.on, this.onTap});
  @override
  Widget build(BuildContext context) {
    return V3Pressable(
      onTap: onTap,
      builder: (p) => AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        width: V3.h(46),
        height: V3.h(26),
        padding: const EdgeInsets.all(3),
        // مسار مسطح: سماوي لما شغال، رمادي خفيف لما مقفول — من غير زجاج
        // ولا لمعة (ماركو ٢١/١٢).
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          color: on
              ? V3.cyan.withValues(alpha: p ? 0.85 : 0.75)
              : Colors.white.withValues(alpha: p ? 0.24 : 0.16),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          alignment: on ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
          child: Container(
            width: V3.h(20),
            height: V3.h(20),
            decoration: BoxDecoration(
              color: on ? Colors.white : V3.veil(0.75),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

/// ظل خفيف للنص الأبيض اللي بيقع على الصورة مش جوه زجاج.
const List<Shadow> _kTxtShadow = [
  Shadow(color: Color(0x99000000), blurRadius: 6),
  Shadow(color: Color(0x66000000), blurRadius: 2),
];

/// زجاج صافي: بلور حقيقي + تدرّج أبيض خفيف + حافة رقيقة. مفيش أي تعبئة
/// كحلية أو سودا تحت الكارت (ماركو ١٩/١٢: «البلور يبان»).
class _PureGlass extends StatelessWidget {
  final Widget child;
  final double radius;
  final double? height;
  final EdgeInsetsGeometry? padding;
  const _PureGlass({
    required this.child,
    this.radius = 18,
    this.height,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    // شريط التنقل مسطح كمان (ماركو ٢١/١٢): مفيش بلور ولا تدرّج ولا حافة
    // بيضا — بس خط رفيع فوقه يفصله عن المحتوى.
    // زجاج شفاف حقيقي (ماركو ٢٢/١٢: «دي ليه مش زجاج شفاف»): بلور على اللي
    // ورا الكارت، تعبئة خفيفة، وحد رفيع على الكارت نفسه — مفيش سطح غامق.
    // نفس مادة [V3GlassPanel] (ملف الزجاج بتاع ماركو ٢٢/١٢).
    return V3GlassPanel(
      radius: radius,
      padding: padding,
      child: DefaultTextStyle.merge(
        style: const TextStyle(shadows: _kTxtShadow),
        child: height == null ? child : SizedBox(height: height, child: child),
      ),
    );
  }
}

/// سطح زجاج بنفس مادة [V3Claude.shell] لكن ببلور حقيقي (BackdropFilter)،
/// وبياخد نفس وسائط Container عشان يستبدله من غير ما نلمس الشجرة.
/// صف حقيقي في قايمة (ماركو ٢١/١٢: «كل حاجة بقت أزرار»).
///
/// من غير زجاج ولا ظل: خلفية شفافة، خط فاصل رفيع بين الصفوف، وتظليل خفيف
/// وقت الضغط بس. الزجاج يفضل للزرار الحقيقي (زرار أساسي، شريط التنقل، شيت).
class V3ListRow extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool pressed;
  final bool selected;
  final bool showDivider;
  const V3ListRow({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    this.pressed = false,
    this.selected = false,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: selected
            ? V3.cyan.withValues(alpha: 0.10)
            : pressed
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.transparent,
        border: showDivider
            ? Border(
                bottom: BorderSide(
                    color: Colors.white.withValues(alpha: 0.07), width: 0.8))
            : null,
      ),
      child: child,
    );
  }
}

class V3GlassBox extends StatelessWidget {
  final Widget? child;
  final Decoration? decoration;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? height;
  final double? width;
  final AlignmentGeometry? alignment;
  final Clip clipBehavior;
  const V3GlassBox({
    super.key,
    this.child,
    this.decoration,
    this.padding,
    this.margin,
    this.height,
    this.width,
    this.alignment,
    this.clipBehavior = Clip.antiAlias,
  });

  @override
  Widget build(BuildContext context) {
    var d = decoration;
    final scope = GlassPressScope.maybeOf(context);
    if (d is V3ClaudeDeco && d.live == null && scope != null) {
      d = d.copyGlass(live: scope.press, fine: scope.fine);
    }
    final br = d is BoxDecoration ? d.borderRadius : null;
    final radius = br is BorderRadius ? br : BorderRadius.circular(18);
    final body = padding == null
        ? (child ?? const SizedBox.shrink())
        : Padding(padding: padding!, child: child ?? const SizedBox.shrink());
    final Widget inner;
    if (d is V3ClaudeDeco && d.live != null && d.css) {
      // عنصر تفاعلي: الظل تحت المحتوى، والجسم والحافة واللمعة فوقه، عشان
      // الصورة (كارت كتاب/إصحاح) ماتغطّيش الحافة.
      inner = DecoratedBox(
        decoration: d.copyGlass(layer: V3GlossLayer.shadow),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: d.copyGlass(layer: V3GlossLayer.rim),
          child: body,
        ),
      );
    } else {
      inner = DecoratedBox(decoration: d ?? const BoxDecoration(), child: body);
    }
    return Container(
      height: height,
      width: width,
      margin: margin,
      alignment: alignment,
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 2.2, sigmaY: 2.2),
          child: inner,
        ),
      ),
    );
  }
}


/// أزاز بالضرب (multiply) — ماركو ٢٣/١٢: «الأبيض بيبان دهان».
/// بدل ما نحط تعبئة بيضا فوق الخلفية، السطح بيلوّن اللي وراه بـ multiply،
/// فياخد لون الخلفية نفسه ويبان أزاز مش دِهان أبيض. البلور والحافة الرفيعة
/// هما اللي بيعرّفوا الشكل.
class V3MultiplyGlass extends StatelessWidget {
  final Widget child;
  final double radius;
  final Color tint;
  final double blur;
  final Border? border;
  const V3MultiplyGlass({
    super.key,
    required this.child,
    this.radius = 18,
    this.tint = const Color(0x59E3EBF5),
    this.blur = 2.2,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: BackdropFilter(
          filter: ColorFilter.mode(tint, BlendMode.multiply),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: r,
              border: border ??
                  Border.all(
                      color: Colors.white.withValues(alpha: 0.16), width: 1),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// صف «لون النص»: الخمس دواير. ماركو ٢٢/١٢: مكانه فوق قسم الخط في شيت
/// «حجم الخط» وشيت «خط النص» وخيارات القراءة والإعدادات — مش تحت.
class V3InkRow extends StatelessWidget {
  const V3InkRow({super.key});

  Widget _sq({
    required Color color,
    required bool on,
    required VoidCallback onTap,
    Widget? child,
  }) =>
      V3Pressable(
        radius: 15,
        onTap: onTap,
        builder: (pressed) => Container(
          width: 30,
          height: V3.h(30),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            color: color,
            border: Border.all(
              color: on ? V3.cyan : Colors.white.withValues(alpha: 0.18),
              width: on ? 2 : 1,
            ),
          ),
          child: on && child == null
              ? const Icon(Icons.check_rounded, size: 16, color: V3.cyan)
              : child,
        ),
      );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: Listenable.merge([AppState.verseColor, AppState.syncColor]),
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Text('لون النص',
                  style: V3.ui(11.5, FontWeight.w500, V3.ink3)),
            ),
            const SizedBox(height: 6),
            // Wrap مش Row: السبعة + «بدون تظليل» أوسع من الشيت، والـWrap
            // بينزلهم سطر تاني بدل ما يتقصّوا (ماركو ٢٢/١٢).
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                for (final ink in AppState.verseInks)
                  _sq(
                    color: Color(ink.$2),
                    on: AppState.verseColor.value == ink.$2,
                    onTap: () => AppState.setVerseColor(ink.$2),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text('لون التظليل',
                  style: V3.ui(11.5, FontWeight.w500, V3.ink3)),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                for (final ink in AppState.verseInks)
                  _sq(
                    color: Color(ink.$2),
                    on: AppState.syncColor.value == ink.$2,
                    onTap: () => AppState.setSyncColor(ink.$2),
                  ),
                _sq(
                  color: Colors.white.withValues(alpha: 0.06),
                  on: AppState.syncColor.value == null,
                  onTap: () => AppState.setSyncColor(null),
                  child: Icon(Icons.not_interested_rounded,
                      size: 15,
                      color: AppState.syncColor.value == null
                          ? V3.cyan
                          : V3.ink3),
                ),
              ],
            ),
          ],
        ),
      );
}
