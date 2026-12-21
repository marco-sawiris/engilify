import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../sheets.dart' show nxShowSettingsSheet;
import 'v3.dart';

/// شيت خط النص في الشكل الجديد — بمواصفات ماركو (١٦ ديسمبر، فويس ١:٠٧):
/// وزن مكتوب (رفيع/عادي/سميك/سميك جدًا)، حجم بـ− و+ والقراءة الحالية بينهم،
/// والخطوط الستة تحت بعض في عمود. المعاينة فوق بتتغيّر وانت بتدوس.
Future<void> showV3FontSheet(BuildContext context) =>
    nxShowSettingsSheet(context, (_) => const V3FontSheet());

class V3FontSheet extends StatelessWidget {
  const V3FontSheet({super.key});

  /// الأوزان الأربعة المكتوبة، بالوزن الحقيقي اللي بيتبعت للخط.
  static const _weights = <(String, int)>[
    ('رفيع', 300),
    ('عادي', 400),
    ('سميك', 700),
    ('سميك جدًا', 800),
  ];

  static const List<double> _sizeSteps = [0.85, 1.0, 1.15, 1.3, 1.5];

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

  void _bump(int dir) {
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
    final next = (i + dir).clamp(0, _sizeSteps.length - 1);
    AppState.setFontScale(_sizeSteps[next]);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        AppState.fontScale,
        AppState.fontFamily,
        AppState.fontWeightStep,
        AppState.verseWeightValue,
        AppState.tashkeel,
      ]),
      builder: (context, _) {
        final fs = AppState.fontScale.value;
        final font = AppState.scriptureFont;
        final wIndex = _weightIndex();
        final style = TextStyle(
          fontFamily: font.family,
          fontSize: 19 * fs,
          fontWeight: AppState.verseWeight,
          height: 1.95,
          color: V3.ink,
        );
        const sample = 'فِي الْبَدْءِ كَانَ الْكَلِمَةُ، وَالْكَلِمَةُ كَانَ عِنْدَ اللهِ.';
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Material(
            type: MaterialType.transparency,
            child: Container(
            // آخر صفوف الشيت لازم تفضل فوق شريط التنقل الحقيقي
            // (ماركو ٢٠/١٢: «الشيت بيتقص من تحت»).
            margin: EdgeInsets.fromLTRB(
                12, 12, 12, 12 + MediaQuery.viewPaddingOf(context).bottom),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              // مش أسود صريح: خلفية التطبيق تبان من ورا الشيت (ماركو ٢١/١٢).
              color: const Color(0xFF07080A).withValues(alpha: 0.86),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.92),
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
                const V3PillHead(title: 'خط النص', sub: 'يتغيّر النص فورًا'),
                const Spacer(),
                V3Pressable(
                  onTap: () => Navigator.maybePop(context),
                  builder: (pressed) => V3GlassBox(
                    width: 30,
                    height: V3.h(30),
                    alignment: Alignment.center,
                    decoration: V3Claude.shell(radius: 15, pressed: pressed),
                    child: Icon(Icons.close_rounded, size: 17, color: V3.ink),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              // المعاينة الحقيقية
              V3GlassBox(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(8), V3.h(18), V3.h(12)),
                decoration: V3Claude.row(radius: 16),
                child: RichText(
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  text: TextSpan(
                    style: style,
                    text: AppState.tashkeel.value
                        ? sample
                        : AppState.stripTashkeel(sample),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // ١) الوزن: أربع اختيارات مكتوبة في صف
              _label('الوزن'),
              const SizedBox(height: 6),
              Row(children: [
                for (var i = 0; i < _weights.length; i++) ...[
                  Expanded(
                    child: V3Pressable(
                      onTap: () => AppState.setVerseWeight(_weights[i].$2),
                      builder: (pressed) => V3Glass(
                        height: V3.h(34),
                        radius: 17,
                        on: i == wIndex,
                        pressed: pressed,
                        child: Center(child: Text(_weights[i].$1,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: V3.ui(11, i == wIndex ? FontWeight.w700 : FontWeight.w500,
                                i == wIndex ? V3.cyan : V3.ink))),
                      ),
                    ),
                  ),
                  if (i != _weights.length - 1) const SizedBox(width: 6),
                ],
              ]),
              const SizedBox(height: 14),
              // ٢) الحجم: − والقراءة الحالية و+
              _label('الحجم'),
              const SizedBox(height: 6),
              Row(children: [
                V3Pressable(
                  onTap: () => _bump(-1),
                  builder: (pressed) => V3GlassBox(
                    width: 44,
                    height: V3.h(38),
                    alignment: Alignment.center,
                    decoration: V3Claude.shell(radius: 19, pressed: pressed),
                    child: Icon(Icons.remove_rounded, size: 18, color: V3.ink),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: V3GlassBox(
                    height: V3.h(38),
                    alignment: Alignment.center,
                    decoration: V3Claude.row(radius: 19),
                    child: Text('${(fs * 100).round()}%',
                        style: V3.ui(13, FontWeight.w700, V3.cyan)),
                  ),
                ),
                const SizedBox(width: 10),
                V3Pressable(
                  onTap: () => _bump(1),
                  builder: (pressed) => V3GlassBox(
                    width: 44,
                    height: V3.h(38),
                    alignment: Alignment.center,
                    decoration: V3Claude.shell(radius: 19, pressed: pressed),
                    child: Icon(Icons.add_rounded, size: 18, color: V3.ink),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              // ٣) الخطوط: شبكة ٣ في السطر، كل خانة «نمط + رقم» مكتوبة
              // بالخط نفسه، من غير أسماء خطوط (ماركو ٢٠/١٢).
              _label('الخط'),
              const SizedBox(height: 6),
              // الست أنماط تحت بعض، كل سطر فيه الاسم + معاينة بالخط نفسه
              // (ماركو ١٦/١٢، وأكّد عليها ٢١/١٢: «مش شرائح ولا صف واحد»).
              Column(children: [
                for (var i = 0; i < AppState.scriptureFonts.length; i++)
                  _fontTile(i, AppState.scriptureFonts[i],
                      last: i == AppState.scriptureFonts.length - 1),
              ]),
              const SizedBox(height: 4),
              V3Pressable(
                onTap: () => AppState.setTashkeel(!AppState.tashkeel.value),
                builder: (pressed) => V3GlassBox(
                  height: V3.h(44),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: V3Claude.shell(radius: 16, pressed: pressed),
                  child: Row(children: [
                    Expanded(
                        child: Text('تشكيل النص العربي',
                            style: V3.ui(12.5, FontWeight.w600, V3.ink))),
                    Text(AppState.tashkeel.value ? 'مفعّل' : 'مقفول',
                        style: V3.ui(11, FontWeight.w600,
                            AppState.tashkeel.value ? V3.cyan : V3.ink3)),
                    const SizedBox(width: 8),
                    V3Switch(
                        on: AppState.tashkeel.value,
                        onTap: () =>
                            AppState.setTashkeel(!AppState.tashkeel.value)),
                  ]),
                ),
              ),
            ]),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _label(String t) => Align(
        alignment: Alignment.centerRight,
        child: Text(t, style: V3.ui(11.5, FontWeight.w500, V3.ink3)),
      );

}

/// خانة خط في شبكة «الخط»: «نمط 1» مكتوب بالخط نفسه، وتحته سطر قصير من
/// الآية بالخط ده كمان، عشان الفرق يبان من غير أسماء خطوط.
Widget _fontTile(int i, ScriptureFont f, {bool last = false}) {
  final on = f.id == AppState.fontFamily.value;
  const sample = 'فِي الْبَدْءِ كَانَ الْكَلِمَةُ، وَالْكَلِمَةُ كَانَ عِنْدَ اللهِ.';
  return V3Pressable(
    radius: 0,
    onTap: () => AppState.setFontFamily(f.id),
    // سطر مسطّح مش خانة زجاج: الاسم على اليمين والمعاينة بالخط نفسه (ماركو ٢١/١٢).
    builder: (pressed) => Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: on
            ? V3.cyan.withValues(alpha: 0.08)
            : pressed
                ? Colors.white.withValues(alpha: 0.04)
                : Colors.transparent,
        border: last
            ? null
            : Border(
                bottom: BorderSide(
                    color: Colors.white.withValues(alpha: 0.07), width: 0.8),
              ),
      ),
      child: Row(children: [
        Text('النمط ${_ordinal(i)}',
            style: V3.ui(11.5, FontWeight.w700, on ? V3.cyan : V3.ink2)),
        const SizedBox(width: 12),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                  AppState.tashkeel.value
                      ? sample
                      : AppState.stripTashkeel(sample),
                  maxLines: 1,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                      fontFamily: f.family,
                      fontSize: 15,
                      color: on ? V3.cyan : V3.ink)),
            ),
          ),
        ),
        if (on) const Icon(Icons.check_rounded, size: 16, color: V3.cyan),
      ]),
    ),
  );
}

const _ordinals = ['الأول', 'الثاني', 'الثالث', 'الرابع', 'الخامس', 'السادس'];
String _ordinal(int i) => _ordinals[i.clamp(0, _ordinals.length - 1)];
