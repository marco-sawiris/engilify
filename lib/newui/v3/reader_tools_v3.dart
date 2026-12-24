import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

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
    required List<Widget> children,
    Color? titleColor,
    Color? subColor}) {
  return Directionality(
    textDirection: TextDirection.rtl,
    child: Material(
      type: MaterialType.transparency,
      child: Container(
        // تحت الشيت لازم ياخد ارتفاع شريط النظام الحقيقي، وإلا آخر
        // صف بيتقص تحت شريط التنقل (ماركو ٢٠/١٢، شاشة الخلفيات).
        margin: EdgeInsets.fromLTRB(
            12, 12, 12, 12 + MediaQuery.viewPaddingOf(context).bottom),
        // زجاج شفاف زي شيت الخط بالظبط: بلور حقيقي على اللي ورا الشيت
        // (ماركو ٢٢/١٢: «ترجع شفافة زي الأول»).
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: const Color(0xFF07080A).withValues(alpha: 0.42),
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
                V3PillHead(
                    title: title,
                    sub: sub,
                    titleColor: titleColor,
                    subColor: subColor),
                const Spacer(),
                V3Pressable(
                  glass: false,
                  onTap: () => Navigator.maybePop(context),
                  builder: (pressed) => V3GlassBox(
                    width: 30,
                    height: V3.h(30),
                    alignment: Alignment.center,
                    decoration: V3Claude.shell(radius: 8, pressed: pressed),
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
        ),
      ),
    ),
  );
}

/// اختيار صوت من الشبكة: يدوس على صوت يشتغل، وصوت تاني يشتغل معاه (٢ كتير).
/// الدوسة التانية على نفس الصوت بتشيله.
void _pickAmbient(String id, {bool mix = true}) {
  final e = AmbientEngine.instance;
  final first = AppState.ambientId.value;
  final second = AppState.ambientSecond.value;
  // «دمج صوتين» مقفول: الصوت الجديد بياخد مكان اللي شغال، مفيش صوت تاني.
  if (!mix) {
    if (id == first) {
      AppState.setAmbient('none');
      e.stop();
      return;
    }
    AppState.setAmbient(id);
    e.play(id);
    if (second != 'none') {
      AppState.setAmbientSecond('none');
      e.stopSecond();
    }
    return;
  }
  if (id == first) {
    if (second != 'none') {
      // اللي كان تاني بياخد مكان الأول.
      AppState.setAmbient(second);
      AppState.setAmbientSecond('none');
      e.play(second);
      e.stopSecond();
    } else {
      AppState.setAmbient('none');
      e.stop();
    }
    return;
  }
  if (id == second) {
    AppState.setAmbientSecond('none');
    e.stopSecond();
    return;
  }
  if (first == 'none') {
    AppState.setAmbient(id);
    e.play(id);
    return;
  }
  // فيه صوت شغال: الجديد يبقى التاني (ولو فيه تاني بالفعل، بياخد مكانه).
  AppState.setAmbientSecond(id);
  e.playSecond(id);
}

/// سطر مستوى: اسم الصوت + سلايدر + النسبة.
Widget _levelRow(String title, double value, ValueChanged<double> onChanged) =>
    Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 12),
      _label(title),
      const SizedBox(height: 6),
      Row(children: [
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 4,
              activeTrackColor: V3.cyan,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.12),
              thumbColor: V3.cyan,
              overlayColor: V3.cyan.withValues(alpha: 0.12),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              value: value.clamp(0.0, 1.0),
              min: 0,
              max: 1,
              divisions: 20,
              label: '${(value * 100).round()}%',
              onChanged: onChanged,
            ),
          ),
        ),
        const SizedBox(width: 6),
        V3GlassBox(
          width: V3.h(58),
          height: V3.h(34),
          alignment: Alignment.center,
          decoration: V3Claude.row(radius: 17),
          child: Text('${(value * 100).round()}%',
              style: V3.ui(12.5, FontWeight.w700, V3.cyan)),
        ),
      ]),
    ]);

