import 'package:flutter/material.dart';

import '../app_state.dart';
import 'selection.dart';
import 'tokens.dart';
import 'tools.dart';
import 'widgets.dart';

/// بيانات مشغل الصوت اللي بيظهر تحت في شاشة القراءة.
class NxReaderAudio {
  final String readerName;

  /// الموضع الحالي، زي «12:34 / 45:00».
  final String position;
  final bool playing;

  /// نسبة التقدم 0..1.
  final double progress;

  /// سرعة التشغيل زي «1.0×».
  final String speed;

  /// مؤقت النوم شغّال ولا لأ.
  final bool sleep;
  const NxReaderAudio({
    required this.readerName,
    required this.position,
    this.playing = false,
    this.progress = 0,
    this.speed = '1.0×',
    this.sleep = false,
  });
}

/// شاشة القراءة — تصميم جديد على بند 2 في المواصفة.
///
/// النص الكتابي هو محور الشاشة: مساحة قراءة واسعة، محاذاة يمين، تباعد أسطر
/// مريح، ورقم كل آية بالسماوي في مربع صغير هادي في أول السطر. فوق: شريط اسم
/// السفر والإصحاح مع تنقّل الإصحاحات، وتحت: مشغل الصوت (لو فيه تسجيل) وشريط
/// الأدوات الزجاجي. الشريطين بيختفوا بهدوء وانت بتنزل في القراءة ويرجعوا أول
/// ما تطلع فوق، عشان ميزحمش النص.
///
/// الوظائف كلها موجودة كـ callbacks من الشاشة الأم: حفظ الموضع وفتح الإصحاح
/// عند الآية المحفوظة، تسجيل الإصحاح كمقروء، العلامات، البحث، التشكيل وحجم
/// الخط، تحديد الآيات ونسخها ومشاركتها وتظليلها، الصوت ومزامنة الآية والكلمة،
/// السرعة، الأصوات المحيطة، مؤقت النوم، وإعدادات الخلفية.
class NxReaderScreen extends StatefulWidget {
  final String bookName;
  final int chapter;
  final List<String> verses;
  final BgTheme? bg;

  final bool bookmarked;
  final bool tashkeel;

  /// عدد إصحاحات السفر (للتنقّل ومن «الإصحاح 3 من 150»).
  final int? chapterCount;

  /// حجم خط النص (افتراضي 21).
  final double fontSize;

  /// عائلة خط الآيات (Cairo / Amiri / Almarai). null = اختيار المستخدم المحفوظ.
  final String? fontFamily;

  /// وزن خط الآيات. null = زي التصميم المعتمد من غير وزن صريح.
  final FontWeight? verseWeight;

  /// الإصحاح اتسجل كمقروء.
  final bool chapterRead;

  /// خلفية فاتحة: النص يبقى كحلي غامق بدل الأبيض.
  final bool lightBackground;

  /// سكريم قوي تحت منطقة النص بس، والصورة تفضل باينة فوق وتحت.
  final bool strongScrim;

  /// تعميق الخلفية كلها (0 = زي ما هي، 1 = كحلي كامل).
  final double bgDim;

  final int activeVerse; // -1 = مفيش تحديد تلقائي
  final int? wordVerse; // الآية اللي فيها كلمة مميزة
  final int? wordIndex;

  /// الآيات المحددة (التحديد المتعدد). فاضية = مفيش تحديد.
  final Set<int> selected;

  /// مشغل الصوت، أو null لو الإصحاح مالوش تسجيل.
  final NxReaderAudio? audio;

  final VoidCallback? onBack;
  final VoidCallback? onBookmark;
  final VoidCallback? onTools;
  final VoidCallback? onFont;
  final VoidCallback? onSettings;
  final VoidCallback? onSearch;
  final VoidCallback? onPrevChapter;
  final VoidCallback? onNextChapter;
  final void Function(int verse)? onLongPressVerse;
  final void Function(int verse)? onTapVerse;
  final VoidCallback? onPlayPause;
  final void Function(double value)? onSeek;
  final VoidCallback? onSpeed;
  final VoidCallback? onSleep;

  /// الآية السابقة / التالية في التشغيل الصوتي.
  final VoidCallback? onPrevVerse;
  final VoidCallback? onNextVerse;

  /// فتح شيت الأصوات المحيطة.
  final VoidCallback? onAmbient;
  final VoidCallback? onCopy;
  final VoidCallback? onShare;
  final VoidCallback? onHighlight;
  final VoidCallback? onClearSelection;
  final bool highlighted;

