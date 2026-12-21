import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../audio.dart';
import '../sheets.dart' show nxShowSettingsSheet;
import 'v3.dart';
import '../../soft_grad.dart';

/// أدوات القارئ بالشكل الجديد: الحجم، الأصوات المحيطة، والخلفيات/الفيديوهات.
/// كلهم شيتات بنفس ستايل شيت الخط (أسود، إطار رفيع، عناصر كلود).

Widget _shell(BuildContext context,
    {required String title,
    required String sub,
    required List<Widget> children}) {
  return Directionality(
    textDirection: TextDirection.rtl,
    child: Material(
      type: MaterialType.transparency,
      child: Container(
        // تحت الشيت لازم ياخد ارتفاع شريط النظام الحقيقي، وإلا آخر
        // صف بيتقص تحت شريط التنقل (ماركو ٢٠/١٢، شاشة الخلفيات).
        margin: EdgeInsets.fromLTRB(
            12, 12, 12, 12 + MediaQuery.viewPaddingOf(context).bottom),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: const Color(0xFF07080A),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.86),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(3)),
              ),
              const SizedBox(height: 10),
              Row(children: [
                V3PillHead(title: title, sub: sub),
                const Spacer(),
                V3Pressable(
                  onTap: () => Navigator.maybePop(context),
                  builder: (pressed) => V3GlassBox(
                    width: 30,
                    height: V3.h(30),
                    alignment: Alignment.center,
                    decoration: V3Claude.shell(radius: 15, pressed: pressed),
                    child:
                        Icon(Icons.close_rounded, size: 17, color: V3.ink),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              ...children,
            ]),
          ),
        ),
      ),
    ),
  );
}

/// خيار 8D / ثابت — نفس شكل بلوكات الأصوات: مسطح، والمختار لبني.
Widget _ambientModeChip(String label, bool on, VoidCallback onTap) => V3Pressable(
      radius: 14,
      onTap: onTap,
      builder: (pressed) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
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
        child: Text(label,
            style: V3.ui(12, on ? FontWeight.w700 : FontWeight.w600,
                on ? V3.cyan : V3.ink)),
      ),
    );

Widget _label(String t) => Align(
      alignment: Alignment.centerRight,
      child: Text(t, style: V3.ui(11.5, FontWeight.w500, V3.ink3)),
    );

// ── الحجم ────────────────────────────────────────────────────────────────
const List<double> kV3SizeSteps = [0.85, 1.0, 1.15, 1.3, 1.5];
const List<double> _sizeSteps = kV3SizeSteps;

int _sizeIndex() {
  final cur = AppState.fontScale.value;
  var i = 1;
  var diff = 999.0;
  for (var k = 0; k < _sizeSteps.length; k++) {
    final d = (_sizeSteps[k] - cur).abs();
    if (d < diff) {
      diff = d;
      i = k;
    }
  }
  return i;
}

void _bumpSize(int dir) {
  final next = (_sizeIndex() + dir).clamp(0, _sizeSteps.length - 1);
  AppState.setFontScale(_sizeSteps[next]);
}