/// خيار 8D / ثابت — نفس شكل بلوكات الأصوات: مسطح، والمختار لبني.
Widget _ambientModeChip(String label, bool on, VoidCallback onTap) => V3Pressable(
  glass: false,
      radius: 8,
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

// ── طريقة العرض ──────────────────────────────────────────────────────────
/// طريقة العرض (نص كامل / تركيز / فقرة) بقت من بار أدوات القارئ نفسه بدل ما
/// المستخدم يمشي للإعدادات (ماركو ٢٤/١٢: «كنت عايزها أقرب في شاشة الكتاب
/// المقدس»). نفس سطور الإعدادات بالظبط: الاسم والمختار سماوي بعلامة صح.
Future<void> showV3DisplaySheet(BuildContext context) => nxShowSettingsSheet(
    context,
    (ctx) => AnimatedBuilder(
          animation: AppState.displayMode,
          builder: (context, _) {
            final m = AppState.displayMode.value;
            Widget opt(String label, IconData icon, int v,
                    {bool last = false}) =>
                V3Pressable(
                  glass: false,
                  radius: 0,
                  onTap: () {
                    Navigator.maybePop(ctx);
                    AppState.setDisplayMode(v);
                  },
                  builder: (pressed) => V3ListRow(
                    showDivider: !last,
                    pressed: pressed,
                    padding: EdgeInsets.symmetric(
                        horizontal: V3.h(4), vertical: V3.h(14)),
                    child: Row(children: [
                      Icon(icon, size: 19, color: V3.cyan),
                      const SizedBox(width: 10),
                      // النص أبيض في كل الحالات (المختار بالوزن الأثقل
                      // بس)، والأيقونة هي السماوي (ماركو ٢٤/١٢).
                      Text(label,
                          style: V3.ui(
                              14,
                              m == v ? FontWeight.w700 : FontWeight.w500,
                              V3.ink)),
                      if (m == v) ...[
                        const SizedBox(width: 7),
                        const Icon(Icons.check_rounded,
                            size: 17, color: V3.cyan),
                      ],
                      const Spacer(),
                    ]),
                  ),
                );
            // الوضع المختار آخر واحد في اللستة (ماركو ٢٤/١٢ — نفس قاعدة
            // ٢٣/١٢ في قايمة الكتب): الباقي بترتيبهم الطبيعي، والمختار
            // بينزل تحت خالص عشان إيده تبقى على اللي هو شغال بيه.
            const all = <(String, IconData, int)>[
              ('نص كامل', Icons.subject_rounded, 0),
              ('وضع التركيز', Icons.filter_center_focus_rounded, 1),
              ('فقرة', Icons.notes_rounded, 2),
            ];
            final order = <(String, IconData, int)>[
              ...all.where((e) => e.$3 != m),
              ...all.where((e) => e.$3 == m),
            ];
            return _shell(context,
                title: 'طريقة العرض',
                sub: 'بتتغيّر وانت في القارئ',
                // النص كله أبيض في الشيت ده، والأيقونات بس سماوي
                // (ماركو ٢٤/١٢).
                titleColor: V3.ink,
                subColor: V3.ink,
                children: [
                  for (var i = 0; i < order.length; i++)
                    opt(order[i].$1, order[i].$2, order[i].$3,
                        last: i == order.length - 1),
                ]);
          }));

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
              // لون النص فوق خالص، قبل الحجم نفسه (ماركو ٢٢/١٢).
              const V3InkRow(),
              const SizedBox(height: 12),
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
                  glass: false,
                  onTap: () => _bumpSize(-1),
                  builder: (pressed) => V3GlassBox(
                    width: 62,
                    height: V3.h(58),
                    alignment: Alignment.center,
                    decoration: V3Claude.shell(radius: 8, pressed: pressed),
                    child: Icon(Icons.remove_rounded, size: 28, color: V3.ink),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: V3GlassBox(
                    height: V3.h(58),
                    alignment: Alignment.center,
                    decoration: V3Claude.row(radius: 29),
                    child: Text(ltr('${(fs * 100).round()}%'),
                        style: V3.ui(20, FontWeight.w700, V3.cyan)),
                  ),
                ),
                const SizedBox(width: 12),
                V3Pressable(
                  glass: false,
                  onTap: () => _bumpSize(1),
                  builder: (pressed) => V3GlassBox(
                    width: 62,
                    height: V3.h(58),
                    alignment: Alignment.center,
                    decoration: V3Claude.shell(radius: 8, pressed: pressed),
                    child: Icon(Icons.add_rounded, size: 28, color: V3.ink),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              Row(children: [
                for (var i = 0; i < _sizeSteps.length; i++) ...[
                  Expanded(
                    child: V3Pressable(
                      glass: false,
                      onTap: () => AppState.setFontScale(_sizeSteps[i]),
                      builder: (pressed) => V3GlassBox(
                        height: V3.h(50),
                        alignment: Alignment.center,
                        decoration: V3Claude.shell(
                            radius: 8,
                            on: i == _sizeIndex(),
                            pressed: pressed),
                        child: Text(ltr('${(_sizeSteps[i] * 100).round()}%'),
                            style: V3.ui(
                                15,
                                i == _sizeIndex()
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                i == _sizeIndex() ? V3.cyan : V3.ink)),
                      ),
                    ),
                  ),
                  if (i != _sizeSteps.length - 1) const SizedBox(width: 8),
                ],
              ]),
              // مسافة مريحة تحت آخر صف بدل ما يبقى لازق في آخر الشيت.
              const SizedBox(height: 14),
            ]);
          },
        ));

