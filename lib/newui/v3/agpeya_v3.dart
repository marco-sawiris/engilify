import 'package:flutter/material.dart';

import '../../bible.dart' show normalizeArabic;
import '../../content/agpeya_content.dart';
import '../../content/registry.dart';
import 'books_v3.dart' show V3LayoutBar;
import 'v3.dart';

/// شاشة الأجبية بالشكل المرجعي: شريط سواعي أفقي + كارت الساعة + صفوف الأقسام
/// + ميني بلير عائم + بار التنقل.
/// لون الساعة المختارة في كروت الأجبية: بني غامق مقروء على الصور
/// الدهبي (ماركو ٢٤/١٢: «اللون اللبني على الدهب مش متناسق»).
const Color kV3AgpeyaSelected = Color(0xFF4A2E1A);


class V3Agpeya extends StatelessWidget {
  final List<String> hours;
  final int selectedHour;
  final String hourTitle;
  final String hourSub;

  /// شرائح تحت عنوان الساعة: «دلوقتي» / «آخر ما فتحت».
  final List<String> hourBadges;

  /// سطر توضيحي تحت الشرائح (زي «تسجيل واحد بيبدأ بالغروب وبعده النوم»).
  final String hourNote;
  final String fullDuration;
  final List<(String, String, int)> rows; // (عنوان، سطر تحت، نوع الأيقونة: 0 تشغيل، 1 سهم، 2 موجة)

  /// صف الصلاة اللي وقتها دلوقتي (شريحة «دلوقتي») — -1 = مفيش.
  final int nowRow;

  /// صف آخر صلاة اتفتحت (سطر «آخر ما فتحت») — -1 = مفيش.
  final int lastRow;

  /// ملاحظات تحت الصفوف: فهرس الصف → السطر (زي «تسجيل واحد بيبدأ بالغروب
  /// وبعده النوم»).
  final Map<int, String> notes;
  final bool playing;
  final String nowPos;
  final String totalPos;
  final double progress;

  /// القارئ المختار اللي الصوت هيشتغل بيه — والضغط عليه بيفتح اختيار القارئ.
  final String reader;
  final VoidCallback? onReader;

  /// الأفعال (فاضي = العنصر مش بيتضغط).
  final VoidCallback? onBack;
  final ValueChanged<int>? onHour;
  final VoidCallback? onPlay;
  final VoidCallback? onPause;
  final VoidCallback? onSearch;
  final VoidCallback? onSettings;

  /// تسجيلات مش بتخص ساعة واحدة (زي «الغروب والنوم» عند عادل ماهر وجرجس).
  final List<(String label, String url)> extras;
  final void Function(String url, String label)? onExtra;
  final ValueChanged<int>? onRow;

  /// طريقة عرض السواعي — نفس أزرار طريقة العرض الأربعة اللي في الكتاب
  /// المقدس (ماركو ٢٤/١٢): 'compact' / 'list' / 'squares' / 'grid'.
  final String layout;

  /// صورة كل ساعة بنفس ترتيب `hours` (من أصول التطبيق ap_*.jpg — ماركو
  /// ٢٤/١٢: «الأجبية ليها صور»). فاضية = كارت نص من غير صورة.
  final List<String> hourImages;
  final ValueChanged<String>? onLayout;
  final int navActive;
  final ValueChanged<int>? onNav;
  const V3Agpeya({
    super.key,
    this.hours = const ['باكر', 'الثالثة', 'السادسة', 'التاسعة', 'الغروب', 'النوم', 'نصف الليل'],
    this.selectedHour = 1,
    this.hourTitle = 'صلاة الساعة الثالثة',
    this.hourSub = 'تذكار حلول الروح القدس · 18 دقيقة',
    this.hourBadges = const [],
    this.hourNote = '',
    this.fullDuration = '18:24',
    this.rows = const [],
    this.playing = true,
    this.nowPos = '04:12',
    this.totalPos = '18:24',
    this.progress = 0.23,
    this.reader = '',
    this.nowRow = -1,
    this.lastRow = -1,
    this.notes = const {},
    this.onReader,
    this.onBack,
    this.onHour,
    this.onPlay,
    this.onPause,
    this.onSearch,
    this.onSettings,
    this.extras = const [],
    this.onExtra,
    this.onRow,
    this.layout = 'compact',
    this.onLayout,
    this.hourImages = const [],
    this.navActive = 2,
    this.onNav,
  });

