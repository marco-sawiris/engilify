import 'package:flutter/material.dart';
import 'dart:ui' as ui;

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
    required this.fontSize,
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

  /// حجم خط النص — بيتحدد بيه ارتفاع المستطيل حوالين جسم الكلمة
  /// (التشكيل فوق والذيل تحت).
  final double fontSize;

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
              fontSize: fontSize,
              scaler: MediaQuery.textScalerOf(c),
            ),
          ),
        ),
        child,
      ]);
    });
  }

  /// بداية ونهاية الكلمة في النص (نفس تقسيم الـspan: split(' '))،
  /// مقصوصة من أي مسافة في الطرفين — المستطيل يبدأ من أول حرف فعلي
  /// (ماركو ٢٥/١٢: «فجايب سبيس من الكلمة اللي قبلها»).
  static (int, int)? wordRange(String text, int word) {
    final parts = text.split(' ');
    if (word < 0 || word >= parts.length) return null;
    var off = 0;
    for (var i = 0; i < word; i++) {
      off += parts[i].length + 1;
    }
    var start = off;
    var end = off + parts[word].length;
    while (start < end && _isSpace(text.codeUnitAt(start))) {
      start++;
    }
    while (end > start && _isSpace(text.codeUnitAt(end - 1))) {
      end--;
    }
    if (end <= start) return null;
    return (start, end);
  }

  static bool _isSpace(int c) =>
      c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D || c == 0xA0;
}

class _BoxPainter extends CustomPainter {
  _BoxPainter({
    required this.span,
    required this.start,
    required this.end,
    required this.color,
    required this.radius,
    required this.fontSize,
    required this.scaler,
  });

  final TextSpan span;
  final int start;
  final int end;
  final Color color;
  final double radius;
  final double fontSize;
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
    // BoxWidthStyle.max: الصناديق بتاخد العرض الكامل للحروف (بما فيها
    // التشكيل والوصلات) — من غيرها التحديد بيقصر عن آخر الكلمة (ماركو ٢٥/١٢).
    final boxes = tp.getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: end),
        boxWidthStyle: ui.BoxWidthStyle.tight);
    if (boxes.isEmpty) return;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    // الكلمة ممكن ترجع أكتر من صندوق (تشكيل/أجزاء الحروف): بنلمّهم سطر
    // سطر في صندوق واحد بدل ما نرسم صناديق منفصلة.
    // العرض: من صناديق الكلمة نفسها (union لكل سطر) — الحدود على أول حرف
    // وآخر حرف بالظبط. الارتفاع: من خط الأساس بتاع السطر، بارتفاع جسم
    // الحروف + التشكيل فوق + ذيل الحروف تحت، عشان المستطيل يبقى حاضن
    // الكلمة مش السطر كله (ماركو ٢٥/١٢: «التحديد بالضبط»).
    final lines = tp.computeLineMetrics();
    double baselineFor(Rect r) {
      final mid = (r.top + r.bottom) / 2;
      for (final l in lines) {
        if (mid >= l.baseline - l.ascent && mid <= l.baseline + l.descent) {
          return l.baseline;
        }
      }
      return r.center.dy + fontSize * 0.35;
    }

    final sorted = [...boxes]..sort((a, b) => a.top.compareTo(b.top));
    var left = sorted.first.left;
    var right = sorted.first.right;
    var base = baselineFor(Rect.fromLTRB(
        sorted.first.left, sorted.first.top, sorted.first.right, sorted.first.bottom));
    void flush() {
      // هامش أفقي صغير جدًا (٪٤ من حجم الخط) عشان الحرف الأول/الأخير
      // ما يتقصّش، مش أكتر — التحديد يفضل على حدود الكلمة (ماركو ٢٥/١٢).
      final padX = fontSize * 0.02;
      final rect = Rect.fromLTRB(left - padX, base - fontSize * 0.95,
          right + padX, base + fontSize * 0.55);
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(radius)), paint);
    }

    for (final b in sorted.skip(1)) {
      final bl = baselineFor(Rect.fromLTRB(b.left, b.top, b.right, b.bottom));
      if ((bl - base).abs() < 1) {
        // نفس السطر: نوسّع الحدود الأفقية بس.
        if (b.left < left) left = b.left;
        if (b.right > right) right = b.right;
      } else {
        flush();
        left = b.left;
        right = b.right;
        base = bl;
      }
    }
    flush();
  }

  @override
  bool shouldRepaint(_BoxPainter old) =>
      old.start != start ||
      old.end != end ||
      old.color != color ||
      old.radius != radius;
}
