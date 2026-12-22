import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'v3.dart';

/// نسخ الرئيسية للمقارنة (ماركو ٢٠/١٢): نسخة ١ هي [V3Home] نفسها،
/// وده فيه نسخة ٢ (صورة أقصر + كروت أكبر) ونسخة ٣ (صفوف أفقية رفيعة).
/// التلاتة بنفس الخلفية full-bleed ونفس التغميق ونفس البار العلوي.

/// نفس ظل النص اللي في v3.dart (خاص هناك).
const _kTxtShadow = [
  Shadow(color: Color(0x99000000), blurRadius: 8, offset: Offset(0, 1)),
];

const _sections = <(IconData?, String, String, bool)>[
  (Icons.menu_book_rounded, 'الكتاب المقدس', 'العهدين · بالصوت', true),
  (null, 'الأجبية', 'صلوات السواعي · بالصوت', true),
  (Icons.library_books_rounded, 'المنجلية', 'مكتبة الكنيسة · ٩ أقسام', false),
];

/// إطار مشترك: الصورة full-bleed + التغميق + البار العلوي الثابت + البار
/// السفلي. المحتوى اللي بيتغير هو [body] بس.
class _HomeFrame extends StatelessWidget {
  final String datePill;
  final VoidCallback? onSearch;
  final Widget body;
  final int navActive;
  final ValueChanged<int>? onNav;
  const _HomeFrame({
    required this.datePill,
    required this.body,
    this.onSearch,
    this.navActive = 0,
    this.onNav,
  });

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final h = MediaQuery.sizeOf(context).height;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF071B3B),
        extendBody: true,
        body: Stack(children: [
          Positioned.fill(
            child: ShaderMask(
              blendMode: BlendMode.multiply,
              shaderCallback: (r) => kHomeScrimGradient.createShader(r),
              child: Image.asset('assets/home/hero_home.jpg',
                  fit: BoxFit.cover, alignment: Alignment.topCenter),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: h * 0.64,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Color(0x85071B3B),
                      Color(0x5C071B3B),
                      Color(0x29071B3B),
                      Color(0x00071B3B),
                    ],
                    stops: [0.0, 0.30, 0.62, 1.0],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: true,
            bottom: false,
            child: Column(children: [
              Expanded(
                child: Stack(clipBehavior: Clip.none, children: [
                  body,
                  Positioned(
                    top: -insets.top,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.fromLTRB(V3.h(18),
                          insets.top + V3.h(6), V3.h(18), V3.h(10)),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xC4071B3B), Color(0x00071B3B)],
                        ),
                      ),
                      child:
                          V3HomeTopBar(datePill: datePill, onSearch: onSearch),
                    ),
                  ),
                ]),
              ),
              V3Nav(active: navActive, onPick: onNav),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// زجاج بسيط بنفس مادة التطبيق (نفس _PureGlass في v3.dart).
class _Glass extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  const _Glass({required this.child, this.radius = 20, this.padding, this.onTap});

  @override
  Widget build(BuildContext context) {
    // استايل الزجاج اللي ماركو رجّعه للرئيسية (٢٢/١٢): بلور حقيقي على
    // اللي ورا الكارت، تعبئة بيضا خفيفة، وحد رفيع — مش سطح فلات.
    final inner = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            color: Colors.white.withValues(alpha: 0.07),
            border: Border.all(
                color: Colors.white.withValues(alpha: 0.16), width: 1),
          ),
          child: child,
        ),
      ),
    );
    if (onTap == null) return inner;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: inner);
  }
}

Widget _glyph((IconData?, String, String, bool) s, double size) => s.$1 == null
    ? V3PrayerBook(size: size, color: V3.cyan)
    : Icon(s.$1!, size: size, color: V3.cyan);

// ───────────────────────── نسخة ٢ ─────────────────────────
/// صورة أقصر (٤٥٪ من الشاشة)، كروت أكبر وأوسع، وآية اليوم أصغر.
class V3HomeV2 extends StatelessWidget {
  final String datePill;
  final String verse;
  final String verseRef;
  final String continueTitle;
  final String continueMeta;
  final double continueProgress;
  final VoidCallback? onSearch;
  final ValueChanged<int>? onSection;
  final VoidCallback? onContinue;
  final VoidCallback? onListenVerse;
  final int navActive;
  final ValueChanged<int>? onNav;
  const V3HomeV2({
    super.key,
    this.datePill = '',
    this.verse = '',
    this.verseRef = '',
    this.continueTitle = '',
    this.continueMeta = '',
    this.continueProgress = 0,
    this.onSearch,
    this.onSection,
    this.onContinue,
    this.onListenVerse,
    this.navActive = 0,
    this.onNav,
  });

