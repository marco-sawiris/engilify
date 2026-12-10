import 'package:flutter/material.dart';

import '../app_state.dart';
import 'tokens.dart';
import 'widgets.dart';

/// شاشة الإعداد الأولي — تصميم جديد على بند 3 في المواصفة.
///
/// الإعداد بقى تلات خطوات واضحة بمؤشر فوق (الخلفية ← الصوت المحيط ← الجاهزية)،
/// كل خطوة فيها اختيارات على شكل كروت، والاختيار الحالي معلّم بإطار سماوي
/// وعلامة صح، وفي الآخر ملخص بيوريك اللي اخترته قبل ما تبدأ. زرار المتابعة
/// ثابت تحت وبيتغيّر مع الخطوة (التالي / ابدأ القراءة الآن)، وفيه رجوع صغير.
///
/// كل الوظائف زي ما هي: اختيار الخلفية بيحفظها في [AppState] وبيختار الصوت
/// المحيط الافتراضي بتاعها لو مفيش صوت مختار، اختيار الصوت بيشغّله/بيوقفه،
/// والزرار الأخير بيروح للقراءة. النصوص والأسماء جاية من البيانات نفسها.
class NxSetupScreen extends StatefulWidget {
  const NxSetupScreen({
    super.key,
    this.trackTitle,
    this.readerName,
    this.bookName,
    this.chapter,
    required this.backgrounds,
    required this.ambients,
    required this.bgId,
    required this.ambientId,
    this.initialStep = 0,
    this.onBack,
    this.onBg,
    this.onAmbient,
    this.onStart,
  });

  /// عنوان التسجيل (نفس عنوان الشريط القديم).
  final String? trackTitle;

  /// القارئ اللي التسجيل بصوته.
  final String? readerName;

  /// السفر والإصحاح اللي هيقرأهم، لو التسجيل له نص.
  final String? bookName;
  final int? chapter;

  final List<BgTheme> backgrounds;
  final List<Ambient> ambients;
  final String bgId;
  final String ambientId;
  final int initialStep;

  final VoidCallback? onBack;
  final ValueChanged<String>? onBg;
  final ValueChanged<String>? onAmbient;
  final VoidCallback? onStart;

  @override
  State<NxSetupScreen> createState() => _NxSetupScreenState();
}

class _NxSetupScreenState extends State<NxSetupScreen> {
  static const _steps = ['الخلفية', 'الصوت', 'الجاهزية'];

