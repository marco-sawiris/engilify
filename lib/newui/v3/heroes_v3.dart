import 'package:flutter/material.dart';

import '../../content/heroes_content.dart';
import 'books_v3.dart' show V3LayoutBar;
import 'v3.dart';

/// حلقة واحدة في القايمة. الداتا دي مؤقتة لحد ما ييجي index ساوند كلاود
/// من ماركو (عناوين + مدد + ملفات) — ساعتها بس بتتربط بالصوت.
class V3HeroEpisode {
  final String title;
  final String duration;
  const V3HeroEpisode(this.title, this.duration);
}



/// تاب «أبطال وأميرات»: اختيارين بس — أبطال الكتاب المقدس وأميراته.
class V3HeroesPage extends StatelessWidget {
  final ValueChanged<int>? onNav;
  const V3HeroesPage({super.key, this.onNav});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(8), V3.h(18), V3.h(120)),
                children: [
                  const Center(
                    child: V3PillHead(title: 'أبطال وأميرات', sub: 'حكايات من الكتاب المقدس'),
                  ),
                  SizedBox(height: V3.h(18)),
                  _Choice(
                    title: 'أبطال الكتاب المقدس',
                    icon: Icons.boy_rounded,
                    onTap: () => Navigator.of(context).push(v3Route(
                        context,
                        const V3HeroesListPage(
                            kind: 'أبطال الكتاب المقدس',
                            section: 'heroes'))),
                  ),
                  SizedBox(height: V3.h(12)),
                  _Choice(
                    title: 'أميرات الكتاب المقدس',
                    crown: true,
                    onTap: () => Navigator.of(context).push(v3Route(
                        context,
                        const V3HeroesListPage(
                            kind: 'أميرات الكتاب المقدس',
                            section: 'heroines'))),
                  ),
                ],
              ),
            ),
            V3Nav(active: 4, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  final String title;
  final IconData? icon;
  final bool crown;
  final VoidCallback onTap;
  const _Choice({
    required this.title,
    this.icon,
    this.crown = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return V3Pressable(
      glass: false,
      onTap: onTap,
      builder: (p) => V3GlassBox(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
        decoration: V3Claude.row(radius: 14, pressed: p),
        child: Row(children: [
          // الاسم فوق والأيقونة تحته (ماركو ٢٦/١٢)، والسهم على الطرف.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: V3.ui(14.5, FontWeight.w700, V3.ink), maxLines: 1),
                SizedBox(height: V3.h(10)),
                // الأيقونة تحت الاسم على اليمين (ماركو ٢٦/١٢).
                Align(
                  alignment: Alignment.centerRight,
                  child: crown
                      ? SizedBox(
                          width: V3.h(44),
                          height: V3.h(36),
                          child: CustomPaint(painter: _CrownPainter(V3.cyan)),
                        )
                      : Icon(icon ?? Icons.boy_rounded,
                          size: V3.h(40), color: V3.cyan),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 18, color: V3.ink3),
        ]),
      ),
    );
  }
}

/// تاج بخط رفيع بلون التطبيق (مفيش أيقونة تاج جاهزة في Material هنا).
class _CrownPainter extends CustomPainter {
  final Color color;
  _CrownPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w * 0.06, h * 0.86)
      ..lineTo(w * 0.06, h * 0.28)
      ..lineTo(w * 0.30, h * 0.52)
      ..lineTo(w * 0.50, h * 0.14)
      ..lineTo(w * 0.70, h * 0.52)
      ..lineTo(w * 0.94, h * 0.28)
      ..lineTo(w * 0.94, h * 0.86)
      ..close();
    canvas.drawPath(path, p);
    // النقط فوق القمم.
    for (final dx in [0.06, 0.50, 0.94]) {
      canvas.drawCircle(Offset(w * dx, h * (dx == 0.50 ? 0.06 : 0.20)),
          w * 0.045, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _CrownPainter old) => old.color != color;
}

/// قايمة الشخصيات: بنفس أشكال عرض الكتاب المقدس (مستطيلات/قائمة/مربعات/شبكة).
class V3HeroesListPage extends StatefulWidget {
  final String kind;

  /// heroes أو heroines.
  final String section;

  /// وضع العرض الابتدائي (compact / list / squares / grid).
  final String initialLayout;
  const V3HeroesListPage(
      {super.key,
      required this.kind,
      this.section = 'heroes',
      this.initialLayout = 'compact'});

  @override
  State<V3HeroesListPage> createState() => _V3HeroesListPageState();
}

class _V3HeroesListPageState extends State<V3HeroesListPage> {
  String _layout = 'compact';
  List<HeroEpisode>? _items;

  int get _cols => switch (_layout) {
        'squares' => 4,
        'grid' => 3,
        'list' => 1,
        _ => 2,
      };

  @override
  void initState() {
    super.initState();
    _layout = widget.initialLayout;
    HeroesContent.load(widget.section).then((v) {
      if (mounted) setState(() => _items = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: items == null
                  ? Center(
                      child: CircularProgressIndicator(
                          color: V3.cyan, strokeWidth: 2))
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                          V3.h(18), V3.h(8), V3.h(18), V3.h(120)),
                      children: [
                        Row(children: [
                          V3IconBtn(Icons.chevron_left_rounded,
                              onTap: () => Navigator.maybePop(context)),
                          const Spacer(),
                          V3PillHead(
                              title: widget.kind,
                              sub: '${items.length} شخصية'),
                          const Spacer(),
                          const SizedBox(width: 34),
                        ]),
                        SizedBox(height: V3.h(12)),
                        V3LayoutBar(
                          layout: _layout,
                          onPick: (k) => setState(() => _layout = k),
                          expand: true,
                        ),
                        SizedBox(height: V3.h(14)),
                        for (var r = 0;
                            r < (items.length / _cols).ceil();
                            r++) ...[
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var c = 0; c < _cols; c++) ...[
                                  Expanded(
                                    child: r * _cols + c < items.length
                                        ? _CharacterCard(
                                            ep: items[r * _cols + c],
                                            dense: _cols >= 3,
                                            crown: widget.section ==
                                                'heroines',
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  if (c != _cols - 1)
                                    const SizedBox(width: 8),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ),
            ),
            const V3Nav(active: 4),
          ]),
        ),
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  final HeroEpisode ep;
  final bool dense;

  /// الأميرات بتاج والأبطال بولد بطل (ماركو ٢٦/١٢).
  final bool crown;
  const _CharacterCard(
      {required this.ep, this.dense = false, this.crown = false});

  @override
  Widget build(BuildContext context) {
    return V3Pressable(
      glass: false,
      onTap: () => Navigator.of(context).push(v3Route(
          context, V3HeroStoryPage(episode: ep))),
      builder: (p) => V3GlassBox(
        padding: EdgeInsets.fromLTRB(10, dense ? 10 : 12, 10, dense ? 10 : 12),
        decoration: V3Claude.row(radius: 12, pressed: p),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (crown)
              SizedBox(
                width: dense ? V3.h(22) : V3.h(26),
                height: dense ? V3.h(18) : V3.h(22),
                child: CustomPaint(painter: _CrownPainter(V3.cyan)),
              )
            else
              Icon(Icons.boy_rounded,
                  size: dense ? V3.h(22) : V3.h(26), color: V3.cyan),
            SizedBox(height: V3.h(6)),
            Text(ep.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: V3.ui(dense ? 11 : 12.5, FontWeight.w700, V3.ink)),
            SizedBox(height: V3.h(2)),
            Text(ep.durationLabel,
                style: V3.ui(9.5, FontWeight.w500, V3.ink3)),
          ],
        ),
      ),
    );
  }
}

/// قراية الحلقة: النص كامل، سطر ورا سطر.
class V3HeroStoryPage extends StatelessWidget {
  final HeroEpisode episode;
  const V3HeroStoryPage({super.key, required this.episode});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding:
                    EdgeInsets.fromLTRB(V3.h(18), V3.h(8), V3.h(18), V3.h(120)),
                children: [
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded,
                        onTap: () => Navigator.maybePop(context)),
                    const Spacer(),
                    V3PillHead(title: episode.title),
                    const Spacer(),
                    const SizedBox(width: 34),
                  ]),
                  SizedBox(height: V3.h(14)),
                  V3GlassBox(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                    decoration: V3.card(strong: true),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final l in episode.lines)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              l,
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.start,
                              style: V3.ui(14, FontWeight.w500, V3.ink, h: 1.9),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const V3Nav(active: 4),
          ]),
        ),
      ),
    );
  }
}
