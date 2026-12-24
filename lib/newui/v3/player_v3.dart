import 'package:flutter/material.dart';

import '../../glass_core/glass_core.dart';

import 'v3.dart';

/// مشغل الصوت بالشكل الجديد: كارت التراك، شريط تقدم، أزرار كلود، السرعة، وقائمة التشغيل.
class V3Player extends StatelessWidget {
  final String title;
  final String sub;
  final String nowPos;
  final String totalPos;
  final double progress;
  final bool playing;
  final String speed; // 1.0 / 1.25 ...
  final List<(String, String, bool)> queue; // (العنوان، المدة، شغال؟)
  /// التاب اللي المستخدم جاي منه (0 الرئيسية، 1 الكتاب المقدس، 2 الأجبية، 3 القراءات، 4 المزيد).
  final int navIndex;
  const V3Player({
    super.key,
    this.title = '',
    this.sub = '',
    this.nowPos = '00:00',
    this.totalPos = '00:00',
    this.progress = 0,
    this.playing = true,
    this.speed = '1.0',
    this.queue = const [],
    this.navIndex = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(120)),
                children: [
                  Row(children: [
                    Icon(Icons.keyboard_arrow_down_rounded, size: 28, color: V3.ink2),
                    const Spacer(),
                    const V3PillHead(title: 'قيد التشغيل', sub: 'صوت مسموع', sound: true),
                    const Spacer(),
                    Icon(Icons.queue_music_rounded, size: 22, color: V3.ink2),
                  ]),
                  const SizedBox(height: 18),
                  // كارت الغلاف
                  V3GlassBox(
                    height: V3.h(150),
                    decoration: V3.card(strong: true),
                    child: Center(
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const V3Cross(size: 30),
                        const SizedBox(height: 10),
                        Text(western(title), style: V3.ui(16, FontWeight.w800, V3.ink)),
                        const SizedBox(height: 4),
                        Text(western(sub), style: V3.ui(11, FontWeight.w500, V3.ink2)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: const Color(0xFF12325A),
                      valueColor: const AlwaysStoppedAnimation(V3.cyan),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(children: [
                    Text(isolateDigits(nowPos), style: V3.ui(10.5, FontWeight.w600, V3.ink2)),
                    const Spacer(),
                    Text(isolateDigits(totalPos), style: V3.ui(10.5, FontWeight.w600, V3.ink3)),
                  ]),
                  const SizedBox(height: 16),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const V3ClaudeRound(Icons.replay_10_rounded, size: 44),
                    const SizedBox(width: 12),
                    V3ClaudeRound(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 62,
                      on: true,
                    ),
                    const SizedBox(width: 12),
                    const V3ClaudeRound(Icons.forward_30_rounded, size: 44),
                  ]),
                  const SizedBox(height: 16),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const V3ClaudeChip('سرعة', icon: Icons.speed_rounded),
                    const SizedBox(width: 8),
                    for (final s in ['0.75', '1.0', '1.25', '1.5']) ...[
                      V3SelectChip(s, on: s == speed),
                      const SizedBox(width: 6),
                    ],
                  ]),
                  const SizedBox(height: 18),
                  Text('التالي في القائمة', style: V3.ui(13, FontWeight.w700, V3.ink)),
                  const SizedBox(height: 8),
                  for (final q in queue) ...[
                    V3GlassBox(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      decoration: V3Claude.row(radius: 16),
                      child: Row(children: [
                        Container(
                          width: 30,
                          height: V3.h(30),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(GlassTokens.buttonRadius),
                            color: V3.cyan.withValues(alpha: q.$3 ? 0.18 : 0.08),
                            border: Border.all(color: V3.cyan.withValues(alpha: q.$3 ? 0.7 : 0.3)),
                          ),
                          child: Icon(q.$3 ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded,
                              size: 15, color: V3.cyan),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          // اسم القارئ لازم يبان كامل («الكتاب المقدس الدرامي»
                          // كان بيتقصّ)، فبيتصغّر بدل ما يتقص.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(western(q.$1),
                                maxLines: 1,
                                style: V3.ui(12.5, FontWeight.w600,
                                    q.$3 ? V3.cyan : V3.ink)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(isolateDigits(q.$2), style: V3.ui(10, FontWeight.w500, V3.ink3)),
                      ]),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
            V3Nav(active: navIndex),
          ]),
        ),
      ),
    );
  }
}
