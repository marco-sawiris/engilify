import 'dart:ui' show FontFeature, ImageFilter;

import 'package:flutter/material.dart';

import '../newui/v3/v3.dart' show V3GlassBox, V3Claude;

/// شاشة البداية: الصورة اللي اعتمدها ماركو (١٠٨٠×٢٣٤٠) بتغطي الشاشة كلها.
/// الاسم والوصف والعداد وشريط التحميل في نفس مكانهم وأحجامهم بالظبط زي السبلاش
/// القديمة — التخطيط نفسه ما اتغيرش، اللي اتغير الصورة بس.
/// الصورة القديمة محفوظة في assets/splash/splash_old.png.
const String splashImageAsset = 'assets/splash/splash_main_v4.jpg';
/// بيتغيّر وقت الرندر بس (اختيار خلفية تانية) — فاضي في التطبيق.
String splashImageOverride = '';
/// مسار AssetSource (من غير assets/) للنغمة؛ بتتبدل بملف بنفس الاسم.
const String splashSoundAsset = 'audio/splash_bells.mp3';
const _blue = Color(0xFF267AFF);
/// نفس أزرق التطبيق المعتمد (cyan في lib/app_state.dart) — اللون اللي بيستخدم
/// كـ accent في الواجهة كلها.
const Color _accentBlue = Color(0xFF20C7E8);
/// آية السبلاش: نص حقيقي من الكتاب المقدس في التطبيق (مزامير ١١٩:١٠٥).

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
        SplashBackdrop(image: splashImageOverride.isEmpty ? splashImageAsset : splashImageOverride),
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
            // كل حالة التحميل (الاسم والوصف والعداد) على كارت زجاج واحد.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              child: V3GlassBox(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                decoration: V3Claude.shell(radius: 26),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Engilify',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                    fontFamily: 'Cairo')),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text('كل ما يجمعك بالكتاب المقدس،\nفي مكان واحد',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Color(0xCCFFFFFF),
                      fontSize: 16,
                      fontWeight: FontWeight.w300,
                      height: 1.5,
                      fontFamily: 'Cairo')),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(children: [
                // عداد رقمي بس — مفيش خط تحميل.
                // العداد: نفس الوزن والحجم زي ما كانوا، أرقام بعرض ثابت (tabular)
                // عشان الرقم ما يتزحزحش، وتبديل ناعم ١٣٠ مللي (تلاشي + تكبير خفيف)
                // بدل القفزات.
                SizedBox(
                  height: 58,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 130),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(
                            scale: Tween<double>(begin: 0.94, end: 1).animate(anim),
                            child: child),
                      ),
                      child: Text('\u2066$pct%\u2069',
                          key: ValueKey<int>(pct),
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Cairo',
                              fontFeatures: [FontFeature.tabularFigures()])),
                    ),
                  ),
                ),
              ]),
            ),
                ]),
              ),
            ),
            const Spacer(flex: 2),
            const SizedBox(height: 72),
          ]),
        ),
      ]),
    );
  }
}

/// الصورة الجديدة ١٠٨٣×١٤٥٢ (٣:٤) والشاشة ١٠٨٠×٢٣٤٠، فالقص بالساوي بيقطع الموبايل
/// والشمعة. التلات طرق دي بتغطي الشاشة كلها من غير ما يقص أي جزء من المشهد:
/// 0 = الصورة كاملة في النص، ونسخة مكبّرة مبلورة مغطّية باقي الشاشة وراها
/// 1 = الصورة بعرض الشاشة من فوق، وتدرّج غامق بنفس لون آخر سطر فيها بيكمّل لتحت
/// 2 = الصورة بعرض الشاشة من فوق، ونسخة مبلورة غامقة من آخرها بتكمّل لتحت
int splashBgMode = 4;
/// تكبير ومزحزحة رأسية لصورة الخلفية في الوضع ٤ (بالبكسل المنطقي).
/// ماركو: صورة الموبايل طالعة لفوق وأولها مقطوع — بنزحزح المشهد لتحت.
double splashBgScale = 1.10;
double splashBgShift = 30;

class SplashBackdrop extends StatelessWidget {
  final String image;
  const SplashBackdrop({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final px = (w * MediaQuery.devicePixelRatioOf(context)).round();
    Widget img({BoxFit fit = BoxFit.cover, Alignment align = Alignment.center}) =>
        Image.asset(image,
            fit: fit,
            alignment: align,
            cacheWidth: px,
            filterQuality: FilterQuality.high);

    if (splashBgMode == 4) {
      // خلفية ماركو الجديدة ١٠٨٠×٢٣٤٠ بالظبط (نفس مقاس الشاشة)، فـcover من غير
      // أي تكبير أو زحزحة: الصورة مالية الشاشة من أولها لآخرها زي ما هي.
      // ماركو: كبّر الصور ١٠٪ — cover + تكبير ١.١ من النص (من غير زحزحة).
      return Transform.translate(
        offset: Offset(0, splashBgShift),
        child: Transform.scale(
          scale: splashBgScale,
          child: Image.asset(image,
              fit: BoxFit.cover,
              cacheWidth: (px * splashBgScale).round(),
              filterQuality: FilterQuality.high),
        ),
      );
    }
    if (splashBgMode == 3) {
      // نسخة طويلة ١٠٨٠×٢٣٤٠ من الصورة نفسها: المشهد كامل بعرض الشاشة من فوق،
      // والامتداد اللي تحت مبلور ومغمّق — مفيش تمطيط ولا قص.
      return img();
    }
    if (splashBgMode == 0) {
      return Stack(fit: StackFit.expand, children: [
        ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 30, sigmaY: 30, tileMode: TileMode.clamp),
            child: img()),
        const ColoredBox(color: Color(0xB3000000)),
        Center(child: img(fit: BoxFit.contain)),
      ]);
    }
    // الصورة بنسبة ٣:٤ — بعرض الشاشة يبقى ارتفاعها ٦٢٪ من الشاشة تقريبًا.
    final top = SizedBox(
        width: w,
        height: w * 1452 / 1083,
        child: img(align: Alignment.topCenter));
    if (splashBgMode == 1) {
      return Column(children: [
        top,
        const Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                // 0xFF462E1D = متوسط لون آخر سطر في الصورة، فالانتقال مش ظاهر.
                colors: [Color(0xFF462E1D), Color(0xFF1A1109), Color(0xFF000000)],
                stops: [0.0, 0.45, 1.0],
              ),
            ),
          ),
        ),
      ]);
    }
    return Column(children: [
      top,
      Expanded(
        child: Stack(fit: StackFit.expand, children: [
          ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 34, sigmaY: 34, tileMode: TileMode.clamp),
              child: img(align: Alignment.bottomCenter)),
          const ColoredBox(color: Color(0xCC000000)),
        ]),
      ),
    ]);
  }
}
