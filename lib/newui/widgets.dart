import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets.dart' show BgBackdrop;
import 'ambient.dart';
import 'glass_button.dart';
import '../liquid_glass.dart';
import 'tokens.dart';

/// خلفية الشاشة الكحلية.
/// خلفية الشاشة: كحلي داكن افتراضيًا، أو خلفية من خلفيات القراءة الموجودة
/// في التطبيق لو المستخدم اختارها (بتتنده بالـ BgTheme نفسه، من غير أي خلفية جديدة).
class NxBackdrop extends StatelessWidget {
  final Widget child;
  final BgTheme? bg;
  const NxBackdrop({super.key, required this.child, this.bg});

  @override
  Widget build(BuildContext context) {
    if (bg != null) return BgBackdrop(bg: bg!, child: child);
    // خلفية المستخدم من الإعدادات: طول ما هو على الوهج الأزرق المعتمد بنفضل
    // على NxGlowBackdrop، وأي خلفية تانية بتتعرض زي ما هي.
    return ValueListenableBuilder<String>(
      valueListenable: AppState.bgId,
      builder: (_, id, __) {
        // خلفية المستخدم دايمًا (صورة) — من غير استثناء الوهج (ماركو ١٩/١٢).
        return BgBackdrop(bg: AppState.bgById(id), child: child);
      },
    );
  }
}

/// خلفية أوبشن ١ اللي ماركو اعتمدها (١٣ ديسمبر): الوهج الأزرق الحالي، وفوقه
/// طبقة شفافة ببلور — الإضاءة تبقى مهيّأة والبانلات تحسّها زجاج.
/// ماركو اختار (١٥ ديسمبر) إن دي تفضل زي ما هي، والزجاج يبان حقيقي بإن
/// المحتوى يعدي ورا البارات ويتبلور، مش بتغيير الخلفية.
class NxGlowBackdrop extends StatelessWidget {
  final Widget child;
  const NxGlowBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: DecoratedBox(decoration: Nx.screen)),
          const Positioned.fill(child: NxAmbient()),
          Positioned.fill(child: child),
        ],
      );
}

/// إطار ثابت من فيديو خلفية التطبيق (bg-glow) مع نفس التعتيم اللي
/// `BgBackdrop` بيحطه فوق الفيديو (scrim 0.62)، للعرض والمراجعة.
class NxVideoFrame extends StatelessWidget {
  const NxVideoFrame({
    super.key,
    required this.asset,
    this.scrim = 0.62,
    this.zoom = 1.0,
  });
  final String asset;
  final double scrim;

  /// تكبير الكادر حوالين حرفه السفلي: الوهج في الفيديو تحت، فالتكبير بيطلّعه
  /// لفوق ورا الكروت. [zoom] 1 = زي التطبيق حاليًا.
  final double zoom;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ClipRect(
        child: Transform.scale(
          scale: zoom,
          alignment: Alignment.bottomCenter,
          child: Image.asset(asset, fit: BoxFit.cover),
        ),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.84 * scrim),
              Colors.black.withValues(alpha: 0.96 * scrim),
            ],
          ),
        ),
      ),
    ],
  );
}

/// هيكل الشاشة: شريط علوي ثابت، المحتوى، وشريط سفلي معتم تحته في Column
/// (مش Stack تحت المحتوى) عشان المحتوى مايتغطاش.
class NxScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget child;
  final Widget? bottomBar;
  final bool showBack;
  final BgTheme? bg;

  const NxScaffold({
    super.key,
    this.bg,
    required this.title,
    this.subtitle,
    this.actions = const [],
    required this.child,
    this.bottomBar,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // شفاف: صورة الخلفية اللي ورا التطبيق هي الأرضية (ماركو ١٩/١٢).
      backgroundColor: Colors.transparent,
      body: NxBackdrop(
        bg: bg,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              NxTopBar(
                title: title,
                subtitle: subtitle,
                actions: actions,
                showBack: showBack,
              ),
              Expanded(child: child),
              if (bottomBar != null) bottomBar!,
            ],
          ),
        ),
      ),
    );
  }
}

class NxTopBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showBack;
  const NxTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: Nx.gutter),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Nx.hair)),
      ),
      child: Row(
        children: [
          if (showBack) ...[
            NxIconButton(
              icon: Icons.arrow_forward_rounded,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            // مسافة بين العنوان وسهم الرجوع (كان لازق فيه).
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Nx.h2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: Nx.uiSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (actions.isNotEmpty) const SizedBox(width: 14),
          ...actions,
        ],
      ),
    );
  }
}