  late int _step;
  late String _bg;
  late String _ambient;

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep.clamp(0, 2);
    _bg = widget.bgId;
    _ambient = widget.ambientId;
  }

  BgTheme get _bgTheme {
    for (final b in widget.backgrounds) {
      if (b.id == _bg) return b;
    }
    return widget.backgrounds.isEmpty
        ? const BgTheme(
            id: 'c-navy',
            label: 'كحلي سادة',
            color: Color(0xFF071B3B),
            credit: '',
          )
        : widget.backgrounds.first;
  }

  String get _ambientLabel {
    if (_ambient == 'none') return 'بدون صوت';
    for (final a in widget.ambients) {
      if (a.id == _ambient) return a.label;
    }
    return 'بدون صوت';
  }

  @override
  Widget build(BuildContext context) {
    final bg = _bgTheme;
    return Scaffold(
      backgroundColor: Nx.navy,
      body: NxBackdrop(
        bg: bg,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Nx.navy.withValues(alpha: 0.72),
                        Nx.navyDeep.withValues(alpha: 0.58),
                        Nx.navyDeep.withValues(alpha: 0.86),
                      ],
                      stops: const [0.0, 0.42, 1.0],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  children: [
                    _header(),
                    _stepBar(),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOutCubic,
                        // كل خطوة بتاخد المساحة كلها وبتقف من فوق (مش في النص).
                        layoutBuilder: (current, previous) => Stack(
                          children: [
                            for (final c in previous) Positioned.fill(child: c),
                            if (current != null)
                              Positioned.fill(child: current),
                          ],
                        ),
                        child: SingleChildScrollView(
                          key: ValueKey(_step),
                          padding: const EdgeInsets.fromLTRB(
                            Nx.gutter,
                            6,
                            Nx.gutter,
                            16,
                          ),
                          child: switch (_step) {
                            0 => _bgStep(),
                            1 => _ambientStep(),
                            _ => _readyStep(),
                          },
                        ),
                      ),
                    ),
                    _bottom(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------- الهيدر

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(Nx.gutter, 4, Nx.gutter, 2),
    child: SizedBox(
      height: 48,
      child: Row(
        children: [
          NxIconButton(icon: Icons.arrow_forward_rounded, onTap: widget.onBack),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'إعداد القراءة',
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    color: Nx.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                if (widget.trackTitle != null)
                  Text(
                    widget.trackTitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      color: Nx.ink45,
                      fontSize: 10.5,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  /// مؤشر الخطوات: التلاتة ظاهرين، الحالية سماوية والمكتملة عليها صح.
  Widget _stepBar() => Padding(
    padding: const EdgeInsets.fromLTRB(Nx.gutter, 4, Nx.gutter, 8),
    child: Row(
      children: [
        for (var i = 0; i < _steps.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                color: i == _step
                    ? Nx.cyan.withValues(alpha: 0.16)
                    : Colors.white.withValues(alpha: 0.06),
                border: Border.all(
                  color: i == _step
                      ? Nx.cyan.withValues(alpha: 0.50)
                      : Colors.white.withValues(alpha: 0.12),
                  width: 0.9,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (i < _step)
                    const Icon(Icons.check_rounded, size: 13, color: Nx.cyan)
                  else
                    Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: i == _step ? Nx.cyan : Nx.ink45,
                      ),
                    ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      _steps[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: i == _step ? Nx.cyan : Nx.ink45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );

  // ------------------------------------------------------- الخطوة الأولى

  Widget _bgStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'اختر الخلفية',
        style: TextStyle(
          fontFamily: 'Cairo',
          color: Nx.ink,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 10),
      LayoutBuilder(
        builder: (context, c) {
          final w = (c.maxWidth - 10) / 2;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [for (final b in widget.backgrounds) _bgCard(b, w)],
          );
        },
      ),
    ],
  );

  Widget _bgCard(BgTheme b, double w) {
    final on = b.id == _bg;
    return SizedBox(
      width: w,
      height: 96,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          setState(() => _bg = b.id);
          widget.onBg?.call(b.id);
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: on
                  ? Nx.cyan.withValues(alpha: 0.85)
                  : Colors.white.withValues(alpha: 0.12),
              width: on ? 1.6 : 0.9,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (b.asset != null)
                  Image.asset(b.asset!, fit: BoxFit.cover)
                else
                  ColoredBox(color: b.color ?? Nx.navy),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00030711), Color(0xD9030711)],
                      stops: [0.35, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 7,
                  child: Text(
                    b.label.replaceAll(' (فيديو)', ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      color: Nx.ink,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (on)
                  Positioned(
                    top: 7,
                    right: 7,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Nx.cyan,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: Color(0xFF06111F),
                      ),
                    ),
                  ),
                if (b.video != null)
                  Positioned(
                    top: 7,
                    left: 7,
                    child: Icon(
                      Icons.play_circle_outline_rounded,
                      size: 16,
                      color: Nx.cyan.withValues(alpha: 0.9),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------- الخطوة التانية

  Widget _ambientStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'اختر الصوت المحيط',
        style: TextStyle(
          fontFamily: 'Cairo',
          color: Nx.ink,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 10),
      LayoutBuilder(
        builder: (context, c) {
          final w = (c.maxWidth - 10) / 2;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _ambientCard('none', 'بدون صوت', Icons.volume_off_rounded, w),
              for (final a in widget.ambients)
                _ambientCard(a.id, a.label, _ambientIcon(a.id), w),
            ],
          );
        },
      ),
    ],
  );

  Widget _ambientCard(String id, String label, IconData icon, double w) {
    final on = id == _ambient;
    return SizedBox(
      width: w,
      height: 62,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          setState(() => _ambient = id);
          widget.onAmbient?.call(id);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: on
                ? Nx.cyan.withValues(alpha: 0.13)
                : Colors.white.withValues(alpha: 0.06),
            border: Border.all(
              color: on
                  ? Nx.cyan.withValues(alpha: 0.75)
                  : Colors.white.withValues(alpha: 0.12),
              width: on ? 1.4 : 0.9,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 17, color: on ? Nx.cyan : Nx.ink70),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    color: on ? Nx.cyan : Nx.ink,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: on ? Nx.cyan : Colors.white.withValues(alpha: 0.30),
                    width: on ? 4.5 : 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _ambientIcon(String id) => switch (id) {
    'birds' => Icons.flutter_dash_rounded,
    'crickets' => Icons.bug_report_rounded,
    'fire' => Icons.local_fire_department_rounded,
    'forest' => Icons.park_rounded,
    'lake' => Icons.water_rounded,
    'night' => Icons.bedtime_rounded,
    'rain' => Icons.water_drop_rounded,
    'rain_after' => Icons.grain_rounded,
    'sea' => Icons.waves_rounded,
    'storm' => Icons.thunderstorm_rounded,
    'stream' => Icons.waterfall_chart_rounded,
    _ => Icons.graphic_eq_rounded,
  };

  // ------------------------------------------------------- الخطوة التالتة

  Widget _readyStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'كل حاجة جاهزة',
        style: TextStyle(
          fontFamily: 'Cairo',
          color: Nx.ink,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 10),
      // معاينة الخلفية المختارة زي ما هي في الشاشة القديمة.
      ClipRRect(
        borderRadius: BorderRadius.circular(Nx.rCard),
        child: SizedBox(
          height: 150,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_bgTheme.asset != null)
                Image.asset(_bgTheme.asset!, fit: BoxFit.cover)
              else
                ColoredBox(color: _bgTheme.color ?? Nx.navy),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x18030B1C), Color(0xE8071B3B)],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xCC071B3B),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Nx.cyan.withValues(alpha: 0.55)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: Nx.cyan,
                        size: 14,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'الخلفية المختارة',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Cairo',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 14,
                left: 14,
                bottom: 12,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _bgTheme.label.replaceAll(' (فيديو)', ''),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _bgTheme.video != null
                                ? 'خلفية مرئية متحركة'
                                : 'خلفية القراءة الحالية',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_bgTheme.video != null)
                      const Icon(
                        Icons.play_circle_outline_rounded,
                        color: Nx.cyan,
                        size: 28,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 10),
      NxGlassCard(
        radius: Nx.rCard,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          children: [
            _summary(
              Icons.wallpaper_rounded,
              'الخلفية',
              _bgTheme.label.replaceAll(' (فيديو)', ''),
            ),
            _summary(Icons.graphic_eq_rounded, 'الصوت المحيط', _ambientLabel),
            if (widget.readerName != null)
              _summary(
                Icons.record_voice_over_rounded,
                'القارئ',
                widget.readerName!,
                last: widget.bookName == null,
              ),
            if (widget.bookName != null)
              _summary(
                Icons.menu_book_rounded,
                'هيقرأ',
                '${widget.bookName} ${widget.chapter ?? 1}',
                last: true,
              ),
          ],
        ),
      ),
      if (widget.bookName != null) ...[
        const SizedBox(height: 10),
        NxGlassCard(
          radius: Nx.rCard,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.text_fields_rounded, size: 17, color: Nx.cyan),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${widget.bookName} ${widget.chapter} — النص كامل مع تظليل الكلمات أثناء القراءة.',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    color: Nx.ink70,
                    fontSize: 11.5,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );

  Widget _summary(
    IconData icon,
    String label,
    String value, {
    bool last = false,
  }) => Container(
    padding: const EdgeInsets.symmetric(vertical: 11),
    decoration: last
        ? null
        : const BoxDecoration(
            border: Border(bottom: BorderSide(color: Nx.hair, width: 0.7)),
          ),
    child: Row(
      children: [
        Icon(icon, size: 16, color: Nx.cyan),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Cairo',
            color: Nx.ink45,
            fontSize: 11,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontFamily: 'Cairo',
              color: Nx.ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );

  // --------------------------------------------------------------- الأسفل

  Widget _bottom() {
    final last = _step == 2;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Nx.gutter, 6, Nx.gutter, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: NxPrimaryButton(
              label: last ? 'ابدأ القراءة الآن' : 'التالي',
              icon: last
                  ? Icons.play_arrow_rounded
                  : Icons.chevron_right_rounded,
              onTap: last
                  ? widget.onStart
                  : () => setState(() => _step = (_step + 1).clamp(0, 2)),
            ),
          ),
          if (_step > 0)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: TextButton(
                onPressed: () =>
                    setState(() => _step = (_step - 1).clamp(0, 2)),
                child: const Text(
                  'السابق',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    color: Nx.ink45,
                    fontSize: 11.5,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
