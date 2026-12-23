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
  // (العنوان، المرجع، فيه نص مخزّن) — الشيب بيظهر بس لما فيه نص فعلاً.
  final List<(String, String, bool)> readings;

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
      ('البولس (رسالة العبرانيين 11: 1-1)', '', true),
      ('الكاثوليكون (1 بطرس 1: 1-9)', '', true),
      ('الإبركسيس (أعمال الرسل 20: 17-24)', '', true),
      ('مزمور وإنجيل القداس', 'مزمور 34: 1-0 · لوقا 1: 1-9', true),
    ],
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
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    Expanded(
                        child: Center(child: V3PillHead(title: title, sub: sub))),
                    V3IconBtn(Icons.search_rounded, onTap: onSearch),
                    const SizedBox(width: 12),
                    V3IconBtn(Icons.bookmark_border_rounded, onTap: onBookmarks),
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
                  // كارت السنكسار مسطّح مش زجاج (ماركو ٢١/١٢).
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                            color: Colors.white.withValues(alpha: 0.07),
                            width: 0.8),
                      ),
                    ),
                    child: Column(children: [
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(
                          width: 56,
                          height: V3.h(56),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: V3.cyan.withValues(alpha: 0.7), width: 1.5),
                            color: const Color(0xFF0A1F3A),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: saintImage == null
                              ? Icon(Icons.person_rounded, size: 28, color: V3.ink3)
                              : Image.asset(saintImage!, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 10),
                        // العنوان سطر واحد بس (ماركو ٢١/١٢).
                        Expanded(
                          child: Text(saintTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: V3.ui(15, FontWeight.w800, V3.ink, h: 1.45)),
                        ),
                      ]),
                      const SizedBox(height: 10),
                      // النص كامل زي الأول — القص كان على العنوان مش عليه
                      // (تصحيح ماركو ٢١/١٢).
                      Text(saintText,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: V3.scripture.copyWith(fontSize: 16.5, height: 1.85)),
                      const SizedBox(height: 10),
                      V3Pressable(
                        onTap: onSaint,
                        builder: (p) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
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
                    V3Pressable(
                      glass: false,
                      onTap: onReading == null ? null : () => onReading!(ri),
                      builder: (p) => V3ListRow(
                      pressed: p,
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      child: Row(children: [
                        Icon(Icons.chevron_left_rounded, size: 20, color: V3.ink3),
                        const SizedBox(width: 10),
                        Expanded(
                          // اسم القراءة والمرجع جنب بعض على سطر واحد
                          // (ماركو ٢١/١٢ — نفس التقويم).
                          child: Row(children: [
                            Flexible(
                              child: Text(western(readings[ri].$1),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: V3.ui(13, FontWeight.w700, V3.ink)),
                            ),
                            if (readings[ri].$2.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Text(formatRef(readings[ri].$2),
                                  maxLines: 1,
                                  style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                            ],
                          ]),
                        ),
                        const SizedBox(width: 8),
                        // الشيب بس للقراءات اللي عندها نص مخزّن (ماركو ٢١/١٢).
                        if (readings[ri].$3)
                          const V3ClaudeChip('اقرأ النص الكامل',
                              icon: Icons.text_fields_rounded),
                      ]),
                    ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}
