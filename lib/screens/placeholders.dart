import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets.dart';

class _SectionItem {
  final String title;
  final String status;
  final String note;
  const _SectionItem(this.title, this.status, this.note);
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;
  final String intro;
  final IconData icon;
  final List<_SectionItem> items;

  final SectionCardStyle sectionStyle;

  /// رقم الكارت المتحَدد (للعرض في الرندر)، أو null.
  final int? selectedSection;

  const _PlaceholderScreen({required this.title, required this.intro, required this.icon, required this.items, this.sectionStyle = SectionCardStyle.frosted, this.selectedSection});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final accent = accentNow();
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        glow: true,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: title, color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: accent.withValues(alpha: 0.28)),
                            ),
                            child: Icon(icon, color: accent, size: 25),
                          ),
                          const SizedBox(height: 14),
                          Text(title, style: TextStyle(color: fg, fontSize: 18, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Text(intro, style: TextStyle(color: fg.withValues(alpha: 0.78), fontSize: 13, height: 1.8)),
                          const SizedBox(height: 12),
                          Row(children: [
                            Icon(Icons.info_outline_rounded, color: accent, size: 15),
                            const SizedBox(width: 6),
                            Text('محتوى قيد التجهيز', style: TextStyle(color: accent, fontSize: 11.5, fontWeight: FontWeight.w700)),
                          ]),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
                      child: Text('الأقسام', style: TextStyle(color: fg.withValues(alpha: 0.9), fontSize: 14, fontWeight: FontWeight.w800)),
                    ),
                    ...items.asMap().entries.map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _SectionCard(
                            style: sectionStyle,
                            selected: selectedSection == e.key,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.055),
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                                  ),
                                  child: Icon(Icons.menu_book_rounded, color: accent, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(e.value.title, style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 5),
                                      Text(e.value.note, style: TextStyle(color: fg.withValues(alpha: 0.62), fontSize: 12, height: 1.65)),
                                      const SizedBox(height: 9),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: accent.withValues(alpha: 0.11),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(color: accent.withValues(alpha: 0.2)),
                                        ),
                                        child: Text(e.value.status, style: TextStyle(color: accent.withValues(alpha: 0.95), fontSize: 10.5, fontWeight: FontWeight.w700)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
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

class KatamerosScreen extends StatelessWidget {
  final SectionCardStyle sectionStyle;
  final int? selectedSection;
  const KatamerosScreen({super.key, this.sectionStyle = SectionCardStyle.frosted, this.selectedSection});

  @override
  Widget build(BuildContext context) {
    return _PlaceholderScreen(
      sectionStyle: sectionStyle,
      selectedSection: selectedSection,
      title: 'القطمارس',
      icon: Icons.calendar_month_rounded,
      intro: 'القطمارس هو ترتيب القراءات اليومية (بولس، كاثوليكون، أعمال، إنجيل) حسب السنة القبطية. الشاشة جاهزة، لكن جدول القراءات نفسه لسه مش محمّل: الجدول الكامل لسه مش متاح.',
      items: const [
        _SectionItem('قراءات اليوم', 'قيد الإضافة', 'هتظهر هنا لما نضيف جدول قراءات موثّق.'),
        _SectionItem('التقويم القبطي', 'قيد الإضافة', 'حساب الشهر القبطي والمناسبات.'),
        _SectionItem('قراءات الأحد', 'قيد الإضافة', 'حسب الأسبوع من السنة القبطية.'),
      ],
    );
  }
}

class KhulagyScreen extends StatelessWidget {
  final SectionCardStyle sectionStyle;
  final int? selectedSection;
  const KhulagyScreen({super.key, this.sectionStyle = SectionCardStyle.frosted, this.selectedSection});

  @override
  Widget build(BuildContext context) {
    return _PlaceholderScreen(
      sectionStyle: sectionStyle,
      selectedSection: selectedSection,
      title: 'الخولاجي',
      icon: Icons.auto_awesome_rounded,
      intro: 'الخولاجي هو كتاب التسبحة والتماجيد القبطية. الشاشة جاهزة، والنصوص واللحن الصوتي لسه مش مضافين لحد ما يتوثقوا.',
      items: [
        _SectionItem('تسبحة نصف الليل', 'قيد الإضافة', 'النص واللحن.'),
        _SectionItem('الهوسات', 'قيد الإضافة', 'هوسات التسبحة السبعة.'),
        _SectionItem('تماجيد القديسين', 'قيد الإضافة', 'تمجيد العذراء والملائكة والقديسين.'),
        _SectionItem('ألحان الكيهك', 'قيد الإضافة', 'ألحان شهر كيهك.'),
      ],
    );
  }
}

/// شكل كارت القسم: الزجاجي الحالي بإطار أبيض، أو إضاءة من فوق من غير إطار.
enum SectionCardStyle {
  /// الحالي: GlassCard بإطار أبيض ولمعة.
  frosted,

  /// إضاءة بيضا نازلة من فوق والكارت بيخلص على لون الخلفية نفسه، من غير إطار.
  whiteFade,

  /// نفس الإضاءة بس بلون اللبن (نفس درجة فروستد الكارت العلوي) ومن غير إطار.
  milkFade,

  /// إضاءة من فوق بس: مفيش إطار ولا ظل ولا تعبئة، والقاع والجوانب بيدوبوا في
  /// الخلفية من غير أي حد ظاهر.
  topGlow,

  /// زجاج غامق حقيقي: بلور للخلفية + تعبئة كحلي أفتح من الخلفية + لمعة بيضا من
  /// فوق + إطار رفيع جدًا ١٢٪. لما الكارت يبقى متحدد/مضغوط بيفتح شوية، الحد
  /// بيبقى أزرق رفيع، وبتطلع منه هالة زرقا حواليه.
  darkGlass,
}

class _SectionCard extends StatefulWidget {
  final SectionCardStyle style;

  /// الحالة المتحَددة: الكارت بيفتح شوية، الحد يبقى أزرق رفيع، وبتطلع منه هالة زرقا.
  final bool selected;
  final Widget child;
  const _SectionCard({required this.style, required this.child, this.selected = false});

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final child = widget.child;
    final on = widget.selected || _down;

    if (style == SectionCardStyle.frosted) {
      return GlassCard(padding: const EdgeInsets.all(15), child: child);
    }
    if (style == SectionCardStyle.darkGlass) {
      final card = _glassBody(on: on, child: child);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        child: on
            ? Stack(clipBehavior: Clip.none, children: [_halo(), card])
            : card,
      );
    }
    if (style == SectionCardStyle.topGlow) {
      // مفيش أي سطح: إضاءة بيضا من فوق بتخفت لحد ما تخلص قبل آخر الكارت،
      // ومخففة على الجوانب كمان، فمفيش حد سفلي ولا جانبي ولا ظل.
      return Stack(children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Colors.transparent, Colors.white, Colors.white, Colors.transparent],
                stops: [0.0, 0.24, 0.76, 1.0],
              ).createShader(rect),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.17),
                      Colors.white.withValues(alpha: 0.10),
                      Colors.white.withValues(alpha: 0.03),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.22, 0.52, 0.90],
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(padding: const EdgeInsets.all(15), child: child),
      ]);
    }

    final r = BorderRadius.circular(28);
    final milky = style == SectionCardStyle.milkFade;
    // اللبن = نفس درجة فروستد الكارت العلوي: أبيض مايل للأزرق فوق تمويه الخلفية.
    final light = milky ? const Color(0xFFCFE0F2) : Colors.white;
    Widget inner = Stack(children: [
      Positioned.fill(
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  light.withValues(alpha: milky ? 0.20 : 0.24),
                  light.withValues(alpha: milky ? 0.07 : 0.08),
                  light.withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
        ),
      ),
      Padding(padding: const EdgeInsets.all(15), child: child),
    ]);
    if (milky) {
      inner = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: inner,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF06152B).withValues(alpha: 0.38),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: r, child: inner),
    );
  }

  /// جسم الكارت الزجاجي الغامق. العادي أغمق، والمتحَدد بيفتح ويبقى فيه لمسة زرقا.
  /// مفيش حد من تحت: الحد بيرسم على القوس العلوي والجوانب وبيختفي عند ٧٢٪ من الطول،
  /// والتعبئة بتدوب في الخلفية في آخر ٢٠٪.
  Widget _glassBody({required bool on, required Widget child}) {
    final rb = BorderRadius.circular(28);
    final rim = on
        ? const Color(0xFF8FD9F2).withValues(alpha: 0.24)
        : Colors.white.withValues(alpha: 0.14);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: rb,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF02060E).withValues(alpha: 0.45),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: rb,
        child: BackdropFilter(
          // بلور + تشبّع: اللون اللي ورا الكارت بيطلع أقوى من جوه، وده إحساس الزجاج.
          filter: ImageFilter.compose(
            outer: ColorFilter.matrix(_saturationMatrix(1.45)),
            inner: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          ),
          child: Stack(children: [
            // تعبئة ٧٠٪ بتدوب لتحت في آخر ٢٠٪ من الكارت.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: rb,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: on
                        ? [
                            const Color(0xFF0E3140).withValues(alpha: 0.70),
                            const Color(0xFF0A2531).withValues(alpha: 0.70),
                            const Color(0xFF061218).withValues(alpha: 0.0),
                          ]
                        : [
                            const Color(0xFF0A1424).withValues(alpha: 0.70),
                            const Color(0xFF081020).withValues(alpha: 0.70),
                            const Color(0xFF050A12).withValues(alpha: 0.0),
                          ],
                    stops: const [0.0, 0.60, 0.88],
                  ),
                ),
              ),
            ),
            // تدرّج داخلي: أفتح فوق، بيدوب لنص الكارت.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: rb,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: on
                          ? [
                              const Color(0xFFBFEFFF).withValues(alpha: 0.12),
                              const Color(0xFFBFEFFF).withValues(alpha: 0.04),
                              const Color(0xFFBFEFFF).withValues(alpha: 0.0),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.11),
                              Colors.white.withValues(alpha: 0.03),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                      stops: const [0.0, 0.32, 0.62],
                    ),
                  ),
                ),
              ),
            ),
            // هالة داخلية ناعمة تحت الحرف العلوي مباشرة.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: rb,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: on ? 0.08 : 0.07),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                      stops: const [0.0, 0.15],
                    ),
                  ),
                ),
              ),
            ),
            // حد علوي وجانبي بيختفي قبل القاع — مفيش أي خط أفقي تحت.
            Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: _RimPainter(color: rim))),
            ),
            // لمعة حادة على الحرف العلوي بس، بتخفت على الجوانب.
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _TopGlintPainter(alpha: on ? 0.62 : 0.72),
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.all(15), child: child),
          ]),
        ),
      ),
    );
  }

  /// هالة زرقا مموّهة حوالين الكارت في الحالة المتحَددة.
  Widget _halo() => Positioned(
        left: -14,
        right: -14,
        top: -14,
        bottom: -14,
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              // الهالة نفسها بتخفت لتحت عشان مايبانش حد عند آخر الكارت.
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF1E7FD0).withValues(alpha: 0.10),
                  const Color(0xFF1E7FD0).withValues(alpha: 0.10),
                  const Color(0xFF1E7FD0).withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.72, 1.0],
              ),
            ),
          ),
        ),
      );
}

