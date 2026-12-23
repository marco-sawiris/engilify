import 'package:flutter/material.dart';

import '../../app_state.dart';
import 'v3.dart';

/// عدّاد «كِيريي إِيليسونُ ٤١ مرة» بواجهة v3.
/// كل ضغطة بتنقص ٣ وبتنقل للسطر اللي بعده:
/// الأسطر ١–٣ بتتكرر ٤ مرات (١٢ ضغطة)، بعدها سطر الـ٣ كيريي (ضغطة ١٣)،
/// وآخر سطر (كيريي مرتين) هو النهاية: ٤١ ← ٢.
class V3KyrieCounter extends StatefulWidget {
  final int total;
  final int step;
  final List<String> lines;
  const V3KyrieCounter({
    super.key,
    required this.total,
    this.step = 3,
    this.lines = const [],
  });

  @override
  State<V3KyrieCounter> createState() => V3KyrieCounterState();
}

class V3KyrieCounterState extends State<V3KyrieCounter> {
  int taps = 0;

  int get _maxTaps => widget.total ~/ widget.step;
  int get left => widget.total - taps * widget.step;
  bool get done => taps >= _maxTaps;

  String get currentLine {
    final l = widget.lines;
    if (l.isEmpty) return '';
    if (l.length < 5) return l[taps % l.length];
    if (done) return l[4];
    if (taps < _maxTaps - 1) return l[taps % 3];
    return l[3];
  }

  void tap() {
    if (done) return;
    setState(() => taps++);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: V3Pressable(
        glass: false,
        onTap: done ? null : tap,
        builder: (p) => V3GlassBox(
          key: const ValueKey('kyrie_counter'),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: V3Claude.shell(radius: 8, pressed: p).copyWith(
            border: Border.all(
                color: V3.cyan.withValues(alpha: done ? 0.55 : 0.35)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Text(done ? 'النهاية' : 'قُل الآن',
                  style: V3.ui(11.5, FontWeight.w700,
                      done ? V3.cyan : V3.ink3)),
              const Spacer(),
              Text('المتبقي ', style: V3.ui(11.5, FontWeight.w500, V3.ink3)),
              Text('$left',
                  style: V3.ui(17, FontWeight.w800, done ? V3.cyan : V3.ink)),
            ]),
            const SizedBox(height: 8),
            Text(
              currentLine,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: AppState.verseFontFamily,
                fontSize: (17 * AppState.fontScale.value).clamp(13.0, 26.0),
                fontWeight: AppState.verseWeight,
                height: 1.8,
                color: V3.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(done ? 'خلصت ٤١ — كيريي مرتين' : 'اضغط بعد كل سطر (−٣)',
                style: V3.ui(11, FontWeight.w500, V3.ink3)),
          ]),
        ),
      ),
    );
  }
}
