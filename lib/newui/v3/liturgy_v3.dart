import 'package:flutter/material.dart';

import 'v3.dart';

/// القداس: أجزاء القداس بالترتيب (الخولاجي)، كل جزء بعنوانه وأول سطر منه.
class V3Liturgy extends StatelessWidget {
  final String title;
  final String sub;
  /// (عنوان الجزء، أول سطر منه)
  final List<(String, String)> parts;
  const V3Liturgy({super.key, this.title = '', this.sub = '', this.parts = const []});

  @override
  Widget build(BuildContext context) {
    final next = parts.isEmpty ? 1 : 1;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(92)),
                children: [
                  Row(children: [
                    const Icon(Icons.chevron_left_rounded, size: 26, color: V3.ink2),
                    const Spacer(),
                    V3PillHead(
                      title: western(title),
                      sub: parts.isEmpty
                          ? null
                          : arCount(parts.length, 'جزء واحد', 'جزءان', 'أجزاء', 'جزء'),
                    ),
                    const Spacer(),
                    const Icon(Icons.search_rounded, size: 21, color: V3.ink2),
                  ]),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    decoration: V3.card(strong: true),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(western(sub), style: V3.ui(13, FontWeight.w700, V3.ink)),
                          const SizedBox(height: 2),
                          Text(western('كمّل من الجزء $next'),
                              style: V3.ui(10.5, FontWeight.w500, V3.ink3, h: 1.9)),
                        ]),
                      ),
                      const V3Claude(text: 'كمّل', height: 36, icon: Icons.play_arrow_rounded),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < parts.length; i++) ...[
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      decoration: V3Claude.row(radius: 16),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        V3ClaudeChip(isolateDigits('${i + 1}')),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(western(parts[i].$1),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: V3.ui(12.5, FontWeight.w700, V3.ink)),
                            if (parts[i].$2.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(western(parts[i].$2),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: V3.ui(10.5, FontWeight.w500, V3.ink3, h: 1.8)),
                            ],
                          ]),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.chevron_right_rounded, size: 18, color: V3.ink3),
                      ]),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
            const V3Nav(active: 4),
          ]),
        ),
      ),
    );
  }
}

/// شاشة البداية: الصليب واسم التطبيق.
class V3Splash extends StatelessWidget {
  const V3Splash({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const V3Cross(size: 54),
            const SizedBox(height: 16),
            Text(kAppName, style: V3.ui(26, FontWeight.w800, V3.ink)),
            const SizedBox(height: 6),
            Text('الكتاب المقدس والأجبية',
                style: V3.ui(12, FontWeight.w500, V3.ink2, h: 1.8)),
            const SizedBox(height: 22),
            Container(
              width: 46,
              height: 3,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: V3.cyan.withValues(alpha: 0.75),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
