import 'package:flutter/material.dart';

import 'v3.dart';

/// البحث بالشكل الجديد: خانة بحث بشكل كلود، فلاتر، ونتائج بمراجع مضبوطة الاتجاه.
class V3Search extends StatelessWidget {
  final String query;
  /// (السفر، الأصحاح، الآية، النص)
  final List<(String, int, int, String)> hits;
  final int total;
  const V3Search({
    super.key,
    this.query = '',
    this.hits = const [],
    this.total = 0,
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
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(92)),
                children: [
                  Row(children: [
                    const Icon(Icons.chevron_left_rounded, size: 26, color: V3.ink2),
                    const Spacer(),
                    V3PillHead(
                      title: 'البحث',
                      sub: hits.isEmpty
                          ? null
                          : arCount(total, 'نتيجة واحدة', 'نتيجتان', 'نتائج', 'نتيجة'),
                    ),
                    const Spacer(),
                    const Icon(Icons.tune_rounded, size: 21, color: V3.ink2),
                    const SizedBox(width: 12),
                    const Icon(Icons.history_rounded, size: 21, color: V3.ink2),
                  ]),
                  const SizedBox(height: 12),
                  // خانة البحث بشكل كلود، بحافة سماوية لأنها في حالة كتابة
                  V3GlassBox(
                    height: V3.h(46),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: V3Claude.shell(radius: 23, on: true),
                    child: Row(children: [
                      const Icon(Icons.search_rounded, size: 19, color: V3.cyan),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(query, style: V3.ui(13, FontWeight.w600, V3.ink)),
                      ),
                      const Icon(Icons.close_rounded, size: 17, color: V3.ink3),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  Row(children: [
                    const V3ClaudeChip('الكل', on: true),
                    const SizedBox(width: 7),
                    const V3ClaudeChip('العهد الجديد'),
                    const SizedBox(width: 7),
                    const V3ClaudeChip('الأجبية'),
                    const SizedBox(width: 7),
                    const V3ClaudeChip('السنكسار'),
                  ]),
                  const SizedBox(height: 14),
                  for (final h in hits) ...[
                    V3GlassBox(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      decoration: V3Claude.row(radius: 16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Text(h.$1, style: V3.ui(12.5, FontWeight.w700, V3.cyan)),
                          const SizedBox(width: 6),
                          Text(isolateDigits('${h.$2}:${h.$3}'),
                              style: V3.ui(11, FontWeight.w600, V3.ink2)),
                          const Spacer(),
                          const Icon(Icons.chevron_right_rounded, size: 18, color: V3.ink3),
                        ]),
                        const SizedBox(height: 4),
                        Text(h.$4,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: V3.scripture.copyWith(fontSize: 14.5, height: 1.75)),
                      ]),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
            const V3Nav(active: 1),
          ]),
        ),
      ),
    );
  }
}
