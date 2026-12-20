import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../audio.dart';
import '../sheets.dart' show nxShowSettingsSheet;
import 'v3.dart';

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
        margin: const EdgeInsets.fromLTRB(12, 12, 12, 12),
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

Future<void> showV3AmbientSheet(BuildContext context, {int columns = 5}) =>
    nxShowSettingsSheet(
    context,
    (ctx) => AnimatedBuilder(
          animation:
              Listenable.merge([AppState.ambientId, AppState.ambientVolume]),
          builder: (context, _) {
            final active = AppState.ambientId.value;
            final items = AppState.ambients;
            return _shell(context, title: 'الأصوات المحيطة', sub: 'صوت واحد بس في المرة', children: [
              // شبكة بلوكات: كل بلوك بنفس العرض والارتفاع، ٣ في الصف، ومسافات
              // متساوية أفقياً ورأسياً — عشان الصفوف تطلع مستوية.
              LayoutBuilder(builder: (context, c) {
                const gap = 8.0;
                final w = (c.maxWidth - gap * (columns - 1)) / columns;
                // الخلية بتصغّر مع عدد الأعمدة: الأيقونة والخط والارتفاع
                // كلهم نسبة من عرض الخلية، عشان ٤ أو ٥ في الصف يطلعوا مظبوطين.
                final h = w * 0.72;
                final iconSize = (w * 0.30).clamp(9.0, 18.0);
                final labelSize = (w * 0.16).clamp(6.5, 10.5);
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
                        builder: (pressed) => V3GlassBox(
                          decoration: V3Claude.shell(
                              radius: 16, on: on, pressed: pressed),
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
/// شريحة اختيار مستوى/لون التغميق.
Widget _dimChip(String label, bool on, bool enabled, VoidCallback onTap) =>
    V3Pressable(
      radius: 15,
      onTap: enabled ? onTap : null,
      builder: (pressed) => V3GlassBox(
        height: V3.h(34),
        alignment: Alignment.center,
        decoration: V3Claude.shell(radius: 15, on: on, pressed: pressed),
        child: Text(label,
            maxLines: 1,
            style: V3.ui(11, on ? FontWeight.w700 : FontWeight.w500,
                !enabled ? Colors.white24 : (on ? V3.cyan : V3.ink2))),
      ),
    );

Future<void> showV3BackgroundSheet(BuildContext context) => nxShowSettingsSheet(
    context,
    (ctx) => ValueListenableBuilder<String>(
          valueListenable: AppState.bgId,
          builder: (context, bgId, _) {
            final items = AppState.backgrounds;
            return _shell(context, title: 'الخلفية', sub: 'صورة أو فيديو ورا النص', children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.82,
                ),
                itemBuilder: (context, i) {
                  final b = items[i];
                  final on = b.id == bgId;
                  final thumb = b.preview ?? b.asset;
                  return V3Pressable(
                    onTap: () => AppState.setBg(b.id),
                    radius: 16,
                    builder: (pressed) => V3GlassBox(
                      decoration: V3Claude.shell(
                          radius: 16, on: on, pressed: pressed),
                      child: Column(children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(15)),
                            child: Stack(fit: StackFit.expand, children: [
                              if (thumb != null)
                                Image.asset(thumb,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => ColoredBox(
                                        color: b.color ?? V3.ground))
                              else
                                ColoredBox(color: b.color ?? V3.ground),
                              if (b.video != null)
                                const Center(
                                  child: Icon(Icons.play_circle_outline_rounded,
                                      size: 22, color: Colors.white70),
                                ),
                              if (on)
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: Icon(Icons.check_circle_rounded,
                                      size: 15, color: V3.cyan),
                                ),
                            ]),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 5),
                          child: Text(
                            b.label.replaceAll(' (فيديو)', ''),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: V3.ui(9.5,
                                on ? FontWeight.w700 : FontWeight.w500,
                                on ? V3.cyan : V3.ink2),
                          ),
                        ),
                      ]),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Text('${items.length} خلفية متاحة',
                    style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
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
                              style: V3.ui(11.5, FontWeight.w500, V3.ink3)),
                        ),
                        if (light) ...[
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                                'الخلفية دي فاتحة والنص عليها غامق، فالتعميق مش متاح',
                                textAlign: TextAlign.right,
                                style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(children: [
                          for (final e in const [
                            (0, 'بدون'),
                            (1, 'خفيف'),
                            (2, 'متوسط'),
                            (3, 'قوي'),
                          ]) ...[
                            if (e.$1 > 0) const SizedBox(width: 8),
                            Expanded(
                              child: _dimChip(e.$2, dim == e.$1, !light,
                                  () => AppState.setBgDim(e.$1)),
                            ),
                          ],
                        ]),
                        const SizedBox(height: 8),
                        Row(children: [
                          Expanded(
                            child: _dimChip('أسود', tint == 0,
                                !light && dim > 0, () => AppState.setBgTint(0)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _dimChip('كحلي', tint == 1,
                                !light && dim > 0, () => AppState.setBgTint(1)),
                          ),
                        ]),
                      ],
                    );
                  },
                ),
              ),
            ]);
          },
        ));