Future<void> showV3SizeSheet(BuildContext context) => nxShowSettingsSheet(
    context,
    (ctx) => AnimatedBuilder(
          animation: Listenable.merge(
              [AppState.fontScale, AppState.fontFamily, AppState.tashkeel]),
          builder: (context, _) {
            final fs = AppState.fontScale.value;
            return _shell(context, title: 'حجم الخط', sub: 'بيتطبّق على النص فورًا', children: [
              V3GlassBox(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(10), V3.h(18), V3.h(14)),
                decoration: V3Claude.row(radius: 16),
                child: Text(
                  'فِي الْبَدْءِ كَانَ الْكَلِمَةُ',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: AppState.verseFontFamily,
                    fontSize: 19 * fs,
                    fontWeight: AppState.verseWeight,
                    height: 1.7,
                    color: V3.ink,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(children: [
                V3Pressable(
                  onTap: () => _bumpSize(-1),
                  builder: (pressed) => V3GlassBox(
                    width: 52,
                    height: V3.h(44),
                    alignment: Alignment.center,
                    decoration: V3Claude.shell(radius: 22, pressed: pressed),
                    child: Icon(Icons.remove_rounded, size: 20, color: V3.ink),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: V3GlassBox(
                    height: V3.h(44),
                    alignment: Alignment.center,
                    decoration: V3Claude.row(radius: 22),
                    child: Text(ltr('${(fs * 100).round()}%'),
                        style: V3.ui(14, FontWeight.w700, V3.cyan)),
                  ),
                ),
                const SizedBox(width: 10),
                V3Pressable(
                  onTap: () => _bumpSize(1),
                  builder: (pressed) => V3GlassBox(
                    width: 52,
                    height: V3.h(44),
                    alignment: Alignment.center,
                    decoration: V3Claude.shell(radius: 22, pressed: pressed),
                    child: Icon(Icons.add_rounded, size: 20, color: V3.ink),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                for (var i = 0; i < _sizeSteps.length; i++) ...[
                  Expanded(
                    child: V3Pressable(
                      onTap: () => AppState.setFontScale(_sizeSteps[i]),
                      builder: (pressed) => V3GlassBox(
                        height: V3.h(34),
                        alignment: Alignment.center,
                        decoration: V3Claude.shell(
                            radius: 17,
                            on: i == _sizeIndex(),
                            pressed: pressed),
                        child: Text(ltr('${(_sizeSteps[i] * 100).round()}%'),
                            style: V3.ui(
                                11,
                                i == _sizeIndex()
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                i == _sizeIndex() ? V3.cyan : V3.ink)),
                      ),
                    ),
                  ),
                  if (i != _sizeSteps.length - 1) const SizedBox(width: 6),
                ],
              ]),
            ]);
          },
        ));

// ── الأصوات المحيطة ──────────────────────────────────────────────────────
/// أيقونة لكل صوت محيط — كل صوت له أيقونة مختلفة، بنفس العائلة والوزن.
/// تلاتة منهم مرسومين فيكتور (عصفور، نهر، بحيرة) عشان يتفرّقوا من أول نظرة
/// ومجموعة Material مفيش فيها بديل واضح ليهم.
IconData ambientIcon(String id) => switch (id) {
      'none' => Icons.volume_off_rounded,
      'rain' => Icons.water_drop_rounded,
      'rain_after' => Icons.grass_rounded,
      'storm' => Icons.thunderstorm_rounded,
      'thunder' => Icons.bolt_rounded,
      'wind' => Icons.air_rounded,
      'stream' => Icons.waves_rounded,
      'lake' => Icons.water_rounded,
      'birds' => Icons.flutter_dash,
      'forest' => Icons.forest_rounded,
      'crickets' => Icons.bug_report_rounded,
      'night' => Icons.nightlight_round,
      'fire' => Icons.local_fire_department_rounded,
      'sea' => Icons.tsunami_rounded,
      'train' => Icons.train_rounded,
      _ => Icons.graphic_eq_rounded,
    };

/// أيقونة الصوت جاهزة للعرض: أيقونة Material، أو فيكتور مرسوم للنهر/البحيرة/العصفور.
Widget ambientGlyph(String id, {required double size, required Color color}) =>
    switch (id) {
      // العصفور مرسوم أنحف من أيقونات Material، فبنتوسّع شوية عشان وزنه
      // البصري يساوي الباقي.
      'birds' => CustomPaint(
          size: Size(size * 1.18, size * 1.18),
          painter: _BirdGlyph(color)),
      'stream' => CustomPaint(
          size: Size(size, size), painter: _RiverGlyph(color)),
      'lake' => CustomPaint(
          size: Size(size, size), painter: _LakeGlyph(color)),
      _ => Icon(ambientIcon(id), size: size, color: color),
    };

/// عصفور: جسم + راس + منقار + ديل، مملّي زي باقي الأيقونات.
class _BirdGlyph extends CustomPainter {
  final Color color;
  const _BirdGlyph(this.color);
  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 24.0;
    canvas.scale(k);
    final p = Paint()..color = color;
    // الجسم
    canvas.drawOval(Rect.fromCenter(center: const Offset(11, 13.6), width: 12.5, height: 8.6), p);
    // الراس
    canvas.drawCircle(const Offset(17.4, 9.6), 3.5, p);
    // المنقار
    final beak = Path()
      ..moveTo(20.4, 8.6)
      ..lineTo(23.4, 10.0)
      ..lineTo(20.4, 11.2)
      ..close();
    canvas.drawPath(beak, p);
    // الديل
    final tail = Path()
      ..moveTo(5.6, 11.4)
      ..lineTo(0.8, 9.6)
      ..lineTo(2.4, 14.6)
      ..lineTo(6.4, 15.0)
      ..close();
    canvas.drawPath(tail, p);
  }

  @override
  bool shouldRepaint(covariant _BirdGlyph old) => old.color != color;
}

/// نهر: شريط ماية جاري بيتلوى من فوق لتحت.
class _RiverGlyph extends CustomPainter {
  final Color color;
  const _RiverGlyph(this.color);
  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 24.0;
    canvas.scale(k);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(15.5, 3.2)
      ..quadraticBezierTo(5.5, 8.2, 13.0, 12.0)
      ..quadraticBezierTo(20.5, 15.8, 8.8, 20.8);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _RiverGlyph old) => old.color != color;
}

/// بحيرة: بركة ماية ساكنة — شكل بيضاوي مقفول مع رِبل صغير جواه.
class _LakeGlyph extends CustomPainter {
  final Color color;
  const _LakeGlyph(this.color);
  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 24.0;
    canvas.scale(k);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(
        Rect.fromCenter(center: const Offset(12, 12.5), width: 20.5, height: 13.5),
        stroke);
    final ripple = Path()
      ..moveTo(7.4, 13.4)
      ..quadraticBezierTo(9.7, 11.0, 12.0, 13.4)
      ..quadraticBezierTo(14.3, 15.8, 16.6, 13.4);
    canvas.drawPath(ripple, stroke);
  }

  @override
  bool shouldRepaint(covariant _LakeGlyph old) => old.color != color;
}

Future<void> showV3AmbientSheet(BuildContext context, {int columns = 3}) =>
    nxShowSettingsSheet(
    context,
    (ctx) => AnimatedBuilder(
          animation:
              Listenable.merge([
                AppState.ambientId,
                AppState.ambientVolume,
                AppState.ambient8d
              ]),
          builder: (context, _) {
            final active = AppState.ambientId.value;
            final items = AppState.ambients;
            return _shell(context, title: 'الأصوات المحيطة', sub: 'صوت واحد بس في المرة', children: [
              // شبكة بلوكات: كل بلوك بنفس العرض والارتفاع، ٣ في الصف، ومسافات
              // متساوية أفقياً ورأسياً — عشان الصفوف تطلع مستوية.
              LayoutBuilder(builder: (context, c) {
                const gap = 8.0;
                final w = (c.maxWidth - gap * (columns - 1)) / columns;
                // شبكة ٣ في الصف بشكل Quranify: خلية مربعة تقريباً، أيقونة
                // كبيرة في النص والاسم تحتها. المقاسات نسبة من عرض الخلية
                // عشان تفضل مظبوطة على أي عرض شاشة.
                final h = w * 0.92;
                final iconSize = (w * 0.34).clamp(9.0, 34.0);
                final labelSize = (w * 0.155).clamp(6.5, 14.0);
                Widget block({
                  required String id,
                  required String label,
                  required bool on,
                  required VoidCallback onTap,
                }) =>
                    SizedBox(
                      width: w,
                      height: h,
                      child: V3Pressable(
                        radius: 16,
                        onTap: onTap,
                        // كل صوت بلوك واضح بسطح مسطح وحافة، والمختار لبني
                        // (ماركو ٢١/١٢: الأيقونات كانت سايحة على الخلفية).
                        builder: (pressed) => V3GlassBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: on
                                ? V3.cyan.withValues(alpha: pressed ? 0.26 : 0.16)
                                : Colors.white
                                    .withValues(alpha: pressed ? 0.12 : 0.07),
                            border: Border.all(
                              color: on
                                  ? V3.cyan.withValues(alpha: 0.9)
                                  : Colors.white.withValues(alpha: 0.10),
                              width: on ? 1.4 : 1,
                            ),
                          ),
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ambientGlyph(id,
                                    size: iconSize,
                                    color: on ? V3.cyan : V3.ink2),
                                SizedBox(height: h * 0.09),
                                Flexible(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: w * 0.06),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(label,
                                          maxLines: 2,
                                          softWrap: true,
                                          textAlign: TextAlign.center,
                                          style: V3.ui(
                                              labelSize,
                                              on
                                                  ? FontWeight.w700
                                                  : FontWeight.w600,
                                              on ? V3.cyan : V3.ink,
                                              h: 1.15)),
                                    ),
                                  ),
                                ),
                              ]),
                        ),
                      ),
                    );
                return Wrap(spacing: gap, runSpacing: gap, children: [
                  block(
                    id: 'none',
                    label: 'بدون صوت',
                    on: active == 'none',
                    onTap: () {
                      AppState.setAmbient('none');
                      AmbientEngine.instance.stop();
                    },
                  ),
                  for (final a in items)
                    block(
                      id: a.id,
                      label: a.label,
                      on: active == a.id,
                      onTap: () {
                        AppState.setAmbient(a.id);
                        AmbientEngine.instance.play(a.id);
                      },
                    ),
                ]);
              }),
              const SizedBox(height: 14),
              // 8D ولا ثابت: نفس الصوت، الفرق إن الرِبل بيلف حوالين الودن.
              Row(children: [
                _ambientModeChip('8D', AppState.ambient8d.value, () {
                  AppState.set8d(true);
                  AmbientEngine.instance.setEightD(true);
                }),
                const SizedBox(width: 8),
                _ambientModeChip('ثابت', !AppState.ambient8d.value, () {
                  AppState.set8d(false);
                  AmbientEngine.instance.setEightD(false);
                }),
              ]),
              const SizedBox(height: 16),
              _label('مستوى الصوت'),
              const SizedBox(height: 6),
              // سلايدر بيتسحب بالإيد، والنسبة بتتغيّر وتظهر معاه وهو بيسحب.
              Row(children: [
                Expanded(
                  child: SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 4,
                      activeTrackColor: V3.cyan,
                      inactiveTrackColor: Colors.white.withValues(alpha: 0.12),
                      thumbColor: V3.cyan,
                      overlayColor: V3.cyan.withValues(alpha: 0.12),
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 8),
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 16),
                    ),
                    // glass-exempt: مدخل نطاق (Slider) مش زر؛ وظيفته ما اتغيّرتش.
                    child: Slider(
                      value: AppState.ambientVolume.value.clamp(0.0, 1.0),
                      min: 0,
                      max: 1,
                      divisions: 20,
                      label:
                          '${(AppState.ambientVolume.value * 100).round()}%',
                      onChanged: (v) {
                        AppState.setVolume(v);
                        AmbientEngine.instance.setVolume(v);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                V3GlassBox(
                  width: V3.h(58),
                  height: V3.h(34),
                  alignment: Alignment.center,
                  decoration: V3Claude.row(radius: 17),
                  child: Text(
                      '${(AppState.ambientVolume.value * 100).round()}%',
                      style: V3.ui(12.5, FontWeight.w700, V3.cyan)),
                ),
              ]),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                    items.isEmpty
                        ? 'مفيش أصوات محيطة محمّلة في النسخة دي'
                        : '${items.length} صوت متاح',
                    style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
              ),
            ]);
          },
        ));

