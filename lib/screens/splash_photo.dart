import 'package:flutter/material.dart';

/// شاشة البداية: صورة واقعية لموبايل هو إنجيل، وشاشته شغالة وباينة فيها صفحة
/// من الإنجيل نفسه. الاسم والوصف على الخلفية (مش فوق الموبايل)، وشريط تحميل واحد.

const Color _navy = Color(0xFF030711);
const Color _cyan = Color(0xFF20C7E8);

class SplashPhoto extends StatelessWidget {
  const SplashPhoto({
    super.key,
    required this.image,
    this.scrimTop = 0.70,
    this.nameTop = 0.745,
    this.taglineTop = 0.808,
    this.progressTop = 0.925,
    this.accent = _cyan,
    this.progress = 0.42,
  });

  final ImageProvider image;
  final double scrimTop;
  final double nameTop;
  final double taglineTop;
  final double progressTop;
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
          // تعتيم سفلي بس، عشان الموبايل وشاشته يفضلوا واضحين
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: const [
                  Color(0x00030711),
                  Color(0xCC030711),
                  Color(0xF2030711),
                ],
                stops: [scrimTop, (scrimTop + 1) / 2, 1.0],
              ),
            ),
          ),
          Positioned(
            top: h * nameTop,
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
            top: h * taglineTop,
            left: 0,
            right: 0,
            child: Text('كل ما يجمعك بالكتاب المقدس،\nفي مكان واحد',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                    fontFamily: 'Cairo',
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: w * 0.034,
                    fontWeight: FontWeight.w300,
                    height: 1.6)),
          ),
          Positioned(
            top: h * progressTop,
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
