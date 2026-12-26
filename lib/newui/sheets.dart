import 'dart:ui';

import 'package:flutter/material.dart';
import '../glass_core/glass_core.dart';

import '../app_state.dart';
import 'tokens.dart';
import 'widgets.dart' show NxPressable;
import 'v3/v3.dart';

/// شيت زجاجي موحّد لكل شيتات القراءة (حجم الخط، الخلفية، غيرها).
/// نفس مادة المشغل: بلور حقيقي + حافة فاتحة من فوق + ظل خفيف.
class NxGlassSheet extends StatelessWidget {
  final String title;
  final Widget child;
  final double maxHeightFactor;

  /// تغميق التعبئة بس: طبقة من لون المواصفة الغامق #030711 فوق نفس مادة الزجاج
  /// (البلور والحافة والخط الفاتح زي ما هما). 0 = المادة الحالية زي ما هي.
  final double fillTint;

  const NxGlassSheet({
    super.key,
    required this.title,
    required this.child,
    this.maxHeightFactor = 0.72,
    this.fillTint = 0,
  });

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        constraints: BoxConstraints(maxHeight: h * maxHeightFactor),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(Nx.rCardBig),
          ),
          boxShadow: nxLight ? const <BoxShadow>[] : [
            BoxShadow(
              color: const Color(0xFF02091A).withValues(alpha: 0.55),
              blurRadius: 30,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(Nx.rCardBig),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 38, sigmaY: 38),
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(Nx.rCardBig),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.22),
                      Colors.white.withValues(alpha: 0.15),
                      Colors.white.withValues(alpha: 0.09),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.32),
                    width: 0.9,
                  ),
                ),
                child: Stack(
                  children: [
                    if (fillTint > 0)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ColoredBox(
                            color: const Color(
                              0xFF030711,
                            ).withValues(alpha: fillTint),
                          ),
                        ),
                      ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 10),
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Nx.gutter,
                          ),
                          child: Row(
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  color: Nx.ink,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Flexible(child: SingleChildScrollView(child: child)),
                      ],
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

/// الحجم الأساسي بالنقط اللي الشيت بيتحسب عليه. `AppState.fontScale` معامل
/// (١.٠ = ١٠٠٪)، والشيت بيتكلم نقط (١٤..٣٠)، فالتحويل بينهم لازم يعدي من هنا
/// في كل مكان بيفتح الشيت — وإلا المعاينة بتبقى بخط ١.٤ نقطة (مش باينة خالص).
const double kNxFontBase = 21;

/// شيت حجم ووزن الخط: سلايدرين بنفس شكل الصورة المرجعية (A صغير شمال، A كبير يمين،
/// والقيمة الحالية مكتوبة فوق السلايدر)، + معاينة مباشرة + اختيار الخط.
class NxFontSheet extends StatefulWidget {
  final double size;

  /// رقم درجة الوزن في العيلة المختارة (0 = الأخف). عدد الدرجات بيختلف
  /// من عيلة لعيلة حسب الأوزان الحقيقية اللي ملفاتها موجودة.
  final int weightStep;
  final String family;
  final List<String>? families;
  final String preview;
  final ValueChanged<double>? onSize;
  final ValueChanged<int>? onWeightStep;
  final ValueChanged<String>? onFamily;

  /// تغميق تعبئة الشيت (بس) — بيتنقل لـ[NxGlassSheet.fillTint].
  final double fillTint;
  const NxFontSheet({
    super.key,
    this.size = 20,
    this.weightStep = 0,
    this.family = 'amiri',
    this.fillTint = 0,
    this.families,
    this.preview =
        'طُوبَى لِلأَبْرَارِ الَّذِينَ هُمْ فِي وَصَايَاهُ سَالِكُونَ.',
    this.onSize,
    this.onWeightStep,
    this.onFamily,
  });

  @override
  State<NxFontSheet> createState() => _NxFontSheetState();
}

class _NxFontSheetState extends State<NxFontSheet> {
  late double _size = widget.size;
  late int _step = widget.weightStep;
  late String _family = widget.family;