// ── الأصوات المحيطة ──────────────────────────────────────────────────────
/// أيقونة لكل صوت محيط — كل صوت له أيقونة مختلفة، بنفس العائلة والوزن.
/// تلاتة منهم مرسومين فيكتور (عصفور، نهر، بحيرة) عشان يتفرّقوا من أول نظرة
/// ومجموعة Material مفيش فيها بديل واضح ليهم.
/// أيقونات الأصوات: مملّية ومطابقة لأيقونات Quranify (ماركو ٢٢/١٢).
/// Material Icons في الأساس، وثلاثة من Font Awesome Free Solid حيث مفيش
/// مقابل في Material: سحابة بمطر، حمامة، نجمة.
/// الأيقونات الرسمية اللي ماركو بعتها في icon.pdf (٢٢/١٢): PNG شفاف،
/// أبيض + لبني زي الملف بالظبط. اللي مالوش أيقونة في الملف بيرجع للأيقونة
/// القديمة (مطر وريح مثلًا).
const kAmbientArtwork = {
  'none', 'rain', 'candle', 'shuriya', 'thunder', 'lake', 'sea',
  'forest', 'fire', 'train', 'wind', 'storm2', 'birds', 'whale', 'owl', 'night',
};

Widget ambientGlyph(String id, {required double size, required Color color}) {
  if (kAmbientArtwork.contains(id)) {
    return Image.asset('assets/ambient/icons/$id.png',
        width: size, height: size, fit: BoxFit.contain, filterQuality: FilterQuality.high);
  }
  final fa = switch (id) {
    'rain' => FontAwesomeIcons.cloudRain,
    'birds' => FontAwesomeIcons.dove,
    'night' => FontAwesomeIcons.solidStar,
    'whale' => FontAwesomeIcons.fish,
    _ => null,
  };
  if (fa != null) return FaIcon(fa, size: size, color: color);
  return Icon(ambientIcon(id), size: size, color: color);
}

IconData ambientIcon(String id) => switch (id) {
      'none' => Icons.do_not_disturb_on,
      'rain_after' => Icons.grass,
      'rain2' => Icons.grain,
      'storm' => Icons.storm,
      'storm2' => Icons.tornado,
      'thunder' => Icons.thunderstorm,
      'wind' => Icons.air,
      'stream' => Icons.water_drop,
      'lake' => Icons.opacity,
      'forest' => Icons.forest,
      'crickets' => Icons.bedtime,
      'fire' => Icons.local_fire_department,
      'sea' => Icons.waves,
      'waves2' => Icons.tsunami,
      'train' => Icons.train,
      // بومة الليل: عين واسعة — أقرب شكل متاح في Material لوش البومة.
      'owl' => Icons.visibility_rounded,
      _ => Icons.graphic_eq,
    };