/// أيقونة من غير بوكس: الأيقونة نفسها هي الزرار (ممنوع إطار في إطار).
class NxIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool active;
  final double size;
  final Color? color;

  /// نفس وصفة [NxButton] بالظبط: جسم شفاف، بلور ٤ (sigma 2)، الحافة
  /// واللمعة على حرف ٣px بس، ومفيش ظل خارجي.
  const NxIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.active = false,
    this.size = 22,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final d = Nx.btn;
    final on = onTap != null;
    final ink = color ?? (active ? Nx.cyan : Nx.ink70);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: d,
          height: d,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(
                      sigmaX: RefGlass.blurSigma,
                      sigmaY: RefGlass.blurSigma,
                    ),
                    child: const ColoredBox(color: Colors.transparent),
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(painter: NxGlassRim(radius: d / 2)),
              ),
              Icon(
                icon,
                size: size,
                color: ink.withValues(alpha: on ? 1.0 : 0.35),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// نص بتدرّج الزجاج (مرجع CodePen). بيلوّن الـalpha بتاع الكتابة بس.
/// ملحوظة: ما ينفعش يتلف على صور أو خلفيات ملونة، لأن ShaderMask بيغيّر
/// كل بكسل ليه alpha — استخدمه على Text بس.
class NxGlassText extends StatelessWidget {
  const NxGlassText(this.child, {super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.srcIn,
    shaderCallback: (rect) => RefGlass.textGradient.createShader(rect),
    child: child,
  );
}

/// زر أيقونة زجاجي (بديل IconButton) بنفس المادة والـrim بتاعة NxIconButton،
/// ومع الحفاظ على سلوك IconButton: onPressed، والـtooltip، والـiconSize،
/// والـpadding. الضغط بيصغّر الزر بـ[RefGlass.pressScale] زي NxButton.
class NxGlassIconButton extends StatefulWidget {
  const NxGlassIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.iconSize,
    this.padding = EdgeInsets.zero,
    this.size = Nx.btn,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double? iconSize;
  final EdgeInsetsGeometry padding;

  /// قطر الزر. الافتراضي [Nx.btn]، ويتغيّر لحقول البحث الصغيرة (34).
  final double size;

  @override
  State<NxGlassIconButton> createState() => _NxGlassIconButtonState();
}

class _NxGlassIconButtonState extends State<NxGlassIconButton> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onPressed == null) return;
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onPressed != null;
    final d = widget.size;
    final core = AnimatedScale(
      scale: _down ? RefGlass.pressScale : 1.0,
      duration: RefGlass.pressDuration,
      curve: RefGlass.pressCurve,
      child: SizedBox(
        width: d,
        height: d,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: ClipOval(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(
                    sigmaX: RefGlass.blurSigma,
                    sigmaY: RefGlass.blurSigma,
                  ),
                  child: const ColoredBox(color: Colors.transparent),
                ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(painter: NxGlassRim(radius: d / 2)),
            ),
            Padding(
              padding: widget.padding,
              child: IconTheme(
                data: IconThemeData(
                  size: widget.iconSize ?? 22,
                  color: on ? null : Colors.white24,
                ),
                child: widget.icon,
              ),
            ),
          ],
        ),
      ),
    );
    Widget child = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: on ? (_) => _set(true) : null,
      onTapUp: on ? (_) => _set(false) : null,
      onTapCancel: on ? () => _set(false) : null,
      onTap: widget.onPressed,
      child: core,
    );
    if (widget.tooltip != null) {
      child = Tooltip(message: widget.tooltip!, child: child);
    }
    return Semantics(
      button: true,
      enabled: on,
      tooltip: widget.tooltip,
      child: child,
    );
  }
}