  /// كارت كبير: المحتوى في النص رأسيًا، والعنوان والوصف تحت بعض.
  Widget _bigCard((IconData?, String, String, bool) s, int i,
          {bool withSub = true}) =>
      _Glass(
        radius: 24,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        onTap: onSection == null ? null : () => onSection!(i),
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _glyph(s, 40),
              const SizedBox(height: 10),
              Text(western(s.$2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: V3.ui(17, FontWeight.w700, V3.ink, h: 1.25)),
              if (withSub) ...[
                const SizedBox(height: 3),
                Text(western(s.$3),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: V3.ui(12, FontWeight.w500, V3.ink3, h: 1.2)),
              ],
            ]),
      );

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    final insets = MediaQuery.paddingOf(context);
    // الصورة بتاخد ٤٥٪ من أول الشاشة، والكروت بتبدأ من هناك.
    final heroSpace = (h * 0.45) - insets.top - 96;
    return _HomeFrame(
      datePill: datePill,
      onSearch: onSearch,
      navActive: navActive,
      onNav: onNav,
      body: Column(children: [
        SizedBox(height: heroSpace < 0 ? 0 : heroSpace),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 2),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              // آية اليوم أصغر شوية من نسخة ١.
              _Glass(
                radius: 18,
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                child: Column(children: [
                  Row(children: [
                    const V3PlainTag('مسموع', icon: Icons.graphic_eq_rounded),
                    const Spacer(),
                    const Icon(Icons.wb_sunny_rounded,
                        size: 13, color: V3.cyan),
                    const SizedBox(width: 5),
                    Text('آية اليوم',
                        style: V3.ui(13, FontWeight.w700, V3.ink)),
                  ]),
                  const SizedBox(height: 3),
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(
                          text: verse,
                          style: V3.scripture
                              .copyWith(fontSize: 13, height: 1.4)),
                      TextSpan(
                          text: '  ' +
                              isolateDigits(verseRef).replaceAll(' ', '\u00A0'),
                          style: V3.ui(10, FontWeight.w600, V3.ink).copyWith(
                              fontSize: 10,
                              height: 1.4,
                              color: V3.ink.withValues(alpha: 0.55))),
                    ]),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: V3HomeGlass(
                      label: 'استمع للآية بصوت مسموع',
                      icon: Icons.play_arrow_rounded,
                      radius: 18,
                      em: 11,
                      onTap: onListenVerse,
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 14),
              Expanded(flex: 5, child: _bigCard(_sections[0], 0)),
              const SizedBox(height: 14),
              Expanded(
                flex: 4,
                child: Row(children: [
                  Expanded(child: _bigCard(_sections[1], 1, withSub: false)),
                  const SizedBox(width: 12),
                  Expanded(child: _bigCard(_sections[2], 2, withSub: false)),
                ]),
              ),
              if (continueTitle.isNotEmpty) ...[
                const SizedBox(height: 14),
                SizedBox(
                  height: 86,
                  child: _Glass(
                    radius: 24,
                    padding: const EdgeInsets.all(14),
                    onTap: onContinue,
                    child: Row(children: [
                      V3ClaudeRound(Icons.play_arrow_rounded,
                          size: 44, onTap: onContinue),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(continueTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: V3.ui(15, FontWeight.w700, V3.ink)),
                              const SizedBox(height: 7),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(
                                  value: continueProgress,
                                  minHeight: 4,
                                  backgroundColor: V3.veil(0.18),
                                  valueColor:
                                      const AlwaysStoppedAnimation(V3.cyan),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(isolateDigits(continueMeta),
                                  style: V3.ui(11, FontWeight.w500, V3.ink)),
                            ]),
                      ),
                    ]),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ]),
    );
  }
}

