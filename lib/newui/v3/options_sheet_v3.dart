import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import '../../app_state.dart';
import '../../bible.dart';
import '../../commentary.dart';
import '../../reading_plan.dart' show arNum;
import '../sheets.dart' show nxShowSettingsSheet, kNxFontBase;
import 'live_pages.dart' show v3HighlightsPage;
import 'verse_sheets_v3.dart' show showV3CommentarySheet;
import 'v3.dart';

/// لوحة «خيارات» في المشغل (ماركو ١٨/١٢) — نفس بنية شيت «حجم ووزن الخط»
/// القديم اللي ماركو بعت صورته («كانت كده»): عنوان، معاينة لايف، سلايدر
/// حجم بسلايدر وزن، وشرائح الأنماط. وبعدهم الصفين الجداد: لون النص والخلفية.
/// مفيش أي اسم خط في الواجهة — الأنماط بس.
Future<void> showV3OptionsSheet(BuildContext context,
        {int bookIndex = -1, int chapter = 1, List<String> verses = const []}) =>
    nxShowSettingsSheet(
        context,
        (_) => V3OptionsSheet(
            bookIndex: bookIndex, chapter: chapter, verses: verses));

class V3OptionsSheet extends StatefulWidget {
  /// السفر/الإصحاح اللي الشيت مفتوح عليه — أدوات الأصحاح (نسخ/تفسير/مقدمة)
  /// محتاجة تعرفهم. -1 = من غير أدوات أصحاح.
  final int bookIndex;
  final int chapter;
  final List<String> verses;
  const V3OptionsSheet(
      {super.key, this.bookIndex = -1, this.chapter = 1, this.verses = const []});

  @override
  State<V3OptionsSheet> createState() => _V3OptionsSheetState();
}

class _V3OptionsSheetState extends State<V3OptionsSheet> {
  static const double _minSize = 14;
  static const double _maxSize = 30;

  // معاينة قصيرة عشان تبان كاملة على سطر واحد من غير قطع.
  static const _preview = 'فِي الْبَدْءِ كَانَ الْكَلِمَةُ.';

  /// أسماء الأنماط — موضعية، من غير أي اسم خط.
  static const _styleNames = [
    'النمط الأول',
    'النمط الثاني',
    'النمط الثالث',
    'النمط الرابع',
    'النمط الخامس',
    'النمط السادس',
  ];

  /// ألوان النص — خمسة ألوان حقيقية، والأبيض هو المحدد افتراضيًا لأن نص
  /// القراية أبيض أصلًا (ماركو ١٨/١٢).
  /// ألوان النص المتاحة بتيجي من AppState حسب لون الخلفية الحالي
  /// (ماركو ٢١/١٢): خلفية غامقة → الفاتحة بس، فاتحة → الغامقة بس.
  List<(String, int)> get _inks => AppState.verseInks;

  double get _size =>
      (kNxFontBase * AppState.fontScale.value).clamp(_minSize, _maxSize);

  List<(int, String)> get _grades => AppState.scriptureFont.grades;

  int get _step {
    final w = AppState.verseWeightValue.value ?? AppState.verseWeight.value;
    final g = _grades;
    var best = 0;
    var diff = 9999;
    for (var i = 0; i < g.length; i++) {
      final d = (g[i].$1 - w).abs();
      if (d < diff) {
        diff = d;
        best = i;
      }
    }
    return best;
  }

  String get _sizeLabel {
    final v = (_size - _minSize) / (_maxSize - _minSize);
    if (v < 0.2) return 'صغير';
    if (v < 0.45) return 'عادي';
    if (v < 0.7) return 'كبير';
    return 'كبير جدًا';
  }

  /// أوضاع التظليل مع الصوت: مقفول / سطر / كلمة.
  static const _hlModes = <String>['مقفول', 'سطر', 'كلمة'];

  /// الأوزان المكتوبة الأربعة (نفس اللي في شيت الخط).
  static const _weights = <(String, int)>[
    ('رفيع', 300),
    ('عادي', 400),
    ('سميك', 700),
    ('سميك جدًا', 800),
  ];

  int get _currentWeight =>
      AppState.verseWeightValue.value ?? AppState.verseWeight.value;