  /// عائلات الخط بتيجي من سجل `AppState.scriptureFonts`، فأي عيلة جديدة
  /// بتظهر هنا لوحدها.
  List<String> get _families =>
      widget.families ?? [for (final f in AppState.scriptureFonts) f.id];

  /// درجات الوزن الحقيقية للعيلة المختارة.
  List<(int, String)> get _grades => AppState.scriptureFontById(_family).grades;

  /// العائلات بتيجي من سجل `AppState.scriptureFonts` بالترتيب، فأي عيلة
  /// جديدة بتظهر هنا لوحدها. الليبل موضعي: النمط الأول/الثاني/الثالث/…
  static final Map<String, String> _familyFont = {
    for (final f in AppState.scriptureFonts) f.id: f.family,
  };
  static final Map<String, String> _familyLabel = {
    for (var i = 0; i < AppState.scriptureFonts.length; i++)
      AppState.scriptureFonts[i].id:
          AppState.fontStyleLabel(i),
  };

  String get _sizeLabel {
    final v = (_size - 14) / 16; // 14..30
    if (v < 0.2) return 'صغير';
    if (v < 0.45) return 'عادي';
    if (v < 0.7) return 'كبير';
    return 'كبير جدًا';
  }

  /// اسم درجة الوزن الحقيقية اللي السلايدر واقف عليها في العيلة المختارة.
  String get _weightLabel => _grades[_step.clamp(0, _grades.length - 1)].$2;

