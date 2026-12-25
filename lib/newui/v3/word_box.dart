import 'package:flutter/material.dart';

/// مستطيل شفاف حوالين الكلمة الحالية، بكيرف بلغة التطبيق (ماركو ٢٥/١٢:
/// «الحواف تبقى كيرف زي الأبلكيشن بالكامل بس مش كيرف عالي»).
///
/// [TextStyle.background] بيرسم مستطيل حاد مفيش طريقة تدوّره، فالرسم هنا
/// بـ[CustomPainter]: بنعمل تخطيط مطابق للنص المعروض وناخد صناديق الكلمة
/// الحالية بالظبط، ونرسم ورا النص rrect بكيرف.
class V3WordBox extends StatelessWidget {
  const V3WordBox({
    super.key,
    required this.span,
    required this.text,
    required this.word,
    required this.color,
    required this.radius,
    required this.child,
  });

  /// نفس الـspan اللي بيتعرض (عشان التخطيط يطابق بالظبط).
  final TextSpan span;

  /// النص المعروض (كلمات مفصولة بمسافة واحدة).
  final String text;

  /// فهرس الكلمة الحالية.
  final int word;

  final Color color;
  final double radius;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (c, cons) {
      final range = wordRange(text, word);
      if (range == null) return child;
      return Stack(children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _BoxPainter(
              span: span,
              start: range.$1,
              end: range.$2,
              color: color,
              radius: radius,
              scaler: MediaQuery.textScalerOf(c),
            ),
          ),
        ),
        child,
      ]);
    });
  }

  /// بداية ونهاية الكلمة في النص (نفس تقسيم الـspan: split(' ')).
  static (int, int)? wordRange(String text, int word) {
    final parts = text.split(' ');
    if (word < 0 || word >= parts.length) return null;
    var off = 0;
    for (var i = 0; i < word; i++) {
      off += parts[i].length + 1;
    }
    return (off, off + parts[word].length);
  }
}

class _BoxPainter extends CustomPainter {
  _BoxPainter({
    required this.span,
    required this.start,
    required this.end,
    required this.color,
    required this.radius,
    required this.scaler,
  });

  final TextSpan span;
  final int start;
  final int end;
  final Color color;
  final double radius;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: span,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.start,
      textScaler: scaler,
      textWidthBasis: TextWidthBasis.parent,
    )..layout(maxWidth: size.width);
    final boxes = tp.getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: end));
    if (boxes.isEmpty) return;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    for (final b in boxes) {
      final r = Rect.fromLTRB(b.left, b.top, b.right, b.bottom).inflate(2.0);
      canvas.drawRRect(
          RRect.fromRectAndRadius(r, Radius.circular(radius)), paint);
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) =>
      old.start != start ||
      old.end != end ||
      old.color != color ||
      old.radius != radius;
}