Future<void> showV3AmbientSheet(BuildContext context, {int columns = 4}) {
  // «دمج صوتين» مفتوح/مقفول — خيار ظاهر فوق الشبكة (ماركو ٢٢/١٢).
  final mixOn =
      ValueNotifier<bool>(AppState.ambientSecond.value != 'none');
  return nxShowSettingsSheet(
    context,
    (ctx) => AnimatedBuilder(
          animation:
              Listenable.merge([
                AppState.ambientId,
                AppState.ambientSecond,
                AppState.ambientVolume,
                AppState.ambientVolume2,
                AppState.ambient8d,
                mixOn,
              ]),
          builder: (context, _) {
            final active = AppState.ambientId.value;
            final second = AppState.ambientSecond.value;
            // ترتيب الشبكة من manifest الأصوات نفسه: كل نوع جنب بعضه.
            // صراصير الليل مش معروضة (ماركو ٢٢/١٢: «شيله وخليه في الريبو
            // فقط») — الملف والـmanifest لسه موجودين، بس البلوك مش بيظهر.
            const hiddenAmbients = {'crickets'};
            final items = AppState.ambients
                .where((a) => !hiddenAmbients.contains(a.id))
                .toList();
            // مستوى لكل صوت شغال — صوت واحد أو صوتين مع بعض.
            final levels = <(String, double, ValueChanged<double>)>[
              if (active != 'none')
                (
                  'مستوى ${AppState.ambientById(active)?.label ?? ''}',
                  AppState.ambientVolume.value,
                  (double v) {
                    AppState.setVolume(v);
                    AmbientEngine.instance.setVolume(v);
                  }
                ),
              if (second != 'none')
                (
                  'مستوى ${AppState.ambientById(second)?.label ?? ''}',
                  AppState.ambientVolume2.value,
                  (double v) {
                    AppState.setVolume2(v);
                    AmbientEngine.instance.setVolume2(v);
                  }
                ),
            ];
            return _shell(context, title: 'الأصوات المحيطة', sub: 'اختار صوت أو صوتين مع بعض', children: [
              // الخيارين ظاهرين فوق الشبكة على طول، مش مخفيين تحت
              // (ماركو ٢٢/١٢: «فين أبشن 8D وعادي ودمج صوتين؟»).
              Row(children: [
                Expanded(child: _label('طريقة الصوت')),
                _ambientModeChip('8D', AppState.ambient8d.value, () {
                  AppState.set8d(true);
                  AmbientEngine.instance.setEightD(true);
                }),
                const SizedBox(width: 6),
                _ambientModeChip('ثابت', !AppState.ambient8d.value, () {
                  AppState.set8d(false);
                  AmbientEngine.instance.setEightD(false);
                }),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: _label('دمج صوتين')),
                // سويتش تشغيل/إيقاف حقيقي (ماركو ٢٢/١٢) — مش زرار بنص.
                Switch(
                  value: mixOn.value,
                  activeThumbColor: V3.cyan,
                  activeTrackColor: V3.cyan.withValues(alpha: 0.35),
                  inactiveThumbColor: V3.ink3,
                  inactiveTrackColor: Colors.white.withValues(alpha: 0.12),
                  onChanged: (v) {
                    mixOn.value = v;
                    if (!v) {
                      AppState.setAmbientSecond('none');
                      AmbientEngine.instance.stopSecond();
                    }
                  },
                ),
              ]),
              const SizedBox(height: 12),
              // شبكة بلوكات: كل بلوك بنفس العرض والارتفاع، ٤ في الصف (ماركو
              // ٢٢/١٢)، ومسافات
              // متساوية أفقياً ورأسياً — عشان الصفوف تطلع مستوية.
              LayoutBuilder(builder: (context, c) {
                const gap = 8.0;
                final w = (c.maxWidth - gap * (columns - 1)) / columns;
                // شبكة ٣ في الصف بشكل Quranify: خلية مربعة تقريباً، أيقونة
                // كبيرة في النص والاسم تحتها. المقاسات نسبة من عرض الخلية
                // عشان تفضل مظبوطة على أي عرض شاشة.
                final h = w * 0.92;
                final iconSize = (w * 0.36).clamp(10.0, 36.0);
                final labelSize = (w * 0.145).clamp(6.5, 13.0);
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
                        glass: false,
                        radius: 8,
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
                    on: active == 'none' && second == 'none',
                    onTap: () {
                      AppState.setAmbient('none');
                      AppState.setAmbientSecond('none');
                      AmbientEngine.instance.stop();
                    },
                  ),
                  for (final a in items)
                    block(
                      id: a.id,
                      label: a.label,
                      on: active == a.id || second == a.id,
                      onTap: () => _pickAmbient(a.id, mix: mixOn.value),
                    ),
                ]);
              }),
              if (levels.isEmpty)
                _levelRow('مستوى الصوت', AppState.ambientVolume.value, (v) {
                  AppState.setVolume(v);
                  AmbientEngine.instance.setVolume(v);
                })
              else
                for (final lv in levels) _levelRow(lv.$1, lv.$2, lv.$3),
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
}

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
          // شبكة موزاييك واحدة: مربعات ملزوقة في بعض من غير فراغات ولا
          // عناوين مجموعات بتقطّع الصفوف (ماركو ٢٢/١٢: «مربع جنب بعض»).
          _bgGridFill(list, widget.sel, perRow: 4, gap: 2),
      ],
    );
  }
}