// ── الخلفيات والفيديوهات ─────────────────────────────────────────────────
Future<void> showV3BackgroundSheet(BuildContext context) => nxShowSettingsSheet(
    context,
    (ctx) => ValueListenableBuilder<String>(
          valueListenable: AppState.bgId,
          builder: (context, bgId, _) {
            final items = AppState.backgrounds;
            // تلات أنواع منفصلة: ألوان سادة، فيديوهات، صور — مش شبكة واحدة
            // مخلوطة (ماركو ٢٠/١٢: «انت زفت كلو في حتة واحدة»).
            final solids = [
              for (final b in items)
                if (b.video == null && b.asset == null) b
            ];
            final videos = [
              for (final b in items)
                if (b.video != null) b
            ];
            final pics = [
              for (final b in items)
                if (b.video == null && b.asset != null) b
            ];
            return _shell(context, title: 'الخلفية', sub: 'صورة أو فيديو ورا النص', children: [
              // تابات: قسم واحد ظاهر بس (ماركو ٢١/١٢).
              _BgTabs(solids: solids, pics: pics, videos: videos, sel: bgId),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Text('${items.length} خلفية متاحة',
                    style: V3.ui(14, FontWeight.w500, V3.ink3)),
              ),
              const SizedBox(height: 14),
              // تغميق الخلفية (كان في الشاشة القديمة واتشال): ٤ مستويات + لون
              // التغميق. مقفول على الخلفيات الفاتحة زي القديم بالحرف.
              ValueListenableBuilder<int>(
                valueListenable: AppState.bgDim,
                builder: (context, dim, _) => ValueListenableBuilder<int>(
                  valueListenable: AppState.bgTint,
                  builder: (context, tint, _) {
                    final light = AppState.bgById(bgId).light;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text('تغميق الخلفية',
                              style: V3.ui(16, FontWeight.w700, V3.ink2)),
                        ),
                        if (light) ...[
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                                'الخلفية دي فاتحة والنص عليها غامق، فالتعميق مش متاح',
                                textAlign: TextAlign.right,
                                style: V3.ui(13, FontWeight.w500, V3.ink3)),
                          ),
                        ],
                        const SizedBox(height: 8),
                        _dimSeg(const [
                          (0, 'بدون'),
                          (1, 'خفيف'),
                          (2, 'متوسط'),
                          (3, 'قوي'),
                        ], dim, !light, AppState.setBgDim),
                        const SizedBox(height: 8),
                        _dimSeg(const [
                          (0, 'أسود'),
                          (1, 'كحلي'),
                        ], tint, !light && dim > 0, AppState.setBgTint),
                      ],
                    );
                  },
                ),
              ),
            ]);
          },
        ));

