import 'package:flutter/material.dart';

import '../about_content.dart';
import '../../app_state.dart';
import '../sheets.dart' show kNxFontBase;
import '../../update_check.dart';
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
      // ماركو ٢٤/١٢: الأيقونة على اليمين والنص جانبها زي كارت «مكتبة الكنيسة
      // في مكان واحد»، والارتفاع بقى على قد المحتوى (مش ١١٦ ثابتة).
      padding: EdgeInsets.fromLTRB(V3.h(11), V3.h(10), V3.h(11), V3.h(10)),
      // كل خلية زرار واضح: سطح مسطح خفيف (أبيض ٧٪) وحافة رفيعة تفصلها عن
      // اللي جنبها (ماركو ٢١/١٢). مفيش زجاج.
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withValues(alpha: pressed ? 0.12 : 0.07),
        border: Border.all(color: V3.veil(0.10)),
      ),
      child: Row(children: [
        V3BareIcon(
          box: 30,
          child: Icon(r.$1, size: V3.h(22), color: V3.cyan),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(western(r.$2),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: V3.ui(12.5, FontWeight.w700, V3.ink, h: 1.25)),
                const SizedBox(height: 2),
                // الوصف سطرين بحد أقصى: العمود بقى أضيق بعد ما الأيقونة
                // اتحركت جنبه، فسطر واحد كان بيقص وصف «صلوات القداس» (ماركو ٢٤/١٢).
                Text(western(r.$3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: V3.ui(9.5, FontWeight.w500, V3.ink3)),
                if (r.$4 > 0) ...[
                  const SizedBox(height: 3),
                  Text(arCount(r.$4, 'عنصر واحد', 'عنصران', 'عناصر', 'عنصرًا'),
                      style: V3.ui(9, FontWeight.w600, V3.cyan.withValues(alpha: 0.9))),
                ],
              ]),
        ),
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
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(120)),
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
                              'المنجلية هي حاملة الإنجيل في الكنيسة القبطية.',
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
                    // IntrinsicHeight: البلوكين في السطر ياخدوا نفس الارتفاع
                    // (الارتفاع بقى على قد المحتوى، ماركو ٢٤/١٢).
                    IntrinsicHeight(
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                      // في RTL أول عنصر في Row بيطلع على اليمين، فالترتيب
                      // الطبيعي c = 0,1 بيدي القسم الأول فوق-يمين. مقاس فعليًا:
                      // القطمارس dx=717 · السنكسار dx=283.
                      for (var c = 0; c < 2; c++) ...[
                        Expanded(
                          child: r * 2 + c < rows.length
                              ? V3Pressable(
                                  glass: false,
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
                    ),
                    const SizedBox(height: 10),
                  ],
                ]),
              ),
            ),
            // المنجلية بقت تاب لوحدها (٢٣/١٢): رقمها ٤ مش ٥. كان فيه +1
            // هنا من وقت ما كانتش تاب، فالمؤشر كان بيروح على «الإعدادات».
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
        glass: false,
        onTap: onRow == null ? null : () => onRow!(r.$2),
        builder: (p) => _rowBody(r, badge: badge, pressed: p),
      );

  Widget _rowBody((IconData, String, String) r, {String? badge, bool pressed = false}) => V3GlassBox(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        // صف مسطّح بخط فاصل، مش كارت زجاج (ماركو ٢١/١٢).
        decoration: V3Claude.row(radius: 8, pressed: pressed),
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
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(120)),
                children: v3Stagger([
                  Row(children: [
                    const Spacer(),
                    const V3PillHead(title: 'الإعدادات', sub: 'كل الأقسام'),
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
            V3Nav(active: navActive + 1, onPick: onNav),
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
    this.bgName = 'وهج أزرق متحرك',
  });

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

  static const _ordinals = ['الأول', 'الثاني', 'الثالث', 'الرابع', 'الخامس', 'السادس'];

  // ── الإعدادات مسطحة (ماركو ٢١/١٢): عنوان لكل مجموعة، سطر لكل اختيار
  //    بعرض الشاشة، فاصل رفيع بين السطور، مفيش كروت ولا إطارات بيضا. ──
  Widget _section(String t) => Padding(
        padding: EdgeInsets.only(top: V3.h(22), bottom: V3.h(6)),
        child: Text(t, style: V3.ui(12.5, FontWeight.w700, V3.ink3)),
      );

  /// عنوان صغير جوه مجموعة (حجم النص، وزن النص…) — كل اختيار تحت عنوانه.
  Widget _sub(String t) => Padding(
        padding: EdgeInsets.only(top: V3.h(16), bottom: V3.h(4)),
        child: Text(t, style: V3.ui(11.5, FontWeight.w600, V3.ink3)),
      );

  Widget _row({
    required Widget child,
    bool last = false,
    VoidCallback? onTap,
  }) =>
      V3Pressable(
        glass: false,
        radius: 0,
        onTap: onTap,
        builder: (p) => V3ListRow(
          showDivider: !last,
          pressed: p,
          padding: EdgeInsets.fromLTRB(V3.h(2), V3.h(15), V3.h(2), V3.h(15)),
          child: child,
        ),
      );

  /// سطر اختيار: الاسم على اليمين بحجم مقروء، والمختار سماوي بعلامة صح.
  Widget _opt(String label,
          {bool on = false, bool last = false, VoidCallback? onTap}) =>
      _row(
        last: last,
        onTap: onTap,
        child: Row(children: [
          Text(label,
              style: V3.ui(14, on ? FontWeight.w700 : FontWeight.w500,
                  on ? V3.cyan : V3.ink)),
          if (on) ...[
            const SizedBox(width: 7),
            Icon(Icons.check_rounded, size: 17, color: V3.cyan),
          ],
          const Spacer(),
        ]),
      );

  /// سطر بأيقونة واسم (طريقة العرض والثيم).
  Widget _optIcon(String label, IconData icon,
          {bool on = false, bool last = false, VoidCallback? onTap}) =>
      _row(
        last: last,
        onTap: onTap,
        child: Row(children: [
          Icon(icon, size: 19, color: on ? V3.cyan : V3.ink2),
          const SizedBox(width: 10),
          Text(label,
              style: V3.ui(14, on ? FontWeight.w700 : FontWeight.w500,
                  on ? V3.cyan : V3.ink)),
          if (on) ...[
            const SizedBox(width: 7),
            Icon(Icons.check_rounded, size: 17, color: V3.cyan),
          ],
          const Spacer(),
        ]),
      );

  /// طرف السلايدر (A صغيرة / A كبيرة) — مسطح، مساحة لمس مريحة.
  Widget _aEnd({
    required double size,
    required FontWeight weight,
    required Color color,
    VoidCallback? onTap,
  }) =>
      V3Pressable(
        onTap: onTap,
        builder: (pressed) => SizedBox(
          width: 34,
          height: V3.h(40),
          child: Center(
            child: Text('A',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: size,
                  fontWeight: weight,
                  color: pressed ? V3.cyan : color,
                  height: 1,
                )),
          ),
        ),
      );

  /// سطر حجم النص: القيمة فوق، وA صغيرة يمين وA كبيرة شمال على نفس السكة.
  Widget _sliderRow({
    required String value,
    required double v,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
    required double smallA,
    required double bigA,
    VoidCallback? onSmallTap,
    VoidCallback? onBigTap,
  }) =>
      Column(children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(value, style: V3.ui(11, FontWeight.w500, V3.ink3)),
        ),
        Row(children: [
          _aEnd(
              size: smallA,
              weight: FontWeight.w600,
              color: V3.ink2,
              onTap: onSmallTap),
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
              child: Slider(
                value: v.clamp(min, max),
                min: min,
                max: max,
                onChanged: onChanged,
              ),
            ),
          ),
          _aEnd(
              size: bigA,
              weight: FontWeight.w800,
              color: V3.ink,
              onTap: onBigTap),
        ]),
      ]);

  /// خطوة حجم واحدة (نقطتين) — بتستخدمها أطراف السلايدر.
  void _step(int dir) {
    final next = (_sizePoints + dir * 2).clamp(14.0, 30.0);
    AppState.setFontScale(next / kNxFontBase);
  }

  /// معاينة النص فوق قسم القراءة — مسطحة، بتتغيّر مع الحجم والوزن والخط
  /// والتشكيل.
  Widget _preview() => AnimatedBuilder(
        animation: Listenable.merge([
          AppState.fontScale,
          AppState.fontFamily,
          AppState.verseWeightValue,
          AppState.tashkeel,
        ]),
        builder: (context, _) {
          const sample = 'الْكَلِمَةُ صَارَ جَسَدًا';
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 14),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                    color: V3.veil(0.07), width: 0.8),
              ),
            ),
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

  /// عرض الأسفار: أربع أيقونات في سطر واحد مسطح، المختار سماوي.
  static const _layouts = <(String, IconData)>[
    ('compact', Icons.view_agenda_rounded),
    ('list', Icons.view_list_rounded),
    ('squares', Icons.grid_view_rounded),
    ('grid', Icons.apps_rounded),
  ];

  Widget _layoutRow() => ValueListenableBuilder<String>(
        valueListenable: AppState.booksLayout,
        builder: (_, v, __) => Row(children: [
          for (var i = 0; i < _layouts.length; i++)
            Expanded(
              child: V3Pressable(
                onTap: () => AppState.setBooksLayout(_layouts[i].$1),
                builder: (p) => SizedBox(
                  height: V3.h(46),
                  child: Center(
                    child: Icon(_layouts[i].$2,
                        size: 22,
                        color: _layouts[i].$1 == v
                            ? V3.cyan
                            : (p ? V3.ink : V3.ink2)),
                  ),
                ),
              ),
            ),
        ]),
      );

  Widget _toggleRow(String t, bool v, {String? key, bool last = false}) => _row(
        last: last,
        onTap: onToggle == null || key == null ? null : () => onToggle!(key, !v),
        child: Row(children: [
          Expanded(
              child: Text(t, style: V3.ui(14, FontWeight.w500, V3.ink))),
          V3Switch(
            on: v,
            onTap: onToggle == null || key == null
                ? null
                : () => onToggle!(key, !v),
          ),
        ]),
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
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(160)),
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    const Spacer(),
                    const V3PillHead(title: 'الإعدادات', sub: 'القراءة والصوت'),
                    const Spacer(),
                    const SizedBox(width: 38),
                  ]),
                  // ── القراءة ──
                  _section('القراءة'),
                  // لون النص فوق خالص في قسم الخط (ماركو ٢٢/١٢).
                  const V3InkRow(),
                  const SizedBox(height: 10),
                  _preview(),
                  _sub('حجم النص'),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: V3.h(14)),
                    child: Column(children: [
                      _sliderRow(
                        value: _sizeLabel,
                        v: _sizePoints,
                        min: 14,
                        max: 30,
                        onChanged: (x) =>
                            AppState.setFontScale(x / kNxFontBase),
                        smallA: 12,
                        bigA: 26,
                        onSmallTap: () => _step(-1),
                        onBigTap: () => _step(1),
                      ),
                      Divider(
                          height: V3.h(18),
                          thickness: 0.8,
                          color: V3.veil(0.07)),
                    ]),
                  ),
                  // وزن النص: أربع درجات، كل واحدة سطر بعرض الشاشة.
                  _sub('وزن النص'),
                  AnimatedBuilder(
                    animation: AppState.verseWeightValue,
                    builder: (context, _) => Column(children: [
                      for (var i = 0; i < _weights.length; i++)
                        _opt(_weights[i].$1,
                            on: AppState.verseWeight.value == _weights[i].$2,
                            onTap: () =>
                                AppState.setVerseWeight(_weights[i].$2)),
                    ]),
                  ),
                  // الخط: ستة أنماط، كل نمط سطر لوحده.
                  _section('الخط'),
                  AnimatedBuilder(
                    animation: AppState.fontFamily,
                    builder: (context, _) => V3StyleGrid(
                      items: [
                        for (var i = 0;
                            i < AppState.scriptureFonts.length;
                            i++)
                          (
                            'النمط '
                                '${_ordinals[i.clamp(0, _ordinals.length - 1)]}',
                            AppState.scriptureFonts[i].family,
                            AppState.scriptureFonts[i].id,
                          ),
                      ],
                      selected: AppState.fontFamily.value,
                      onPick: AppState.setFontFamily,
                    ),
                  ),
                  _section('عرض الأسفار'),
                  _layoutRow(),
                  Divider(
                      height: V3.h(18),
                      thickness: 0.8,
                      color: V3.veil(0.07)),
                  _toggleRow('تشكيل النص العربي', tashkeel, key: 'tashkeel'),
                  // ── الثيم ──
                  _section('الثيم'),
                  ValueListenableBuilder<String>(
                    valueListenable: AppState.bgId,
                    builder: (context, id, _) {
                      final light = AppState.bgById(id).light;
                      void pick(bool wantLight) {
                        final saved = AppState.lastBgFor(wantLight);
                        final target = saved != null
                            ? AppState.bgById(saved)
                            : AppState.backgrounds.firstWhere(
                                (b) => b.light == wantLight,
                                orElse: () => AppState.backgrounds.first,
                              );
                        AppState.setBg(target.id);
                      }

                      return Column(children: [
                        _optIcon('فاتح', Icons.light_mode_rounded,
                            on: light, onTap: () => pick(true)),
                        _optIcon('غامق', Icons.dark_mode_rounded,
                            on: !light, last: true, onTap: () => pick(false)),
                      ]);
                    },
                  ),
                  // ── الخلفية ──
                  _section('الخلفية'),
                  _row(
                    onTap: onBackground,
                    last: true,
                    child: Row(children: [
                      Expanded(
                          child: Text(bgName,
                              style:
                                  V3.ui(14, FontWeight.w500, V3.ink))),
                      V3Claude(
                          text: 'تغيير',
                          icon: Icons.image_outlined,
                          height: V3.h(34),
                          onTap: onBackground),
                    ]),
                  ),
                  // ── الصوت ──
                  _section('الصوت'),
                  _row(
                    child: Row(children: [
                      Expanded(
                          child: Text('الصوت المحيط',
                              style: V3.ui(14, FontWeight.w500, V3.ink))),
                      V3Claude(
                          text: 'تغيير',
                          icon: Icons.graphic_eq_rounded,
                          height: V3.h(34),
                          onTap: () => showV3AmbientSheet(context)),
                    ]),
                  ),
                  _row(
                    last: true,
                    child: Row(children: [
                      Expanded(
                          child: Text('قارئ الإصحاحات',
                              style: V3.ui(14, FontWeight.w500, V3.ink))),
                      const V3PlainTag('الترجمة العربية الجديدة'),
                    ]),
                  ),
                  // ── عن التطبيق ──
                  SizedBox(height: V3.h(14)),
                  _row(
                    last: true,
                    onTap: onAbout,
                    child: Row(children: [
                      V3BareIcon(
                        box: 30,
                        child: Icon(Icons.info_outline_rounded,
                            size: 22, color: V3.cyan),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('عن التطبيق',
                            style: V3.ui(14, FontWeight.w500, V3.ink)),
                      ),
                      Text(isolateDigits('الإصدار $kAppVersion'),
                          style: V3.ui(11, FontWeight.w500, V3.ink3)),
                      const SizedBox(width: 6),
                      Icon(Icons.chevron_right_rounded,
                          size: 18, color: V3.ink3),
                    ]),
                  ),
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav, showMini: false),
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
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(120)),
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    const Spacer(),
                    V3PillHead(title: 'عن التطبيق', sub: isolateDigits('إصدار $version')),
                    const Spacer(),
                    const SizedBox(width: 38),
                  ]),
                  const SizedBox(height: 16),
                  Center(child: V3Cross(size: 34)),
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
                  const SizedBox(height: 12),
                  const _UpdateCard(),
                ]),
              ),
            ),
            V3Nav(active: navActive + 1, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}


