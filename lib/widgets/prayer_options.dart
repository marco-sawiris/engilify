import 'package:flutter/material.dart';
import '../glass_core/glass_core.dart';

import '../agpeya_player.dart';
import '../app_state.dart';
import '../audio.dart';
import '../widgets.dart';
import 'bg_picker.dart';
import '../newui/widgets.dart' show NxGlassIconButton;
import '../newui/widgets.dart' show NxPressable;

/// لوحة «عِش الأجواء» في شاشة الصلاة: الخط، الأصوات المحيطة، الصور، المشاهد المرئية.
/// نفس تبويبات قارئ الكتاب، وتفتح من غير ما تقاطع صوت الصلاة الشغال.
Future<void> showPrayerOptionsSheet(BuildContext context, {int initialTab = 0}) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    isScrollControlled: true,
    builder: (ctx) => _PrayerOptionsSheet(initialTab: initialTab),
  );
  // معاينة الأصوات المحيطة تقف مع قفل اللوحة، إلا لو صوت الصلاة نفسه شغال.
  if (!AgpeyaPlayer.instance.playing.value) AmbientEngine.instance.pause();
}

class _PrayerOptionsSheet extends StatefulWidget {
  final int initialTab;
  const _PrayerOptionsSheet({required this.initialTab});
  @override
  State<_PrayerOptionsSheet> createState() => _PrayerOptionsSheetState();
}

class _PrayerOptionsSheetState extends State<_PrayerOptionsSheet> {
  late int tab = widget.initialTab;

  bool get _light => AppState.bgById(AppState.bgId.value).light;
  Color get _ink => _light ? const Color(0xFF101A20) : Colors.white;
  Color get _inkSoft =>
      _light ? const Color(0xFF3A464E) : Colors.white.withValues(alpha: 0.72);
  Color get _hairline =>
      _light ? Colors.black.withValues(alpha: 0.16) : Colors.white24;

  static const _ambientIcons = <String, IconData>{
    'none': Icons.volume_off_rounded,
    'rain': Icons.water_drop_rounded,
    'rain_after': Icons.cloud_rounded,
    'storm': Icons.thunderstorm_rounded,
    'thunder': Icons.flash_on_rounded,
    'wind': Icons.air_rounded,
    'stream': Icons.water_rounded,
    'lake': Icons.kayaking_rounded,
    'sea': Icons.waves_rounded,
    'forest': Icons.park_rounded,
    'birds': Icons.music_note_rounded,
    'crickets': Icons.pest_control_rounded,
    'night': Icons.nightlight_round,
    'fire': Icons.local_fire_department_rounded,
    'train': Icons.train_rounded,
  };