  @override
  Widget build(BuildContext context) {
    final family = _familyFont[_family] ?? 'Amiri';
    final grades = _grades;
    final step = _step.clamp(0, grades.length - 1);
    return NxGlassSheet(
      title: 'حجم ووزن الخط',
      fillTint: widget.fillTint,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 0, Nx.gutter, Nx.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // معاينة مباشرة للنص الكتابي
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Nx.rCard),
                color: Colors.white.withValues(alpha: 0.04),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 0.8,
                ),
              ),
              child: Text(
                widget.preview,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: family,
                  fontSize: _size,
                  height: 1.9,
                  fontWeight: FontWeight.values[(grades[step].$1 ~/ 100) - 1],
                  color: Nx.ink,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _section(
              'حجم النص',
              _sizeLabel,
              _size,
              14,
              30,
              (v) {
                setState(() => _size = v);
                widget.onSize?.call(v);
              },
              smallA: 12,
              bigA: 26,
            ),
            const SizedBox(height: 14),
            _section(
              'وزن النص',
              _weightLabel,
              step.toDouble(),
              0,
              (grades.length - 1).toDouble(),
              (v) {
                final i = v.round();
                setState(() => _step = i);
                widget.onWeightStep?.call(i);
              },
              smallA: 17,
              bigA: 17,
              weightPreview: true,
              divisions: grades.length - 1,
            ),
            const SizedBox(height: 16),
            const Text(
              'الخط',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: Nx.ink45,
                fontSize: 11,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, box) {
                const gap = 8.0;
                final w = (box.maxWidth - gap * 2) / 3;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final f in _families) ...[
                      SizedBox(
                        width: w,
                        child: NxPressable(glass: true, borderRadius: BorderRadius.circular(14), 
                          onTap: () {
                            setState(() {
                              _family = f;
                              _step = _step.clamp(
                                0,
                                AppState.scriptureFontById(f).gradeCount - 1,
                              );
                            });
                            widget.onFamily?.call(f);
                          },
                          child: Container(
                            height: 44,
                            alignment: Alignment.center,
                            decoration: glassStrip(BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: _family == f
                                  ? Nx.cyan.withValues(alpha: 0.14)
                                  : Colors.white.withValues(alpha: 0.04),
                              border: Border.all(
                                color: _family == f
                                    ? Nx.cyan.withValues(alpha: 0.55)
                                    : Colors.white.withValues(alpha: 0.10),
                                width: 0.9,
                              ),
                            )),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Text(
                                  _familyLabel[f] ?? f,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily: _familyFont[f] ?? f,
                                    color: _family == f ? Nx.cyan : Nx.ink70,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(
    String label,
    String value,
    double v,
    double min,
    double max,
    ValueChanged<double> onChanged, {
    required double smallA,
    required double bigA,
    bool weightPreview = false,
    int? divisions,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Cairo',
            color: Nx.ink45,
            fontSize: 11,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Nx.rCard),
            color: Colors.white.withValues(alpha: 0.04),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
              width: 0.8,
            ),
          ),
          child: Column(
            children: [
              // القيمة الحالية مكتوبة فوق السلايدر
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  color: Nx.ink70,
                  fontSize: 11,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    'A',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: smallA,
                      fontWeight: weightPreview
                          ? FontWeight.w300
                          : FontWeight.w600,
                      color: Nx.ink70,
                      height: 1.0,
                    ),
                  ),
                  Expanded(
                    child: SliderTheme(
                      data: SliderThemeData(
                        trackHeight: 3,
                        activeTrackColor: Nx.cyan,
                        inactiveTrackColor: Colors.white.withValues(
                          alpha: 0.14,
                        ),
                        thumbColor: Colors.white,
                        overlayShape: SliderComponentShape.noOverlay,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 7,
                        ),
                        trackShape: const RoundedRectSliderTrackShape(),
                      ),
                      // glass-exempt: مدخل نطاق (Slider) مش زر؛ وظيفته ما اتغيّرتش.
                      child: Slider(
                        value: v,
                        min: min,
                        max: max,
                        divisions: divisions,
                        onChanged: onChanged,
                      ),
                    ),
                  ),
                  Text(
                    'A',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: bigA,
                      fontWeight: weightPreview
                          ? FontWeight.w900
                          : FontWeight.w800,
                      color: Nx.ink,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// شيت الخلفيات: شبكة ٣ أعمدة من خلفيات التطبيق الموجودة نفسها، والخلفية النشطة
/// عليها حد سماوي واضح، وتحتها سويتش ألوان مخصصة وشرائح الخط.
class NxBackgroundSheet extends StatefulWidget {
  final String activeId;
  final bool customColors;
  final String family;
  final ValueChanged<String>? onPick;
  final ValueChanged<bool>? onCustomColors;
  final ValueChanged<String>? onFamily;
  const NxBackgroundSheet({
    super.key,
    this.activeId = 'c-navy',
    this.customColors = false,
    this.family = 'amiri',
    this.onPick,
    this.onCustomColors,
    this.onFamily,
  });

  @override
  State<NxBackgroundSheet> createState() => _NxBackgroundSheetState();
}

class _NxBackgroundSheetState extends State<NxBackgroundSheet> {
  late String _active = widget.activeId;

  /// العائلات بتيجي من سجل `AppState.scriptureFonts` بالترتيب، فأي عيلة
  /// جديدة بتظهر هنا لوحدها. الليبل موضعي: النمط الأول/الثاني/الثالث/…
  static final Map<String, String> _familyFont = {
    for (final f in AppState.scriptureFonts) f.id: f.family,
  };
  static final Map<String, String> _familyLabel = {
    for (var i = 0; i < AppState.scriptureFonts.length; i++)
      AppState.scriptureFonts[i].id:
          AppState.fontStyleLabel(i),
  };

  @override
  Widget build(BuildContext context) {
    final list = AppState.backgrounds
        .where((b) => b.id.startsWith('c-') || b.asset != null)
        .toList();
    return NxGlassSheet(
      title: 'إعدادات القراءة والخلفية',
      maxHeightFactor: 0.82,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 0, Nx.gutter, Nx.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'الخلفيات',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: Nx.ink45,
                fontSize: 11,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemBuilder: (context, i) {
                final b = list[i];
                final on = b.id == _active;
                return NxPressable(glass: true, selected: on, borderRadius: BorderRadius.circular(16), 
                  onTap: () {
                    // الاختيار يتسجل ويتطبق فورًا، والشيت يقفل عشان المستخدم
                    // يشوف النتيجة بدل ما تفضل متغطية.
                    setState(() => _active = b.id);
                    widget.onPick?.call(b.id);
                    Navigator.of(context).maybePop();
                  },
                  child: Container(
                    decoration: glassStrip(BoxDecoration(
                      borderRadius: BorderRadius.circular(Nx.rBtn),
                      border: Border.all(
                        color: on
                            ? Nx.cyan
                            : Colors.white.withValues(alpha: 0.10),
                        width: on ? 2 : 0.8,
                      ),
                    )),
                    padding: const EdgeInsets.all(3),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(Nx.rBtn - 4),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (b.asset != null)
                            Image.asset(b.asset!, fit: BoxFit.cover)
                          else
                            ColoredBox(color: b.color ?? Nx.navyCard),
                          if (b.asset != null)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.10),
                                    Colors.black.withValues(alpha: 0.62),
                                  ],
                                ),
                              ),
                            ),
                          if (b.video != null)
                            const Positioned(
                              top: 6,
                              right: 6,
                              child: Icon(
                                Icons.play_circle_fill_rounded,
                                size: 15,
                                color: Colors.white70,
                              ),
                            ),
                          Positioned(
                            left: 6,
                            right: 6,
                            bottom: 6,
                            child: Text(
                              b.label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                color: b.light
                                    ? const Color(0xFF0B1220)
                                    : (on
                                          ? Colors.white
                                          : Colors.white.withValues(
                                              alpha: 0.85,
                                            )),
                                fontSize: 9.5,
                                height: 1.2,
                                fontWeight: on
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Nx.rBtn),
                color: Colors.white.withValues(alpha: 0.04),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 0.8,
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'استخدام ألوان مخصصة',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Nx.ink,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  V3Switch(
                    on: widget.customColors,
                    onTap: widget.onCustomColors == null
                        ? null
                        : () => widget.onCustomColors!(!widget.customColors),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'الخط',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: Nx.ink45,
                fontSize: 11,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final f in _familyFont.keys) ...[
                  Expanded(
                    child: NxPressable(glass: true, borderRadius: BorderRadius.circular(14), 
                      onTap: () => widget.onFamily?.call(f),
                      child: Container(
                        height: 42,
                        alignment: Alignment.center,
                        decoration: glassStrip(BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: widget.family == f
                              ? Nx.cyan.withValues(alpha: 0.14)
                              : Colors.white.withValues(alpha: 0.04),
                          border: Border.all(
                            color: widget.family == f
                                ? Nx.cyan.withValues(alpha: 0.55)
                                : Colors.white.withValues(alpha: 0.10),
                            width: 0.9,
                          ),
                        )),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              _familyLabel[f]!,
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: _familyFont[f],
                                color: widget.family == f ? Nx.cyan : Nx.ink70,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (f != _familyFont.keys.last) const SizedBox(width: 8),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// شيت الأصوات المحيطة: شبكة عمودين، اختيار صوت واحد بس، والنشط واضح.
class NxAmbientSheet extends StatelessWidget {
  final String activeId;
  final List<(String, String, Color)> items; // (id, label, tint)
  final ValueChanged<String>? onPick;
  const NxAmbientSheet({
    super.key,
    this.activeId = 'none',
    this.items = const [
      ('rain', 'مطر', Color(0xFF1B3B5A)),
      ('storm', 'رعد', Color(0xFF243B63)),
      ('sea', 'بحر', Color(0xFF15455C)),
      ('forest', 'غابة', Color(0xFF173B3F)),
      ('birds', 'عصافير', Color(0xFF1D3B4F)),
      ('night', 'ليل', Color(0xFF101C36)),
      ('fire', 'نار', Color(0xFF3A2A2A)),
      ('train', 'قطر', Color(0xFF22303F)),
    ],
    this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return NxGlassSheet(
      title: 'الأصوات المحيطة',
      maxHeightFactor: 0.74,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 0, Nx.gutter, Nx.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'صوت واحد بس في المرة',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: Nx.ink45,
                fontSize: 11,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length + 1,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.35,
              ),
              itemBuilder: (context, i) {
                if (i == 0) {
                  final on = activeId == 'none';
                  return NxPressable(
                    onTap: () => onPick?.call('none'),
                    child: _tile(
                      'بدون صوت',
                      Nx.navyCard,
                      on,
                      Icons.volume_off_rounded,
                    ),
                  );
                }
                final it = items[i - 1];
                final on = activeId == it.$1;
                return NxPressable(
                  onTap: () => onPick?.call(it.$1),
                  child: _tile(it.$2, it.$3, on, Icons.graphic_eq_rounded),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(String label, Color tint, bool on, IconData icon) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(Nx.rBtn),
      border: Border.all(
        color: on ? Nx.cyan : Colors.white.withValues(alpha: 0.10),
        width: on ? 2 : 0.8,
      ),
    ),
    padding: const EdgeInsets.all(3),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Nx.rBtn - 4),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint, tint.withValues(alpha: 0.55)],
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 16, color: on ? Nx.cyan : Colors.white70),
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              if (on)
                const Icon(
                  Icons.check_circle_rounded,
                  size: 14,
                  color: Nx.cyan,
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// يفتح شيت الخط مربوط بإعدادات التطبيق نفسها: الحجم والوزن وعائلة الخط.
/// الاختيار بيتحفظ في AppState (`font_family`)، فالخط المختار بيفضل بعد قفل التطبيق.
/// الافتراضي Amiri، والمستخدم بيختار من التلاتة اللي في التطبيق (Cairo / Amiri / Almarai).
/// شيت واحد بس في نفس الوقت لشاشة الإعدادات. أي شيت جديد بيقفل اللي قبله
/// بدل ما يتكدس فوقه (باج ماركو ١٥ ديسمبر: شيت الخلفية فتح فوق شيت الخط
/// والاتنين فضلوا مفتوحين).
Route<void>? _settingsSheet;

Future<void> nxShowSettingsSheet(BuildContext context, WidgetBuilder builder,
    {double barrierAlpha = 0.62}) async {
  final nav = Navigator.of(context);
  final prev = _settingsSheet;
  if (prev != null && prev.isActive) {
    _settingsSheet = null;
    nav.removeRoute(prev);
  }
  final route = V3SheetRoute<void>(
    context: context,
    builder: builder,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    // الصفحة اللي ورا الشيت بتتغمّق، فالشيت مايبقاش واقف فوق نص مقروء
    // (ماركو ٢١/١٢). الشيت اللي محتوى وراه نص كتير (التفسير) بيطلب تعتيم
    // أغمق بنفسه، والباقي بيفضل على ٠.٦٢ زي ما هو (ماركو ٢٤/١٢).
    barrierLabel: 'إغلاق',
    // الثيم الفاتح: الستارة بيضا، وإلا الصفحة الفاتحة اللي ورا الشيت
    // بتتحوّل لسواد (ماركو ٢٤/١٢).
    modalBarrierColor:
        (V3.onLight ? Colors.white : Colors.black).withValues(alpha: barrierAlpha),
    capturedThemes: InheritedTheme.capture(from: context, to: nav.context),
  );
  _settingsSheet = route;
  await nav.push(route);
  if (identical(_settingsSheet, route)) _settingsSheet = null;
}

Future<void> nxShowFontSheet(BuildContext context, {double baseSize = kNxFontBase}) {
  return nxShowSettingsSheet(
    context,
    (_) => NxFontSheet(
      size: (baseSize * AppState.fontScale.value).clamp(14.0, 30.0),
      weightStep: AppState.fontWeightStep.value,
      family: AppState.fontFamily.value,
      onSize: (v) => AppState.setFontScale(v / baseSize),
      onWeightStep: AppState.setFontWeightStep,
      onFamily: AppState.setFontFamily,
    ),
  );
}