/// كارت التحديث الداخلي في «عن التطبيق» (ماركو ٢٥/١٢): بيقرأ ملف التغذية
/// الغير معلن، يقارن بالنسخة المثبّتة على الجهاز، وينزّل الـAPK ويفتح مثبّت
/// أندرويد. مفيش تحديث إجباري، ومفيش أي حاجة بتتنشر من هنا.
/// للرندرات: تثبيت حالة «فيه تحديث» في كارت التحديث قبل الرسم.
void debugUpdateCardFeed(UpdateInfo? f) => _UpdateCard.debugFeed = f;

class _UpdateCard extends StatefulWidget {
  const _UpdateCard();

  /// للرندرات بس: حالة «فيه تحديث» جاهزة عشان ماركو يشوف شكلها من غير نت.
  static UpdateInfo? debugFeed;

  @override
  State<_UpdateCard> createState() => _UpdateCardState();
}

class _UpdateCardState extends State<_UpdateCard> {
  InstalledApp? _cur;
  UpdateInfo? _feed;
  bool _checking = false;
  bool _downloading = false;
  double? _progress;
  bool _hasUpdate = false;
  String _status = '';

  @override
  void initState() {
    super.initState();
    final d = _UpdateCard.debugFeed;
    if (d != null) {
      _feed = d;
      _hasUpdate = true;
      _status = 'فيه تحديث جديد ${isolateDigits(d.version)}';
    }
    installedApp().then((a) {
      if (mounted) setState(() => _cur = a);
    });
  }

