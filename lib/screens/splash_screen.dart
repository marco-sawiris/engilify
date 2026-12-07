import 'package:flutter/material.dart';

/// شاشة البداية: الصورة اللي اعتمدها ماركو (١٠٨٠×٢٣٤٠) بتغطي الشاشة كلها.
/// الاسم والوصف والعداد وشريط التحميل في نفس مكانهم وأحجامهم بالظبط زي السبلاش
/// القديمة — التخطيط نفسه ما اتغيرش، اللي اتغير الصورة بس.
/// الصورة القديمة محفوظة في assets/splash/splash_old.png.
const String splashImageAsset = 'assets/splash/splash_main.jpg';
/// مسار AssetSource (من غير assets/) للنغمة؛ بتتبدل بملف بنفس الاسم.
const String splashSoundAsset = 'audio/splash_bells.mp3';
const _blue = Color(0xFF267AFF);

class SplashScreen extends StatelessWidget {
  /// 0..1 — قيمة التحميل الفعلية.
  final double progress;

  /// تعتيم فوق وتحت عشان النص يتقرا. الطبقة السفلية اتقوّت في صورة ماركو الجديدة
  /// لأن ورق الكتاب الدهبي بيعدي من نص الشاشة لتحت، والاسم كان واقع عليه.
  final bool scrim;

  const SplashScreen({super.key, this.progress = 0, this.scrim = true});

  @override
  Widget build(BuildContext context) {
    final v = progress.clamp(0.0, 1.0);
    final pct = (v * 100).round();
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        // الصورة بنسبة الشاشة بالظبط (١٠٨٠×٢٣٤٠)، فمفيش قص ولا تكبير وقت التشغيل.
        Builder(builder: (context) {
          // بنفكّ الصورة على عرض الشاشة بس، مش بأي مقاس أعلى.
          final px = (MediaQuery.sizeOf(context).width *
                  MediaQuery.devicePixelRatioOf(context))
              .round();
          return Image.asset(splashImageAsset,
              cacheWidth: px,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              filterQuality: FilterQuality.high);
        }),
        if (scrim)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x99000000), Color(0x00000000), Color(0x59000000), Color(0xE6000000)],
                stops: [0.0, 0.22, 0.50, 0.92],
              ),
            ),
          ),
        SafeArea(
          child: Column(children: [
            const Spacer(flex: 100),
            const Text('إنجىلى فاى',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: 0)),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text('كل ما يجمعك بالكتاب المقدس،\nفي مكان واحد',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 16, fontWeight: FontWeight.w300, height: 1.5)),
            ),
            const Spacer(flex: 2),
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
            const SizedBox(height: 24),
          ]),
        ),
      ]),
    );
  }
}
