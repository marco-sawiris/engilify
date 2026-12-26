import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'v3.dart';

/// البار العلوي المشترك بين قارئ الكتاب المقدس وصفحة قراية الحكاية —
/// نفس المكوّن ونفس الترتيب ونفس الارتفاع (ماركو ٢٦/١٢: «زي البار العلوي
/// بتاع الكتاب المقدس»): زرار رجوع، بار زجاج جواه خانتين اختيار بينهم
/// فاصل، وزرار على اليمين.
class V3ReaderTopBar extends StatelessWidget {
  final String label1;
  final IconData icon1;
  final VoidCallback? onTap1;
  final String label2;
  final IconData icon2;
  final VoidCallback? onTap2;
  final VoidCallback? onBack;
  final IconData trailingIcon;
  final VoidCallback? onTrailing;
  final bool trailingOn;

  const V3ReaderTopBar({
    super.key,
    required this.label1,
    required this.label2,
    this.icon1 = Icons.menu_book_rounded,
    this.icon2 = Icons.tag_rounded,
    this.onTap1,
    this.onTap2,
    this.onBack,
    this.trailingIcon = Icons.bookmark_border_rounded,
    this.onTrailing,
    this.trailingOn = false,
  });

  Widget _headBtn(IconData icon, VoidCallback? onTap, {bool on = false}) =>
      V3Pressable(
        glass: false,
        radius: 8,
        onTap: onTap,
        builder: (pressed) => Container(
          width: V3.h(46),
          height: V3.h(46),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: on
                ? V3.cyan.withValues(alpha: 0.16)
                : pressed
                    ? V3.veil(0.13)
                    : V3.veil(0.07),
            border: Border.all(
                color: on ? V3.cyan : V3.veil(0.18), width: 1),
          ),
          child: Icon(icon, size: V3.h(24), color: V3.cyan),
        ),
      );

  Widget _bar({required Widget child, EdgeInsets? padding}) => ClipRRect(
        borderRadius: BorderRadius.circular(V3.h(14)),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: padding ??
                EdgeInsets.symmetric(horizontal: V3.h(8), vertical: V3.h(5)),
            decoration: BoxDecoration(
              color: V3.onLight ? V3.bar : V3.veil(0.06),
              borderRadius: BorderRadius.circular(V3.h(14)),
              border: Border.all(
                  color: V3.onLight ? V3.line : V3.veil(0.12), width: 0.8),
            ),
            child: child,
          ),
        ),
      );

  Widget get _sep => Container(
      width: 0.8, height: V3.h(18), color: V3.veil(0.16));

  Widget _fitOneLine(String text, Color color) =>
      LayoutBuilder(builder: (context, c) {
        var size = 12.5;
        while (size > 10.0) {
          final tp = TextPainter(
            text: TextSpan(
                text: text, style: V3.ui(size, FontWeight.w700, color)),
            maxLines: 1,
            textDirection: TextDirection.rtl,
          )..layout();
          final w = tp.width;
          tp.dispose();
          if (w <= c.maxWidth) break;
          size -= 0.5;
        }
        return Text(text,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: V3.ui(size, FontWeight.w700, color));
      });

  Widget _cell(String label, IconData icon, VoidCallback? onTap) {
    return V3Pressable(
      glass: false,
      radius: 10,
      onTap: onTap,
      builder: (pressed) => Container(
        height: V3.h(34),
        padding: EdgeInsets.symmetric(horizontal: V3.h(4)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: pressed ? V3.veil(0.10) : Colors.transparent,
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: V3.h(15), color: V3.cyan),
          SizedBox(width: V3.h(5)),
          Flexible(child: _fitOneLine(label, V3.cyan)),
          SizedBox(width: V3.h(1)),
          Icon(Icons.keyboard_arrow_down_rounded,
              size: V3.h(16), color: V3.cyan),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _headBtn(Icons.chevron_left_rounded, onBack),
      const SizedBox(width: 10),
      Expanded(
        child: _bar(
          padding: EdgeInsets.symmetric(horizontal: V3.h(4), vertical: V3.h(3)),
          child: Row(children: [
            Expanded(flex: 4, child: _cell(label1, icon1, onTap1)),
            _sep,
            Expanded(flex: 2, child: _cell(label2, icon2, onTap2)),
          ]),
        ),
      ),
      const SizedBox(width: 10),
      _headBtn(trailingIcon, onTrailing, on: trailingOn),
    ]);
  }
}