// ── تابات شيت الخلفية ────────────────────────────────────────────────────
/// تابات شيت الخلفية: ألوان / صور / فيديو — المستخدم يختار واحد فيظهر قسمه
/// هو بس بدل ما كل الأقسام تتحط تحت بعض (ماركو ٢١/١٢).
class _BgTabs extends StatefulWidget {
  const _BgTabs(
      {required this.solids,
      required this.pics,
      required this.videos,
      required this.sel});
  final List<BgTheme> solids;
  final List<BgTheme> pics;
  final List<BgTheme> videos;
  final String sel;

  /// الألوان السادة من غير التدرجات.
  List<BgTheme> get plain => [
        for (final b in solids)
          if (b.color2 == null && !b.soft) b
      ];

  /// التدرجات اللونية (لها لون تاني أو «النعّم»).
  List<BgTheme> get grads => [
        for (final b in solids)
          if (b.color2 != null || b.soft) b
      ];
  @override
  State<_BgTabs> createState() => _BgTabsState();
}

class _BgTabsState extends State<_BgTabs> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final labels = <(String, int)>[
      ('ألوان', widget.solids.length),
      ('صور', widget.pics.length),
      ('فيديو', widget.videos.length),
    ];
    final i = _i < 0 || _i > 2 ? 0 : _i;
    final list = i == 0
        ? widget.solids
        : i == 1
            ? widget.pics
            : widget.videos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          for (var k = 0; k < labels.length; k++) ...[
            if (k > 0) const SizedBox(width: 8),
            Expanded(
              child: _bgTab(labels[k].$1, labels[k].$2, k == i,
                  () => setState(() => _i = k)),
            ),
          ],
        ]),
        const SizedBox(height: 12),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text('مفيش عناصر في القسم ده',
                  style: V3.ui(13.5, FontWeight.w500, V3.ink3)),
            ),
          )
        else if (i == 0) ...[
          _bgGrid(widget.plain, widget.sel),
          // التدرجات اللونية خيار مستقل جوه نفس التاب (ماركو ٢١/١٢).
          if (widget.grads.isNotEmpty) ...[
            _bgSceneHead('تدرج لوني'),
            _bgGrid(widget.grads, widget.sel),
          ],
        ]
        else if (i == 2)
          // تاب الفيديو: شبكة واحدة متصلة، ٤ في السطر، مربعات ١:١، من غير
          // عناوين مجموعات (ماركو ٢١/١٢: «٤ في الصف وكلهم تحت بعض»).
          _bgGridFill(_bgVideosFlat(widget.videos), widget.sel, perRow: 4)
        else
          ..._bgSceneBlocks(list, widget.sel),
      ],
    );
  }
}

