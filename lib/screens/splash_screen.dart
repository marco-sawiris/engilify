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
  const SplashScreen({super.key, this.progress = 0});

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
        // تعتيم خفيف فوق وتحت بس، عشان الاسم والعداد يبانوا على الخشب.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xC7000000), Color(0x00000000), Color(0x00000000), Color(0xE6000000)],
              stops: [0.0, 0.24, 0.60, 1.0],
            ),
          ),
        ),
        SafeArea(
          child: Column(children: [
            SizedBox(height: h * 0.085),
            const Text('إنجيلى فاى',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: 0)),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text('كل ما يجمعك بالكتاب المقدس،\nفي مكان واحد',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 16, fontWeight: FontWeight.w300, height: 1.5)),
            ),
            const Spacer(),
            Padding(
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
            ),
            const SizedBox(height: 44),
          ]),
        ),
      ]),
    );
  }
}
