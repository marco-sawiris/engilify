import 'package:flutter/material.dart';

/// مقترح اتجاه بصري كامل (كلود، ١٦ ديسمبر). ده ملف عرض بس — مش مربوط
/// بالتطبيق ومش بيغيّر أي شاشة موجودة. الغرض إن ماركو يشوف الاتجاه ويتحكم
/// قبل ما يتعمّم على أي شاشة.
class Look {
  static const ground = Color(0xFF14120F);
  static const raised = Color(0xFF1C1916);
  static const overlay = Color(0xFF26221E);
  static const t1 = Color(0xFFE9E2D6);
  static const t2 = Color(0xFFA89F91);
  static const t3 = Color(0xFF7A7266);
  static const accent = Color(0xFFD4A95A);
  static const hair = Color(0x14FFFFFF); // 8%
}

TextStyle _cairo(double size, FontWeight w, Color c, {double h = 1.4}) => TextStyle(
      fontFamily: 'Cairo',
      fontSize: size,
      fontWeight: w,
      color: c,
      height: h,
      decoration: TextDecoration.none,
    );

/// ستايل النص الكتابي: Cairo ٢١ / ارتفاع ١.٩، بدون أي تزويق.
/// (Amiri كان بيطلّع التشكيل متفلّت عن الحروف — الرندر أثبت إن Cairo بيشكّله صح)
const TextStyle _scripture = TextStyle(
  fontFamily: 'Cairo',
  fontWeight: FontWeight.w400,
  fontSize: 21,
  height: 1.9,
  color: Look.t1,
  decoration: TextDecoration.none,
);

/// خط فاصل داخلي (مش حدود حوالين حاجة).
class _Hair extends StatelessWidget {
  final double inset;
  const _Hair({this.inset = 24});
  @override
  Widget build(BuildContext context) =>
      Container(height: 1, margin: EdgeInsets.symmetric(horizontal: inset), color: Look.hair);
}

/// ===== ١) الهوم =====
class LookHome extends StatelessWidget {
  final String wordmark;
  final String bibleTitle;
  final String bibleMeta;
  final String artAsset;
  final String resumeLabel;
  final String resumeTitle;
  final String resumeMeta;
  final String agpeyaLabel;
  final String agpeyaTitle;
  final String agpeyaMeta;
  final String agpeyaIcon;
  const LookHome({
    super.key,
    this.wordmark = 'إنجليفي',
    this.bibleTitle = 'الكتاب المقدس',
    this.bibleMeta = '66 سفرًا · 1189 إصحاحًا',
    this.artAsset = 'assets/headers/hdr_john.webp',
    this.resumeLabel = 'تابع القراءة',
    this.resumeTitle = 'إنجيل يوحنا 3',
    this.resumeMeta = 'آية 16',
    this.agpeyaLabel = 'الآن · الساعة السادسة',
    this.agpeyaTitle = 'الأجبية',
    this.agpeyaMeta = '7 سواعي · 6 قرّاء',
    this.agpeyaIcon = 'assets/img/ap_sext.jpg',
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Look.ground,
        body: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          final artH = w * 9 / 16;
          final tileW = (w - 40 - 12) / 2;
          return SizedBox(
            height: c.maxHeight,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ١) سَلب فاتحة الإصحاح: الصورة + شريط «تابع القراءة»
                  _Slab(
                    width: w,
                    artHeight: artH,
                    artAsset: artAsset,
                    wordmark: wordmark,
                    title: bibleTitle,
                    meta: bibleMeta,
                    resumeLabel: resumeLabel,
                    resumeTitle: resumeTitle,
                    resumeMeta: resumeMeta,
                  ),
                  const SizedBox(height: 28),
                  // ٢) الأجبية: الكتلة المتوسطة، الأيقونة ملزوقة في طرف البداية
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        height: 128,
                        color: Look.raised,
                        child: Row(children: [
                          SizedBox(
                            width: 128,
                            height: 128,
                            child: Image.asset(agpeyaIcon,
                                fit: BoxFit.cover, alignment: Alignment.center),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(agpeyaLabel,
                                      style: _cairo(12, FontWeight.w600, Look.accent)),
                                  const SizedBox(height: 6),
                                  Text(agpeyaTitle,
                                      style: _cairo(22, FontWeight.w700, Look.t1, h: 1.25)),
                                  const SizedBox(height: 4),
                                  Text(agpeyaMeta,
                                      style: _cairo(13, FontWeight.w400, Look.t2)),
                                ],
                              ),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // ٣) بلاطتين بالصور
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(children: [
                      _Tile(
                        width: tileW,
                        art: 'assets/headers/hdr_mark.webp',
                        title: 'المنجلية',
                        meta: 'قراءات اليوم',
                      ),
                      const SizedBox(width: 12),
                      _Tile(
                        width: tileW,
                        art: 'assets/headers/hdr_psalms.webp',
                        title: 'التسبيحات',
                        meta: 'إبصلمودية',
                      ),
                    ]),
                  ),
                  const Spacer(),
                  // ٤) صف أداة على الأرضية، من غير سطح
                  SizedBox(
                    height: 48,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text('عن التطبيق',
                            style: _cairo(14, FontWeight.w500, Look.t3)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
          );
        }),
      ),
    );
  }
}