/// تاب واحد: سطح مسطح بلون خفيف، والمختار لبني — نفس أسلوب باقي الأزرار.
Widget _bgTab(String label, int n, bool on, VoidCallback onTap) => V3Pressable(
  glass: false,
      radius: 8,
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
Widget _bgGridFill(List<BgTheme> list, String sel,
    {int perRow = 3, double gap = 6}) {
  if (list.isEmpty) return const SizedBox.shrink();
  final rows = <Widget>[];
  for (var i = 0; i < list.length; i += perRow) {
    final end = i + perRow > list.length ? list.length : i + perRow;
    final row = list.sublist(i, end);
    final cells = <Widget>[
      for (var k = 0; k < row.length; k++) ...[
        if (k > 0) SizedBox(width: gap),
        Expanded(
          child: AspectRatio(
            aspectRatio: 1,
            child: _bgTile(row[k], row[k].id == sel),
          ),
        ),
      ],
      for (var k = row.length; k < perRow; k++) ...[
        SizedBox(width: gap),
        const Expanded(child: SizedBox.shrink()),
      ],
    ];
    rows.add(Row(children: cells));
    rows.add(SizedBox(height: gap));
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
        // مربعات متساوية في شبكة منتظمة ٤ في السطر (ماركو ٢٢/١٢:
        // «الصور خليهم مربع وشبكة») — مش خانات بعرض مختلف لكل مجموعة.
        _bgGridFill(pick(g[0]), sel, perRow: 4),
      ],
    if (rest.isNotEmpty) ...[
      _bgSceneHead('أخرى'),
      _bgGridFill(rest, sel, perRow: 4),
    ],
  ];
}

/// مربّع خلفية في الشبكة: الصورة/الفيديو نفسه من غير أي زجاج أو لمعة فوقه
/// (ماركو ٢٠/١٢: «الشين بيتغطى فمش شايف الخلفية»)، والاسم تحته بحجم مقروء.
Widget _bgTile(BgTheme b, bool on) {
  final thumb = b.preview ?? b.asset;
  return V3Pressable(
    glass: false,
    radius: 8,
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
                glass: false,
                radius: 8,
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
