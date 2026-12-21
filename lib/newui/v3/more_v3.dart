import 'package:flutter/material.dart';

import '../about_content.dart';
import '../../app_state.dart';
import '../sheets.dart' show kNxFontBase;
import 'books_v3.dart' show V3LayoutBar;
import 'reader_tools_v3.dart';
import 'v3.dart';

/// بلوك قسم في المنجلية: أيقونة، عنوان، سطر تحتي، وعدّاد العناصر.
class _MangaliaBlock extends StatelessWidget {
  final (IconData, String, String, int, bool) r;
  final bool pressed;
  const _MangaliaBlock(this.r, {this.pressed = false});

  @override
  Widget build(BuildContext context) {
    return V3GlassBox(
      // ماركو ١٩/١٢: البلوكات تبقى أصغر شوية — نفس التقسيمة، ارتفاع أقصر.
      height: V3.h(116),
      padding: EdgeInsets.fromLTRB(V3.h(11), V3.h(10), V3.h(11), V3.h(10)),
      // بلوك مسطّح مش كارت زجاج (ماركو ٢١/١٢).
      decoration: V3Claude.row(radius: 18, pressed: pressed),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        V3BareIcon(
          box: 30,
          child: Icon(r.$1, size: V3.h(22), color: V3.cyan),
        ),
        const Spacer(),
        Text(western(r.$2),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: V3.ui(12.5, FontWeight.w700, V3.ink, h: 1.25)),
        const SizedBox(height: 2),
        Text(western(r.$3),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: V3.ui(9.5, FontWeight.w500, V3.ink3)),
        if (r.$4 > 0) ...[
          const SizedBox(height: 3),
          Text(arCount(r.$4, 'عنصر واحد', 'عنصران', 'عناصر', 'عنصرًا'),
              style: V3.ui(9, FontWeight.w600, V3.cyan.withValues(alpha: 0.9))),
        ],
      ]),
    );
  }
}

/// المنجلية (مكتبة الكنيسة) بالشكل الجديد: pill، كارت تعريفي، وبلوكات الأقسام.
class V3Mangalia extends StatelessWidget {
  /// (الأيقونة، العنوان، السطر التحتي، عدد العناصر، فيه نص؟)
  final List<(IconData, String, String, int, bool)> rows;
  final VoidCallback? onBack;
  final ValueChanged<int>? onRow;
  final VoidCallback? onSearch;
  final int navActive;
  final ValueChanged<int>? onNav;
  const V3Mangalia({
    super.key,
    this.rows = const [],
    this.onBack,
    this.onRow,
    this.onSearch,
    this.navActive = 4,
    this.onNav,
  });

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
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(92)),
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    const Spacer(),
                    const V3PillHead(title: 'المنجلية', sub: 'مكتبة الكنيسة'),
                    const Spacer(),
                    V3IconBtn(Icons.search_rounded, onTap: onSearch),

                  ]),
                  const SizedBox(height: 12),
                  V3GlassBox(
                    padding: EdgeInsets.all(V3.h(12)),
                    decoration: V3.card(strong: true),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      V3BareIcon(
                        box: 40,
                        child: Icon(Icons.library_books_rounded, size: V3.h(28), color: V3.cyan),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('مكتبة الكنيسة في مكان واحد',
                              style: V3.ui(14, FontWeight.w700, V3.ink)),
                          const SizedBox(height: 4),
                          Text(
                              'المنجلية هي حاملة الإنجيل في الكنيسة القبطية، وبيتُقرأ منها كتب الكنيسة على مدار السنة.',
                              style: V3.ui(11, FontWeight.w500, V3.ink2, h: 1.7)),
                        ]),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  // بلوكات كبيرة جنب بعض (٢ في السطر) زي شبكة أسفار الكتاب المقدس.
                  // الشبكة بتترتب من الشمال لليمين، وفي RTL أول عنصر بيقع
                  // فوق-يمين، فمفيش داعي لعكس الترتيب.
                  for (var r = 0; r < (rows.length + 1) ~/ 2; r++) ...[
                    Row(children: [
                      // في RTL أول عنصر في Row بيطلع على اليمين، فالترتيب
                      // الطبيعي c = 0,1 بيدي القسم الأول فوق-يمين. مقاس فعليًا:
                      // القطمارس dx=717 · السنكسار dx=283.
                      for (var c = 0; c < 2; c++) ...[
                        Expanded(
                          child: r * 2 + c < rows.length
                              ? V3Pressable(
                                  onTap: onRow == null
                                      ? null
                                      : () => onRow!(r * 2 + c),
                                  builder: (p) => _MangaliaBlock(rows[r * 2 + c],
                                      pressed: p),
                                )
                              : const SizedBox.shrink(),
                        ),
                        if (c == 0) const SizedBox(width: 10),
                      ],
                    ]),
                    const SizedBox(height: 10),
                  ],
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}