/// السَلب: صورة غلاف كتاب + تدرّج يذوّبها في السطح + شريط الاستمرار.
class _Slab extends StatelessWidget {
  final double width;
  final double artHeight;
  final String artAsset;
  final String wordmark;
  final String title;
  final String meta;
  final String resumeLabel;
  final String resumeTitle;
  final String resumeMeta;
  const _Slab({
    required this.width,
    required this.artHeight,
    required this.artAsset,
    required this.wordmark,
    required this.title,
    required this.meta,
    required this.resumeLabel,
    required this.resumeTitle,
    required this.resumeMeta,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: artHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(artAsset,
                    fit: BoxFit.cover,
                    alignment: Alignment.centerLeft,
                    cacheWidth: 1080),
                // سكاف أعلى عشان أيقونات الحالة
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    height: 28,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x8C14120F), Color(0x0014120F)],
                      ),
                    ),
                  ),
                ),
                // ذوبان الصورة في سطح الشريط اللي تحتها
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: 56,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x001C1916), Look.raised],
                      ),
                    ),
                  ),
                ),
                // عمود النص فوق الجزء الفاضي من الصورة (ناحية البداية)
                Positioned(
                  top: 64,
                  right: 18,
                  width: width * 0.39,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(wordmark, style: _cairo(12, FontWeight.w600, Look.accent)),
                      const SizedBox(height: 8),
                      Text(title,
                          style: _cairo(28, FontWeight.w800, Look.t1, h: 1.25)),
                      const SizedBox(height: 8),
                      Text(meta, style: _cairo(13, FontWeight.w400, Look.t2)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // شريط الاستمرار: نفس سطح الصورة، فمش كونتينر جوه كونتينر
          Container(
            height: 104,
            color: Look.raised,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(resumeLabel,
                          style: _cairo(12, FontWeight.w600, Look.accent)),
                      const SizedBox(height: 6),
                      Text(resumeTitle,
                          style: _cairo(17, FontWeight.w700, Look.t1)),
                      const SizedBox(height: 3),
                      Text(resumeMeta, style: _cairo(13, FontWeight.w400, Look.t2)),
                    ],
                  ),
                ),
                // علامة الكتاب: أكسنت مليان واحد بس على الشاشة
                Positioned(
                  left: 24,
                  top: 0,
                  child: ClipPath(
                    clipper: _RibbonClipper(),
                    child: Container(width: 14, height: 44, color: Look.accent),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RibbonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(s.width, 0)
      ..lineTo(s.width, s.height)
      ..lineTo(s.width / 2, s.height - 7)
      ..lineTo(0, s.height)
      ..close();
    return p;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// بلاطة بعنوان وسطر تحت، الصورة ملزوقة ومقصوصة بالحدود نفسها.
class _Tile extends StatelessWidget {
  final double width;
  final String art;
  final String title;
  final String meta;
  const _Tile({required this.width, required this.art, required this.title, required this.meta});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: width,
        height: 176,
        color: Look.raised,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 104,
              child: Image.asset(art,
                  fit: BoxFit.cover, alignment: Alignment.centerLeft, cacheWidth: 640),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _cairo(17, FontWeight.w700, Look.t1)),
                    const SizedBox(height: 3),
                    Text(meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _cairo(12, FontWeight.w400, Look.t2, h: 1.25)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ===== ٢) القارئ =====
class LookReader extends StatelessWidget {
  final String title;
  /// كل آية جملة واحدة؛ [active] هي اللي بتتقرأ دلوقتي.
  final List<(String, bool)> verses;
  const LookReader({super.key, required this.title, required this.verses});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Look.ground,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [
                    const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Look.t2),
                    const SizedBox(width: 14),
                    Text(title, style: _cairo(15, FontWeight.w400, Look.t2)),
                    const Spacer(),
                    const Icon(Icons.more_horiz_rounded, size: 22, color: Look.t2),
                  ]),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 140),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                    for (final v in verses)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text.rich(
                          TextSpan(children: [
                            TextSpan(
                              text: v.$1,
                              style: TextStyle(
                                background: v.$2
                                    ? (Paint()..color = Look.accent.withValues(alpha: 0.16))
                                    : null,
                              ),
                            ),
                          ]),
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: _scripture,
                        ),
                      ),
                  ],
                  ),
                ),
              ),
              // دوك التشغيل: المستوى الوحيد المرفوع
              Container(
                decoration: const BoxDecoration(
                  color: Look.raised,
                  border: Border(top: BorderSide(color: Look.hair)),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    // خط تقدم ٢dp على الحرف العلوي
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: 0.34,
                        child: Container(height: 2, color: Look.accent),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 64),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                                color: Look.accent, shape: BoxShape.circle),
                            child: const Icon(Icons.pause_rounded, color: Look.ground, size: 26),
                          ),
                          const Spacer(),
                          Text('١×', style: _cairo(15, FontWeight.w600, Look.t2)),
                          const Spacer(),
                          const Icon(Icons.skip_next_rounded, size: 24, color: Look.t2),
                          const SizedBox(width: 18),
                          const Icon(Icons.skip_previous_rounded, size: 24, color: Look.t2),
                        ]),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ===== ٣) ساعة الأجبية =====
