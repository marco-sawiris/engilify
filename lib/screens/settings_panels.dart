import 'package:flutter/material.dart';

import '../app_state.dart';
import '../audio.dart';
import '../glass.dart';
import '../widgets.dart';

/// شيتات الإعدادات المشتركة: الثيمات، الخط، الفيديو والخلفية، الصوت.
/// كل واحدة بتقرا وتكتب على AppState الحقيقي، ومفيش قيمة مخترعة.

String ambientLabelOf(String id) {
  if (id == 'none') return 'بدون صوت';
  for (final a in AppState.ambients) {
    if (a.id == id) return a.label;
  }
  return 'بدون صوت';
}

String fontLabelOf(String id) => switch (id) {
  'cairo' => 'القاهرة',
  'amiri' => 'أميري',
  'almarai' => 'المراعي',
  'alexandria' => 'ألكسندريا',
  'readex' => 'ريديكس',
  _ => 'أميري',
};

Future<void> showThemeSheet(
  BuildContext context, {
  required VoidCallback onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    // مفيش سُتْر أسود: الخلفية الحقيقية (فيديو/صورة) لازم تبان حوالين الشيت.
    barrierColor: Colors.transparent,
    elevation: 0,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) {
        final light = AppState.bgById(AppState.bgId.value).light;
        Widget tile(String label, bool wantLight, IconData icon) {
          final on = light == wantLight;
          return Expanded(
            child: PressScale(
              onTap: () {
                final target = AppState.backgrounds.firstWhere(
                  (b) => b.light == wantLight,
                  orElse: () => AppState.backgrounds.first,
                );
                AppState.setBg(target.id);
                setSheet(() {});
                onChanged();
              },
              child: Container(
                height: 74,
                decoration: BoxDecoration(
                  color: on
                      ? cyan.withValues(alpha: 0.18)
                      : Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: on ? cyan : Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon,
                        size: 20,
                        color: on ? cyan : Colors.white.withValues(alpha: 0.6)),
                    const SizedBox(height: 6),
                    Text(label,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: on ? cyan : Colors.white70,
                        )),
                  ],
                ),
              ),
            ),
          );
        }

        return GlassSheetPanel(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SheetTitle('الثيمات'),
                const SizedBox(height: 12),
                Row(children: [
                  tile('فاتح', true, Icons.light_mode_rounded),
                  const SizedBox(width: 10),
                  tile('غامق', false, Icons.dark_mode_rounded),
                ]),
              ],
            ),
          ),
        );
      },
    ),
  );
}