/// حد الزجاج: بيرسم القوس العلوي والجوانب بس، وبيختفي عند ٧٢٪ من طول الكارت،
/// فمفيش أي حد أفقي في آخر الكارت.
class _RimPainter extends CustomPainter {
  final Color color;
  const _RimPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(28)).deflate(0.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color, color, color.withValues(alpha: 0.0)],
        stops: const [0.0, 0.45, 0.72],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_RimPainter old) => old.color != color;
}

/// ماتريكس تشبّع بسيط (حول الرمادي) بيتحط على البلور عشان لون الخلفية يطلع أقوى.
List<double> _saturationMatrix(double s) {
  const lr = 0.2126, lg = 0.7152, lb = 0.0722;
  final inv = 1 - s;
  return <double>[
    inv * lr + s, inv * lg, inv * lb, 0, 0, //
    inv * lr, inv * lg + s, inv * lb, 0, 0, //
    inv * lr, inv * lg, inv * lb + s, 0, 0, //
    0, 0, 0, 1, 0,
  ];
}

/// لمعة حادة على الحرف العلوي بس (خط رفيع)، بتخفت وبتختفي على الجوانب.
class _TopGlintPainter extends CustomPainter {
  final double alpha;
  const _TopGlintPainter({required this.alpha});

  @override
  void paint(Canvas canvas, Size size) {
    const r = 28.0;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0.9, h * 0.22)
      ..lineTo(0.9, r)
      ..arcToPoint(const Offset(28.9, 0.9), radius: const Radius.circular(r))
      ..lineTo(w - 28.9, 0.9)
      ..arcToPoint(Offset(w - 0.9, r), radius: const Radius.circular(r))
      ..lineTo(w - 0.9, h * 0.22);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: alpha),
          Colors.white.withValues(alpha: alpha),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.16, 0.84, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TopGlintPainter old) => old.alpha != alpha;
}