/// أي عنصر تفاعلي بشكل مخصص (chip، صف اختيار، حلقة تشغيل) يحصل على نفس حركة
/// الضغط بتاعة الزر الزجاجي: scale بـ[RefGlass.pressScale] بنفس منحنى NxButton.
/// لا يغيّر الـonTap ولا شكل العنصر ولا منطق الاختيار. فاضي = غير تفاعلي وبدون حركة.
class NxPressable extends StatefulWidget {
  const NxPressable({
    super.key,
    required this.child,
    this.onTap,
    this.behavior = HitTestBehavior.opaque,
    this.borderRadius,
    this.splashColor,
    this.highlightColor,
    this.noSplash = false,
    this.ripple = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final HitTestBehavior behavior;

  /// ألوان التموج والإضاءة اللي كانت على الـInkWell الأصلي (بتتمرر لـInkWell).
  final Color? splashColor;
  final Color? highlightColor;

  /// بدون تموج (زي InkWell بـNoSplash.splashFactory)، مع الاحتفاظ بالـhighlight.
  final bool noSplash;

  /// تموج Material الافتراضي (للـInkWell الأصلي اللي كان بدون borderRadius).
  final bool ripple;

  /// لو فيه أي خاصية تخص الـInkWell، بنستخدمه عشان السلوك الأصلي يفضل.
  bool get _useInk =>
      ripple ||
      borderRadius != null ||
      splashColor != null ||
      highlightColor != null ||
      noSplash;

  /// لو متحدد: التقاط اللمس بيتم بـInkWell فيظهر الـsplash (تموج) بنفس الـradius
  /// اللي كان على الـInkWell الأصلي. فاضي = GestureDetector بدون تموج.
  final BorderRadius? borderRadius;

  @override
  State<NxPressable> createState() => _NxPressableState();
}

class _NxPressableState extends State<NxPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
    reverseDuration: const Duration(milliseconds: 280),
  );
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeOutCubic,
  );

  bool get _on => widget.onTap != null;

  @override
  void didUpdateWidget(covariant NxPressable old) {
    super.didUpdateWidget(old);
    if (!_on && _c.value > 0) _c.reverse();
  }

  void _set(bool down) {
    if (!_on) return;
    if (down) {
      _c.forward();
    } else {
      _c.reverse();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaled = AnimatedBuilder(
      animation: _a,
      builder: (context, child) => Transform.scale(
        scale: 1 - (1 - RefGlass.pressScale) * _a.value,
        child: child,
      ),
      child: widget.child,
    );
    if (widget._useInk) {
      return InkWell(
        borderRadius: widget.borderRadius,
        splashColor: widget.splashColor,
        highlightColor: widget.highlightColor,
        splashFactory: widget.noSplash ? NoSplash.splashFactory : null,
        onTapDown: _on ? (_) => _set(true) : null,
        onTapUp: _on ? (_) => _set(false) : null,
        onTapCancel: _on ? () => _set(false) : null,
        onTap: widget.onTap,
        child: scaled,
      );
    }
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: _on ? (_) => _set(true) : null,
      onTapUp: _on ? (_) => _set(false) : null,
      onTapCancel: _on ? () => _set(false) : null,
      onTap: widget.onTap,
      child: scaled,
    );
  }
}

