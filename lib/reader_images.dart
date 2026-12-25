import 'package:flutter/material.dart';

import 'tracks.dart';

/// صور القراء: مصدر واحد للربط بين اسم القارئ وصورته.
/// كانت الخريطة خاصة جوّه newui/hub.dart، واتنقلت هنا عشان شاشة القراءة
/// وشيت قارئ الأجبية يستخدموها من غير نسخة تانية تختلف مع الوقت.
/// الصور التسعة كلها من شغل ماركو بنفس الستايل (١٧/١٢).
const Map<String, String> kReaderImages = <String, String>{
  kReaderBarsoumName: 'assets/img/reader_barsoum.jpg',
  kReaderNosshyName: 'assets/img/nasshi.jpg',
  kReaderDramaName: 'assets/img/reader_drama.png',
  kReaderOnav: 'assets/img/reader_onav.jpg',
  'بولس ملاك': 'assets/img/reader_boles.jpg',
  'عادل ماهر': 'assets/img/reader_adel.jpg',
  'فريق الشهيد العظيم أبو فام': 'assets/img/reader_abofam.jpg',
  'جرجس فلتاؤس': 'assets/img/reader_gergis.jpg',
  'ساتر ميخائيل': 'assets/img/reader_sater.jpg',
  kReaderIbrahimMarkName: 'assets/img/reader_ayad.jpg',
};

/// صورة كارت القارئ العريضة (٣:٢ — ٤٧٤×٢٧٦ زي كارت القرّاء). اللي مش
/// عنده صورة عريضة بيرجع للمربعة.
const Map<String, String> kReaderCardImages = <String, String>{
  kReaderIbrahimMarkName: 'assets/img/reader_ayad_card.png',
};

String readerCardImage(String name) =>
    kReaderCardImages[name] ?? readerImage(name);

/// صورة القارئ. الأسماء التسعة كلها مربوطة، فالرجوع لصورة برسوم
/// (زي ما الشاشة القديمة بتعمل) مش بيحصل عمليًا.
String readerImage(String name) =>
    kReaderImages[name] ?? 'assets/img/reader_barsoum.jpg';

/// دايرة صورة القارئ اللي بتتعرض جنب اسمه.
class ReaderAvatar extends StatelessWidget {
  final String name;
  final double size;
  const ReaderAvatar({super.key, required this.name, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: ClipOval(
        child: Image.asset(readerImage(name),
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox.shrink()),
      ),
    );
  }
}
