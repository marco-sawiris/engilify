import 'package:flutter/material.dart';

import '../../glass_core/glass_core.dart';

import '../../reader_images.dart' show ReaderAvatar;
import 'v3.dart';

/// شبكة قراء: ٢ في السطر بكروت أعرض (ماركو ٢٢/١٢: «كل ٢ في صف وعروض»)،
/// صورة القارئ فوق واسمه تحتها، والمختار لبني.
/// ماركو ٢٢/١٢: «خليهم شبكة زي الفيديو بجانب بعض» — نفس الفكرة في شيت
/// الأجبية وشيت الإصحاح.
class V3ReaderGrid extends StatelessWidget {
  const V3ReaderGrid({
    super.key,
    required this.names,
    required this.selected,
    required this.onPick,
    this.perRow = 2,
    this.avatarSize = 44,
    this.tileHeight = 88,
    this.footer,
    this.card = false,
  });

  final List<String> names;
  final String? selected;
  final ValueChanged<String> onPick;
  final int perRow;
  final double avatarSize;
  final double tileHeight;

  /// true = كارت مستطيل بزوايا مدوّرة، الصورة دايرية في النص فوق والاسم
  /// تحتها في النص (شيت الأجبية — سكرين ماركو ٢٢/١٢).
  final bool card;

  /// سطر إضافي تحت الاسم جوه الكارت (زي «تحميل») — بيرجع null لو مش محتاج.
  final Widget? Function(String name)? footer;

  @override
  Widget build(BuildContext context) {
    const gap = 8.0;
    if (names.isEmpty) return const SizedBox.shrink();
    final rows = <Widget>[];
    for (var i = 0; i < names.length; i += perRow) {
      final end = i + perRow > names.length ? names.length : i + perRow;
      final row = names.sublist(i, end);
      final cells = <Widget>[
        for (var k = 0; k < row.length; k++) ...[
          if (k > 0) const SizedBox(width: gap),
          Expanded(child: _tile(row[k])),
        ],
        // الصف الناقص بيتحاذى لبداية السطر بدل ما يتوسّط (زي شبكة الخلفيات).
        for (var k = row.length; k < perRow; k++) ...[
          const SizedBox(width: gap),
          const Expanded(child: SizedBox.shrink()),
        ],
      ];
      // كل الصفوف بنفس الارتفاع بالظبط (مش ارتفاع المحتوى).
      rows.add(SizedBox(
          height: tileHeight + 2, child: Row(children: cells)));
      if (end < names.length) rows.add(const SizedBox(height: gap));
    }
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(mainAxisSize: MainAxisSize.min, children: rows),
    );
  }

  Widget _tile(String name) {
    final on = name == selected;
    final f = footer?.call(name);
    if (card) {
      return V3Pressable(
        glass: false,
        radius: GlassTokens.buttonRadius,
        onTap: () => onPick(name),
        builder: (pressed) => Container(
          height: tileHeight,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GlassTokens.buttonRadius),
            color: on
                ? V3.cyan.withValues(alpha: pressed ? 0.26 : 0.16)
                : Colors.white.withValues(alpha: pressed ? 0.14 : 0.06),
            border: Border.all(
              color: on ? V3.cyan : Colors.white.withValues(alpha: 0.18),
              width: on ? 1.4 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ReaderAvatar(name: name, size: avatarSize),
              const SizedBox(height: 8),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: V3.ui(11.5, on ? FontWeight.w700 : FontWeight.w600,
                    on ? V3.cyan : V3.ink, h: 1.2),
              ),
            ],
          ),
        ),
      );
    }
    // حبة صغيرة زي صورة ماركو (٢٢/١٢): صورة دايرية صغيرة في آخر الحبة على
    // اليمين، والاسم على شمالها في سطر واحد، والاسم الطويل خطه بيصغر مش
    // سطرين. المختار: حد لبني والاسم لبني.
    final r = tileHeight / 2;
    return V3Pressable(
      glass: false,
      radius: r,
      onTap: () => onPick(name),
      builder: (pressed) => Container(
        height: tileHeight,
        padding: EdgeInsets.symmetric(horizontal: V3.h(6)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r),
          color: on
              ? V3.cyan.withValues(alpha: pressed ? 0.26 : 0.16)
              : Colors.white.withValues(alpha: pressed ? 0.14 : 0.06),
          border: Border.all(
            color: on ? V3.cyan : Colors.white.withValues(alpha: 0.18),
            width: on ? 1.4 : 1,
          ),
        ),
        child: Row(children: [
          ReaderAvatar(name: name, size: avatarSize),
          SizedBox(width: V3.h(10)),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(name,
                  maxLines: 1,
                  softWrap: false,
                  // اسم القارئ أكبر وبولد (ماركو ٢٣/١٢). الحبة ارتفاعها
                  // قصير، فالخط الكبير بيتصغّر لوحده لو الاسم طويل
                  // (FittedBox) — سطر واحد من غير قص.
                  // الحجم هنا بالبكسل الحقيقي: V3.ui بتضرب في 0.8،
                  // فبنرجّع المقاس بعدها لـ ١٤ فعلي (وإلا يفضل صغير زي
                  // ما ماركو شافه: «الخط مش بولد»). الوزن ٨٠٠ (Cairo
                  // ExtraBold) عشان الفرق يبان مش مجرد رقم في الكود.
                  style: V3.ui(14, FontWeight.w800, on ? V3.cyan : V3.ink,
                          h: 1.15)
                      .copyWith(fontSize: 14)),
            ),
          ),
          if (f != null) ...[
            SizedBox(width: V3.h(4)),
            f,
          ],
        ]),
      ),
    );
  }
}