  const NxReaderScreen({
    super.key,
    required this.bookName,
    required this.chapter,
    required this.verses,
    this.bg,
    this.bookmarked = false,
    this.tashkeel = true,
    this.chapterCount,
    this.fontSize = 21,
    this.fontFamily,
    this.verseWeight,
    this.chapterRead = false,
    this.lightBackground = false,
    this.strongScrim = false,
    this.bgDim = 0,
    this.activeVerse = -1,
    this.wordVerse,
    this.wordIndex,
    this.selected = const {},
    this.audio,
    this.onBack,
    this.onBookmark,
    this.onTools,
    this.onFont,
    this.onSettings,
    this.onSearch,
    this.onPrevChapter,
    this.onNextChapter,
    this.onLongPressVerse,
    this.onTapVerse,
    this.onPlayPause,
    this.onSeek,
    this.onSpeed,
    this.onSleep,
    this.onPrevVerse,
    this.onNextVerse,
    this.onAmbient,
    this.onCopy,
    this.onShare,
    this.onHighlight,
    this.onClearSelection,
    this.highlighted = false,
  });

  @override
  State<NxReaderScreen> createState() => _NxReaderScreenState();
}

class _NxReaderScreenState extends State<NxReaderScreen> {
  static final _tashkeelRe = RegExp(
    '[\u0617-\u061A\u064B-\u0652\u0670\u06D6-\u06ED]',
  );