/// عنصر في [NxIconBar]: أيقونة من غير نص، ولها tooltip للوصول.
class NxIconBarItem {
  const NxIconBarItem({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
}

/// صف أزرار أيقونات موحّد: 4 أزرار (أو أي عدد) متساوية بـExpanded جوه Row،
/// نفس الارتفاع والـradius والبوردر والزجاج. الزر النشط ([activeIndex])
/// بيتلوّن أزرق.
class NxIconBar extends StatelessWidget {
  const NxIconBar({
    super.key,
    required this.items,
    this.activeIndex = -1,
    this.height = 52,
    this.gap = 10,
    this.activeFilled = true,
  });

  final List<NxIconBarItem> items;
  final int activeIndex;
  final double height;
  final double gap;

  /// النشط: تعبئة زرقا كاملة (true) أو بوردر أزرق بس من غير تعبئة (false).
  final bool activeFilled;

  static const _radius = 16.0;
  static const _activeFill = Nx.glassRimCool; // أزرق من توكنات Nx

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(child: _tile(items[i], i == activeIndex)),
        ],
      ],
    );
  }

  Widget _tile(NxIconBarItem it, bool active) {
    return Semantics(
      button: true,
      selected: active,
      label: it.tooltip,
      child: Tooltip(
        message: it.tooltip,
        child: NxPressable(
          onTap: it.onTap,
          borderRadius: BorderRadius.circular(_radius),
          child: SizedBox(
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                NxGlassCard(
                  radius: _radius,
                  padding: EdgeInsets.zero,
                  child: const SizedBox.expand(),
                ),
                if (active)
                  Container(
                    decoration: BoxDecoration(
                      color: activeFilled
                          ? _activeFill.withValues(alpha: 0.30)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(_radius),
                      border: Border.all(color: _activeFill),
                    ),
                  ),
                Center(
                  child: Icon(
                    it.icon,
                    size: 22,
                    color: active
                        ? (activeFilled ? Colors.white : _activeFill)
                        : Colors.white70,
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

/// خيار واحد في [NxLayoutToggle]: معرّف ثابت، أيقونة، وtooltip.
class NxLayoutOption {
  const NxLayoutOption({
    required this.id,
    required this.icon,
    required this.tooltip,
  });
  final String id;
  final IconData icon;
  final String tooltip;
}

/// مفتاح تبديل شكل العرض (قائمة / شبكة / ...). بيبني على [NxIconBar]،
/// فيأخذ أي عدد خيارات بالتساوي، والنشط أزرق من توكن Nx.
/// [dense] = نسخة بارتفاع ٤٠ للأماكن جنب عنوان داخل الصفحة.
class NxLayoutToggle extends StatelessWidget {
  const NxLayoutToggle({
    super.key,
    required this.options,
    required this.value,
    required this.onChange,
    this.dense = false,
    this.activeFilled = true,
  });

  final List<NxLayoutOption> options;
  final String value;
  final ValueChanged<String> onChange;
  final bool dense;

  /// تعبئة النشط. خليها false لما يبقى جنب مجموعة تانية عشان يبانوا كوبنتين.
  final bool activeFilled;

  @override
  Widget build(BuildContext context) {
    final active = options.indexWhere((o) => o.id == value);
    return NxIconBar(
      height: dense ? 40 : 52,
      gap: dense ? 6 : 10,
      activeIndex: active,
      activeFilled: activeFilled,
      items: [
        for (final o in options)
          NxIconBarItem(
            icon: o.icon,
            tooltip: o.tooltip,
            onTap: () => onChange(o.id),
          ),
      ],
    );
  }
}

class NxGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;

  /// زجاج حقيقي: بلور [Nx.glassBlur] + تشبّع/إضاءة على اللي ورا الكارت.
  final bool frosted;

  /// تدرّج على النص (مرجع CodePen). افتراضي مقفول: الكارت ممكن يحتوي صور
  /// أو عناصر ملونة. فعّله لكروت النص بس.
  final bool textEffect;

  /// مضاعف التمويه (0..2). الافتراضي 1 = blur كامل. الكروت القديمة كانت بتبعت
  /// قيم بين 0.42 و0.65 عشان تبقى أخف، فالقيمة دي بتحفظ الشكل ده.
  final double strength;

  /// شدة التعبئة الزجاجية (0..1). 1 = التدرج الافتراضي.
  final double fill;
  const NxGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = Nx.rCard,
    this.onTap,
    this.frosted = true,
    this.textEffect = false,
    this.strength = 1,
    this.fill = 1,
  });

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);
    final t = strength.clamp(0.0, 2.0);
    final f = fill.clamp(0.0, 1.0);
    final surface = Container(
      decoration: BoxDecoration(
        borderRadius: br,
        gradient: RefGlass.fillGradient(scale: f),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: NxGlassRim(radius: radius)),
            ),
          ),
          Padding(
            padding: padding,
            child: textEffect ? NxGlassText(child) : child,
          ),
        ],
      ),
    );
    final shadow = BoxDecoration(borderRadius: br, boxShadow: Nx.glassShadow);
    Widget card = Container(decoration: shadow, child: surface);
    if (frosted) {
      card = Container(
        decoration: shadow,
        child: ClipRRect(
          borderRadius: br,
          child: BackdropFilter(
            filter: ui.ImageFilter.compose(
              outer: ui.ColorFilter.matrix(Nx.glassColorMatrix()),
              inner: ui.ImageFilter.blur(
                sigmaX: RefGlass.blurSigma * t,
                sigmaY: RefGlass.blurSigma * t,
              ),
            ),
            child: surface,
          ),
        ),
      );
    }
    if (onTap == null) return card;
    return InkWell(borderRadius: br, onTap: onTap, child: card);
  }
}

/// لون نص زر الزجاج حسب الخلفية اللي وراه: أبيض على الغامق، غامق على الفاتح.
/// بياخده من BgTheme.light — نفس اللي بيستعمله باقي التطبيق.
Color nxButtonInk(BgTheme? bg) =>
    (bg?.light ?? false) ? const Color(0xFF0E1218) : Colors.white;

