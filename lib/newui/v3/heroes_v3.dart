import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;

import '../../content/heroes_content.dart';
import 'books_v3.dart' show V3LayoutBar;
import 'glass_image_button.dart' show GlassImageButton;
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

  // نفس أعمدة أوضاع الكتاب المقدس: مستطيلات ٢ / قائمة ٢ / مربعات ٤ / شبكة ٥.
  int get _cols => switch (_layout) {
        'squares' => 4,
        'grid' => 5,
        _ => 2,
      };

  @override
  void initState() {
    super.initState();
    _layout = widget.initialLayout;
    HeroCovers.load().then((_) {
      if (mounted) setState(() {});
    });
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
                        LayoutBuilder(builder: (c, box) {
                          const gap = 8.0;
                          final cols = _cols;
                          final w =
                              (box.maxWidth - gap * (cols - 1)) / cols;
                          final h = _layout == 'grid'
                              ? w * 1.12
                              : _layout == 'squares'
                                  ? w * 1.12
                                  : V3.h(96);
                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              for (final ep in items)
                                SizedBox(
                                  width: w,
                                  height: h,
                                  child: _CharacterCard(
                                    ep: ep,
                                    dense: cols >= 4,
                                    crown:
                                        widget.section == 'heroines',
                                  ),
                                ),
                            ],
                          );
                        }),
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

  Widget _label() => Column(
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
          // في الشبكة الأعمدة ضيقة، فالعنوان بيصغر نفسه بدل ما يتقطع نص كلمة.
          if (dense)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(ep.title,
                  maxLines: 1,
                  style: V3.ui(11, FontWeight.w700, V3.ink)),
            )
          else
            Text(ep.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: V3.ui(12.5, FontWeight.w700, V3.ink)),
          SizedBox(height: V3.h(2)),
          Text(ep.durationLabel, style: V3.ui(9.5, FontWeight.w500, V3.ink3)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    // كارت السفر نفسه: صورة الغلاف بتملا الكارت والاسم فوقها (GlassImageButton).
    // لحد ما صور ساوند كلاود توصل، الكارت بيبقى زجاج بنفس المقاس والحواف.
    final cover = ep.cover;
    if (cover != null && cover.isNotEmpty && HeroCovers.has(cover)) {
      return LayoutBuilder(builder: (c, box) {
        final w = box.maxWidth.isFinite ? box.maxWidth : V3.h(150);
        return GlassImageButton(
          image: AssetImage('assets/heroes/covers/$cover'),
          size: w,
          borderRadius: 14,
          borderWidth: 1.5,
          imageAlignment: Alignment.center,
          onPressed: () => Navigator.of(context)
              .push(v3Route(context, V3HeroStoryPage(episode: ep))),
          overlay: _label(),
        );
      });
    }
    return LayoutBuilder(builder: (c, box) {
      final w = box.maxWidth.isFinite ? box.maxWidth : V3.h(120);
      final pad = dense ? 6.0 : 10.0;
      return V3Pressable(
        glass: false,
        onTap: () => Navigator.of(context)
            .push(v3Route(context, V3HeroStoryPage(episode: ep))),
        builder: (p) => V3GlassBox(
          padding: EdgeInsets.all(pad),
          decoration: V3Claude.row(radius: 14, pressed: p),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: SizedBox(width: w - pad * 2, child: _label()),
          ),
        ),
      );
    });
  }
}

/// أغلفة الحلقات: بنعرضها بس لو الصورة موجودة فعلاً في الـassets،
/// عشان لما الصور توصل تظهر لوحدها من غير ما الكارت يقع.
class HeroCovers {
  static Set<String>? _paths;

  static Future<void> load() async {
    try {
      final m = await AssetManifest.loadFromAssetBundle(rootBundle);
      _paths = m.listAssets().toSet();
    } catch (_) {
      _paths = const {};
    }
  }

  static bool has(String name) =>
      _paths?.contains('assets/heroes/covers/$name') ?? false;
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
                    V3PillHead(
                        title: episode.title, sub: episode.durationLabel),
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