/// المزيد: كل الأقسام اللي مش في البار السفلي.
class V3More extends StatelessWidget {
  final int bookmarkCount;
  final int todayMinutes;

  /// بيدّي عنوان الصف اللي اتضغط (نفس نص العرض).
  final void Function(String title)? onRow;
  final VoidCallback? onSearch;
  final int navActive;
  final ValueChanged<int>? onNav;
  const V3More({
    super.key,
    this.bookmarkCount = 0,
    this.todayMinutes = 0,
    this.onRow,
    this.onSearch,
    this.navActive = 4,
    this.onNav,
  });

  static const _library = <(IconData, String, String)>[
    (Icons.library_books_rounded, 'المنجلية', 'الخولاجي والقطمارس والسنكسار والإبصلمودية'),
    (Icons.music_note_rounded, 'التسبيحات', 'الهوسات والثيؤطوكيات والإبصاليات'),
    (Icons.bookmark_border_rounded, 'العلامات', 'الأصحاحات المحفوظة'),
    (Icons.format_color_text_rounded, 'الآيات الملونة', 'الآيات اللي لوّنتها'),
  ];
  static const _follow = <(IconData, String, String)>[
    (Icons.insights_rounded, 'الإحصائيات', 'السمع والقراءة بالأرقام'),
    (Icons.trending_up_rounded, 'تقدّمي', 'القراءة حسب السفر'),
    (Icons.event_available_rounded, 'خطة القراءة', 'خطط يومية للمتابعة'),
  ];
  static const _app = <(IconData, String, String)>[
    (Icons.settings_outlined, 'الإعدادات', 'الخط والخلفية والصوت'),
    (Icons.info_outline_rounded, 'عن التطبيق', 'الإصدار والمصادر'),
  ];

  Widget _row(BuildContext c, (IconData, String, String) r, {String? badge}) =>
      V3Pressable(
        onTap: onRow == null ? null : () => onRow!(r.$2),
        builder: (p) => _rowBody(r, badge: badge, pressed: p),
      );

