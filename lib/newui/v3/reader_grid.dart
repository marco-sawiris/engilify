import 'package:flutter/material.dart';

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
  });

  final List<String> names;
  final String? selected;
  final ValueChanged<String> onPick;
  final int perRow;
  final double avatarSize;
  final double tileHeight;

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
    return V3Pressable(
      radius: 14,
      onTap: () => onPick(name),
      builder: (pressed) => Container(
        height: tileHeight,
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: on
              ? V3.cyan.withValues(alpha: pressed ? 0.30 : 0.20)
              : Colors.white.withValues(alpha: pressed ? 0.16 : 0.11),
          border: Border.all(
            color: on
                ? V3.cyan.withValues(alpha: 0.9)
                : Colors.white.withValues(alpha: 0.18),
            width: on ? 1.4 : 1,
          ),
        ),
        // الصورة والاسم في سطر واحد: الصورة على اليمين والاسم جنبها
        // (ماركو ٢٢/١٢: «خلي الصورة والاسم في سطر واحد»).
        child: Row(children: [
          ReaderAvatar(name: name, size: avatarSize),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // سطرين بدل سطر واحد: الاسم بيطول جنب الصورة ومش بيتقص
                // (ماركو ٢٢/١٢: «برسوم القمص إ...»).
                Text(name,
                    maxLines: 3,
                    textAlign: TextAlign.start,
                    overflow: TextOverflow.ellipsis,
                    style: V3.ui(
                        11.5, on ? FontWeight.w700 : FontWeight.w600,
                        on ? V3.cyan : V3.ink, h: 1.25)),
                if (footer?.call(name) != null) ...[
                  const SizedBox(height: 3),
                  footer!(name)!,
                ],
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