/// تاب واحد: سطح مسطح بلون خفيف، والمختار لبني — نفس أسلوب باقي الأزرار.
Widget _bgTab(String label, int n, bool on, VoidCallback onTap) => V3Pressable(
      radius: 14,
      onTap: onTap,
      builder: (pressed) => Container(
        height: V3.h(46),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on
              ? V3.cyan.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: pressed ? 0.12 : 0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: on ? V3.cyan : Colors.white.withValues(alpha: 0.14)),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(label,
              style: V3.ui(14.5, FontWeight.w700, on ? V3.cyan : V3.ink2)),
          const SizedBox(width: 5),
          Text('$n',
              style: V3.ui(11.5, FontWeight.w600, on ? V3.cyan : V3.ink3)),
        ]),
      ),
    );

// ── تقسيم الخلفيات ───────────────────────────────────────────────────────
/// ترتيب المشاهد جوه قسم الفيديوهات وقسم الصور: النار لوحدها، المطر والرعد
/// مع بعض، الغابات، البحر… زي التقسيم اللي كان موجود قبل ما يتلخبط.
const List<List<String>> _bgSceneOrder = [
  // الفيديو — ٨ مجموعات (تقسيمة ماركو ٢١/١٢).
  ['storm-rain', 'المطر والعواصف'],
  ['fire-warm', 'النار والدفء'],
  ['sea-lake', 'البحر والبحيرات'],
  ['forest-nature', 'الغابات وأصوات الطبيعة'],
  ['sky-space', 'السماء والفضاء'],
  ['night-stars', 'الليل والنجوم'],
  ['glow-light', 'الوهج والخلفيات الضوئية'],
  ['travel', 'الحركة والسفر'],
  // الصور — ٣ مجموعات.
  ['scene-nature', 'الطبيعة والمناظر'],
  ['scene-night', 'الليل والإضاءة'],
  ['scene-church', 'أجواء كنسية'],
];

