import 'dart:ui';

import 'package:flutter/material.dart';

import 'tokens.dart';

/// شيت زجاجي موحّد لكل شيتات القراءة (حجم الخط، الخلفية، غيرها).
/// نفس مادة المشغل: بلور حقيقي + حافة فاتحة من فوق + ظل خفيف.
class NxGlassSheet extends StatelessWidget {
  final String title;
  final Widget child;
  final double maxHeightFactor;
  const NxGlassSheet({
    super.key,
    required this.title,
    required this.child,
    this.maxHeightFactor = 0.72,
  });

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        constraints: BoxConstraints(maxHeight: h * maxHeightFactor),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(Nx.rCardBig)),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFF02091A).withValues(alpha: 0.55),
                blurRadius: 30,
                offset: const Offset(0, -6)),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(Nx.rCardBig)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
            child: Material(
              type: MaterialType.transparency,
              child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(Nx.rCardBig)),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.16),
                    const Color(0xFF0A1F42).withValues(alpha: 0.72),
                    const Color(0xFF061733).withValues(alpha: 0.82),
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
                border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.22), width: 0.9)),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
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
                  padding: const EdgeInsets.symmetric(horizontal: Nx.gutter),
                  child: Row(children: [
                    Text(title,
                        style: const TextStyle(
                            fontFamily: 'Cairo', color: Nx.ink, fontSize: 15, fontWeight: FontWeight.w800)),
                  ]),
                ),
                const SizedBox(height: 10),
                Flexible(child: SingleChildScrollView(child: child)),
              ]),
            ),
            ),
          ),
        ),
      ),
    );
  }
}

/// شيت حجم ووزن الخط: سلايدرين بنفس شكل الصورة المرجعية (A صغير شمال، A كبير يمين،
/// والقيمة الحالية مكتوبة فوق السلايدر)، + معاينة مباشرة + اختيار الخط.
class NxFontSheet extends StatefulWidget {
  final double size;
  final double weight;
  final String family;
  final List<String> families;
  final String preview;
  final ValueChanged<double>? onSize;
  final ValueChanged<double>? onWeight;
  final ValueChanged<String>? onFamily;
  const NxFontSheet({
    super.key,
    this.size = 20,
    this.weight = 0.5,
    this.family = 'amiri',
    this.families = const ['cairo', 'amiri', 'almarai'],
    this.preview = 'طُوبَى لِلأَبْرَارِ الَّذِينَ هُمْ فِي وَصَايَاهُ سَالِكُونَ.',
    this.onSize,
    this.onWeight,
    this.onFamily,
  });

  @override
  State<NxFontSheet> createState() => _NxFontSheetState();
}

class _NxFontSheetState extends State<NxFontSheet> {
  late double _size = widget.size;
  late double _weight = widget.weight;
  late String _family = widget.family;

  static const _familyNames = {'cairo': 'Cairo', 'amiri': 'Amiri', 'almarai': 'Almarai'};

  String get _sizeLabel {
    final v = (_size - 14) / 16; // 14..30
    if (v < 0.2) return 'صغير';
    if (v < 0.45) return 'عادي';
    if (v < 0.7) return 'كبير';
    return 'كبير جدًا';
  }

  String get _weightLabel {
    if (_weight < 0.25) return 'خفيف';
    if (_weight < 0.5) return 'عادي';
    if (_weight < 0.75) return 'عريض';
    return 'عريض جدًا';
  }

  @override
  Widget build(BuildContext context) {
    final family = _familyNames[_family] ?? 'Amiri';
    return NxGlassSheet(
      title: 'حجم ووزن الخط',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 0, Nx.gutter, Nx.gutter),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // معاينة مباشرة للنص الكتابي
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Nx.rCard),
              color: Colors.white.withValues(alpha: 0.04),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 0.8),
            ),
            child: Text(widget.preview,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: family,
                  fontSize: _size,
                  height: 1.9,
                  fontWeight: FontWeight.values[(_weight * 6).round().clamp(0, 6) * 1],
                  color: Nx.ink,
                )),
          ),
          const SizedBox(height: 16),
          _section('حجم النص', _sizeLabel, _size, 14, 30, (v) {
            setState(() => _size = v);
            widget.onSize?.call(v);
          }, smallA: 12, bigA: 26),
          const SizedBox(height: 14),
          _section('وزن النص', _weightLabel, _weight, 0, 1, (v) {
            setState(() => _weight = v);
            widget.onWeight?.call(v);
          }, smallA: 17, bigA: 17, weightPreview: true),
          const SizedBox(height: 16),
          const Text('الخط',
              style: TextStyle(fontFamily: 'Cairo', color: Nx.ink45, fontSize: 11, height: 1.0)),
          const SizedBox(height: 8),
          Row(children: [
            for (final f in widget.families) ...[
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _family = f);
                    widget.onFamily?.call(f);
                  },
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: _family == f ? Nx.cyan.withValues(alpha: 0.14) : Colors.white.withValues(alpha: 0.04),
                      border: Border.all(
                          color: _family == f ? Nx.cyan.withValues(alpha: 0.55) : Colors.white.withValues(alpha: 0.10),
                          width: 0.9),
                    ),
                    child: Text(_familyNames[f] ?? f,
                        style: TextStyle(
                            fontFamily: _familyNames[f] ?? f,
                            color: _family == f ? Nx.cyan : Nx.ink70,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
              if (f != widget.families.last) const SizedBox(width: 8),
            ],
          ]),
        ]),
      ),
    );
  }

  Widget _section(String label, String value, double v, double min, double max, ValueChanged<double> onChanged,
      {required double smallA, required double bigA, bool weightPreview = false}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(label, style: const TextStyle(fontFamily: 'Cairo', color: Nx.ink45, fontSize: 11, height: 1.0)),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Nx.rCard),
          color: Colors.white.withValues(alpha: 0.04),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 0.8),
        ),
        child: Column(children: [
          // القيمة الحالية مكتوبة فوق السلايدر
          Text(value, style: const TextStyle(fontFamily: 'Cairo', color: Nx.ink70, fontSize: 11, height: 1.0)),
          const SizedBox(height: 2),
          Row(children: [
            Text('A',
                style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: smallA,
                    fontWeight: weightPreview ? FontWeight.w300 : FontWeight.w600,
                    color: Nx.ink70,
                    height: 1.0)),
            Expanded(
              child: SliderTheme(
                data: SliderThemeData(
                  trackHeight: 3,
                  activeTrackColor: Nx.cyan,
                  inactiveTrackColor: Colors.white.withValues(alpha: 0.14),
                  thumbColor: Colors.white,
                  overlayShape: SliderComponentShape.noOverlay,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                  trackShape: const RoundedRectSliderTrackShape(),
                ),
                child: Slider(value: v, min: min, max: max, onChanged: onChanged),
              ),
            ),
            Text('A',
                style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: bigA,
                    fontWeight: weightPreview ? FontWeight.w900 : FontWeight.w800,
                    color: Nx.ink,
                    height: 1.0)),
          ]),
        ]),
      ),
    ]);
  }
}