class LookAgpeya extends StatelessWidget {
  final String title;
  final List<String> sections;
  final int open;
  final List<String> body; // جمل القسم المفتوح
  final int active; // الجملة اللي بتتقرأ
  const LookAgpeya({
    super.key,
    required this.title,
    required this.sections,
    required this.open,
    required this.body,
    this.active = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Look.ground,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [
                    const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Look.t2),
                    const SizedBox(width: 14),
                    const Spacer(),
                    const Icon(Icons.more_horiz_rounded, size: 22, color: Look.t2),
                  ]),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 2),
                      child: Text(title, style: _cairo(26, FontWeight.w700, Look.t1, h: 1.3)),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
                      child: Text('${sections.length} قسمًا', style: _cairo(14, FontWeight.w400, Look.t2)),
                    ),
                    for (var i = 0; i < sections.length; i++) ...[
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 56),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Row(children: [
                            SizedBox(
                              width: 30,
                              child: Text('${i + 1}',
                                  style: _cairo(14, FontWeight.w600,
                                      i == open ? Look.accent : Look.t3, h: 1.2)),
                            ),
                            Expanded(
                              child: Text(sections[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: _cairo(17,
                                      i == open ? FontWeight.w600 : FontWeight.w400,
                                      i == open ? Look.t1 : Look.t2)),
                            ),
                            Icon(
                              i == open
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              size: 20,
                              color: Look.t3,
                            ),
                          ]),
                        ),
                      ),
                      if (i == open)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 6, 24, 12),
                          child: Text.rich(
                            TextSpan(children: [
                              for (var k = 0; k < body.length; k++)
                                TextSpan(
                                  text: '${body[k]} ',
                                  style: TextStyle(
                                    background: k == active
                                        ? (Paint()..color = Look.accent.withValues(alpha: 0.16))
                                        : null,
                                  ),
                                ),
                            ]),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style: _scripture,
                          ),
                        ),
                      const _Hair(),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