  /// شريحة صغيرة تحت عنوان الصلاة.
  Widget _badge(String text, Color color, {bool strong = false}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: strong ? 0.16 : 0.08),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: color.withValues(alpha: strong ? 0.5 : 0.25)),
        ),
        child: Text(text,
            style: V3.ui(9.5, strong ? FontWeight.w800 : FontWeight.w600, color)),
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
                    V3IconBtn(Icons.chevron_left_rounded,
                        onTap: onBack, glass: true),
                    Expanded(
                        child: Center(
                            child: V3PillHead(
                                title: 'الأجبية',
                                sub: 'صلوات السواعي · صوت مسموع',
                                sound: true))),
                    V3IconBtn(Icons.search_rounded,
                        onTap: onSearch, glass: true),
                    const SizedBox(width: 12),
                    V3IconBtn(Icons.settings_outlined,
                        onTap: onSettings, glass: true),
                  ]),
                  const SizedBox(height: 14),
                  if (extras.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Row(children: [
                      Icon(Icons.library_music_rounded,
                          color: V3.cyan, size: 17),
                      const SizedBox(width: 7),
                      Text('تسجيلات أخرى',
                          style: V3.ui(14, FontWeight.w800, V3.ink)),
                    ]),
                    const SizedBox(height: 8),
                    for (final e in extras) ...[
                      V3Pressable(
                        glass: false,
                        onTap: onExtra == null ? null : () => onExtra!(e.$2, e.$1),
                        builder: (p) => V3ListRow(
                        pressed: p,
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        child: Row(children: [
                            Icon(Icons.play_circle_fill_rounded,
                                color: V3.cyan, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                                child: Text(e.$1,
                                    style: V3.ui(13, FontWeight.w700, V3.ink))),
                            Text('تسجيل واحد',
                                style: V3.ui(10, FontWeight.w500, V3.ink3)),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                  Center(child: Text('شريط السواعي', style: V3.ui(13, FontWeight.w700, V3.ink))),
                  const SizedBox(height: 8),
                  // أزرار طريقة العرض الأربعة (ماركو ٢٤/١٢) — نفس شريط شاشة
                  // الكتاب المقدس بالظبط: نفس الشكل ونفس الترتيب ونفس الثبات
                  // في المكان، واللي بيتغير لون المختار بس (#20C7E8).
                  V3LayoutBar(
                      layout: layout,
                      onPick: onLayout,
                      expand: true,
                      glass: true,
                      columns: 4,
                      height: 44),
                  const SizedBox(height: 10),
                  _hours(),
                  const SizedBox(height: 14),
                  // كارت الساعة
                  V3GlassBox(
                    padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                    decoration: V3.card(strong: true),
                    child: Column(children: [
                      Text(hourTitle, style: V3.ui(21, FontWeight.w800, V3.ink)),
                      const SizedBox(height: 6),
                      Text(hourSub, style: V3.ui(11.5, FontWeight.w500, V3.ink2)),
                      // زي الشاشة القديمة بالحرف: «دلوقتي» شيبس زجاج خفيف بلون
                      // النص (مش سماوي)، و«آخر ما فتحت» نص سماوي من غير إطار.
                      if (hourBadges.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                for (final b in hourBadges)
                                  if (b == 'دلوقتي')
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: V3.veil(0.06),
                                        borderRadius: BorderRadius.circular(9),
                                        border: Border.all(
                                            color: V3.veil(0.14)),
                                      ),
                                      child: Text(b,
                                          style: V3.ui(9.5, FontWeight.w800,
                                              V3.ink.withValues(alpha: 0.8))),
                                    )
                                  else
                                    Text(b,
                                        style: V3.ui(11, FontWeight.w600,
                                            V3.cyan.withValues(alpha: 0.85))),
                              ]),
                        ),
                      if (hourNote.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(western(hourNote),
                              textAlign: TextAlign.center,
                              style: V3.ui(11, FontWeight.w500,
                                  V3.cyan.withValues(alpha: 0.8))),
                        ),
                      if (reader.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Center(
                          child: V3Pressable(
                            glass: false,
                            onTap: onReader,
                            builder: (p) => V3ListRow(
                            pressed: p,
                            padding: const EdgeInsets.fromLTRB(10, 5, 8, 5),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                                Icon(Icons.record_voice_over_rounded,
                                    size: 13, color: V3.cyan),
                                const SizedBox(width: 5),
                                Text('اسمع الصلاة بصوت: $reader',
                                    style: V3.ui(11, FontWeight.w600, V3.ink2)),
                                const SizedBox(width: 3),
                                Icon(Icons.expand_more_rounded,
                                    size: 15, color: V3.ink3),
                              ]),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      V3Claude(
                        text: 'تشغيل الصلاة كاملة بصوت مسموع',
                        icon: Icons.play_arrow_rounded,
                        height: V3.h(46),
                        fontSize: 12.5,
                        fill: true,
                        glass: true,
                        onTap: onPlay,
                      ),
                      const SizedBox(height: 8),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.graphic_eq_rounded, size: 11, color: V3.cyan),
                        const SizedBox(width: 4),
                        Text('صوت مسموع', style: V3.ui(9.5, FontWeight.w500, V3.ink3)),
                        const SizedBox(width: 10),
                        Text(fullDuration, style: V3.ui(10.5, FontWeight.w600, V3.ink2)),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  for (var ri = 0; ri < rows.length; ri++) ...[
                    V3Pressable(
                      glass: false,
                      onTap: onRow == null ? null : () => onRow!(ri),
                      builder: (p) => V3ListRow(
                      pressed: p,
                      padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            // سطر المقتطف الرمادي اتشال (ماركو ٢٣/١٢: «شيل
                            // السطر اللي تحت») — العنوان لوحده والصف أقصر.
                            Text(western(rows[ri].$1), style: V3.ui(14, FontWeight.w700, V3.ink)),
                            if (ri == nowRow || ri == lastRow || notes[ri] != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Wrap(spacing: 6, runSpacing: 4, children: [
                                  if (ri == nowRow)
                                    _badge('دلوقتي', V3.cyan, strong: true),
                                  if (ri == lastRow)
                                    _badge('آخر ما فتحت', V3.cyan),
                                  if (notes[ri] != null)
                                    Text(western(notes[ri]!),
                                        style: V3.ui(10, FontWeight.w500, V3.cyan)),
                                ]),
                              ),
                          ]),
                        ),
                        const SizedBox(width: 10),
                        if (rows[ri].$3 == 0)
                          V3ClaudeRound(Icons.play_arrow_rounded,
                              size: 32,
                              glass: true,
                              onTap: onRow == null ? null : () => onRow!(ri))
                        else if (rows[ri].$3 == 1)
                          Icon(Icons.chevron_right_rounded, size: 20, color: V3.ink3)
                        else
                          Icon(Icons.graphic_eq_rounded, size: 18, color: V3.cyan),
                      ]),
                    ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ]),
              ),
            ),
            if (playing)
              Container(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E2138),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: V3.cardLine.withValues(alpha: 0.8)),
                ),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('قيد التشغيل · \u2066$nowPos / $totalPos\u2069',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: V3.ui(10.5, FontWeight.w600, V3.ink2)),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 3.5,
                          backgroundColor: const Color(0xFF12325A),
                          valueColor: AlwaysStoppedAnimation(V3.cyan),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 10),
                  V3ClaudeRound(Icons.pause_rounded,
                      size: 34, glass: true, onTap: onPause),
                ]),
              ),
            V3Nav(active: navActive, onPick: onNav, showMini: false),
          ]),
        ),
      ),
    );
  }

  /// السواعي بالشكل المختار من أزرار طريقة العرض — نفس عدد الأعمدة اللي
  /// بيستخدمه الكتاب المقدس: ٢ (مستطيلات) / ١ (قائمة) / ٤ (مربعات) /
  /// ٥ (شبكة).
  ///
  /// ماركو ٢٤/١٢: «خليها دايرة عشان الصورة دايرة» — صور السواعي مداليات
  /// دايرية، فالمربعات والشبكة كارت دايرة كاملة على قد المدالية،
  /// والمستطيلات دايرة على جنب والاسم جنبها.
  Widget _hours() {
    if (layout == 'list') {
      return Column(children: [
        for (var i = 0; i < hours.length; i++) ...[
          _hourRow(i),
          if (i < hours.length - 1) const SizedBox(height: 8),
        ],
      ]);
    }
    final cols = switch (layout) {
      'squares' => 4,
      'grid' => 5,
      _ => 2,
    };
    return LayoutBuilder(builder: (context, c) {
      const gap = 8.0;
      final w = (c.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (var i = 0; i < hours.length; i++)
            layout == 'compact' ? _hourWide(i, w) : _hourCircle(i, w),
        ],
      );
    });
  }

  /// صف ساعة في وضع «قائمة»: صورة صغيرة مستديرة + الاسم + علامة صح
  /// للمختار.
  Widget _hourRow(int i) {
    final on = i == selectedHour;
    // ماركو ٢٤/١٢: اللبني مش متناسق على الدهبي — المختار في كروت
    // السواعي بقى بني غامق، ونفس الدرجة في الأربع أوضاع.
    const accent = kV3AgpeyaSelected;
    final img = i < hourImages.length ? hourImages[i] : '';
    return SizedBox(
      height: V3.h(64),
      child: Container(
        foregroundDecoration: on
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent, width: 2),
              )
            : null,
        child: v3GlassButton(
        onTap: onHour == null ? null : () => onHour!(i),
        radius: 14,
        shine: false,
        // نفس تعبئة كل الصفوف — الاختيار بيبان من لون الاسم بس.
        fillColors: kV3GlassDarkFill,
        rimAlpha: kV3GlassDarkRim,
        pressTiltDeg: 8,
        pressScale: 0.94,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(children: [
          if (img.isNotEmpty)
            // دايرة زي باقي الأوضاع (ماركو ٢٤/١٢).
            _hourDisc(img, V3.h(48)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(western(hours[i]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: V3.ui(14, on ? FontWeight.w800 : FontWeight.w600,
                    on ? accent : V3.ink)),
          ),
        ]),
        ),
      ),
    );
  }

  /// قرص الساعة: الصورة مقصوصة جوه الدايرة، مكبّرة (١٫٢٠×) عشان الريم
  /// الدهبي المرسوم جوه بعض الصور يخرج بره القص. مفيش أي حلقة أو إطار
  /// على أي كارت (ماركو ٢٤/١٢: «شيل التحديد اللي شبه الدايرة»).
  Widget _hourDisc(String img, double d, {bool on = false}) => SizedBox(
        width: d,
        height: d,
        child: Stack(fit: StackFit.expand, children: [
          ClipOval(
            child: img.isEmpty
                ? const ColoredBox(color: Color(0xFFE3D6B8))
                : Transform.scale(
                    scale: 1.20,
                    child: Image.asset(img,
                        width: d, height: d, fit: BoxFit.cover),
                  ),
          ),
          // المختار بس: إطار بني غامق على أطراف الدايرة نفسها (ماركو ٢٤/١٢:
          // «خلي التحديد على أطراف الدايرة»).
          if (on)
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: kV3AgpeyaSelected, width: 2),
                ),
              ),
            ),
        ]),
      );

  /// كارت ساعة في «مربعات» و«شبكة»: دايرة كاملة على قد المدالية،
  /// الصورة مالية الدايرة من الحافة للحافة، والاسم تحتها.
  /// مفيش أي حلقة أو إطار أو علامة على المختار — الاختيار بيبان من لون
  /// الاسم بس (ماركو ٢٤/١٢).
  Widget _hourCircle(int i, double d) {
    final on = i == selectedHour;
    const accent = kV3AgpeyaSelected;
    final img = i < hourImages.length ? hourImages[i] : '';
    return SizedBox(
      width: d,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        GestureDetector(
          onTap: onHour == null ? null : () => onHour!(i),
          child: _hourDisc(img, d, on: on),
        ),
        SizedBox(height: V3.h(6)),
        Text(western(hours[i]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: V3.ui(11.5, on ? FontWeight.w800 : FontWeight.w600,
                on ? accent : V3.ink)),
      ]),
    );
  }

  /// كارت ساعة في «مستطيلات»: دايرة على قد المدالية على جنب، والاسم
  /// جنبها على كارت زي كروت القائمة.
  Widget _hourWide(int i, double w) {
    final on = i == selectedHour;
    const accent = kV3AgpeyaSelected;
    final img = i < hourImages.length ? hourImages[i] : '';
    final d = V3.h(52);
    return SizedBox(
      width: w,
      height: V3.h(66),
      child: Container(
        foregroundDecoration: on
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent, width: 2),
              )
            : null,
        child: v3GlassButton(
        onTap: onHour == null ? null : () => onHour!(i),
        radius: 14,
        shine: false,
        fillColors: kV3GlassDarkFill,
        rimAlpha: kV3GlassDarkRim,
        pressTiltDeg: 8,
        pressScale: 0.94,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(children: [
          _hourDisc(img, d),
          const SizedBox(width: 10),
          Expanded(
            child: Text(western(hours[i]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.rtl,
                style: V3.ui(14, on ? FontWeight.w800 : FontWeight.w600,
                    on ? accent : V3.ink)),
          ),
        ]),
        ),
      ),
    );
  }
}