  final _scroll = ScrollController();
  final _keys = <int, GlobalKey>{};
  bool _barsHidden = false;
  bool _playerOpen = false;
  double _lastOffset = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant NxReaderScreen old) {
    super.didUpdateWidget(old);
    // الآية اللي بتتقرأ صوتيًا: الشاشة تروحلها لوحدها.
    if (widget.activeVerse != old.activeVerse && widget.activeVerse >= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealActive());
    }
  }

  void _revealActive() {
    final ctx = _keys[widget.activeVerse]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      alignment: 0.3,
    );
  }

  /// الشريطين يختفوا بهدوء وانت بتنزل، ويرجعوا أول ما تطلع.
  void _onScroll() {
    final o = _scroll.offset;
    final d = o - _lastOffset;
    _lastOffset = o;
    if (d > 6 && o > 60 && !_barsHidden) setState(() => _barsHidden = true);
    if (d < -6 && _barsHidden) setState(() => _barsHidden = false);
  }

  String _strip(String s) => s.replaceAll(_tashkeelRe, '');

  @override
  Widget build(BuildContext context) {
    final selecting = widget.selected.isNotEmpty;
    return Scaffold(
      backgroundColor: Nx.navy,
      body: NxBackdrop(
        bg: widget.bg,
        child: Stack(
          children: [
            if (widget.bgDim > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: Nx.navy.withValues(alpha: widget.bgDim),
                  ),
                ),
              ),
            // تغميق القراءة: النص هو العنصر البصري الأول.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: widget.strongScrim
                          ? [
                              Nx.navy.withValues(alpha: 0.10),
                              Nx.navy.withValues(alpha: 0.86),
                              Nx.navy.withValues(alpha: 0.86),
                              Nx.navy.withValues(alpha: 0.20),
                            ]
                          : [
                              Nx.navy.withValues(alpha: 0.62),
                              Nx.navyDeep.withValues(alpha: 0.40),
                              Nx.navyDeep.withValues(alpha: 0.52),
                            ],
                      stops: widget.strongScrim
                          ? const [0.0, 0.06, 0.94, 1.0]
                          : const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  AnimatedSlide(
                    offset: _barsHidden ? const Offset(0, -1.05) : Offset.zero,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    child: AnimatedOpacity(
                      opacity: _barsHidden ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: _header(),
                    ),
                  ),
                  Expanded(child: _list()),
                  AnimatedSlide(
                    offset: _barsHidden && !selecting
                        ? const Offset(0, 1.05)
                        : Offset.zero,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    child: AnimatedOpacity(
                      opacity: _barsHidden && !selecting ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: _bottom(selecting),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------- الهيدر

  Widget _header() {
    final total = widget.chapterCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Nx.gutter, 4, Nx.gutter, 4),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 46,
              child: Row(
                children: [
                  NxIconButton(
                    icon: Icons.arrow_forward_rounded,
                    onTap: widget.onBack,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.bookName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            color: Nx.ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        Text(
                          'الإصحاح ${widget.chapter}${total == null ? '' : ' من $total'}',
                          maxLines: 1,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            color: Nx.ink45,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.chapterRead)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 13,
                            color: Nx.cyan,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'مقروء',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              color: Nx.cyan.withValues(alpha: 0.9),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            _chapterStrip(),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  /// شريط تنقّل الإصحاحات: إصحاح قبل، الحالي في النص، إصحاح بعد.
  Widget _chapterStrip() => NxGlassCard(
    radius: Nx.rBtn,
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: SizedBox(
      height: 40,
      child: Row(
        children: [
          _navBtn(Icons.chevron_left_rounded, widget.onPrevChapter, 'السابق'),
          Expanded(
            child: Center(
              child: Text(
                'الإصحاح ${widget.chapter}',
                maxLines: 1,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  color: Nx.ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          _navBtn(Icons.chevron_right_rounded, widget.onNextChapter, 'التالي'),
        ],
      ),
    ),
  );

  Widget _navBtn(IconData icon, VoidCallback? onTap, String tooltip) => Tooltip(
    message: tooltip,
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 36,
        child: Icon(icon, size: 20, color: onTap == null ? Nx.ink25 : Nx.ink70),
      ),
    ),
  );

  // --------------------------------------------------------------- النص

  Widget _list() => ListView.builder(
    controller: _scroll,
    padding: const EdgeInsets.fromLTRB(Nx.gutter, 10, Nx.gutter, 24),
    itemCount: widget.verses.length + 1,
    itemBuilder: (_, i) {
      if (i == widget.verses.length) return _chapterEnd();
      return _verse(i);
    },
  );

  Widget _verse(int i) {
    final active = i == widget.activeVerse;
    final picked = widget.selected.contains(i);
    final raw = widget.verses[i];
    final text = widget.tashkeel ? raw : _strip(raw);
    final words = text.split(' ');
    final ink = widget.lightBackground ? Nx.navy : Nx.ink;
    final key = _keys.putIfAbsent(i, () => GlobalKey());

    return Padding(
      key: key,
      padding: const EdgeInsets.only(bottom: 2),
      child: GestureDetector(
        onTap: widget.onTapVerse == null ? null : () => widget.onTapVerse!(i),
        onLongPress: widget.onLongPressVerse == null
            ? null
            : () => widget.onLongPressVerse!(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: picked
                ? Nx.cyan.withValues(alpha: 0.16)
                : active
                ? Nx.cyan.withValues(alpha: 0.08)
                : Colors.transparent,
            border: Border.all(
              color: picked
                  ? Nx.cyan.withValues(alpha: 0.45)
                  : Colors.transparent,
              width: 0.9,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // رقم الآية: سماوي هادي في أول السطر.
              Padding(
                padding: const EdgeInsets.only(top: 7, left: 8),
                child: Container(
                  width: 21,
                  height: 21,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(7),
                    color: Nx.cyan.withValues(
                      alpha: active || picked ? 0.18 : 0.10,
                    ),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10,
                      height: 1.0,
                      color: active || picked
                          ? Nx.cyan
                          : Nx.cyan.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        for (var w = 0; w < words.length; w++)
                          TextSpan(
                            text: words[w] + (w == words.length - 1 ? '' : ' '),
                            style:
                                (widget.wordVerse == i && widget.wordIndex == w)
                                ? TextStyle(
                                    backgroundColor: Nx.cyan.withValues(
                                      alpha: 0.22,
                                    ),
                                    color: ink,
                                  )
                                : null,
                          ),
                      ],
                    ),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: Nx.scripture(size: widget.fontSize, height: 2.0)
                        .copyWith(
                          fontFamily:
                              widget.fontFamily ?? AppState.verseFontFamily,
                          fontWeight:
                              widget.verseWeight ?? AppState.verseWeight,
                          color: ink,
                          shadows: widget.lightBackground
                              ? const []
                              : [
                                  Shadow(
                                    color: const Color(
                                      0xFF02091A,
                                    ).withValues(alpha: 0.80),
                                    blurRadius: 7,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// آخر الإصحاح: تنقّل للإصحاح اللي بعده أو اللي قبله.
  Widget _chapterEnd() => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        children: [
          Expanded(
            child: NxGlassButton(
              label: 'الإصحاح ${widget.chapter > 1 ? widget.chapter - 1 : 1}',
              icon: Icons.chevron_left_rounded,
              enabled: widget.onPrevChapter != null && widget.chapter > 1,
              onTap: widget.onPrevChapter,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: NxGlassButton(
              label: 'الإصحاح ${widget.chapter + 1}',
              icon: Icons.chevron_right_rounded,
              enabled: widget.onNextChapter != null,
              onTap: widget.onNextChapter,
            ),
          ),
        ],
      ),
    ),
  );

  // -------------------------------------------------------------- الأسفل

  Widget _bottom(bool selecting) => Padding(
    padding: const EdgeInsets.fromLTRB(Nx.gutter, 6, Nx.gutter, 14),
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.audio != null) ...[
            _player(widget.audio!),
            const SizedBox(height: 10),
          ],
          if (selecting)
            NxSelectionToolbar(
              onCopy: widget.onCopy,
              onShare: widget.onShare,
              onHighlight: widget.onHighlight,
              onBookmark: widget.onBookmark,
              onClear: widget.onClearSelection,
              bookmarked: widget.bookmarked,
              highlighted: widget.highlighted,
            )
          else
            NxToolsCapsule(
              bookmarked: widget.bookmarked,
              onSearch: widget.onSearch,
              onBookmark: widget.onBookmark,
              onFont: widget.onFont,
              onSettings: widget.onSettings,
              onMore: widget.onTools,
            ),
        ],
      ),
    ),
  );

  /// مشغل الصوت: القارئ، الموضع، تشغيل/إيقاف، سرعة، مؤقت نوم، وشريط تقدم.
  Widget _player(NxReaderAudio a) => NxGlassCard(
    radius: Nx.rCard,
    padding: EdgeInsets.zero,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: widget.onPlayPause,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Nx.cyan.withValues(alpha: 0.16),
                      border: Border.all(
                        color: Nx.cyan.withValues(alpha: 0.40),
                        width: 0.9,
                      ),
                    ),
                    child: Icon(
                      a.playing
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 22,
                      color: Nx.cyan,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.readerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          color: Nx.ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          a.position,
                          maxLines: 1,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            color: Nx.ink45,
                            fontSize: 9.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _pill(a.speed, widget.onSpeed, active: a.speed != '1.0×'),
                const SizedBox(width: 6),
                _pill(
                  null,
                  widget.onSleep,
                  icon: Icons.bedtime_outlined,
                  active: a.sleep,
                ),
                const SizedBox(width: 6),
                _pill(
                  null,
                  () => setState(() => _playerOpen = !_playerOpen),
                  icon: _playerOpen
                      ? Icons.keyboard_arrow_down_rounded
                      : Icons.expand_less_rounded,
                  active: _playerOpen,
                ),
              ],
            ),
          ),
        ),
        // مجموعة أزرار التشغيل: الآية السابقة، الآية التالية، والأصوات
        // المحيطة، في شريط واحد مقسّم عشان الشريط الرئيسي يفضل مرتاح.
        _navGroup(),
        // شريط التقدم: بيتسحب للتنقل في الصوت.
        LayoutBuilder(
          builder: (context, c) {
            return GestureDetector(
              onTapDown: widget.onSeek == null
                  ? null
                  : (d) => widget.onSeek!(
                      (d.localPosition.dx / c.maxWidth).clamp(0.0, 1.0),
                    ),
              onHorizontalDragUpdate: widget.onSeek == null
                  ? null
                  : (d) => widget.onSeek!(
                      (d.localPosition.dx / c.maxWidth).clamp(0.0, 1.0),
                    ),
              child: Container(
                height: 14,
                margin: const EdgeInsets.fromLTRB(10, 0, 10, 6),
                alignment: Alignment.center,
                child: Stack(
                  children: [
                    Container(
                      height: 3,
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                    FractionallySizedBox(
                      widthFactor: a.progress.clamp(0.0, 1.0),
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: Nx.cyan,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    ),
  );

  /// الآية السابقة / التالية / الأصوات المحيطة في شريط زجاجي واحد مقسّم.
  /// مطوي: أيقونات بس. مفتوح: أيقونة + اسم، مساحة لمس أكبر.
  Widget _navGroup() {
    final items = <(IconData, String, VoidCallback?)>[
      (Icons.chevron_left_rounded, 'الآية السابقة', widget.onPrevVerse),
      (Icons.chevron_right_rounded, 'الآية التالية', widget.onNextVerse),
      (Icons.graphic_eq_rounded, 'الأصوات المحيطة', widget.onAmbient),
    ];
    return Container(
      height: _playerOpen ? 40 : 30,
      margin: const EdgeInsets.fromLTRB(10, 4, 10, 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
          width: 0.9,
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Container(
                width: 0.9,
                height: 16,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: items[i].$3,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      items[i].$1,
                      size: _playerOpen ? 18 : 16,
                      color: items[i].$3 == null ? Nx.ink45 : Nx.ink70,
                    ),
                    if (_playerOpen) ...[
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          items[i].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Nx.ink70,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _pill(
    String? label,
    VoidCallback? onTap, {
    IconData? icon,
    bool active = false,
  }) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: onTap,
    child: Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: active
            ? Nx.cyan.withValues(alpha: 0.16)
            : Colors.white.withValues(alpha: 0.07),
        border: Border.all(
          color: active
              ? Nx.cyan.withValues(alpha: 0.40)
              : Colors.white.withValues(alpha: 0.14),
          width: 0.9,
        ),
      ),
      child: icon != null
          ? Icon(icon, size: 14, color: active ? Nx.cyan : Nx.ink70)
          : Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                label ?? '',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: active ? Nx.cyan : Nx.ink70,
                ),
              ),
            ),
    ),
  );
}