  Future<void> _check() async {
    if (_checking || _downloading) return;
    setState(() {
      _checking = true;
      _hasUpdate = false;
      _feed = null;
      _status = 'بيدوّر على تحديث…';
    });
    final cur = _cur ?? await installedApp();
    final feed = await fetchUpdateInfo();
    if (!mounted) return;
    if (feed == null) {
      setState(() {
        _checking = false;
        _cur = cur;
        _status = 'معرفناش نقرا التحديث. اتأكد من النت وجرّب تاني.';
      });
      return;
    }
    final newer = isNewer(feed, cur);
    setState(() {
      _checking = false;
      _cur = cur;
      _feed = newer ? feed : null;
      _hasUpdate = newer;
      _status = newer
          ? 'فيه تحديث جديد ${isolateDigits(feed.version)}'
          : 'إنت على آخر إصدار';
    });
  }

  Future<void> _download() async {
    final feed = _feed;
    if (feed == null || _downloading) return;
    setState(() {
      _downloading = true;
      _progress = null;
      _status = 'بننزّل التحديث…';
    });
    final f = await downloadApk(feed.url, (p) {
      if (!mounted) return;
      setState(() {
        _progress = p;
        if (p != null) {
          _status =
              'بننزّل التحديث… ${isolateDigits('${(p * 100).round()}')}٪';
        }
      });
    });
    if (!mounted) return;
    if (f == null) {
      setState(() {
        _downloading = false;
        _status = 'التنزيل فشل. جرّب تاني.';
      });
      return;
    }
    final r = await installApk(f);
    if (!mounted) return;
    setState(() {
      _downloading = false;
      _status = switch (r) {
        'started' => 'فتحنا المثبّت. كمّل التثبيت من الشاشة اللي طلعت.',
        'permission' =>
          'اسمح للتطبيق إنه يثبّت تطبيقات، وبعدها دوس «نزّل وثبّت» تاني.',
        'missing' => 'الملف مش موجود. نزّله تاني.',
        _ => 'معرفناش نفتح المثبّت.',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final cur = _cur;
    final busy = _checking || _downloading;
    return V3GlassBox(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: V3.card(radius: 18),
      child:
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
              child: Text('تحديث التطبيق',
                  style: V3.ui(12.5, FontWeight.w700, V3.ink))),
          if (cur != null && cur.version.isNotEmpty)
            Text(isolateDigits('المثبّت ${cur.label}'),
                style: V3.ui(10.5, FontWeight.w600, V3.ink3)),
        ]),
        if (_feed != null && _feed!.notes.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(_feed!.notes,
              textAlign: TextAlign.center,
              style: V3.ui(10.5, FontWeight.w500, V3.ink2, h: 1.7)),
        ],
        if (_status.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(_status,
              textAlign: TextAlign.center,
              style: V3.ui(10.5, FontWeight.w600,
                  _hasUpdate ? V3.cyan : V3.ink2, h: 1.6)),
        ],
        if (_downloading) ...[
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 4,
              backgroundColor: V3.veil(0.10),
              valueColor: AlwaysStoppedAnimation<Color>(V3.cyan),
            ),
          ),
        ],
        const SizedBox(height: 10),
        V3ClaudeButton(
          _hasUpdate ? 'نزّل وثبّت' : 'افحص التحديث',
          glass: true,
          on: _hasUpdate,
          onTap: busy ? null : (_hasUpdate ? _download : _check),
        ),
      ]),
    );
  }
}
