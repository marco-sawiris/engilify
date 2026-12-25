import 'package:flutter/material.dart';

/// «المعلم» كبادئة أصغر قبل الاسم الكبير (ماركو ٢٥/١٢).
/// الاسم الكامل في البيانات يفضل زي ما هو («المعلم إبراهيم عياد») —
/// التقسيم ده للعرض بس، عشان الاسم الكبير يبان من غير ما يتقطع.
const String kReaderNamePrefix = 'المعلم ';

/// نسبة حجم البادئة من حجم الاسم.
const double kReaderNamePrefixScale = 0.78;

/// ستايل البادئة: أصغر شوية وأخف من الاسم.
TextStyle readerNamePrefixStyle(TextStyle s) => s.copyWith(
      fontSize: (s.fontSize ?? 14) * kReaderNamePrefixScale,
      fontWeight: FontWeight.w600,
    );

/// اسم القارئ جاهز للعرض: لو بيبدأ بـ«المعلم» بتتكتب أصغر والباقي كبير.
Widget readerNameText(
  String name, {
  required TextStyle style,
  TextAlign textAlign = TextAlign.start,
  int maxLines = 1,
  bool softWrap = false,
  TextOverflow overflow = TextOverflow.ellipsis,
}) {
  if (!name.startsWith(kReaderNamePrefix)) {
    return Text(
      name,
      maxLines: maxLines,
      softWrap: softWrap,
      overflow: overflow,
      textAlign: textAlign,
      textDirection: TextDirection.rtl,
      style: style,
    );
  }
  return Text.rich(
    TextSpan(children: [
      TextSpan(text: kReaderNamePrefix, style: readerNamePrefixStyle(style)),
      TextSpan(text: name.substring(kReaderNamePrefix.length)),
    ]),
    maxLines: maxLines,
    softWrap: softWrap,
    overflow: overflow,
    textAlign: textAlign,
    textDirection: TextDirection.rtl,
    style: style,
  );
}