/// ترتيب اللقطات جوه كل مجموعة بالأسماء الظاهرة — زي ما ماركو رتّبها بالنص.
const List<String> _bgLabelOrder = [
  // أسماء فيديوهات الخلفية — اختيار شات جي بي تي (ماركو ٢١/١٢)، من غير أرقام.
  'مطر ناعم', 'أثر المطر', 'مطر عاصف', 'مطر غزير', 'رعد بعيد', 'برق بعيد',
  'مطر الليل',
  'نار متقدة', 'حطب مشتعل',
  'أمواج البحر', 'بحيرة ساكنة', 'تموجات البحيرة',
  'غابة هادئة', 'أعماق الغابة', 'زقزقة العصافير', 'صراصير الليل', 'همس الليل',
  'غيوم عابرة', 'الأرض من الفضاء',
  'سماء مرصعة بالنجوم', 'سكون الليل', 'ليل ساكن',
  'وهج أزرق', 'ضوء أزرق',
  'قطار عابر', 'رحلة القطار',
  // أسماء الصور (زي ما هي).
  'مطر', 'بحر', 'جبال', 'غابة', 'جبال في الضباب',
  'ليل ونور دافي', 'سماء ليل',
  'داخل الكنيسة',
];

int _bgRank(BgTheme b) {
  final i = _bgLabelOrder.indexOf(b.label);
  return i < 0 ? _bgLabelOrder.length : i;
}

