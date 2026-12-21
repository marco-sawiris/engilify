import 'package:flutter/material.dart';
import '../glass_core/glass_core.dart';

import '../app_state.dart';
import '../audio.dart';
import '../glass.dart';
import '../liquid_glass.dart' show RefGlass;
import '../widgets.dart';
import '../newui/widgets.dart' show NxPressable;

/// بانلات الإعدادات اللي بتتفتح جوه الكارت تحت الصف نفسه (مفيش شيتات).
/// كل واحدة بتقرا وتكتب على AppState الحقيقي.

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

/// الثيمات: فاتح/غامق على نظام الخلفيات الموجود.
class ThemeOptions extends StatelessWidget {
  final VoidCallback onChanged;
  const ThemeOptions({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) => GlassFrozen(child: _buildFrozen(context));

  Widget _buildFrozen(BuildContext context) {
    final light = AppState.bgById(AppState.bgId.value).light;
    Widget tile(String label, bool wantLight, IconData icon) {
      final on = light == wantLight;
      return Expanded(
        child: PressScale(glass: true, selected: on, borderRadius: BorderRadius.circular(16), 
          onTap: () {
            final target = AppState.backgrounds.firstWhere(
              (b) => b.light == wantLight,
              orElse: () => AppState.backgrounds.first,
            );
            AppState.setBg(target.id);
            onChanged();
          },
          child: Container(
            height: 68,
            decoration: glassStrip(on
              ? BoxDecoration(
                  color: cyan.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cyan))
              : RefGlass.glassSurface(16,
                  edge: Colors.white.withValues(alpha: 0.12))),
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

    return Row(children: [
      tile('فاتح', true, Icons.light_mode_rounded),
      const SizedBox(width: 10),
      tile('غامق', false, Icons.dark_mode_rounded),
    ]);
  }
}

/// الخط: خمس خطوط + الوزن + الحجم + معاينة.
class FontOptions extends StatelessWidget {
  final VoidCallback onChanged;
  const FontOptions({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) => GlassFrozen(child: _buildFrozen(context));

  Widget _buildFrozen(BuildContext context) {
    final font = AppState.scriptureFont;
    final step = AppState.fontWeightStep.value;
    final scale = AppState.fontScale.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in AppState.scriptureFonts)
              PressScale(glass: true, borderRadius: BorderRadius.circular(20), 
                onTap: () {
                  AppState.setFontFamily(f.id);
                  AppState.setFontWeightStep(0);
                  onChanged();
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: glassStrip(f.id == font.id
                        ? BoxDecoration(
                            color: cyan.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: cyan))
                        : RefGlass.glassSurface(20,
                            edge: Colors.white.withValues(alpha: 0.12))),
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
                  fontFamily: 'Cairo', fontSize: 12, color: Colors.white54)),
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
              PressScale(glass: true, borderRadius: BorderRadius.circular(18), 
                onTap: () {
                  AppState.setFontWeightStep(i);
                  onChanged();
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: glassStrip(i == step
                        ? BoxDecoration(
                            color: cyan.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: cyan))
                        : RefGlass.glassSurface(18,
                            edge: Colors.white.withValues(alpha: 0.12))),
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
                  fontFamily: 'Cairo', fontSize: 12, color: Colors.white54)),
          const Spacer(),
          Text('\u2066${(scale * 100).round()}٪\u2069',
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
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
          ),
          // glass-exempt: مدخل نطاق (Slider) مش زر؛ وظيفته ما اتغيّرتش.
          child: Slider(
            value: scale.clamp(0.8, 1.6),
            min: 0.8,
            max: 1.6,
            divisions: 16,
            onChanged: (v) {
              AppState.setFontScale(v);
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
        const SizedBox(height: 4),
      ],
    );
  }
}

/// الفيديو والخلفية: شريط الخلفيات.
class BgOptions extends StatelessWidget {
  final VoidCallback onChanged;
  const BgOptions({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) => GlassFrozen(child: _buildFrozen(context));

  Widget _buildFrozen(BuildContext context) {
    return SizedBox(
      height: 142,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: AppState.backgrounds.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final b = AppState.backgrounds[i];
          final on = b.id == AppState.bgId.value;
          return NxPressable(
            onTap: () {
              AppState.setBg(b.id);
              if (b.ambient != 'none' && AppState.ambientId.value == 'none') {
                AppState.setAmbient(b.ambient);
                AmbientEngine.instance.play(b.ambient);
              }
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
                              image: AssetImage(b.asset!), fit: BoxFit.cover)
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
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 10),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// الصوت: الأصوات المحيطة.
class SoundOptions extends StatelessWidget {
  final VoidCallback onChanged;
  const SoundOptions({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) => GlassFrozen(child: _buildFrozen(context));

  Widget _buildFrozen(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _chip('none', 'بدون صوت', onChanged),
        for (final a in AppState.ambients) _chip(a.id, a.label, onChanged),
      ],
    );
  }

  Widget _chip(String id, String label, VoidCallback onChanged) {
    final on = AppState.ambientId.value == id;
    return PressScale(glass: true, selected: on, borderRadius: BorderRadius.circular(20), 
      onTap: () {
        AppState.setAmbient(id);
        if (id == 'none') {
          AmbientEngine.instance.stop();
        } else {
          AmbientEngine.instance.play(id);
        }
        onChanged();
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: appButtonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: glassStrip(on
            ? BoxDecoration(
                color: cyan.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cyan))
            : RefGlass.glassSurface(20, edge: Colors.white24)),
        child: Text(label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12.5,
              color: on ? cyan : Colors.white,
            )),
      ),
    );
  }
}