// ───────────────────────── نسخة ٣ ─────────────────────────
/// زي نسخة ١ بس الكروت صفوف أفقية رفيعة (أيقونة + نص قصير) عشان كل حاجة
/// تبان أخف والصورة تاخد مساحة أكبر.
class V3HomeV3 extends StatelessWidget {
  final String datePill;
  final String verse;
  final String verseRef;
  final String continueTitle;
  final String continueMeta;
  final double continueProgress;
  final VoidCallback? onSearch;
  final ValueChanged<int>? onSection;
  final VoidCallback? onContinue;
  final VoidCallback? onListenVerse;
  final int navActive;
  final ValueChanged<int>? onNav;
  const V3HomeV3({
    super.key,
    this.datePill = '',
    this.verse = '',
    this.verseRef = '',
    this.continueTitle = '',
    this.continueMeta = '',
    this.continueProgress = 0,
    this.onSearch,
    this.onSection,
    this.onContinue,
    this.onListenVerse,
    this.navActive = 0,
    this.onNav,
  });

  Widget _row({
    required Widget icon,
    required String title,
    String? tag,
    VoidCallback? onTap,
    Widget? trailing,
  }) =>
      _Glass(
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        onTap: onTap,
        child: Row(children: [
          icon,
          const SizedBox(width: 10),
          Expanded(
            child: Text(western(title),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: V3.ui(13.5, FontWeight.w700, V3.ink, h: 1.2)),
          ),
          if (tag != null) ...[
            const SizedBox(width: 6),
            V3PlainTag(tag, icon: Icons.graphic_eq_rounded),
            const SizedBox(width: 4),
          ],
          trailing ??
              Icon(Icons.chevron_left_rounded, size: 18, color: V3.veil(0.45)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return _HomeFrame(
      datePill: datePill,
      onSearch: onSearch,
      navActive: navActive,
      onNav: onNav,
      body: Column(children: [
        // الصورة بتاخد الفاضي كله فوق، والصفوف بتقعد تحت — زي نسخة ١.
        const Expanded(child: SizedBox()),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 2),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
            _Glass(
              radius: 18,
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
              child: Column(children: [
                Row(children: [
                  const V3PlainTag('مسموع', icon: Icons.graphic_eq_rounded),
                  const Spacer(),
                  const Icon(Icons.wb_sunny_rounded, size: 13, color: V3.cyan),
                  const SizedBox(width: 5),
                  Text('آية اليوم',
                      style: V3.ui(13, FontWeight.w700, V3.ink)),
                ]),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: verse,
                        style:
                            V3.scripture.copyWith(fontSize: 14, height: 1.45)),
                    TextSpan(
                        text: '  ' +
                            isolateDigits(verseRef).replaceAll(' ', '\u00A0'),
                        style: V3.ui(10, FontWeight.w600, V3.ink).copyWith(
                            fontSize: 10,
                            height: 1.45,
                            color: V3.ink.withValues(alpha: 0.55))),
                  ]),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 7),
                SizedBox(
                  width: double.infinity,
                  child: V3HomeGlass(
                    label: 'استمع للآية بصوت مسموع',
                    icon: Icons.play_arrow_rounded,
                    radius: 18,
                    em: 11.5,
                    onTap: onListenVerse,
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Text('أقسام التطبيق الرئيسية',
                style: V3.ui(13, FontWeight.w700, V3.ink)
                    .copyWith(shadows: _kTxtShadow)),
            const SizedBox(height: 8),
            _row(
                icon: _glyph(_sections[0], 22),
                title: _sections[0].$2,
                tag: 'مسموع',
                onTap: onSection == null ? null : () => onSection!(0)),
            const SizedBox(height: 8),
            _row(
                icon: _glyph(_sections[1], 22),
                title: _sections[1].$2,
                tag: 'مسموع',
                onTap: onSection == null ? null : () => onSection!(1)),
            const SizedBox(height: 8),
            _row(
                icon: _glyph(_sections[2], 22),
                title: _sections[2].$2,
                tag: 'نصي',
                onTap: onSection == null ? null : () => onSection!(2)),
            if (continueTitle.isNotEmpty) ...[
              const SizedBox(height: 12),
              _row(
                icon: V3ClaudeRound(Icons.play_arrow_rounded,
                    size: 28, onTap: onContinue),
                title: continueTitle,
                onTap: onContinue,
                trailing: SizedBox(
                  width: 44,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: continueProgress,
                      minHeight: 4,
                      backgroundColor: V3.veil(0.18),
                      valueColor: const AlwaysStoppedAnimation(V3.cyan),
                    ),
                  ),
                ),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}