/// عنوان مشهد جوّه القسم (النار / المطر والرعد…).
Widget _bgSceneHead(String title) => Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(title, style: V3.ui(15.5, FontWeight.w700, V3.ink2)),
      ),
    );

/// كل الفيديوهات في قايمة واحدة: نفس ترتيب المجموعات القديم (مجموعة
/// بمجموعة، وجوه كل مجموعة بالترتيب اللي ماركو رتّبه)، بس من غير أي
/// فواصل أو عناوين (ماركو ٢١/١٢).
List<BgTheme> _bgVideosFlat(List<BgTheme> list) {
  final groupIndex = {
    for (var i = 0; i < _bgSceneOrder.length; i++) _bgSceneOrder[i][0]: i
  };
  final out = [...list];
  out.sort((a, b) {
    final ga = groupIndex[a.group.isEmpty ? '' : a.group] ?? 999;
    final gb = groupIndex[b.group.isEmpty ? '' : b.group] ?? 999;
    if (ga != gb) return ga.compareTo(gb);
    final ra = _bgRank(a);
    final rb = _bgRank(b);
    if (ra != rb) return ra.compareTo(rb);
    return a.label.compareTo(b.label);
  });
  return out;
}

/// شبكة مربّعة: ٣ في السطر بمقاس واحد لكل الخانات (١:١)، والصف الناقص
/// بيتحاذى لبداية السطر بدل ما يتوسّط ويسيب فراغ في النص (ماركو ٢١/١٢).
Widget _bgGridFill(List<BgTheme> list, String sel, {int perRow = 3}) {
  const gap = 6.0;
  if (list.isEmpty) return const SizedBox.shrink();
  final rows = <Widget>[];
  for (var i = 0; i < list.length; i += perRow) {
    final end = i + perRow > list.length ? list.length : i + perRow;
    final row = list.sublist(i, end);
    final cells = <Widget>[
      for (var k = 0; k < row.length; k++) ...[
        if (k > 0) const SizedBox(width: gap),
        Expanded(
          child: AspectRatio(
            aspectRatio: 1,
            child: _bgTile(row[k], row[k].id == sel),
          ),
        ),
      ],
      for (var k = row.length; k < perRow; k++) ...[
        const SizedBox(width: gap),
        const Expanded(child: SizedBox.shrink()),
      ],
    ];
    rows.add(Row(children: cells));
    rows.add(const SizedBox(height: gap));
  }
  return Column(mainAxisSize: MainAxisSize.min, children: rows);
}

/// شبكة ٤ في السطر لمجموعة خلفيات. [ratio] نسبة الخانة (عرض/طول):
/// الألوان مربعة تقريبًا، والفيديوهات والصور بالعرض (ماركو ٢١/١٢).
Widget _bgGrid(List<BgTheme> list, String sel, {double ratio = 0.78}) =>
    GridView.builder(
      shrinkWrap: true,
      // من غير حافة زيادة: كل مشهد بيبدأ فورًا بعد اللي قبله.
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      // ٤ في السطر ومسافات أقل، عشان الشيت يقصر (ماركو ٢١/١٢).
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: ratio,
      ),
      itemBuilder: (context, i) => _bgTile(list[i], list[i].id == sel),
    );

