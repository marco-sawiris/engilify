import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// شاشة البداية بالصورة الواقعية: صورة الموبايل اللي هو إنجيل،
/// وفوقها الآية في كارت زجاجي، والاسم تحت، وشريط تحميل واحد بس.

const Color _navy = Color(0xFF030711);
const Color _cyan = Color(0xFF20C7E8);

class SplashPhoto extends StatelessWidget {
  const SplashPhoto({
    super.key,
    required this.image,
    required this.verse,
    required this.reference,
    this.accent = _cyan,
    this.progress = 0.42,
  });

  final ImageProvider image;
  final String verse;
  final String reference;
  final Color accent;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _navy,
      body: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;
        return Stack(fit: StackFit.expand, children: [
          Image(image: image, fit: BoxFit.cover),
          // تعتيم متدرج: غامق فوق وتحت عشان النص يبان، والموبايل نفسه فاضل واضح
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xB3030711),
                  Color(0x4D030711),
                  Color(0x14030711),
                  Color(0xAA030711),
                  Color(0xF0030711),
                ],
                stops: [0.0, 0.16, 0.40, 0.60, 1.0],
              ),
            ),
          ),
          // الآية في كارت زجاجي
          Positioned(
            top: h * 0.255,
            left: w * 0.085,
            right: w * 0.085,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(w * 0.058),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: w * 0.055, vertical: h * 0.021),
                  decoration: BoxDecoration(
                    color: _navy.withValues(alpha: 0.42),
                    borderRadius: BorderRadius.circular(w * 0.058),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16), width: 1),
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(
                      verse,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          color: const Color(0xFFF4FAFF),
                          fontSize: w * 0.049,
                          fontWeight: FontWeight.w600,
                          height: 1.75),
                    ),
                    SizedBox(height: h * 0.012),
                    Text(
                      reference,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          color: accent,
                          fontSize: w * 0.029,
                          fontWeight: FontWeight.w600),
                    ),
                  ]),
                ),
              ),
            ),
          ),
          Positioned(
            top: h * 0.615,
            left: 0,
            right: 0,
            child: Text('إنجيلي فاي',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                    fontFamily: 'Cairo',
                    color: Colors.white,
                    fontSize: w * 0.078,
                    fontWeight: FontWeight.w800,
                    height: 1.1)),
          ),
          Positioned(
            top: h * 0.672,
            left: 0,
            right: 0,
            child: Text('كل ما يجمعك بالكتاب المقدس،\nفي مكان واحد',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                    fontFamily: 'Cairo',
                    color: Colors.white.withValues(alpha: 0.80),
                    fontSize: w * 0.034,
                    fontWeight: FontWeight.w300,
                    height: 1.6)),
          ),
          Positioned(
            top: h * 0.905,
            left: w * 0.19,
            right: w * 0.19,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}
