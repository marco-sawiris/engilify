import 'package:flutter/material.dart';

import 'v3.dart';

/// شاشة القراءات اليومية: هيدر بالتاريخ القبطي + سيجمنت القطمارس/السنكسار
/// + كارت السنكسار + صفوف القطمارس.
class V3Readings extends StatelessWidget {
  final String title;
  final String sub;
  final int tab; // 0 = السنكسار، 1 = القطمارس
  /// مدخلات السنكسار: (العنوان، النص). اليوم ممكن يكون فيه أكتر من قديس
  /// (ماركو ٢٤/١٢)، فبيتعرضوا ورا بعض بالترتيب.
  final List<(String, String)> saints;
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
    this.saints = const [
      (
        'تذكار نياحة القديس تكلا هيمانوت الحبشي',
        'في مثل هذا اليوم، تُذكارُ نياحة القدّيس العظيم الأنبا تكلا هيمانوت الحبشيّ. كان رجلًا مُمتلئًا من النعمة والروح القدس، جال مُبشِّرًا…'
      ),
    ],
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
                  // تابات زجاج من غير إطار خارجي (ماركو ٢٤/١٢): كل تاب زر
                  // زجاج لوحده زي تابات «العهد القديم/الجديد» في الأسفار.
                  V3ClaudeSeg(
                    items: const ['السنكسار', 'القطمارس'],
                    active: tab,
                    glass: true,
                    onPick: onTab,
                  ),
                  const SizedBox(height: 16),
                  // كل تاب بيعرض قسمه بس (ماركو ٢٤/١٢): السنكسار لوحده،
                  // والقطمارس لوحده.
                  if (tab == 0) ...[
                  // عنوان القسم في وسط النص (ماركو ٢٤/١٢).
                  Center(
                      child: Text('السنكسار',
                          style: V3.ui(15.5, FontWeight.w700, V3.ink))),
                  const SizedBox(height: 10),
                  // كارت السنكسار مسطّح مش زجاج (ماركو ٢١/١٢).
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                            color: V3.veil(0.07),
                            width: 0.8),
                      ),
                    ),
                    child: Column(children: [
                      // كل قديس: عنوانه وتحته نصه، ورا بعض بالترتيب (ماركو ٢٤/١٢).
                      for (var si = 0; si < saints.length; si++) ...[
                        if (si > 0) const SizedBox(height: 14),
                        // عنوان القديس في وسط النص وباللون السماوي (ماركو ٢٤/١٢).
                        Center(
                          child: Text(saints[si].$1,
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: V3.ui(15, FontWeight.w800, V3.cyan, h: 1.45)),
                        ),
                        if (saints[si].$2.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          // النص كامل زي الأول — القص كان على العنوان مش عليه
                          // (تصحيح ماركو ٢١/١٢).
                          Text(saints[si].$2,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.rtl,
                              style: V3.scripture.copyWith(fontSize: 16.5, height: 1.85)),
                        ],
                      ],
                      const SizedBox(height: 10),
                      V3Pressable(
                        onTap: onSaint,
                        builder: (p) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: V3.cyan),
                          const SizedBox(width: 4),
                          Text('قراءة السيرة كاملة', style: V3.ui(11.5, FontWeight.w600, V3.cyan)),
                        ]),
                      ),
                      ),
                    ]),
                  ),
                  ],
                  if (tab == 1) ...[
                  Center(
                      child: Text('القطمارس',
                          style: V3.ui(15.5, FontWeight.w700, V3.ink))),
                  const SizedBox(height: 10),
                  for (var ri = 0; ri < readings.length; ri++) ...[
                    _V3ReadingRow(
                      name: readings[ri].$1,
                      ref: readings[ri].$2,
                      hasText: readings[ri].$3,
                      last: ri == readings.length - 1,
                      onOpen: onReading == null ? null : () => onReading!(ri),
                    ),
                    const SizedBox(height: 8),
                  ],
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

/// صف قراءة في القطمارس: الاسم كامل على سطر واحد من غير نقط، والمرجع
/// («مزامير ١٣٢: ٩…») بيظهر تحت الاسم لما تدوس على الصف (ماركو ٢٤/١٢:
/// «مزمور العشية مقطوعة… خليها لو دوست عليها يبان السطر اللي تحته»).
/// الشيب «اقرأ النص الكامل» هو اللي بيفتح القراءة، عشان الدوسة على الصف
/// بقت بتفتح المرجع.
class _V3ReadingRow extends StatefulWidget {
  const _V3ReadingRow({
    required this.name,
    required this.ref,
    required this.hasText,
    this.onOpen,
    this.last = false,
  });

  final String name;
  final String ref;
  final bool hasText;
  final VoidCallback? onOpen;
  final bool last;

  @override
  State<_V3ReadingRow> createState() => _V3ReadingRowState();
}

class _V3ReadingRowState extends State<_V3ReadingRow> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final showRef = _open && widget.ref.isNotEmpty;
    return V3Pressable(
      glass: false,
      onTap: () => setState(() => _open = !_open),
      builder: (p) => V3ListRow(
        pressed: p,
        // مفيش فاصل تحت آخر قراءة (ماركو ٢٤/١٢).
        showDivider: !widget.last,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(children: [
          Icon(_open ? Icons.keyboard_arrow_down_rounded : Icons.chevron_left_rounded,
              size: 20, color: V3.ink3),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // الاسم لوحده على سطر كامل — مفيش نقط قطع.
                Text(western(widget.name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: V3.ui(13, FontWeight.w700, V3.ink)),
                if (showRef) ...[
                  const SizedBox(height: 4),
                  Text(formatRef(widget.ref),
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          // الشيب بس للقراءات اللي عندها نص مخزّن (ماركو ٢١/١٢)، وهو اللي
          // بيفتح القراءة بعد ما الصف بقى بيفتح المرجع.
          if (widget.hasText)
            GestureDetector(
              onTap: widget.onOpen,
              child: const V3ClaudeChip('اقرأ النص الكامل',
                  icon: Icons.text_fields_rounded),
            ),
        ]),
      ),
    );
  }
}