  Widget _tabBtn(String label, IconData icon, bool on, VoidCallback tap) {
    return Expanded(
      child: NxPressable(glass: true, selected: on, borderRadius: BorderRadius.circular(12), 
        onTap: tap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 44,
          decoration: glassStrip(BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: on ? accentNow().withValues(alpha: 0.22) : Colors.transparent,
            border: Border.all(
              color: on ? accentNow() : _hairline,
              width: on ? 1.5 : 1,
            ),
          )),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 17, color: on ? accentNow() : _inkSoft),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: on ? _ink : _inkSoft,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// نوع خط نص الصلاة: نفس إعداد القارئ (AppState.fontFamily) ونفس الأنماط
  /// الخمسة ونفس ملفات الخط — اختيار من هنا بيظهر في القارئ والعكس.
  Widget _fontFamilyPicker() => GlassFrozen(child: _fontFamilyPickerFrozen());

  Widget _fontFamilyPickerFrozen() {
    final fonts = [for (final f in AppState.scriptureFonts) (f.id, f.family)];
    const labels = [
      'النمط الأول',
      'النمط الثاني',
      'النمط الثالث',
      'النمط الرابع',
      'النمط الخامس',
    ];
    return ValueListenableBuilder<String>(
      valueListenable: AppState.fontFamily,
      builder: (context, sel, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('نوع الخط',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: _ink)),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, box) {
              const gap = 8.0;
              final w = (box.maxWidth - gap * 2) / 3;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var fi = 0; fi < fonts.length; fi++)
                    SizedBox(
                      width: w,
                      child: NxPressable(glass: true, borderRadius: BorderRadius.circular(12), 
                        onTap: () => AppState.setFontFamily(fonts[fi].$1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 52,
                          alignment: Alignment.center,
                          decoration: glassStrip(BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: sel == fonts[fi].$1
                                ? accentNow().withValues(alpha: 0.22)
                                : Colors.transparent,
                            border: Border.all(
                              color: sel == fonts[fi].$1 ? accentNow() : _hairline,
                              width: sel == fonts[fi].$1 ? 1.5 : 1,
                            ),
                          )),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: Text(
                                labels[fi.clamp(0, labels.length - 1)],
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: fonts[fi].$2,
                                  fontSize: 16,
                                  color: sel == fonts[fi].$1 ? _ink : _inkSoft,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _fontTab() => AnimatedBuilder(
        animation: Listenable.merge([AppState.fontScale, AppState.fontFamily]),
        builder: (context, _) {
          final scale = AppState.fontScale.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fontFamilyPicker(),
              const SizedBox(height: 20),
              Text('حجم الخط',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink)),
              const SizedBox(height: 4),
              Row(
                children: [
                  NxGlassIconButton(
                    icon: Icon(Icons.remove_circle_outline, color: accentNow()),
                    onPressed: () =>
                        AppState.setFontScale((scale - 0.1).clamp(0.8, 1.8)),
                  ),
                  Expanded(
                    // glass-exempt: مدخل نطاق (Slider) مش زر؛ وظيفته ما اتغيّرتش.
                    child: Slider(
                      value: scale,
                      min: 0.8,
                      max: 1.8,
                      divisions: 10,
                      activeColor: accentNow(),
                      onChanged: AppState.setFontScale,
                    ),
                  ),
                  NxGlassIconButton(
                    icon: Icon(Icons.add_circle_outline, color: accentNow()),
                    onPressed: () =>
                        AppState.setFontScale((scale + 0.1).clamp(0.8, 1.8)),
                  ),
                ],
              ),
              Text(
                'نص تجريبي بحجم ${(19 * scale).round()}',
                style: TextStyle(
                  fontSize: 19 * scale,
                  fontWeight: FontWeight.w600,
                  height: 1.7,
                  fontFamily: AppState.verseFontFamily,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'الحجم والخط بيتطبقوا على نص الصلاة هنا وعلى قارئ الكتاب.',
                style: TextStyle(fontSize: 12.5, height: 1.5, color: _inkSoft),
              ),
            ],
          );
        },
      );

  Widget _ambientCell(String id, String label, String sel, VoidCallback onTap) {
    final cur = id == sel;
    return SizedBox(
      width: 68,
      child: NxPressable(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: cur
                        ? cyan.withValues(alpha: 0.18)
                        : Colors.white.withValues(alpha: 0.08),
                    border: Border.all(color: cur ? cyan : _hairline, width: cur ? 2 : 1),
                  ),
                  child: Icon(
                    _ambientIcons[id] ?? Icons.music_note_rounded,
                    color: cur ? cyan : _ink,
                    size: 24,
                  ),
                ),
                if (cur)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: cyan,
                      child:
                          const Icon(Icons.check_rounded, size: 12, color: Colors.black),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.25,
                color: _ink,
                fontWeight: cur ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _pickAmbient(String id) {
    AppState.setAmbient(id);
    if (id == 'none') {
      AmbientEngine.instance.stop();
    } else {
      AmbientEngine.instance.play(id);
    }
  }

  Widget _ambientTab() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('الأصوات المحيطة',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink)),
          const SizedBox(height: 4),
          Text('صوت خفيف تحت الصلاة، من غير ما يوقف صوت الصلاة نفسها.',
              style: TextStyle(fontSize: 12.5, height: 1.5, color: _inkSoft)),
          const SizedBox(height: 14),
          ValueListenableBuilder<String>(
            valueListenable: AppState.ambientId,
            builder: (context, sel, _) => SizedBox(
              width: double.infinity,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Wrap(
                  alignment: WrapAlignment.spaceEvenly,
                  spacing: 10,
                  runSpacing: 18,
                  children: [
                    _ambientCell('none', 'بدون', sel, () => _pickAmbient('none')),
                    for (final a in AppState.ambients)
                      _ambientCell(a.id, a.label, sel, () => _pickAmbient(a.id)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('مستوى الأصوات المحيطة',
                  style: TextStyle(fontSize: 13, color: _ink)),
              Expanded(
                child: ValueListenableBuilder<double>(
                  valueListenable: AppState.ambientVolume,
                  // glass-exempt: مدخل نطاق (Slider) مش زر؛ وظيفته ما اتغيّرتش.
                  builder: (context, v, _) => Slider(
                    value: v,
                    activeColor: accentNow(),
                    onChanged: (nv) {
                      AppState.setVolume(nv);
                      AmbientEngine.instance.setVolume(nv);
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return GlassSheet(
      light: _light,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: _ink),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('عِش الأجواء',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800, color: _ink)),
                  const SizedBox(height: 4),
                  Text(
                    'الخط والخلفية والأصوات المحيطة للصلاة، في لحظات من السلام والهدوء.',
                    style: TextStyle(fontSize: 12.5, height: 1.5, color: _inkSoft),
                  ),
                  const SizedBox(height: 14),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Row(
                      children: [
                        _tabBtn('الخط', Icons.text_fields, tab == 0,
                            () => setState(() => tab = 0)),
                        const SizedBox(width: 6),
                        _tabBtn('الأصوات المحيطة', Icons.spa_outlined, tab == 1,
                            () => setState(() => tab = 1)),
                        const SizedBox(width: 6),
                        _tabBtn('الصور', Icons.image_outlined, tab == 2,
                            () => setState(() => tab = 2)),
                        const SizedBox(width: 6),
                        _tabBtn('المشاهد المرئية', Icons.play_circle_outline, tab == 3,
                            () => setState(() => tab = 3)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (tab == 0) _fontTab(),
                  if (tab == 1) _ambientTab(),
                  if (tab == 2)
                    BgPicker(key: const ValueKey('ppic'), videos: false, onPick: () {}),
                  if (tab == 3)
                    BgPicker(key: const ValueKey('pvid'), videos: true, onPick: () {}),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