  Widget _rowBody((IconData, String, String) r, {String? badge, bool pressed = false}) => V3GlassBox(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        // صف مسطّح بخط فاصل، مش كارت زجاج (ماركو ٢١/١٢).
        decoration: V3Claude.row(radius: 16, pressed: pressed),
        child: Row(children: [
          V3BareIcon(
            box: 34,
            child: Icon(r.$1, size: V3.h(24), color: V3.cyan),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(western(r.$2), style: V3.ui(14, FontWeight.w700, V3.ink)),
              const SizedBox(height: 2),
              Text(western(r.$3),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
            ]),
          ),
          if (badge != null) ...[
            const SizedBox(width: 8),
            V3PlainTag(badge),
          ],
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded, size: 20, color: V3.ink3),
        ]),
      );

  Widget _head(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 8),
        child: Text(t, style: V3.ui(14, FontWeight.w700, V3.ink)),
      );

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
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(92)),
                children: v3Stagger([
                  Row(children: [
                    const Spacer(),
                    const V3PillHead(title: 'المزيد', sub: 'كل الأقسام'),
                    const Spacer(),
                  ]),
                  const SizedBox(height: 12),
                  _head('المكتبة'),
                  for (final r in _library)
                    _row(context, r,
                        badge: r.$2 == 'العلامات'
                            ? isolateDigits('$bookmarkCount')
                            : null),
                  _head('المتابعة'),
                  for (final r in _follow)
                    _row(context, r,
                        badge: r.$2 == 'الإحصائيات'
                            ? arCount(todayMinutes, 'دقيقة واحدة', 'دقيقتان', 'دقائق', 'دقيقة')
                            : null),
                  _head('التطبيق'),
                  for (final r in _app) _row(context, r),
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}

/// الإعدادات بالشكل الجديد.
class V3Settings extends StatelessWidget {
  final VoidCallback? onBack;
  final ValueChanged<int>? onItem;
  final int navActive;
  final ValueChanged<int>? onNav;
  final ValueChanged<int>? onFontStep;
  final ValueChanged<String>? onFontFamily;
  final void Function(String key, bool value)? onToggle;
  final VoidCallback? onBackground;
  final VoidCallback? onAbout;
  final int fontStep; // 0 صغير، 1 عادي، 2 كبير
  final String fontId; // amiri / cairo / almarai
  final bool tashkeel;
  /// طريقة العرض: 0 نص كامل، 1 تركيز، 2 فقرة.
  final int displayMode;
  final ValueChanged<int>? onDisplayMode;
  final bool focusMode;
  final bool paraMode;
  final String bgName;
  const V3Settings({
    this.onBack,
    this.onItem,
    this.navActive = 4,
    this.onNav,
    this.onFontStep,
    this.onFontFamily,
    this.onToggle,
    this.onBackground,
    this.onAbout,
    super.key,
    this.fontStep = 1,
    this.fontId = 'amiri',
    this.tashkeel = true,
    this.displayMode = 0,
    this.onDisplayMode,
    this.focusMode = false,
    this.paraMode = false,
    this.bgName = 'وهج أزرق متحرك',
  });

  Widget _group(String title, List<Widget> kids) => V3GlassBox(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: V3.card(radius: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: V3.ui(13, FontWeight.w700, V3.ink)),
          const SizedBox(height: 10),
          ...kids,
        ]),
      );

  /// أرقام الشاشة لاتينية زي باقي التطبيق (ماركو ١٩/١٢).
  static String _num(int n) => '$n';

  /// حجم النص بالنقط (شيت القارئ بيتكلم نقط ١٤..٣٠، والتخزين معامل).
  double get _sizePoints =>
      (AppState.fontScale.value * kNxFontBase).clamp(14.0, 30.0);

  /// اسم درجة الحجم اللي السلايدر واقف عليها — نفس تسميات شيت القارئ.
  String get _sizeLabel {
    final v = (_sizePoints - 14) / 16;
    if (v < 0.2) return 'صغير';
    if (v < 0.45) return 'عادي';
    if (v < 0.7) return 'كبير';
    return 'كبير جدًا';
  }

  /// أوزان النص الأربعة بالاسم، بالوزن الحقيقي اللي بيتبعت للخط.
  static const _weights = <(String, int)>[
    ('رفيع', 300),
    ('عادي', 400),
    ('سميك', 700),
    ('سميك جدًا', 800),
  ];

  /// سطر سلايدر بشكل شيت «حجم ووزن الخط»: القيمة فوق، وA صغيرة يمين وA كبيرة
  /// شمال على نفس السكة السماوية.
  Widget _sliderRow({
    required String value,
    required double v,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
    required double smallA,
    required double bigA,
    bool weightPreview = false,
    int? divisions,
    VoidCallback? onSmallTap,
    VoidCallback? onBigTap,
  }) =>
      V3GlassBox(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: V3Claude.shell(radius: 16),
        child: Column(children: [
          Text(value, style: V3.ui(11, FontWeight.w500, V3.ink2)),
          Row(children: [
            // حرف A الصغير بيكبّر ويصغّر فعلاً (ماركو ١٩/١٢) — مش ديكور.
            _aEnd(
              size: smallA,
              weight: weightPreview ? FontWeight.w300 : FontWeight.w600,
              color: V3.ink2,
              onTap: onSmallTap,
            ),
            Expanded(
              child: SliderTheme(
                data: SliderThemeData(
                  trackHeight: 3,
                  activeTrackColor: V3.cyan,
                  inactiveTrackColor: V3.veil(0.14),
                  thumbColor: V3.veil(1),
                  overlayShape: SliderComponentShape.noOverlay,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 7),
                  trackShape: const RoundedRectSliderTrackShape(),
                ),
                // glass-exempt: مدخل نطاق (Slider) مش زر؛ وظيفته ما اتغيّرتش.
                child: Slider(
                  value: v.clamp(min, max),
                  min: min,
                  max: max,
                  divisions: divisions,
                  onChanged: onChanged,
                ),
              ),
            ),
            _aEnd(
              size: bigA,
              weight: weightPreview ? FontWeight.w900 : FontWeight.w800,
              color: V3.ink,
              onTap: onBigTap,
            ),
          ]),
        ]),
      );

  /// خطوة حجم واحدة (نقطتين) — بتستخدمها أطراف السلايدر.
  void _step(int dir) {
    final next = (_sizePoints + dir * 2).clamp(14.0, 30.0);
    AppState.setFontScale(next / kNxFontBase);
  }

  /// طرف السلايدر (A صغيرة / A كبيرة) كزر بمساحة لمس مريحة.
  Widget _aEnd({
    required double size,
    required FontWeight weight,
    required Color color,
    VoidCallback? onTap,
  }) =>
      V3Pressable(
        onTap: onTap,
        builder: (pressed) => V3GlassBox(
          width: 34,
          height: V3.h(40),
          alignment: Alignment.center,
          decoration: V3Claude.shell(radius: 12, pressed: pressed),
          child: Text('A',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: size,
                fontWeight: weight,
                color: color,
                height: 1,
              )),
        ),
      );

  /// معاينة النص فوق قسم القراءة — نفس سطر شيت «حجم ووزن الخط»،
  /// بتتغيّر مع الحجم والوزن والخط والتشكيل.
  Widget _preview() => AnimatedBuilder(
        animation: Listenable.merge([
          AppState.fontScale,
          AppState.fontFamily,
          AppState.verseWeightValue,
          AppState.tashkeel,
        ]),
        builder: (context, _) {
          // سطر واحد بس (ماركو ١٩/١٢): «سطر معاينة للنص فوق». السطر الطويل
          // كان بيتكسّر سطرين والكلمة الأخيرة كانت بتتراكب فوق بعضها.
          const sample = 'الْكَلِمَةُ صَارَ جَسَدًا';
          return V3GlassBox(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: V3Claude.row(radius: 16),
            child: SizedBox(
              height: V3.h(42),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  AppState.tashkeel.value
                      ? sample
                      : AppState.stripTashkeel(sample),
                  textDirection: TextDirection.rtl,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontFamily: AppState.scriptureFont.family,
                    fontSize: _sizePoints,
                    fontWeight: AppState.verseWeight,
                    height: 1.4,
                    color: V3.ink,
                  ),
                ),
              ),
            ),
          );
        },
      );

  /// شريحة نمط: واسعة، والنص مكتوب بخط النمط نفسه (من غير أسماء خطوط).
  Widget _fontChip(int i) {
    final f = AppState.scriptureFonts[i];
    final on = f.id == AppState.fontFamily.value;
    return V3Pressable(
      onTap: () => onFontFamily == null
          ? AppState.setFontFamily(f.id)
          : onFontFamily!(f.id),
      builder: (pressed) => V3GlassBox(
        height: V3.h(42),
        alignment: Alignment.center,
        decoration: V3Claude.shell(radius: 21, on: on, pressed: pressed),
        child: Text('نمط ${_num(i + 1)}',
            maxLines: 1,
            style: TextStyle(
              fontFamily: f.family,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: on ? V3.cyan : V3.ink,
            )),
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t, style: V3.ui(11, FontWeight.w500, V3.ink3)),
      );

  Widget _toggle(String t, bool v, {String? key}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: V3Pressable(
          onTap: onToggle == null || key == null ? null : () => onToggle!(key, !v),
          builder: (p) => V3GlassBox(
            height: V3.h(44),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: V3Claude.shell(radius: 16, pressed: p),
            child: Row(children: [
              Expanded(child: Text(t, style: V3.ui(12.5, FontWeight.w600, V3.ink))),
              // سويتش بيتزحلق ON/OFF (ماركو ١٩/١٢) — نفس سويتش التطبيق،
              // مسار سماوي لما يبقى شغال ورمادي لما يقف.
              V3Switch(
                on: v,
                onTap: onToggle == null || key == null
                    ? null
                    : () => onToggle!(key, !v),
              ),
            ]),
          ),
        ),
      );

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
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(92)),
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    const Spacer(),
                    const V3PillHead(title: 'الإعدادات', sub: 'القراءة والصوت'),
                    const Spacer(),
                    const SizedBox(width: 38),
                  ]),
                  const SizedBox(height: 12),
                  _group('القراءة', [
                    // نفس ترتيب شيت «حجم ووزن الخط» في القارئ بالظبط
                    // (ماركو ١٩/١٢): معاينة، حجم، وزن، خط.
                    _preview(),
                    const SizedBox(height: 12),
                    _label('حجم النص'),
                    _sliderRow(
                      value: _sizeLabel,
                      v: _sizePoints,
                      min: 14,
                      max: 30,
                      onChanged: (x) => AppState.setFontScale(x / kNxFontBase),
                      smallA: 12,
                      bigA: 26,
                      onSmallTap: () => _step(-1),
                      onBigTap: () => _step(1),
                    ),
                    const SizedBox(height: 12),
                    _label('وزن النص'),
                    // أربع درجات بالاسم (ماركو ١٩/١٢) — مش سلايدر.
                    AnimatedBuilder(
                      animation: AppState.verseWeightValue,
                      builder: (context, _) => Row(children: [
                        for (var i = 0; i < _weights.length; i++) ...[
                          Expanded(
                            child: V3Pressable(
                              onTap: () =>
                                  AppState.setVerseWeight(_weights[i].$2),
                              builder: (pressed) {
                                final on = AppState.verseWeight.value ==
                                    _weights[i].$2;
                                return V3GlassBox(
                                  height: V3.h(38),
                                  alignment: Alignment.center,
                                  decoration: V3Claude.shell(
                                      radius: 19, on: on, pressed: pressed),
                                  child: Text(_weights[i].$1,
                                      maxLines: 1,
                                      style: V3.ui(
                                          12,
                                          on
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          on ? V3.cyan : V3.ink2)),
                                );
                              },
                            ),
                          ),
                          if (i != _weights.length - 1)
                            const SizedBox(width: 6),
                        ],
                      ]),
                    ),
                    const SizedBox(height: 12),
                    _label('الخط'),
                    // ستة أنماط (ماركو ١٩/١٢: ستة مش خمسة) — شرايح واسعة،
                    // ٣ في السطر وسطرين، زي الشيت مش ٦ مضغوطين في سطر.
                    AnimatedBuilder(
                      animation: AppState.fontFamily,
                      builder: (context, _) => LayoutBuilder(
                        builder: (context, box) {
                          const gap = 8.0;
                          const perRow = 3;
                          final w =
                              (box.maxWidth - gap * (perRow - 1)) / perRow;
                          final fonts = AppState.scriptureFonts;
                          return Column(children: [
                            for (var r = 0;
                                r * perRow < fonts.length && r < 2;
                                r++) ...[
                              if (r > 0) const SizedBox(height: gap),
                              Row(children: [
                                for (var c = 0; c < perRow; c++) ...[
                                  if (c > 0) const SizedBox(width: gap),
                                  SizedBox(
                                    width: w,
                                    child: r * perRow + c < fonts.length
                                        ? _fontChip(r * perRow + c)
                                        : const SizedBox(),
                                  ),
                                ],
                              ]),
                            ],
                          ]);
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    _label('عرض الأسفار'),
                    // أربع طرق عرض (ماركو ١٩/١٢): نفس أيقونات شريط شاشة
                    // الكتاب، بعرض الشاشة، من غير كلام.
                    ValueListenableBuilder<String>(
                      valueListenable: AppState.booksLayout,
                      builder: (_, v, __) => V3LayoutBar(
                        layout: v,
                        onPick: AppState.setBooksLayout,
                        expand: true,
                        height: V3.h(40),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _toggle('تشكيل النص العربي', tashkeel, key: 'tashkeel'),
                    // طريقة العرض: اختيار واحد من تلاتة بدل توگلين منفصلين.
                    _label('طريقة العرض'),
                    LayoutBuilder(builder: (context, box) {
                      const gap = 7.0;
                      final w = (box.maxWidth - gap * 2) / 3;
                      const names = ['نص كامل', 'وضع التركيز', 'فقرة'];
                      const icons = [
                        Icons.subject_rounded,
                        Icons.filter_center_focus_rounded,
                        Icons.notes_rounded,
                      ];
                      return Row(children: [
                        for (var i = 0; i < 3; i++) ...[
                          if (i > 0) const SizedBox(width: gap),
                          SizedBox(
                            width: w,
                            child: V3Pressable(
                              onTap: onDisplayMode == null
                                  ? null
                                  : () => onDisplayMode!(i),
                              builder: (pr) => V3GlassBox(
                                height: V3.h(40),
                                alignment: Alignment.center,
                                decoration: V3Claude.shell(
                                    radius: 16,
                                    on: displayMode == i,
                                    pressed: pr),
                                // أيقونة بس (ماركو ١٩/١٢): «أيقونات مش
                                // شرايح كلام».
                                child: Tooltip(
                                  message: names[i],
                                  child: Icon(icons[i],
                                      size: 19,
                                      color: displayMode == i
                                          ? V3.cyan
                                          : V3.ink2),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ]);
                    }),
                    const SizedBox(height: 12),
                  ]),
                  // الثيم: فاتح/غامق — زي الإعدادات القديمة (ماركو ١٩/١٢).
                  _group('الثيم', [
                    ValueListenableBuilder<String>(
                      valueListenable: AppState.bgId,
                      builder: (context, id, _) {
                        final light = AppState.bgById(id).light;
                        Widget tile(
                                String label, bool wantLight, IconData icon) =>
                            V3Pressable(
                              onTap: () {
                                // الوضع اللي اتختار قبل كده بيرجع زي ما كان.
                                final saved = AppState.lastBgFor(wantLight);
                                final target = saved != null
                                    ? AppState.bgById(saved)
                                    : AppState.backgrounds.firstWhere(
                                        (b) => b.light == wantLight,
                                        orElse: () => AppState.backgrounds.first,
                                      );
                                AppState.setBg(target.id);
                              },
                              builder: (pr) => V3GlassBox(
                                height: V3.h(44),
                                alignment: Alignment.center,
                                decoration: V3Claude.shell(
                                    radius: 16,
                                    on: light == wantLight,
                                    pressed: pr),
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(icon,
                                          size: 18,
                                          color: light == wantLight
                                              ? V3.cyan
                                              : V3.ink2),
                                      const SizedBox(width: 6),
                                      Text(label,
                                          style: V3.ui(12, FontWeight.w700,
                                              V3.ink)),
                                    ]),
                              ),
                            );
                        return Row(children: [
                          Expanded(
                              child: tile(
                                  'فاتح', true, Icons.light_mode_rounded)),
                          const SizedBox(width: 10),
                          Expanded(
                              child: tile(
                                  'غامق', false, Icons.dark_mode_rounded)),
                        ]);
                      },
                    ),
                  ]),
                  _group('الخلفية', [
                    Row(children: [
                      Expanded(child: Text(bgName, style: V3.ui(12.5, FontWeight.w600, V3.ink))),
                      V3Claude(text: 'تغيير', icon: Icons.image_outlined, height: V3.h(34), onTap: onBackground),
                    ]),
                  ]),
                  _group('الصوت', [
                    // الصوت المحيط: نفس شيت القارئ (قرار ماركو ١٨/١٢).
                    Row(children: [
                      Expanded(
                          child: Text('الصوت المحيط',
                              style:
                                  V3.ui(12.5, FontWeight.w600, V3.ink))),
                      V3Claude(
                          text: 'تغيير',
                          icon: Icons.graphic_eq_rounded,
                          height: V3.h(34),
                          onTap: () => showV3AmbientSheet(context)),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: Text('قارئ الإصحاحات', style: V3.ui(12.5, FontWeight.w600, V3.ink))),
                      const V3PlainTag('الترجمة العربية الجديدة'),
                    ]),
                  ]),
                  _group('عن التطبيق', [
                    V3Pressable(
                      onTap: onAbout,
                      builder: (p) => Row(children: [
                        V3BareIcon(
                          box: 30,
                          child: Icon(Icons.info_outline_rounded, size: V3.h(22), color: V3.cyan),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('عن التطبيق',
                                    style:
                                        V3.ui(12.5, FontWeight.w600, V3.ink)),
                                const SizedBox(height: 2),
                                Text(isolateDigits('الإصدار $kAppVersion'),
                                    style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                              ]),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            size: 18, color: V3.ink3),
                      ]),
                    ),
                  ]),
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}

/// عن التطبيق.
class V3About extends StatelessWidget {
  final VoidCallback? onBack;
  final ValueChanged<int>? onItem;
  final int navActive;
  final ValueChanged<int>? onNav;
  final String version;
  const V3About({
    this.onBack,
    this.onItem,
    this.navActive = 4,
    this.onNav,super.key, this.version = '0.1.36'});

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
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(92)),
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    const Spacer(),
                    V3PillHead(title: 'عن التطبيق', sub: isolateDigits('إصدار $version')),
                    const Spacer(),
                    const SizedBox(width: 38),
                  ]),
                  const SizedBox(height: 16),
                  Center(child: const V3Cross(size: 34)),
                  const SizedBox(height: 10),
                  Center(child: Text('إنجليفي', style: V3.ui(22, FontWeight.w800, V3.ink))),
                  const SizedBox(height: 4),
                  Center(
                      child: Text(kNxAboutTagline,
                          textAlign: TextAlign.center,
                          style: V3.ui(11.5, FontWeight.w500, V3.ink2))),
                  const SizedBox(height: 16),
                  V3GlassBox(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: V3.card(radius: 18),
                    child: Column(children: [
                      Text(ltr(kNxAboutOwner),
                          textAlign: TextAlign.center,
                          style: V3.ui(12.5, FontWeight.w700, V3.ink)),
                      const SizedBox(height: 4),
                      Text('جميع الحقوق محفوظة.',
                          textAlign: TextAlign.center,
                          style: V3.ui(11.5, FontWeight.w600, V3.ink2)),
                      const SizedBox(height: 10),
                      Text(kNxAboutIntro,
                          textAlign: TextAlign.center,
                          style: V3.ui(10.5, FontWeight.w500, V3.ink3, h: 1.7)),
                    ]),
                  ),
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}
