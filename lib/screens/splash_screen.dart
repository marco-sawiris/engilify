import 'package:flutter/material.dart';

/// شاشة البداية: الصورة اللي اعتمدها ماركو (١٠٨٠×٢٣٤٠) بتغطي الشاشة كلها،
/// وفوقها الاسم والوصف والعداد الحقيقي. الصورة القديمة محفوظة في
/// assets/splash/splash_old.png للرجوع لها لو احتجنا.
const String splashImageAsset = 'assets/splash/splash_main.jpg';
/// مسار AssetSource (من غير assets/) للنغمة؛ بتتبدل بملف بنفس الاسم.
const String splashSoundAsset = 'audio/splash_bells.mp3';
const _blue = Color(0xFF267AFF);

class SplashScreen extends StatelessWidget {
  /// 0..1 — قيمة التحميل الفعلية.
  final double progress;

  /// عرض/إخفاء النص والعداد — بيستخدمها الرندر عشان نقارن الشكلين.
  final bool showText;
  final bool showProgress;

  /// تعتيم خفيف فوق وتحت الصورة.
  final bool scrim;

  /// حزام غامق مدموج ورا النص عشان يتقرا على الخشب.
  final bool textBand;

  final double nameSize;
  final double taglineSize;

  const SplashScreen({
    super.key,
    this.progress = 0,
    this.showText = true,
    this.showProgress = true,
    this.scrim = true,
    this.textBand = true,
    this.nameSize = 42,
    this.taglineSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    final v = progress.clamp(0.0, 1.0);
    final pct = (v * 100).round();
    final h = MediaQuery.sizeOf(context).height;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        // الصورة بنسبة الشاشة بالظبط (١٠٨٠×٢٣٤٠)، فمفيش قص ولا تكبير وقت التشغيل.
        Image.asset(splashImageAsset,
            fit: BoxFit.cover, alignment: Alignment.topCenter, filterQuality: FilterQuality.high),
        if (scrim)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xA6000000), Color(0x00000000), Color(0x00000000), Color(0xCC000000)],
                stops: [0.0, 0.22, 0.62, 1.0],
              ),
            ),
          ),
        SafeArea(
          child: Column(children: [
            SizedBox(height: h * 0.075),
            if (showText) _textBlock(),
            const Spacer(),
            if (showProgress) _progressBlock(v, pct),
            const SizedBox(height: 44),
          ]),
        ),
      ]),
    );
  }

  Widget _textBlock() {
    final inner = Column(children: [
      Text('إنجيلي فاي',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: nameSize, fontWeight: FontWeight.w900, letterSpacing: 0)),
      const SizedBox(height: 12),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Text('كل ما يجمعك بالكتاب المقدس،\nفي مكان واحد',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xE6FFFFFF), fontSize: 20, fontWeight: FontWeight.w500, height: 1.5)),
      ),
    ]);
    if (!textBand) return inner;
    // حزام بعرض الشاشة كلها بيدوب من فوق ومن تحت، فمفيش حواف ظاهرة حواليه.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 26),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xB3000000), Color(0xB3000000), Color(0x00000000)],
          stops: [0.0, 0.30, 0.70, 1.0],
        ),
      ),
      child: inner,
    );
  }

  Widget _progressBlock(double v, int pct) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: Column(children: [
        Text('\u2066$pct%\u2069',
            textDirection: TextDirection.ltr,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
              value: v,
              minHeight: 4,
              backgroundColor: const Color(0x33FFFFFF),
              valueColor: const AlwaysStoppedAnimation(_blue)),
        ),
      ]),
    );
  }
}