/// المشاهد الموجودة فعلاً في [list]، كل مشهد بعنوانه وشبكته.
List<Widget> _bgSceneBlocks(List<BgTheme> list, String sel,
    {bool fill = false}) {
  final known = {for (final g in _bgSceneOrder) g[0]};
  List<BgTheme> pick(String key) => [
        for (final b in list)
          if ((b.group.isEmpty ? '' : b.group) == key) b
      ]..sort((a, b) => _bgRank(a).compareTo(_bgRank(b)));
  final rest = [
    for (final b in list)
      if (!known.contains(b.group.isEmpty ? '' : b.group)) b
  ];
  return [
    for (final g in _bgSceneOrder)
      if (pick(g[0]).isNotEmpty) ...[
        _bgSceneHead(g[1]),
        if (fill)
          _bgGridFill(pick(g[0]), sel)
        else
          _bgGrid(pick(g[0]), sel, ratio: 1.35),
      ],
    if (rest.isNotEmpty) ...[
      _bgSceneHead('أخرى'),
      if (fill)
        _bgGridFill(rest, sel)
      else
        _bgGrid(rest, sel, ratio: 1.35),
    ],
  ];
}

/// مربّع خلفية في الشبكة: الصورة/الفيديو نفسه من غير أي زجاج أو لمعة فوقه
/// (ماركو ٢٠/١٢: «الشين بيتغطى فمش شايف الخلفية»)، والاسم تحته بحجم مقروء.
Widget _bgTile(BgTheme b, bool on) {
  final thumb = b.preview ?? b.asset;
  return V3Pressable(
    radius: 14,
    onTap: () => AppState.setBg(b.id),
    builder: (pressed) => Transform.scale(
      scale: pressed ? 0.96 : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: on ? V3.cyan : V3.ink.withValues(alpha: 0.16),
                    width: on ? 2 : 1),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Stack(fit: StackFit.expand, children: [
                  if (thumb != null)
                    Image.asset(thumb,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            ColoredBox(color: b.color ?? V3.ground))
                  else if (b.soft)
                    const SoftGradBackground()
                  else if (b.color2 != null)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [b.color ?? V3.ground, b.color2!],
                        ),
                      ),
                    )
                  else
                    ColoredBox(color: b.color ?? V3.ground),
                  if (b.video != null)
                    const Center(
                      child: Icon(Icons.play_circle_outline_rounded,
                          size: 24, color: Colors.white),
                    ),
                  if (on)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Icon(Icons.check_circle_rounded,
                          size: 17, color: V3.cyan),
                    ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            b.label.replaceAll(' (فيديو)', ''),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            // الاسم أصغر: ٤ في السطر (ماركو ٢١/١٢).
            style: V3.ui(10.5, on ? FontWeight.w700 : FontWeight.w500,
                on ? V3.cyan : V3.ink2),
          ),
        ],
      ),
    ),
  );
}

/// صف اختيار مستوى/لون التغميق: شريط زجاجي واحد مقسوم خانات متساوية،
/// والنص بيتصغّر لو الخانة ضيقة بدل ما يتقص (ماركو ٢٠/١٢: الأسماء صغيرة
/// ومقصّصة). الخانة المختارة بتاخد خلفية سماوية خفيفة.
Widget _dimSeg(
  List<(int, String)> opts,
  int sel,
  bool enabled,
  ValueChanged<int> onTap,
) =>
    V3GlassBox(
      height: V3.h(56),
      padding: const EdgeInsets.all(4),
      decoration: V3Claude.row(radius: 18),
      child: Row(
        children: [
          for (final e in opts)
            Expanded(
              child: V3Pressable(
                radius: 14,
                onTap: enabled ? () => onTap(e.$1) : null,
                builder: (pressed) => Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: sel == e.$1
                        ? V3.cyan.withValues(alpha: 0.18)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(e.$2,
                        maxLines: 1,
                        style: V3.ui(
                            16, sel == e.$1 ? FontWeight.w700 : FontWeight.w500,
                            !enabled
                                ? Colors.white24
                                : (sel == e.$1 ? V3.cyan : V3.ink2))),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