Future<void> showFontSheet(
  BuildContext context, {
  required VoidCallback onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    // مفيش سُتْر أسود: الخلفية الحقيقية (فيديو/صورة) لازم تبان حوالين الشيت.
    barrierColor: Colors.transparent,
    elevation: 0,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) {
        final font = AppState.scriptureFont;
        final step = AppState.fontWeightStep.value;
        final scale = AppState.fontScale.value;
        return GlassSheetPanel(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SheetTitle('الخط'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final f in AppState.scriptureFonts)
                      PressScale(
                        onTap: () {
                          AppState.setFontFamily(f.id);
                          AppState.setFontWeightStep(0);
                          setSheet(() {});
                          onChanged();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 8),
                          decoration: BoxDecoration(
                            color: f.id == font.id
                                ? cyan.withValues(alpha: 0.20)
                                : Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: f.id == font.id
                                  ? cyan
                                  : Colors.white.withValues(alpha: 0.12),
                            ),
                          ),
                          child: Text(fontLabelOf(f.id),
                              style: TextStyle(
                                fontFamily: f.family,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: f.id == font.id ? cyan : Colors.white,
                              )),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(children: [
                  const Text('الوزن',
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          color: Colors.white54)),
                  const Spacer(),
                  Text(AppState.gradeLabel(step),
                      style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < font.gradeCount; i++)
                      PressScale(
                        onTap: () {
                          AppState.setFontWeightStep(i);
                          setSheet(() {});
                          onChanged();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: i == step
                                ? cyan.withValues(alpha: 0.20)
                                : Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                                color: i == step
                                    ? cyan
                                    : Colors.white.withValues(alpha: 0.12)),
                          ),
                          child: Text(AppState.gradeLabel(i),
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11.5,
                                color: i == step ? cyan : Colors.white70,
                              )),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(children: [
                  const Text('الحجم',
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          color: Colors.white54)),
                  const Spacer(),
                  Text('${(scale * 100).round()}٪',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ]),
                SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: cyan,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: cyan,
                    overlayColor: cyan.withValues(alpha: 0.16),
                    trackHeight: 3,
                    tickMarkShape: SliderTickMarkShape.noTickMark,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 7),
                  ),
                  child: Slider(
                    value: scale.clamp(0.8, 1.6),
                    min: 0.8,
                    max: 1.6,
                    divisions: 16,
                    onChanged: (v) {
                      AppState.setFontScale(v);
                      setSheet(() {});
                      onChanged();
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'سَبِّحُوا الرَّبَّ يَا كُلَّ الأُمَمِ. جَمِّدُوهُ يَا كُلَّ الشُّعُوبِ.',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: AppState.verseFontFamily,
                      fontWeight: AppState.verseWeight,
                      fontSize: 15 * scale,
                      height: 1.9,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

Future<void> showBgSheet(
  BuildContext context, {
  required VoidCallback onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    // مفيش سُتْر أسود: الخلفية الحقيقية (فيديو/صورة) لازم تبان حوالين الشيت.
    barrierColor: Colors.transparent,
    elevation: 0,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => GlassSheetPanel(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SheetTitle('الفيديو والخلفية'),
              const SizedBox(height: 12),
              SizedBox(
                height: 142,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: AppState.backgrounds.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final b = AppState.backgrounds[i];
                    final on = b.id == AppState.bgId.value;
                    return GestureDetector(
                      onTap: () {
                        AppState.setBg(b.id);
                        if (b.ambient != 'none' &&
                            AppState.ambientId.value == 'none') {
                          AppState.setAmbient(b.ambient);
                          AmbientEngine.instance.play(b.ambient);
                        }
                        setSheet(() {});
                        onChanged();
                      },
                      child: Column(
                        children: [
                          GlassImageFrame(
                            width: 84,
                            height: 110,
                            radius: 16,
                            selected: on,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                image: b.asset != null
                                    ? DecorationImage(
                                        image: AssetImage(b.asset!),
                                        fit: BoxFit.cover)
                                    : null,
                                color: b.color,
                              ),
                              child: on
                                  ? const Center(
                                      child: Icon(Icons.check_circle_rounded,
                                          color: cyan, size: 22),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: 78,
                            child: Text(
                              b.label.replaceAll(' (فيديو)', ''),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontFamily: 'Cairo', fontSize: 10),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> showSoundSheet(
  BuildContext context, {
  required VoidCallback onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    // مفيش سُتْر أسود: الخلفية الحقيقية (فيديو/صورة) لازم تبان حوالين الشيت.
    barrierColor: Colors.transparent,
    elevation: 0,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => GlassSheetPanel(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SheetTitle('الصوت'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _soundChip('none', 'بدون صوت', setSheet, onChanged),
                  for (final a in AppState.ambients)
                    _soundChip(a.id, a.label, setSheet, onChanged),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _soundChip(
    String id, String label, StateSetter setSheet, VoidCallback onChanged) {
  final on = AppState.ambientId.value == id;
  return PressScale(
    onTap: () {
      AppState.setAmbient(id);
      if (id == 'none') {
        AmbientEngine.instance.stop();
      } else {
        AmbientEngine.instance.play(id);
      }
      setSheet(() {});
      onChanged();
    },
    child: Container(
      constraints: const BoxConstraints(minHeight: appButtonHeight),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: on
            ? cyan.withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: on ? cyan : Colors.white24),
      ),
      child: Text(label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12.5,
            color: on ? cyan : Colors.white,
          )),
    ),
  );
}

class _SheetTitle extends StatelessWidget {
  final String text;
  const _SheetTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(
        text,
        textDirection: TextDirection.rtl,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      );
}
