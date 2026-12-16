import 'package:flutter/material.dart';

import 'v3.dart';

/// إعداد القراءة بالشكل الجديد (v3): معاينة الخلفية، صفوف الإعدادات بشكل
/// زر كلود، والزر الأسود تحت. كل القيم جاية من حالة التطبيق الحقيقية
/// (الخلفية، الصوت المحيط، القارئ، هيقرأ، حجم الخط) — مفيش قيم ثابتة هنا.
class V3Setup extends StatelessWidget {
  final String bgLabel;
  final String? bgAsset;
  final bool bgIsVideo;
  final String ambientLabel;
  final String readerLabel;
  final String willReadLabel;
  final int fontPercent;

  /// لو أي واحد منهم null، الصف بيتعرض زي ما هو لكن مش بيتضغط.
  final VoidCallback? onBg;
  final VoidCallback? onAmbient;
  final VoidCallback? onFont;
  final VoidCallback? onStart;
  final VoidCallback? onBack;

  const V3Setup({
    super.key,
    required this.bgLabel,
    required this.bgAsset,
    this.bgIsVideo = false,
    required this.ambientLabel,
    required this.readerLabel,
    required this.willReadLabel,
    required this.fontPercent,
    this.onBg,
    this.onAmbient,
    this.onFont,
    this.onStart,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.ground,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                children: [
                  Row(children: [
                    GestureDetector(
                      onTap: onBack,
                      child: const Icon(Icons.chevron_left_rounded,
                          size: 26, color: V3.ink2),
                    ),
                    const Spacer(),
                    const V3PillHead(
                        title: 'إعداد القراءة', sub: 'كل حاجة جاهزة'),
                    const Spacer(),
                    const SizedBox(width: 26),
                  ]),
                  const SizedBox(height: 12),
                  _preview(),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
                    decoration: V3.card(),
                    child: Column(children: [
                      _row(Icons.wallpaper_rounded, 'الخلفية', bgLabel, onBg),
                      _sep(),
                      _row(Icons.graphic_eq_rounded, 'الصوت المحيط',
                          ambientLabel, onAmbient),
                      _sep(),
                      _row(Icons.record_voice_over_rounded, 'القارئ',
                          readerLabel, null),
                      _sep(),
                      _row(Icons.menu_book_rounded, 'هيقرأ', willReadLabel, null),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
                    decoration: V3.card(),
                    child: _row(Icons.text_fields_rounded, 'حجم الخط',
                        ltr('$fontPercent%'), onFont),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              child: Center(
                child: V3Claude(
                  text: 'ابدأ القراءة الآن',
                  icon: Icons.play_arrow_rounded,
                  height: 46,
                  fontSize: 13.5,
                  onTap: onStart,
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _preview() => ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 148,
          child: Stack(fit: StackFit.expand, children: [
            if (bgAsset != null)
              Image.asset(bgAsset!, fit: BoxFit.cover)
            else
              const ColoredBox(color: Color(0xFF071B3B)),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0x18030B1C),
                    const Color(0xE8071B3B).withValues(alpha: 0.91),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              top: 12,
              end: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF071B3B).withValues(alpha: 0.80),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: V3.cyan.withValues(alpha: 0.55)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.check_circle_rounded,
                      color: V3.cyan, size: 14),
                  const SizedBox(width: 4),
                  Text('الخلفية المختارة',
                      style: V3.ui(10, FontWeight.w700, V3.ink)),
                ]),
              ),
            ),
            PositionedDirectional(
              start: 15,
              end: 15,
              bottom: 13,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(western(bgLabel.replaceAll(' (فيديو)', '')),
                        style: V3.ui(17, FontWeight.w800, V3.ink)),
                    const SizedBox(height: 4),
                    Text(
                        bgIsVideo
                            ? 'خلفية مرئية متحركة'
                            : 'خلفية القراءة الحالية',
                        style: V3.ui(11, FontWeight.w500, V3.ink2)),
                  ]),
            ),
          ]),
        ),
      );

  Widget _row(IconData icon, String title, String value, VoidCallback? tap) =>
      GestureDetector(
        onTap: tap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
          decoration: V3Claude.row(radius: 14),
          child: Row(children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: V3.cyan.withValues(alpha: 0.10),
                border: Border.all(color: V3.cyan.withValues(alpha: 0.40)),
              ),
              child: Icon(icon, size: 17, color: V3.cyan),
            ),
            const SizedBox(width: 10),
            Text(title, style: V3.ui(13, FontWeight.w600, V3.ink)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(western(value),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.left,
                  style: V3.ui(11, FontWeight.w500, V3.ink3)),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_left_rounded, size: 18, color: V3.ink3),
          ]),
        ),
      );

  Widget _sep() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Divider(
            height: 8, thickness: 1, color: Colors.white.withValues(alpha: 0.06)),
      );
}