  /// سطح خيار مسطح: لون خفيف مختلف عن خلفية الشيت + حافة رفيعة، والمختار
  /// لبني (ماركو ٢١/١٢ — الخيارات كانت نص عريان سايح على الخلفية فمحدش
  /// يعرف إنه زرار).
  BoxDecoration _optSurface(
          {required bool on, bool pressed = false, double radius = 12}) =>
      BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: on
            ? V3.cyan.withValues(alpha: pressed ? 0.26 : 0.16)
            : Colors.white.withValues(alpha: pressed ? 0.12 : 0.07),
        border: Border.all(
          color: on
              ? V3.cyan.withValues(alpha: 0.9)
              : Colors.white.withValues(alpha: 0.10),
          width: on ? 1.4 : 1,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        AppState.fontScale,
        AppState.fontFamily,
        AppState.fontWeightStep,
        AppState.verseWeightValue,
        AppState.verseColor,
        AppState.bgId,
        AppState.syncHighlight,
      ]),
      builder: (context, _) {
        final font = AppState.scriptureFont;
        final grades = _grades;
        final step = _step.clamp(0, grades.length - 1);
        final size = _size;
        final sel = AppState.verseColor.value ?? 0xFFFFFFFF;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              // مساحة زيادة تحت عشان آخر صف مايقعدش على حرف الشاشة
              // (ماركو ٢١/١٢: «في حاجة تحت أنا مش شايفها»).
              padding: EdgeInsets.fromLTRB(
                  16, 12, 16, 16 + MediaQuery.viewPaddingOf(context).bottom),
              decoration: BoxDecoration(
                // معتم: اللي ورا الشيت مايبانش ويتلخبط مع المحتوى
                // (ماركو ٢١/١٢).
                color: const Color(0xFF07080A).withValues(alpha: 0.985),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
              ),
              // لو الشاشة أقصر من اللوحة، بتسكرول بدل ما تفيض.
              child: ConstrainedBox(
                // الشيت بياخد أغلب الشاشة عشان محتواه يبان كامل ويتسكرول
                // لآخر صف (ماركو ٢١/١٢).
                constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.80),
                child: SingleChildScrollView(
                  child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  Row(children: [
                    Text('حجم ووزن الخط',
                        style: V3.ui(15, FontWeight.w800, V3.ink)),
                    const Spacer(),
                    V3Pressable(
                      radius: 14,
                      onTap: () => Navigator.maybePop(context),
                      builder: (pressed) => Container(
                        width: 30,
                        height: V3.h(30),
                        decoration:
                            V3Claude.shell(radius: 15, pressed: pressed),
                        child: Icon(Icons.close_rounded,
                            size: 15, color: V3.ink2),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  // معاينة لايف: نفس النص بخط وحجم ووزن القراية الحاليين.
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: Colors.white.withValues(alpha: 0.04),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                          width: 0.8),
                    ),
                    child: Text(
                      _preview,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: font.family,
                        fontSize: size.clamp(_minSize, 24),
                        height: 1.8,
                        fontWeight:
                            FontWeight.values[(grades[step].$1 ~/ 100) - 1],
                        color: sel == 0xFFFFFFFF ? V3.ink : Color(sel),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('حجم النص', style: V3.ui(11.5, FontWeight.w500, V3.ink3)),
                  const SizedBox(height: 6),
                  Row(children: [
                    V3Pressable(
                      key: const ValueKey('size_down'),
                      radius: 19,
                      onTap: () => AppState.setFontScale(
                          (_size - 1).clamp(_minSize, _maxSize) / kNxFontBase),
                      builder: (pressed) => Container(
                        width: 44,
                        height: V3.h(38),
                        alignment: Alignment.center,
                        decoration:
                            _optSurface(on: false, pressed: pressed, radius: 19),
                        child: Icon(Icons.remove_rounded,
                            size: 18, color: V3.ink),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: V3.h(38),
                        alignment: Alignment.center,
                        decoration: _optSurface(on: false, radius: 19),
                        child: Text(_sizeLabel,
                            style: V3.ui(13, FontWeight.w700, V3.cyan)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    V3Pressable(
                      key: const ValueKey('size_up'),
                      radius: 19,
                      onTap: () => AppState.setFontScale(
                          (_size + 1).clamp(_minSize, _maxSize) / kNxFontBase),
                      builder: (pressed) => Container(
                        width: 44,
                        height: V3.h(38),
                        alignment: Alignment.center,
                        decoration:
                            _optSurface(on: false, pressed: pressed, radius: 19),
                        child: Icon(Icons.add_rounded,
                            size: 18, color: V3.ink),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Text('وزن النص', style: V3.ui(11.5, FontWeight.w500, V3.ink3)),
                  const SizedBox(height: 6),
                  Row(children: [
                    for (var i = 0; i < _weights.length; i++) ...[
                      Expanded(
                        child: V3Pressable(
                          key: ValueKey('weight_$i'),
                          radius: 16,
                          onTap: () => AppState.setVerseWeight(_weights[i].$2),
                          builder: (pressed) {
                            final on = _weights[i].$2 == _currentWeight;
                            return Container(
                              height: V3.h(34),
                              alignment: Alignment.center,
                              decoration: _optSurface(
                                  on: on, pressed: pressed, radius: 16),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(_weights[i].$1,
                                    maxLines: 1,
                                    style: V3.ui(11.5,
                                        on ? FontWeight.w700 : FontWeight.w500,
                                        on ? V3.cyan : V3.ink2)),
                              ),
                            );
                          },
                        ),
                      ),
                      if (i != _weights.length - 1) const SizedBox(width: 8),
                    ],
                  ]),
                  const SizedBox(height: 10),
                  Text('الخط', style: V3.ui(11.5, FontWeight.w500, V3.ink3)),
                  const SizedBox(height: 6),
                  // الست أنماط تحت بعض، كل سطر فيه الاسم + سطر معاينة بالخط
                  // نفسه (ماركو ١٦/١٢، وبيكّد عليها ٢١/١٢).
                  Column(children: [
                    for (var r = 0; r * 3 < AppState.scriptureFonts.length; r++) ...[
                      if (r > 0) const SizedBox(height: 8),
                      Row(children: [
                        for (var c = 0; c < 3; c++) ...[
                          if (c > 0) const SizedBox(width: 8),
                          Expanded(
                            child: r * 3 + c < AppState.scriptureFonts.length
                                ? _styleRow(r * 3 + c, font)
                                : const SizedBox(),
                          ),
                        ],
                      ]),
                    ],
                  ]),
                  const SizedBox(height: 10),
                  Text('لون النص', style: V3.ui(11.5, FontWeight.w500, V3.ink3)),
                  const SizedBox(height: 6),
                  Row(children: [
                    for (var i = 0; i < _inks.length; i++) ...[
                      V3Pressable(
                        key: ValueKey('ink_$i'),
                        radius: 17,
                        onTap: () => AppState.setVerseColor(_inks[i].$2),
                        builder: (pressed) => Container(
                          width: 32,
                          height: V3.h(32),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(_inks[i].$2),
                            border: Border.all(
                              color: sel == _inks[i].$2
                                  ? V3.cyan
                                  : Colors.white.withValues(alpha: 0.18),
                              width: sel == _inks[i].$2 ? 2 : 1,
                            ),
                          ),
                        ),
                      ),
                      if (i != _inks.length - 1) const SizedBox(width: 8),
                    ],
                  ]),
                  const SizedBox(height: 14),
                  // تظليل مع الصوت (ماركو ٢٢/١٢): سطر-سطر أو كلمة-كلمة،
                  // والصفحة بتمرر لوحدها على الآية اللي بتتقرا.
                  Text('تظليل مع الصوت',
                      style: V3.ui(11.5, FontWeight.w500, V3.ink3)),
                  const SizedBox(height: 6),
                  Row(children: [
                    for (var i = 0; i < _hlModes.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: V3Pressable(
                          key: ValueKey('sync_hl_$i'),
                          radius: 12,
                          onTap: () => AppState.setSyncHighlight(i),
                          builder: (pressed) => Container(
                            height: V3.h(36),
                            alignment: Alignment.center,
                            decoration: _optSurface(
                                on: AppState.syncHighlight.value == i,
                                pressed: pressed),
                            child: Text(_hlModes[i],
                                style: V3.ui(
                                    12,
                                    FontWeight.w700,
                                    AppState.syncHighlight.value == i
                                        ? V3.cyan
                                        : V3.ink)),
                          ),
                        ),
                      ),
                    ],
                  ]),
                  // قسم «الخلفية» اتشال من الشيت بالكامل (ماركو ٢١/١٢):
                  // فيه أيقونة خلفية في الهيدر، فمش محتاجينه هنا.
                  if (widget.bookIndex >= 0) ...[
                    const SizedBox(height: 14),
                    Text('الأصحاح',
                        style: V3.ui(11.5, FontWeight.w500, V3.ink3)),
                    const SizedBox(height: 6),
                    Row(children: [
                      _chapBtn('نسخ الأصحاح', Icons.copy_rounded, _copyChapter),
                      const SizedBox(width: 8),
                      _chapBtn('الآيات الملونة', Icons.format_color_fill_rounded,
                          _openHighlights),
                      const SizedBox(width: 8),
                      _chapBtn('مقدمة السفر', Icons.info_outline_rounded,
                          _openIntro),
                    ]),
                    const SizedBox(height: 8),
                    _commentaryCard(),
                  ],
                ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// زرار من أدوات الأصحاح: أيقونة فوق وليبل تحت، بنفس مادة زر كلود.
  Widget _chapBtn(String label, IconData icon, VoidCallback onTap) =>
      Expanded(
        child: V3Pressable(
          radius: 16,
          onTap: onTap,
          builder: (pressed) => V3GlassBox(
            height: V3.h(62),
            decoration: _optSurface(on: false, pressed: pressed, radius: 16),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 18, color: V3.ink2),
              const SizedBox(height: 4),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: V3.ui(10.5, FontWeight.w600, V3.ink2)),
            ]),
          ),
        ),
      );

  /// كارت التفسير: المصدر مكتوب تحت العنوان، ولو مفيش تفسير للسفر يبقى «قيد التوثيق».
  Widget _commentaryCard() {
    final has = widget.bookIndex >= 0 && Commentary.has(widget.bookIndex);
    return V3Pressable(
      radius: 18,
      onTap: has ? _openCommentary : null,
      builder: (pressed) => V3GlassBox(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: _optSurface(on: false, pressed: pressed, radius: 18),
        child: Row(children: [
          Icon(Icons.menu_book_outlined,
              size: 20, color: has ? V3.cyan : Colors.white24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('التفسير', style: V3.ui(13, FontWeight.w700, V3.ink)),
              const SizedBox(height: 2),
              Text(
                  has
                      ? 'القمص تادرس يعقوب ملطي · القمص أنطونيوس فكري'
                      : 'قيد التوثيق',
                  maxLines: 2,
                  style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
            ]),
          ),
          if (has)
            const Icon(Icons.chevron_left_rounded, size: 18, color: Colors.white38),
        ]),
      ),
    );
  }

  /// سطر نمط: الاسم على اليمين وسطر معاينة بالخط نفسه، بخط فاصل رفيع،
  /// والمختار عليه لون سماوي (مش كبسولة زجاج) — ماركو ١٦/١٢.
  /// خلية نمط: الاسم بخط النمط نفسه. الستة في سطرين، تلاتة في كل سطر
  /// (ماركو ٢١/١٢).
  Widget _styleRow(int i, dynamic font, {bool last = false}) {
    if (i >= AppState.scriptureFonts.length) return const SizedBox.shrink();
    final f = AppState.scriptureFonts[i];
    final on = f.id == font.id;
    return V3Pressable(
      key: ValueKey('stylerow_$i'),
      radius: 12,
      onTap: () => AppState.setFontFamily(f.id),
      builder: (pressed) => Container(
        height: V3.h(42),
        alignment: Alignment.center,
        decoration: _optSurface(on: on, pressed: pressed, radius: 12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(_styleNames[i.clamp(0, _styleNames.length - 1)],
                maxLines: 1,
                style: TextStyle(
                  fontFamily: f.family,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: on ? V3.cyan : V3.ink2,
                )),
          ),
        ),
      ),
    );
  }

  /// خلية نمط واحدة: الاسم بخط النمط نفسه، بتتظبط بالحجم لو ما دخلتش.
  Widget _styleCell(int i, dynamic font) {
    if (i >= AppState.scriptureFonts.length) return const SizedBox.shrink();
    final f = AppState.scriptureFonts[i];
    final on = f.id == font.id;
    return V3Pressable(
      key: ValueKey('style_$i'),
      radius: 14,
      onTap: () => AppState.setFontFamily(f.id),
      builder: (pressed) => V3GlassBox(
        height: V3.h(34),
        alignment: Alignment.center,
        decoration: V3Claude.shell(radius: 14, on: on, pressed: pressed),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              _styleNames[i.clamp(0, _styleNames.length - 1)],
              maxLines: 1,
              style: TextStyle(
                fontFamily: f.family,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: on ? V3.cyan : V3.ink2,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _copyChapter() async {
    final b = Bible.books[widget.bookIndex];
    final body = [
      for (var i = 0; i < widget.verses.length; i++)
        '${i + 1} ${widget.verses[i]}'
    ].join('\n');
    await Clipboard.setData(
        ClipboardData(text: '${b.name} ${widget.chapter}\n\n$body'));
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
        content: Text('تم نسخ الأصحاح'), duration: Duration(seconds: 2)));
  }

  void _openHighlights() {
    Navigator.maybePop(context);
    final nav = Navigator.of(context, rootNavigator: true);
    nav.push(v3Route(v3HighlightsPage()));
  }

  void _openCommentary() {
    Navigator.maybePop(context);
    showV3CommentarySheet(context,
        bookIndex: widget.bookIndex, chapter: widget.chapter);
  }

  void _openIntro() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => Container(
        margin: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
        decoration: BoxDecoration(
          color: const Color(0xFF07080A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Text('مقدمة السفر', style: V3.ui(14, FontWeight.w700, V3.ink)),
              const Spacer(),
              Text('قيد التوثيق', style: V3.ui(11, FontWeight.w500, V3.ink3)),
            ]),
            const SizedBox(height: 8),
            Text('مقدمة ${Bible.books[widget.bookIndex].name} لسه مش متسجّلة.',
                style: V3.ui(12, FontWeight.w500, V3.ink2)),
          ]),
        ),
      ),
    );
  }
}
