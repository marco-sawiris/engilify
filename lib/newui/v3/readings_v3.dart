import 'package:flutter/material.dart';

import 'v3.dart';

/// شاشة القراءات اليومية: هيدر بالتاريخ القبطي + سيجمنت القطمارس/السنكسار
/// + كارت السنكسار + صفوف القطمارس.
class V3Readings extends StatelessWidget {
  final String title;
  final String sub;
  final int tab; // 0 = السنكسار، 1 = القطمارس
  final String saintTitle;
  final String saintText;
  final String? saintImage;
  final List<(String, String)> readings; // (العنوان، المرجع)

  /// الأفعال (فاضي = العنصر مش بيتضغط).
  final VoidCallback? onBack;
  final ValueChanged<int>? onTab;
  final ValueChanged<int>? onReading;
  final VoidCallback? onSaint;
  final VoidCallback? onSearch;
  final VoidCallback? onBookmarks;
  final int navActive;
  final ValueChanged<int>? onNav;
  const V3Readings({
    super.key,
    this.title = 'القراءات اليومية — 24 كيهك',
    this.sub = '3 يناير · قبطي: 24 كيهك',
    this.tab = 0,
    this.saintTitle = 'تذكار نياحة القديس تكلا هيمانوت الحبشي',
    this.saintText = 'في مثل هذا اليوم، تُذكارُ نياحة القدّيس العظيم الأنبا تكلا هيمانوت الحبشيّ. كان رجلًا مُمتلئًا من النعمة والروح القدس، جال مُبشِّرًا…',
    this.saintImage,
    this.onBack,
    this.onTab,
    this.onReading,
    this.onSaint,
    this.onSearch,
    this.onBookmarks,
    this.navActive = 3,
    this.onNav,
    this.readings = const [
      ('البولس (رسالة العبرانيين 11: 1-1)', ''),
      ('الكاثوليكون (1 بطرس 1: 1-9)', ''),
      ('الإبركسيس (أعمال الرسل 20: 17-24)', ''),
      ('مزمور وإنجيل القداس', 'مزمور 34: 1-0 · لوقا 1: 1-9'),
    ],
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.ground,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 76),
                children: [
                  Row(children: [
                    GestureDetector(
                      onTap: onBack,
                      child: const Icon(Icons.chevron_left_rounded,
                          size: 26, color: V3.ink2),
                    ),
                    const Spacer(),
                    V3PillHead(title: title, sub: sub),
                    const Spacer(),
                    GestureDetector(
                    onTap: onSearch,
                    child: const Icon(Icons.search_rounded, size: 21, color: V3.ink2),
                  ),
                    const SizedBox(width: 12),
                    GestureDetector(
                    onTap: onBookmarks,
                    child: const Icon(Icons.bookmark_border_rounded, size: 21, color: V3.ink2),
                  ),
                  ]),
                  const SizedBox(height: 14),
                  // سيجمنت بشكل كلود
                  V3ClaudeSeg(
                    items: const ['السنكسار', 'القطمارس'],
                    active: tab,
                    onPick: onTab,
                  ),
                  const SizedBox(height: 16),
                  Text('السنكسار اليوم', style: V3.ui(15.5, FontWeight.w700, V3.ink)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                    decoration: V3.card(strong: true),
                    child: Column(children: [
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: V3.cyan.withValues(alpha: 0.7), width: 1.5),
                            color: const Color(0xFF0A1F3A),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: saintImage == null
                              ? const Icon(Icons.person_rounded, size: 28, color: V3.ink3)
                              : Image.asset(saintImage!, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(saintTitle,
                              style: V3.ui(15, FontWeight.w800, V3.ink, h: 1.45)),
                        ),
                      ]),
                      const SizedBox(height: 10),
                      Text(saintText,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: V3.scripture.copyWith(fontSize: 16.5, height: 1.85)),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: onSaint,
                        child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: V3.cyan.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: V3.cyan),
                          const SizedBox(width: 4),
                          Text('قراءة السيرة كاملة', style: V3.ui(11.5, FontWeight.w600, V3.cyan)),
                        ]),
                      ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  Text('القطمارس — قراءات اليوم', style: V3.ui(15.5, FontWeight.w700, V3.ink)),
                  const SizedBox(height: 10),
                  for (var ri = 0; ri < readings.length; ri++) ...[
                    GestureDetector(
                      onTap: onReading == null ? null : () => onReading!(ri),
                      child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      decoration: V3.card(radius: 14),
                      child: Row(children: [
                        const Icon(Icons.chevron_left_rounded, size: 20, color: V3.ink3),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(western(readings[ri].$1), style: V3.ui(13, FontWeight.w700, V3.ink)),
                            if (readings[ri].$2.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(formatRef(readings[ri].$2),
                                  style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                            ],
                          ]),
                        ),
                        const SizedBox(width: 8),
                        const V3ClaudeChip('نصي', icon: Icons.text_fields_rounded),
                      ]),
                    ),
                    ),
                    const SizedBox(height: 9),
                  ],
                ],
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}
