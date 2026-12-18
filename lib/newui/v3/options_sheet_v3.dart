import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../sheets.dart' show nxShowSettingsSheet;
import 'v3.dart';

/// لوحة «خيارات» في المشغل (ماركو ١٨/١٢): حجم النص، الوزن، لون النص،
/// ولون الخلفية — من غير أسماء خطوط.
Future<void> showV3OptionsSheet(BuildContext context) =>
    nxShowSettingsSheet(context, (_) => const V3OptionsSheet());

class V3OptionsSheet extends StatelessWidget {
  const V3OptionsSheet({super.key});

  static const _weights = <(String, int)>[
    ('رفيع', 300),
    ('عادي', 400),
    ('سميك', 700),
    ('سميك جدًا', 800),
  ];

  static const _sizeSteps = [0.85, 1.0, 1.15, 1.3, 1.5];

  /// ألوان النص: (اسم، ARGB) — أول واحد = لون الثيم الافتراضي.
  /// ألوان النص — خمسة ألوان حقيقية بس. «افتراضي» اتشال لأنه كان أبيض زي
  /// «أبيض» بالظبط فديرتين متطابقتين (ماركو ١٨/١٢).
  static const _inks = <(String, int)>[
    ('أبيض', 0xFFFFFFFF),
    ('كريمي', 0xFFF3E7CE),
    ('رملي', 0xFFE8D3A9),
    ('ذهبي', 0xFFD9B25F),
    ('لبني', 0xFF9EC8FF),
  ];

  int _weightIndex() {
    final w = AppState.verseWeightValue.value ?? AppState.verseWeight.value;
    var best = 0;
    var diff = 9999;
    for (var i = 0; i < _weights.length; i++) {
      final d = (_weights[i].$2 - w).abs();
      if (d < diff) {
        diff = d;
        best = i;
      }
    }
    return best;
  }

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

  void _bump(int dir) {
    final next = (_sizeIndex() + dir).clamp(0, _sizeSteps.length - 1);
    AppState.setFontScale(_sizeSteps[next]);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        AppState.fontScale,
        AppState.verseWeightValue,
        AppState.verseColor,
        AppState.bgId,
      ]),
      builder: (context, _) {
        final fs = AppState.fontScale.value;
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // مقبض الشيت
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: V3.ink3.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(children: [
                Text('خيارات النص',
                    style: V3.ui(15, FontWeight.w800, V3.ink)),
                const Spacer(),
                V3Pressable(
                  radius: 14,
                  onTap: () => Navigator.maybePop(context),
                  builder: (pressed) => Container(
                    width: 30,
                    height: 30,
                    decoration: V3Claude.shell(radius: 15, pressed: pressed),
                    child: const Icon(Icons.close_rounded,
                        size: 15, color: V3.ink2),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              _label('حجم النص'),
              const SizedBox(height: 6),
              Row(children: [
                V3Pressable(
                  onTap: () => _bump(-1),
                  builder: (pressed) => Container(
                    width: 44,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: V3Claude.shell(radius: 19, pressed: pressed),
                    child:
                        const Icon(Icons.remove_rounded, size: 18, color: V3.ink),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    height: 38,
                    alignment: Alignment.center,
                    decoration: V3Claude.row(radius: 19),
                    child: Text('${(fs * 100).round()}%',
                        style: V3.ui(13, FontWeight.w700, V3.cyan)),
                  ),
                ),
                const SizedBox(width: 10),
                V3Pressable(
                  onTap: () => _bump(1),
                  builder: (pressed) => Container(
                    width: 44,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: V3Claude.shell(radius: 19, pressed: pressed),
                    child: const Icon(Icons.add_rounded, size: 18, color: V3.ink),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              _label('الوزن'),
              const SizedBox(height: 6),
              Row(children: [
                for (var i = 0; i < _weights.length; i++) ...[
                  Expanded(
                    child: V3Pressable(
                      radius: 16,
                      onTap: () => AppState.setVerseWeight(_weights[i].$2),
                      builder: (pressed) {
                        final on = i == _weightIndex();
                        return Container(
                          height: 34,
                          alignment: Alignment.center,
                          decoration: V3Claude.shell(
                              radius: 16, on: on, pressed: pressed),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(_weights[i].$1,
                                maxLines: 1,
                                style: V3.ui(11.5,
                                    on ? FontWeight.w700 : FontWeight.w500,
                                    on ? V3.cyan : V3.ink2)),
                          ),
                        );
                      },
                    ),
                  ),
                  if (i != _weights.length - 1) const SizedBox(width: 6),
                ],
              ]),
              const SizedBox(height: 14),
              _label('لون النص'),
              const SizedBox(height: 6),
              // نص القراية أبيض افتراضيًا، فـ«أبيض» هو المحدد لحد ما يختار
              // لون تاني، والحلقة بتتنقل مع الاختيار (ماركو ١٨/١٢).
              Builder(builder: (context) {
                final sel = AppState.verseColor.value ?? 0xFFFFFFFF;
                return Row(children: [
                  for (var i = 0; i < _inks.length; i++) ...[
                  V3Pressable(
                    key: ValueKey('ink_$i'),
                    radius: 17,
                    onTap: () => AppState.setVerseColor(_inks[i].$2),
                    builder: (pressed) => Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(_inks[i].$2),
                        border: Border.all(
                          color: sel == _inks[i].$2
                              ? V3.cyan
                              : Colors.white.withValues(alpha: 0.18),
                          width: sel == _inks[i].$2 ? 2 : 1,
                        ),
                      ),
                    ),
                  ),
                  if (i != _inks.length - 1) const SizedBox(width: 8),
                ],
                ]);
              }),
              const SizedBox(height: 14),
              _label('الخلفية'),
              const SizedBox(height: 6),
              SizedBox(
                height: 54,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: AppState.backgrounds.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final bg = AppState.backgrounds[i];
                    final on = bg.id == AppState.bgId.value;
                    return V3Pressable(
                      radius: 14,
                      onTap: () => AppState.setBg(bg.id),
                      builder: (pressed) => Container(
                        width: 66,
                        alignment: Alignment.center,
                        decoration:
                            V3Claude.shell(radius: 14, on: on, pressed: pressed),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(bg.label,
                                maxLines: 1,
                                style: V3.ui(11,
                                    on ? FontWeight.w700 : FontWeight.w500,
                                    on ? V3.cyan : V3.ink2)),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
            ),
          ),
        );
      },
    );
  }

  static Widget _label(String t) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(t, style: V3.ui(11.5, FontWeight.w500, V3.ink3)),
      );
}