/// بحث الأجبية: بيدوّر في نصوص كل السواعي (العناوين والفقرة)، والضغط على
/// نتيجة بيفتح الساعة على القسم نفسه. (كان في الشاشة القديمة واتشال — ماركو ١٩/١٢.)
class V3AgpeyaSearchPage extends StatefulWidget {
  /// فتح نتيجة: (معرّف الساعة، عنوانها، فهرس القسم).
  final void Function(String id, String title, int section)? onOpen;
  const V3AgpeyaSearchPage({super.key, this.onOpen});

  @override
  State<V3AgpeyaSearchPage> createState() => _V3AgpeyaSearchPageState();
}

class _V3AgpeyaSearchPageState extends State<V3AgpeyaSearchPage> {
  final TextEditingController _ctl = TextEditingController();
  List<(String id, String hour, int section, String title, String snip)> _all =
      const [];
  List<(String id, String hour, int section, String title, String snip)> _hits =
      const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final entries = ContentRegistry.byId('agpeya').entries;
    final out = <(String, String, int, String, String)>[];
    for (final e in entries) {
      final secs = await AgpeyaContent.sections(e.id) ?? const [];
      for (var i = 0; i < secs.length; i++) {
        final body = secs[i].paragraphs.join(' ').replaceAll('\n', ' ');
        out.add((e.id, e.title, i, secs[i].title, body));
      }
    }
    if (!mounted) return;
    setState(() {
      _all = out;
      _loading = false;
    });
    _run(_ctl.text);
  }

  void _run(String v) {
    final q = normalizeArabic(v.trim());
    if (q.isEmpty) {
      setState(() => _hits = const []);
      return;
    }
    final out = <(String, String, int, String, String)>[];
    for (final s in _all) {
      if (normalizeArabic(s.$4).contains(q) || normalizeArabic(s.$5).contains(q)) {
        out.add(s);
        if (out.length >= 80) break;
      }
    }
    setState(() => _hits = out);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), 0),
              child: Row(children: [
                V3IconBtn(Icons.chevron_left_rounded,
                    onTap: () => Navigator.maybePop(context), glass: true),
                const Spacer(),
                V3PillHead(
                    title: 'بحث الأجبية',
                    sub: _loading
                        ? 'بيتحمّل…'
                        : (_hits.isEmpty
                            ? 'صلوات السواعي'
                            : arCount(_hits.length, 'نتيجة واحدة',
                                'نتيجتان', 'نتائج', 'نتيجة'))),
                const Spacer(),
                const SizedBox(width: 36),
              ]),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: V3.h(18)),
              child: V3GlassBox(
                height: V3.h(46),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration:
                    V3Claude.shell(radius: 8),
                child: Row(children: [
                  Icon(Icons.search_rounded, size: 19, color: V3.cyan),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _ctl,
                      autofocus: true,
                      textDirection: TextDirection.rtl,
                      style: V3.ui(13.5, FontWeight.w500, V3.ink),
                      cursorColor: V3.cyan,
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'ابحث في صلوات الأجبية',
                        hintStyle: V3.ui(13, FontWeight.w400, V3.ink3),
                      ),
                      onChanged: _run,
                    ),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _hits.isEmpty
                  ? Center(
                      child: Text(
                          _loading
                              ? ''
                              : (_ctl.text.trim().isEmpty
                                  ? 'اكتب كلمة للبحث في الصلوات'
                                  : 'مفيش نتيجة للبحث ده'),
                          style: V3.ui(12.5, FontWeight.w500, V3.ink3)))
                  : ListView.separated(
                      // آخر نتيجة لازم تطلع فوق شريط التنقل
                      padding: EdgeInsets.fromLTRB(
                          V3.h(18),
                          0,
                          V3.h(18),
                          V3.h(24) + MediaQuery.viewPaddingOf(context).bottom),
                      itemCount: _hits.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final h = _hits[i];
                        return v3DarkGlass(
                          onTap: () {
                            final f = widget.onOpen;
                            if (f == null) return;
                            Navigator.maybePop(context);
                            f(h.$1, h.$2, h.$3);
                          },
                          radius: 8,
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                          child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Text(h.$2,
                                        style: V3.ui(11.5, FontWeight.w700,
                                            V3.cyan)),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(h.$4,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: V3.ui(12, FontWeight.w700,
                                              V3.ink)),
                                    ),
                                  ]),
                                  const SizedBox(height: 4),
                                  Text(h.$5,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: V3.scripture.copyWith(
                                          fontSize: 14, height: 1.7)),
                                ]),
                        );
                      }),
            ),
          ]),
        ),
      ),
    );
  }
}
