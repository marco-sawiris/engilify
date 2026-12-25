import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;

/// مستطيل شفاف حوالين الكلمة الحالية، بكيرف بلغة التطبيق (ماركو ٢٥/١٢:
/// «الحواف تبقى كيرف زي الأبلكيشن بالكامل بس مش كيرف عالي»).
///
/// [TextStyle.background] بيرسم مستطيل حاد مفيش طريقة تدوّره، فالرسم هنا
/// بـ[CustomPainter] ورا النص.
///
/// الحدود (ماركو ٢٥/١٢: «التحديد جاي من بعد الكتابة وواخد تقريبًا التاء
/// المربوطة»): مبنحسبهاش بتخطيط تاني للنص — التخطيط التاني بيطلع مزحوط
/// عن النص المرسوم فعلاً، فالمستطيل كان بيتقدّم ناحية الكلمة اللي قبله.
/// بناخد الحدود من النص المرسوم نفسه: [RenderEditable] بتاع النص بيدينا
/// مكان المؤشّر (caret) عند أول الكلمة وآخرها، والمستطيل بيقف عليهم
/// بالظبط — نفس الحدود اللي التطبيق بيستخدمها في التحديد.
class V3WordBox extends StatefulWidget {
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

  /// نفس الـspan اللي بيتعرض (لحساب مكان الكلمة لو النص لسه مش مرسوم).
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
  State<V3WordBox> createState() => _V3WordBoxState();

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

class _V3WordBoxState extends State<V3WordBox> {
  final GlobalKey _anchor = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (c, cons) {
      final range = V3WordBox.wordRange(widget.text, widget.word);
      if (range == null) return widget.child;
      return Stack(children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _BoxPainter(
              span: widget.span,
              start: range.$1,
              end: range.$2,
              color: widget.color,
              radius: widget.radius,
              fontSize: widget.fontSize,
              scaler: MediaQuery.textScalerOf(c),
              anchor: _anchor,
            ),
          ),
        ),
        KeyedSubtree(key: _anchor, child: widget.child),
      ]);
    });
  }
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
    required this.anchor,
  });

  final TextSpan span;
  final int start;
  final int end;
  final Color color;
  final double radius;
  final double fontSize;
  final TextScaler scaler;

  /// مفتاح النص المرسوم — بنوصل منه لـ[RenderEditable].
  final GlobalKey anchor;

  /// حدود الكلمة من النص المرسوم نفسه (أو null لو لسه مش متاح).
  Rect? _realBox() {
    final ctx = anchor.currentContext;
    if (ctx == null) return null;
    final root = ctx.findRenderObject();
    if (root is! RenderBox) return null;
    RenderEditable? ed;
    void find(Element e) {
      if (ed != null) return;
      final ro = e.renderObject;
      if (ro is RenderEditable) {
        ed = ro;
        return;
      }
      e.visitChildren(find);
    }

    ctx.visitChildElements(find);
    final editable = ed;
    if (editable == null) return null;
    if (!editable.hasSize) return null;
    final a = editable.getLocalRectForCaret(TextPosition(offset: start));
    final b = editable.getLocalRectForCaret(TextPosition(offset: end));
    // الإحداثيات بتاعة الـeditable؛ بنحوّلها لإحداثيات الستاك (اللي
    // المستطيل بيترسم فيها).
    final delta = editable.localToGlobal(Offset.zero) -
        root.localToGlobal(Offset.zero);
    final left = (a.left < b.left ? a.left : b.left) + delta.dx;
    final right = (a.left > b.left ? a.left : b.left) + delta.dx;
    final top = a.top + delta.dy;
    final bottom = a.bottom + delta.dy;
    if (right - left < 0.5) return null;
    return Rect.fromLTRB(left, top, right, bottom);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    // هامش صغير جدًا حوالين حدود الكلمة عشان الحرف ما يتقصّش.
    const padX = 0.8;

    // خط الأساس: من مقاييس السطر (نفس الستايل والارتفاع) مربوط بأعلى
    // الصندوق الحقيقي — عشان المستطيل يتوسّط الكلمة رأسيًا من أول التشكيل
    // لآخر نازل تحت الحروف (ماركو ٢٥/١٢: «المربع يكون في النص»).
    final tp = TextPainter(
      text: span,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.start,
      textScaler: scaler,
      textWidthBasis: TextWidthBasis.parent,
    )..layout(maxWidth: size.width);
    final lines = tp.computeLineMetrics();

    final real = _realBox();
    if (real != null) {
      final mid = real.top + 1;
      double? base;
      for (final l in lines) {
        final top = l.baseline - l.ascent;
        if (mid >= top - 1 && mid <= l.baseline + l.descent + 1) {
          base = real.top + l.ascent;
          break;
        }
      }
      base ??= real.top + fontSize * 0.9;
      final rect = Rect.fromLTRB(real.left - padX, base - fontSize * 0.94,
          real.right + padX, base + fontSize * 0.38);
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(radius)), paint);
      return;
    }

    // احتياطي (النص لسه مش مرسوم): تخطيط مطابق وناخد صندوق الكلمة.
    final boxes = tp.getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: end),
        boxWidthStyle: ui.BoxWidthStyle.tight);
    if (boxes.isEmpty) return;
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
    var base = baselineFor(Rect.fromLTRB(sorted.first.left, sorted.first.top,
        sorted.first.right, sorted.first.bottom));
    void flush() {
      final rect = Rect.fromLTRB(left - padX, base - fontSize * 0.95,
          right + padX, base + fontSize * 0.55);
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(radius)), paint);
    }

    for (final b in sorted.skip(1)) {
      final bl = baselineFor(Rect.fromLTRB(b.left, b.top, b.right, b.bottom));
      if ((bl - base).abs() < 1) {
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