/// زر التطبيق الأساسي: نفس شكل زر ag92 بالظبط، بجسم شفاف بالكامل
/// (بلور بس، من غير أي أبيض)، واللمعة على 3px من الحرف.
/// الضغط: scale 0.98 + لمعة الحرف · معطّل: النص أبيض 0.35.
class NxPrimaryButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool tonal;
  final bool enabled;

  /// لون النص حسب الخلفية (nxButtonInk). فاضي = أبيض.
  final Color? ink;

  /// قوة الحافة الغامقة (ضل جوّه الحرف). صفر = من غير حافة.
  static double edgeAlpha = 0.12;

  const NxPrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.tonal = false,
    this.enabled = true,
    this.ink,
  });

  @override
  State<NxPrimaryButton> createState() => _NxPrimaryButtonState();
}

class _NxPrimaryButtonState extends State<NxPrimaryButton> {
  @override
  Widget build(BuildContext context) => NxButton(
    label: widget.label,
    icon: widget.icon,
    onTap: widget.onTap,
    enabled: widget.enabled,
    ink: widget.ink,
  );
}

/// زر زجاجي: نفس مادة الكروت، النص سماوي، ارتفاع موحّد.
class NxGlassButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool enabled;
  final Color? ink;
  const NxGlassButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.enabled = true,
    this.ink,
  });

  @override
  Widget build(BuildContext context) => NxPrimaryButton(
    label: label,
    icon: icon,
    onTap: onTap,
    enabled: enabled,
    ink: ink,
  );
}

/// عنوان قسم: كلمة صغيرة سماوية وخط رفيع يمتد.
class NxSectionLabel extends StatelessWidget {
  final String text;
  const NxSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(text, style: Nx.label),
      const SizedBox(width: 10),
      Expanded(child: Container(height: 1, color: Nx.hair)),
    ],
  );
}

/// رقم/نسبة: الرقم لوحده باتجاه ltr عشان مايتقلبش.
class NxNumber extends StatelessWidget {
  final String value;
  final String? unit;
  final double size;
  final Color color;
  const NxNumber({
    super.key,
    required this.value,
    this.unit,
    this.size = 26,
    this.color = Nx.ink,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Nx.digits(
        value,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: size,
          fontWeight: FontWeight.w800,
          height: 1.0,
        ),
        color: color,
      ),
      if (unit != null) ...[
        const SizedBox(width: 3),
        Text(
          unit!,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: size * 0.52,
            fontWeight: FontWeight.w700,
            height: 1.0,
            color: color.withValues(alpha: 0.7),
          ),
        ),
      ],
    ],
  );
}

/// شريط سفلي معتم ثابت.
class NxBottomBar extends StatelessWidget {
  final List<Widget> children;
  const NxBottomBar({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF06152F),
        border: Border(top: BorderSide(color: Nx.hair)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Nx.gutter,
            vertical: 12,
          ),
          child: Row(children: children),
        ),
      ),
    );
  }
}

/// شريط التنقل السفلي الموحّد لكل الشاشات.
class NxNavBar extends StatelessWidget {
  final int active;
  final ValueChanged<int>? onTap;
  const NxNavBar({super.key, this.active = 0, this.onTap});

  static const items = [
    (Icons.home_rounded, 'الرئيسية'),
    (Icons.menu_book_rounded, 'الكتاب'),
    (Icons.schedule_rounded, 'الأجبية'),
    (Icons.grid_view_rounded, 'المزيد'),
  ];

  @override
  Widget build(BuildContext context) {
    return NxBottomBar(
      children: [
        for (var i = 0; i < items.length; i++)
          Expanded(
            child: InkResponse(
              onTap: () => onTap?.call(i),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // العنصر النشط جوه كبسولة سماوية خفيفة، عشان مكانه يبان
                  // من غير ما نغيّر شكل الشريط.
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: i == active
                          ? Nx.cyan.withValues(alpha: 0.14)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      items[i].$1,
                      size: 22,
                      color: i == active ? Nx.cyan : Nx.ink45,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    items[i].$2,
                    style: Nx.uiSmall.copyWith(
                      fontSize: 10,
                      color: i == active ? Nx.cyan : Nx.ink45,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
