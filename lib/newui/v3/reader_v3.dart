import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../motion.dart';
import 'package:flutter/rendering.dart';

import '../../app_state.dart';
import '../../highlights.dart' show kHighlightColors;
import 'player_bar_v3.dart';
import 'reader_tools_v3.dart' show showV3DisplaySheet;
import '../../bible.dart' show Bible;
import '../../book_names.dart' show headerBookName;
import 'v3.dart';
import 'word_box.dart';

/// للرندرات بس: يطبع قياسات القص.
bool debugClipLog = false;

/// للرندرات التشخيصية بس: يلوّن الستارة أحمر عشان يبان مداها.
bool debugMaskRed = false;


/// شاشة القراءة بالشكل الجديد: pill علوي، شريط أصحاحات بشكل كلود،
/// نص كتابي بخط نسخي مع أرقام آيات، وشريط أدوات سفلي + ميني بلير.
class V3Reader extends StatelessWidget {
  final String book;
  final int chapter;
  final List<String> verses;
  final int chapters;
  final bool playing;
  final String nowPos;
  final String totalPos;
  final double progress;
  /// ستايل نص الآيات (حجم/عائلة/وزن) — جاي من AppState وقت البناء،
  /// فالتغيير في الإعدادات بيظهر في القارئ فورًا.
  final TextStyle? verseStyle;

  /// الآية اللي الصوت واقف عليها (فهرس من ٠) — بتتظلل مع الصوت.
  final int activeVerse;

  /// فهرس الكلمة الشغالة جوه الآية (من توقيتات الكلمات الحقيقية) — null
  /// معناها مفيش توقيت، فبيرجع للتظليل القديم (٢٥/١٢).
  final int? activeWord;

  /// السحب على شريط التقدم.
  final ValueChanged<double>? onSeek;
  /// أصوات القراءة المتاحة للإصحاح (اسم القارئ لكل صوت).
  final List<String> voices;
  final String? voice;
  /// الصوت المختار مش متاح للإصحاح ده فبنشغّل صوت تاني.
  final bool voiceFallback;
  final ValueChanged<String>? onVoice;

  /// اختيار سفر من قايمة الهيدر (ماركو ٢١/١٢).
  final ValueChanged<int>? onPickBook;
  const V3Reader({
    super.key,
    required this.book,
    required this.chapter,
    required this.verses,
    this.chapters = 21,
    this.playing = true,
    this.nowPos = '02:41',
    this.totalPos = '06:08',
    this.progress = 0.44,
    this.verseStyle,
    this.activeVerse = -1,
    this.activeWord,
    this.onSeek,
    this.voices = const [],
    this.voice,
    this.voiceFallback = false,
    this.onVoice,
    this.onPickBook,
    this.bookmarked = false,
    this.onBack,
    this.onChapter,
    this.onBookmark,
    this.onListen,
    this.onCommentary,
    this.onHighlight,
    this.onFont,
    this.onSize,
    this.onAmbient,
    this.onBackground,
    this.transparentBg = false,
    this.backdrop,
    this.selectedVerse,
    this.onVerseTap,
    this.onPickVerse,
    this.highlights = const {},
    this.onCommentaryVerse,
    this.onVerseLongPress,
    this.onClearVerse,
    this.onCopy,
    this.onShare,
    this.navActive = 1,
    this.onNav,
    this.verseKeys = const {},
    this.controller,
    this.allVersesActive = false,
    this.focus = false,
    this.mode = -1,
    this.paraStart,
    this.para = false,
    this.paraCtl,
    this.paraPage = 0,
    this.onParaPage,
    this.downloadProgress,
    this.offline = false,
    this.verseProgress = 0,
    this.onDownload,
    this.onPrevChapter,
    this.onNextChapter,
    this.onPrevVerse,
    this.onNextVerse,
    this.hasPrevChapter = true,
    this.hasNextChapter = true,
    this.playerCollapsed = false,
    this.onPlayerCollapsed,
    this.onOptions,
    this.onSpeed,
    this.onSleep,
    this.speedLabel = '1.0x',
  });

  /// الأفعال (فاضي = العنصر مش بيتضغط).
  final bool bookmarked;
  final VoidCallback? onBack;
  final ValueChanged<int>? onChapter;
  final VoidCallback? onBookmark;
  final VoidCallback? onListen;
  final VoidCallback? onCommentary;
  final VoidCallback? onHighlight;
  final VoidCallback? onFont;
  final VoidCallback? onSize;
  final VoidCallback? onAmbient;
  final VoidCallback? onBackground;

  /// الخلفية بتترسم من برّه (صورة/فيديو من اختيار ماركو)، فالأرضية تبقى شفافة.
  final bool transparentBg;

  /// طبقة الخلفية (صورة/فيديو) اللي بتترسم ورا المحتوى.
  final Widget? backdrop;

  /// تقدّم الصوت جوه الآية الشغالة (0..1) — للتظليل سطر/كلمة مع الصوت.
  final double verseProgress;

  /// الآية المختارة بالضغط (رقمها من ١) — null يعني مفيش اختيار.
  final int? selectedVerse;
  final ValueChanged<int>? onVerseTap;

  /// دوسة على رقم آية في شريط الأرقام: الصفحة تروح للآية دي.
  final ValueChanged<int>? onPickVerse;

  /// ألوان التلوين المحفوظة للإصحاح ده: رقم الآية → اسم اللون.
  final Map<int, String> highlights;
  final VoidCallback? onCommentaryVerse;
  /// ضغط طويل على آية = يفتح شريط (تلوين/تفسير/نسخ). ضغطة بره = يقفله.
  final ValueChanged<int>? onVerseLongPress;
  final VoidCallback? onClearVerse;
  final VoidCallback? onCopy;
  /// مشاركة الآية المختارة (كارت صورة + نسخ) — كانت في الشاشة القديمة.
  final VoidCallback? onShare;
  final int navActive;
  final ValueChanged<int>? onNav;

  /// المزمور بيتظلل كله أثناء التشغيل (التسجيل مزمور كامل مش مقسّم على آيات).
  final bool allVersesActive;

  /// مفاتيح الآيات — بتستخدمها الشاشة عشان تقفز لآية معيّنة (نتيجة بحث/مرجع).
  final Map<int, GlobalKey> verseKeys;
  /// كونترولر سكرول الآيات (القفز لآية بيحرّكه).
  final ScrollController? controller;

  /// وضع التركيز: النص في وسط الشاشة والكارت شفاف عشان الخلفية تبان.
  final bool focus;

  /// طريقة العرض: 0 = نص كامل، 1 = تركيز، 2 = فقرة. -1 = حسب focus/para.
  final int mode;
  /// بداية نافذة الفقرات لما المستخدم بيسحب بنفسه (null = تتبع الصوت).
  final int? paraStart;
  /// فقرة واحدة في المرة: PageView بفقرة لكل صفحة.
  final bool para;
  final PageController? paraCtl;
  final int paraPage;
  final ValueChanged<int>? onParaPage;

  /// صف التنقل في المشغل (ماركو ١٨/١٢): إصحاح السابق · آية السابقة · ▶ ·
  /// آية التالية · الإصحاح التالي — تحت النص جنب المشغل مش فوقه.
  final VoidCallback? onPrevChapter;
  final VoidCallback? onNextChapter;
  final VoidCallback? onPrevVerse;
  final VoidCallback? onNextVerse;
  final bool hasPrevChapter;
  final bool hasNextChapter;
  /// المشغل مطوي؟ (بار رفيع) — السحب لتحت يطوي ولفوق يفتح.
  final bool playerCollapsed;
  final ValueChanged<bool>? onPlayerCollapsed;
  /// زر «خيارات»: بيفتح لوحة النص (حجم/وزن/لون/خلفية).
  final VoidCallback? onOptions;
  /// سرعة التشغيل (زي القديم: 1.0x / 1.5x) ومؤقت النوم.
  final VoidCallback? onSpeed;
  final VoidCallback? onSleep;
  final String speedLabel;

  /// زر التنزيل: نسبة التحميل الشغال، ومحمّل على الجهاز ولا لأ.
  final double? downloadProgress;
  final bool offline;
  final VoidCallback? onDownload;

  /// خلفية الآية: التلوين المحفوظ، أو الآية المختارة، أو الآية الشغالة في الصوت.
  /// سطح مسطح لكل أزرار المشغل والقارئ: مفيش زجاج ولا لمعة ولا حافة بيضا
  /// (ماركو ٢١/١٢). الحالة النشطة بتتعلّم بالسماوي بس.
  /// سطح مسطح زي لغة الزرار المعتمدة: تعبئة بيضا خفيفة + إطار رفيع،
  /// والمختار سماوي. [surface] بيتفعّل جوه المشغل عشان الأزرار ما تختفيش
  /// على خلفية غامقة (ماركو ٢١/١٢).
  BoxDecoration _flat(
          {double radius = 14,
          bool on = false,
          bool pressed = false,
          bool surface = false}) =>
      BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: on
            ? V3.cyan.withValues(alpha: 0.16)
            : pressed
                ? V3.veil(0.12)
                : surface
                    ? V3.veil(0.05)
                    : Colors.transparent,
        border: (surface || on)
            ? Border.all(
                color: on ? V3.cyan : V3.veil(0.14),
                width: 1)
            : null,
      );

  Color _tileTint(int v) {
    if (selectedVerse == v) return V3.cyan.withValues(alpha: 0.16);
    if (allVersesActive) return V3.cyan.withValues(alpha: 0.10);
    final c = kHighlightColors[highlights[v]];
    if (c != null) return c.withValues(alpha: 0.30);
    // مع التظليل مفيش بوكس حوالين الآية (ماركو ٢٢/١٢: مفيش بوكس في بوكس).
    final sc = AppState.syncColor.value;
    if (v - 1 == activeVerse && AppState.syncHighlight.value == 0 && sc != null) {
      return Color(sc).withValues(alpha: 0.10);
    }
    return Colors.transparent;
  }

  Color _tileBorder(int v) {
    if (selectedVerse == v) return V3.cyan.withValues(alpha: 0.85);
    // التلوين تعبئة بس من غير حافة — الحافة معناها «مختارة».
    final c = kHighlightColors[highlights[v]];
    if (c != null) return Colors.transparent;
    final sc2 = AppState.syncColor.value;
    if (v - 1 == activeVerse && AppState.syncHighlight.value == 0 && sc2 != null) {
      return Color(sc2).withValues(alpha: 0.45);
    }
    return Colors.transparent;
  }

  /// رقم إصحاح في شريط الأصحاحات: مسطح تمامًا — مفيش زجاج ولا لمعة ولا
  /// حافة بيضا (ماركو ٢١/١٢). المختار بس سماوي.
  /// [size] بتصغّر الشيب لما يقعد في البار الثابت (ماركو ٢٢/١٢).
  Widget _chapterChip(int n, bool on,
          {double size = 42, VoidCallback? onTap}) =>
      V3Pressable(
        glass: false,
        radius: size / 2,
        onTap: onTap ?? (onChapter == null ? null : () => onChapter!(n)),
        builder: (pressed) => Container(
          width: V3.h(size),
          height: V3.h(size),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on
                ? V3.cyan.withValues(alpha: 0.12)
                : pressed
                    ? V3.veil(0.05)
                    : Colors.transparent,
          ),
          child: Text(isolateDigits('$n'),
              style: V3.ui(size < 34 ? 11.5 : 14, FontWeight.w700,
                  on ? V3.cyan : V3.ink2)),
        ),
      );

  /// زرار صغير في شريط الآية: أيقونة ١٣ ونص ١١ في مساحة ضيقة.
  Widget _barBtn(String label, IconData icon, VoidCallback? onTap) => Expanded(
        child: V3Pressable(
          glass: false,
          radius: 8,
          onTap: onTap,
          builder: (pressed) => V3GlassBox(
            height: V3.h(32),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: _flat(radius: 8, pressed: pressed),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 13, color: V3.cyan),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: V3.ui(11, FontWeight.w700, V3.ink)),
                  ),
                ]),
          ),
        ),
      );

  /// شريط صغير بيطلع مع اختيار آية: تلوين / تفسير / نسخ.
  Widget _verseBar() {
    return V3GlassBox(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: V3Claude.row(radius: 18),
      // زراير صغيرة بعرض متساوي: الصف كان بيطلع منه ١٤px بره الشاشة (ماركو ١٨/١٢).
      child: Row(children: [
        _barBtn('تلوين', Icons.brush_rounded, onHighlight),
        _barBtn('تفسير', Icons.menu_book_rounded, onCommentaryVerse),
        _barBtn('نسخ', Icons.copy_rounded, onCopy),
        _barBtn('مشاركة', Icons.ios_share_rounded, onShare),
        const SizedBox(width: 4),
        Text('آية ${isolateDigits('$selectedVerse')}',
            style: V3.ui(10.5, FontWeight.w700, V3.cyan)),
      ]),
    );
  }

  /// المشغل مطوي: بار رفيع — تشغيل، الصوت، الوقت، وسهم يفتحه.
  Widget _collapsedPlayer() => GestureDetector(
        onVerticalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v < -140) onPlayerCollapsed?.call(false);
        },
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          decoration: BoxDecoration(
            color: V3.veil(0.05),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: V3.veil(0.16), width: 1),
          ),
          child: Row(children: [
            V3Pressable(
              glass: false,
              radius: 8,
              onTap: onListen,
              builder: (pressed) => Container(
                width: V3.h(34),
                height: V3.h(34),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: playing
                      ? V3.cyan.withValues(alpha: 0.12)
                      : pressed
                          ? V3.veil(0.05)
                          : Colors.transparent,
                ),
                child: Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: V3.h(34) * 0.52,
                    color: playing ? V3.cyan : V3.ink),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              // العنوان يبان كامل: بيتصغّر بدل ما يتقص بـ«...»
              // (ماركو ٢٠/١٢: «بصوت الترجمة العربية ا...»).
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  voice == null ? 'اسمع الإصحاح بصوت' : 'بصوت $voice',
                  maxLines: 1,
                  style: V3.ui(11.5, FontWeight.w700, V3.ink)),
              ),
            ),
            // المدة الكلية بتظهر أول ما تتعرف؛ قبل كده الوقت اللي فات بس
            // (مفيش «00:00» ولا «--:--»).
            Text(totalPos.isEmpty ? '\u2066$nowPos\u2069' : '\u2066$nowPos / $totalPos\u2069',
                style: V3.ui(10, FontWeight.w600, V3.ink2)),
            const SizedBox(width: 6),
            V3Pressable(
              glass: false,
              key: const ValueKey('player_expand'),
              radius: 8,
              onTap: () => onPlayerCollapsed?.call(false),
              builder: (pressed) => V3GlassBox(
                width: 30,
                height: V3.h(26),
                decoration: _flat(radius: 8, pressed: pressed, surface: true),
                child: Icon(Icons.keyboard_arrow_up_rounded,
                    size: 16, color: V3.ink2),
              ),
            ),
          ]),
        ),
      );

  /// المشغل المفتوح: نفس المكوّن المشترك اللي الأجبية بتستخدمه
  /// (`V3PlayerBar`) — مفيش نسخة تانية من الشريط.
  Widget _player() {
    if (playerCollapsed) return _collapsedPlayer();
    return V3PlayerBar(
      playing: playing,
      onListen: onListen,
      statusText: playing
          ? 'قيد التشغيل · \u2066$nowPos / $totalPos\u2069'
          : 'اسمع الإصحاح بصوت',
      progress: progress,
      onSeek: onSeek,
      voices: voices,
      voice: voice,
      onVoice: onVoice,
      voiceFallback: voiceFallback,
      onDownload: onDownload,
      downloadProgress: downloadProgress,
      offline: offline,
      speedLabel: speedLabel,
      onSpeed: onSpeed,
      onSleep: onSleep,
      onOptions: onOptions,
      onCollapse:
          onPlayerCollapsed == null ? null : () => onPlayerCollapsed!.call(true),
      showChapterVerse: true,
      prevLabel: 'الإصحاح',
      nextLabel: 'الإصحاح',
      hasPrev: hasPrevChapter,
      hasNext: hasNextChapter,
      onPrev: onPrevChapter,
      onNext: onNextChapter,
      onPrevVerse: onPrevVerse,
      onNextVerse: onNextVerse,
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: transparentBg ? Colors.transparent : V3.ground,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            // السطر الأول: رجوع + بار اختيار السفر والأصحاح + العلامة.
            // بار لوحده، ومفيش أي خلفية أو خط بيشيله مع اللي تحته
            // (ماركو ٢٣/١٢).
            Padding(
                padding: EdgeInsets.fromLTRB(
                    V3.h(18), V3.h(6), V3.h(18), V3.h(2)),
                child: _header(context)),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: onClearVerse,
                child: Stack(children: [
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.only(top: _barH),
                    child: (_mode == 1 || _mode == 2)
                        // نفس معالجة «نص كامل»: مسافة ثابتة تحت النص قبل
                        // بانل الصوت وستارة تخلي آخر سطر كامل — والمسافة
                        // من البار فوق (ماركو ٢٤/١٢: النص ما يلمسش البار).
                        ? _CleanBottom(
                            keys: verseKeys,
                            gap: _bottomGap,
                            mask: !transparentBg,
                            // وضع الفقرة عنده ستارة فوق جوه الكارت نفسه،
                            // فالستارة هنا كانت بتقص سطر «فقرات … من …».
                            topMask: _mode != 2,
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                  V3.h(18), V3.h(18), V3.h(18), V3.h(0)),
                              child: _verseArea(context),
                            ),
                          )
                        : _CleanBottom(
                            keys: verseKeys,
                            gap: _bottomGap,
                            // الستارة شغالة في الحالتين: بلون أرضية الصفحة،
                            // فالحد ما بيبانش لكن النص اللي تحت الحد بيتغطى
                            // (ماركو ٢٥/١٢).
                            mask: true,
                            maskColor: debugMaskRed
                                ? const Color(0xFFFF0000)
                                : V3.pageSolid,
                            topMask: true,
                            child: _AutoCenterList(
                              controller: controller,
                              activeVerse: activeVerse,
                              keys: verseKeys,
                              bottomPad: voices.length > 1 ? 132 : 96,
                              children: [_verseArea(context)],
                            ),
                          ),
                  ),
                ),
                // بار واحد ثابت فوق مساحة القراية: الأدوات + أرقام
                // الأصحاح في بار واحد، والنص بيسكرول تحته والزجاج بيبلّره
                // (ماركو ٢٢/١٢: «دول كلهم خليهم في بار وخليه ثابت»).
                // خلفية صلدة ورا البارين بنفس أرضية الشاشة: النص اللي
                // بيسكرول مايبانش نصّه ورا البارات ولا في المسافة بينهم
                // (ماركو ٢٣/١٢).
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: transparentBg
                        ? V3.pageSolid.withValues(alpha: 0.86)
                        : V3.ground,
                    padding: EdgeInsets.only(top: V3.h(4)),
                    child: _pinnedBar(context),
                  ),
                ),
                // تلاشي تحت مساحة القراية: السطر اللي بيطلع من تحت يتلاشى بدل
                // ما يتقص نصه عند حافة الشريط (ماركو ١٨/١٢).
                // تلاشي أطول وبدرجتين: السطر اللي بيطلع من تحت بيتلاشى بالكامل
                // بدل ما يتقصّ نصّه عند حافة مساحة القراية (ماركو ٢٠/١٢).
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: V3.h(48),
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            V3.pageSolid.withValues(alpha: 0),
                            V3.pageSolid.withValues(alpha: 0.72),
                            V3.pageSolid,
                          ],
                          stops: const [0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
              ),
            ),
            // الشريط مخفي افتراضيًا وبيطلع بالضغط الطويل على آية، وبينزل
            // بحركة بسيطة عشان النص ما يتنطّش (ماركو ١٨/١٢).
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              alignment: AlignmentDirectional.topCenter,
              child: selectedVerse == null
                  ? const SizedBox(width: double.infinity)
                  : _verseBar(),
            ),
            _player(),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
    if (backdrop == null) return page;
    return Stack(fit: StackFit.expand, children: [
      Positioned.fill(child: backdrop!),
      page,
    ]);
  }

  /// قايمة الأسفار بالترتيب: الدوس على اسم السفر فوق بيفتحها (ماركو ٢١/١٢).
  /// نفس شكل قايمة الصلوات في الأجبية.
  Future<void> _openBooks(BuildContext context) async {
    final cur = Bible.books.indexWhere((b) => b.name == book);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: V3.barrier,
      isScrollControlled: true,
      builder: (sheetCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: const Color(0xFF07080A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: V3.veil(0.22)),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetCtx).size.height * 0.62),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: Bible.books.length + 1,
              itemBuilder: (_, k) {
                if (k == 0) {
                  return Padding(
                    padding: EdgeInsets.fromLTRB(
                        V3.h(6), V3.h(2), V3.h(6), V3.h(8)),
                    child: Text('الأسفار',
                        style: V3.ui(15, FontWeight.w800, V3.ink)),
                  );
                }
                final i = k - 1;
                final b = Bible.books[i];
                final on = i == cur;
                return V3Pressable(
                  glass: false,
                  radius: 8,
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    if (on) return;
                    onPickBook?.call(i);
                  },
                  builder: (pressed) => Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: pressed
                          ? V3.veil(0.82)
                          : V3.veil(0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: on
                            ? V3.cyan.withValues(alpha: 0.55)
                            : V3.veil(0.10),
                      ),
                    ),
                    child: Row(children: [
                      Text(isolateDigits('${i + 1}'),
                          style: V3.ui(11, FontWeight.w600,
                              on ? V3.cyan : V3.ink3)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(b.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: V3.ui(13.5, FontWeight.w700,
                                on ? V3.cyan : V3.ink)),
                      ),
                      if (on)
                        Icon(Icons.graphic_eq_rounded,
                            size: 13, color: V3.cyan),
                    ]),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// هيدر الشاشة: رجوع/علامة، اختيار السفر والأصحاح، أدوات القراءة، وشريط
  /// الأصحاحات. في وضع التركيز الأدوات والشريط بيتخفوا والنص يبقى هو الشاشة.
  ///
  /// كل سطر في بار لوحده (ماركو ٢٣/١٢: «شيل البار اللي تحتهم وخلي كل سطر في
  /// بار لوحدة»): بار الهيدر فوق، وبار الأدوات، وبار أرقام الأصحاح — كل واحد
  /// بزجاجه وحوافه، وبينهم مسافة. مفيش بار واحد بيشيل السطور كلها.
  double get _barH => V3.h(84);

  /// مسافة الأمان تحت النص قبل بانل الصوت — نفس المستوى سواء البانل
  /// مفتوح أو مطوي (ماركو ٢٣/١٢: «نفس الجاب … عشان نريح العين»).
  double get _bottomGap => V3.h(56);

  /// بار زجاج مستقل بحواف — السطر بيقعد فيه لوحده.
  Widget _bar({required Widget child, EdgeInsets? padding}) => ClipRRect(
        borderRadius: BorderRadius.circular(V3.h(14)),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: padding ??
                EdgeInsets.symmetric(horizontal: V3.h(8), vertical: V3.h(5)),
            decoration: BoxDecoration(
              // الثيم الفاتح: البار سطح فاتح مصمت تقريبًا؛ veil الغامق كان
              // بيسيب شريط غامق على صفحة بيضا (ماركو ٢٤/١٢).
              color: V3.onLight ? V3.bar : V3.veil(0.06),
              borderRadius: BorderRadius.circular(V3.h(14)),
              border: Border.all(
                  color: V3.onLight ? V3.line : V3.veil(0.12), width: 0.8),
            ),
            child: child,
          ),
        ),
      );

  /// فاصل «|» رفيع بين عناصر البار الواحد.
  Widget get _barSep => _thinSep();

  /// أداة «طريقة العرض» في البار: الضغط بيفتح الثلاثة (نص كامل / تركيز /
  /// فقرة)، وأيقونتها بتتبع الوضع الشغال — نفس لغة باقي الأدوات.
  Widget _displayTool(BuildContext context) {
    final icon = switch (_mode) {
      1 => Icons.filter_center_focus_rounded,
      2 => Icons.notes_rounded,
      _ => Icons.subject_rounded,
    };
    return Expanded(
      child: V3Pressable(
        glass: false,
        key: const ValueKey('tool_display'),
        onTap: () => showV3DisplaySheet(context),
        radius: 10,
        builder: (pressed) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: pressed
                ? V3.veil(0.10)
                : Colors.transparent,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: V3.h(17), color: V3.cyan),
              SizedBox(width: V3.h(4)),
              Flexible(
                child: Text('العرض',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: V3.ui(10, FontWeight.w600, V3.ink, h: 1.15)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// السطر التاني: بار أدوات القراءة، كل أداة لوحدها وبينها فاصل.
  /// طريقة العرض (نص كامل/تركيز/فقرة) بقت أول أداة فيه — أقرب للقارئ من
  /// الإعدادات (ماركو ٢٤/١٢: «كنت عايزها أقرب في شاشة الكتاب المقدس»).
  Widget _toolsBar(BuildContext context) {
    const tools = <(String, IconData, String)>[
      ('الحجم', Icons.format_size_rounded, 'tool_size'),
      ('الخط', Icons.text_fields_rounded, 'tool_font'),
      ('التفسير', Icons.menu_book_rounded, 'tool_comm'),
      ('الصوت', Icons.graphic_eq_rounded, 'tool_ambient'),
      ('الخلفية', Icons.wallpaper_rounded, 'tool_bg'),
    ];
    return _bar(
      child: SizedBox(
        height: V3.h(30),
        child: Row(children: [
          _displayTool(context),
          _barSep,
          for (var ti = 0; ti < tools.length; ti++) ...[
            if (ti > 0) _barSep,
            Expanded(
              child: V3Pressable(
                glass: false,
                key: ValueKey(tools[ti].$3),
                onTap: switch (tools[ti].$3) {
                  'tool_size' => onSize ?? onFont,
                  'tool_font' => onFont,
                  'tool_comm' => onCommentary,
                  'tool_ambient' => onAmbient,
                  _ => onBackground,
                },
                radius: 10,
                builder: (pressed) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: pressed
                        ? V3.veil(0.10)
                        : Colors.transparent,
                  ),
                  // الأيقونة جانب النص في صف واحد: الزرار أقصر (ماركو ٢٣/١٢).
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(tools[ti].$2, size: V3.h(17), color: V3.cyan),
                      SizedBox(width: V3.h(4)),
                      Flexible(
                        child: Text(tools[ti].$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: V3.ui(10, FontWeight.w600, V3.ink,
                                h: 1.15)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ]),
      ),
    );
  }

  /// السطر التالت: بار أرقام الأصحاحات لوحده — نافذة ٨ أرقام بس بسهمين
  /// للتنقل السريع (ماركو ٢٣/١٢).
  Widget _chaptersBar() => _bar(
        padding: EdgeInsets.symmetric(horizontal: V3.h(4), vertical: V3.h(5)),
        child: SizedBox(
          height: V3.h(28),
          child: _VerseStrip(
            verse: activeVerse >= 0 ? activeVerse + 1 : 1,
            count: verses.length,
            chip: (n, on) => _chapterChip(n, on,
                size: 26,
                onTap: onPickVerse == null ? null : () => onPickVerse!(n)),
          ),
        ),
      );

  /// البارين الثابتين فوق النص: الأدوات، وتحتها أرقام الأصحاح.
  Widget _pinnedBar(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(horizontal: V3.h(12)),
        child: Column(children: [
          _toolsBar(context),
          SizedBox(height: V3.h(6)),
          _chaptersBar(),
        ]),
      );

  /// زرار الشريط العلوي: مربع زجاج واضح ومقاسه ثابت، والأيقونة لبني
  /// موحّد مع اسم السفر (ماركو ٢٢/١٢: «صغيرة أوي ووحّد لونهم للبني»).
  Widget _headBtn(IconData icon, VoidCallback? onTap, {bool on = false}) =>
      V3Pressable(
        glass: false,
        radius: 8,
        onTap: onTap,
        builder: (pressed) => Container(
          width: V3.h(46),
          height: V3.h(46),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: on
                ? V3.cyan.withValues(alpha: 0.16)
                : pressed
                    ? V3.veil(0.13)
                    : V3.veil(0.07),
            border: Border.all(
                color: on ? V3.cyan : V3.veil(0.18),
                width: 1),
          ),
          child: Icon(icon, size: V3.h(24), color: V3.cyan),
        ),
      );

  Widget _header(BuildContext context) {
    return Row(children: [
      _headBtn(Icons.chevron_left_rounded, onBack),
      const SizedBox(width: 10),
      Expanded(
        // اختيار السفر واختيار الأصحاح في بار واحد جانب بعض، وبينهم فاصل،
        // وكل واحد واخد مساحته — مفيش تراكب (ماركو ٢٣/١٢).
        child: _bar(
          padding: EdgeInsets.symmetric(horizontal: V3.h(4), vertical: V3.h(3)),
          child: Row(children: [
            Expanded(
              flex: 4,
              child: _pickerCell(
                  headerBookName(book),
                  Icons.menu_book_rounded,
                  onPickBook == null ? null : () => _openBooks(context)),
            ),
            _barSep,
            Expanded(
              flex: 2,
              child: _pickerCell(
                  'الأصحاح ${isolateDigits('$chapter')}',
                  Icons.tag_rounded,
                  onChapter == null ? null : () => _openChapters(context)),
            ),
          ]),
        ),
      ),
      const SizedBox(width: 10),
      _headBtn(
          bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          onBookmark,
          on: bookmarked),
    ]);
  }

  /// خانة اختيار في بار الهيدر: أيقونة + الاسم + سهم لتحت، زجاج جوه البار
  /// وبينهم فاصل «|» (ماركو ٢٣/١٢: «زي دي» على نسخة 9a14a77).
  Widget _pickerCell(String label, IconData icon, VoidCallback? onTap) {
    // اسم السفر على سطر واحد دايمًا (ماركو ٢٤/١٢): الاسم المختصر الكنسي من
    // [headerBookName]، ولو لسه أطول من الخانة المقاس بينزل لحد أدنى ١٠ —
    // مفيش لفّ على سطرين ومفيش قصّ ونقاط.
    return V3Pressable(
      glass: false,
      radius: 10,
      onTap: onTap,
      builder: (pressed) => Container(
        height: V3.h(34),
        padding: EdgeInsets.symmetric(horizontal: V3.h(4)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: pressed
              ? V3.veil(0.10)
              : Colors.transparent,
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: V3.h(15), color: V3.cyan),
          SizedBox(width: V3.h(5)),
          Flexible(child: _fitOneLine(label, V3.cyan)),
          SizedBox(width: V3.h(1)),
          Icon(Icons.keyboard_arrow_down_rounded,
              size: V3.h(16), color: V3.cyan),
        ]),
      ),
    );
  }

  /// نص في سطر واحد: أكبر مقاس (١٢٫٥) بيدخل في المساحة، ولو مش داخل بينزل
  /// نص درجة لحد ١٠ — والقصّ مش بيحصل.
  Widget _fitOneLine(String text, Color color) =>
      LayoutBuilder(builder: (context, c) {
        var size = 12.5;
        while (size > 10.0) {
          final tp = TextPainter(
            text: TextSpan(
                text: text, style: V3.ui(size, FontWeight.w700, color)),
            maxLines: 1,
            textDirection: TextDirection.rtl,
          )..layout();
          final w = tp.width;
          tp.dispose();
          if (w <= c.maxWidth) break;
          size -= 0.5;
        }
        return Text(text,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: V3.ui(size, FontWeight.w700, color));
      });

  /// قايمة أرقام الأصحاحات: زرار «الأصحاح ١» في الهيدر بيفتحها (ماركو ٢٣/١٢).
  Future<void> _openChapters(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: V3.barrier,
      isScrollControlled: true,
      builder: (sheetCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: const Color(0xFF07080A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: V3.veil(0.22)),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.62),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                Text('الأصحاحات', style: V3.ui(15, FontWeight.w800, V3.ink)),
                const Spacer(),
                Text(
                    ltr('${isolateDigits('$chapter')} / '
                        '${isolateDigits('$chapters')}'),
                    style: V3.ui(12, FontWeight.w700, V3.cyan)),
              ]),
              const SizedBox(height: 10),
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var n = 1; n <= chapters; n++)
                        V3Pressable(
                          glass: false,
                          radius: 8,
                          onTap: () {
                            Navigator.pop(sheetCtx);
                            if (n != chapter) onChapter?.call(n);
                          },
                          builder: (pressed) => Container(
                            width: V3.h(46),
                            height: V3.h(46),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: n == chapter
                                  ? V3.cyan.withValues(alpha: 0.16)
                                  : pressed
                                      ? V3.veil(0.12)
                                      : V3.veil(0.05),
                              border: Border.all(
                                color: n == chapter
                                    ? V3.cyan.withValues(alpha: 0.55)
                                    : V3.veil(0.10),
                              ),
                            ),
                            child: Text(isolateDigits('$n'),
                                style: V3.ui(13, FontWeight.w700,
                                    n == chapter ? V3.cyan : V3.ink)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  /// آية واحدة: رقمها على اليمين والنص بعدّه، بالتلوين والاختيار والآية
  /// اللي الصوت واقف عليها.
  /// نص الآية مع تظليل اللي بيتنطق: كلمة-كلمة أو سطر-سطر (ماركو ٢٢/١٢).
  /// مفيش توقيت كلمة من الملف، فبنقسّم مدة الآية على عدد الكلمات بنسبة طول
  /// الكلمة — تقريب معقول لأن القارئ بيمشي على الآية بالتساوي.
  TextSpan _verseSpan(int v, [double t = 1]) {
    final base = (verseStyle ?? V3.scripture).copyWith(height: 1.95);
    final text = tidyPunct(verses[v - 1]);
    final mode = AppState.syncHighlight.value;
    final live = mode > 0 && v - 1 == activeVerse;
    // وضع «كلمة-كلمة» (mode 2) مع توقيتات حقيقية: كلمة واحدة بس هي اللي
    // بتتلوّن، واللي بعدها عادي (ماركو ٢٥/١٢).
    final w = activeWord;
    if (live && mode == 2 && w != null) {
      return syncExactWordSpan(text, w, base,
          trail: AppState.syncTrail.value, t: t);
    }
    return syncGlowSpan(text, live ? verseProgress : 0, base, live ? mode : 0);
  }

  /// نص الآية كودجت. لما الكلمة الشغالة تتغيّر، التلوين بيدخل في ١٨٠ms
  /// easeInOut (٢٥/١٢) — المفتاح على (الآية، الكلمة) فبس البلاطة دي اللي
  /// بتتبني من جديد، والباقي بيفضل زي ما هو.
  Widget _verseText(BuildContext context, int v) {
    Widget text(double t) => SelectableText.rich(
          _verseSpan(v, t),
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.start,
          onTap: onVerseTap == null ? null : () => onVerseTap!(v),
          onSelectionChanged: (sel, cause) {
            if (cause == SelectionChangedCause.longPress && !sel.isCollapsed) {
              onVerseLongPress?.call(v);
            }
          },
          style: (verseStyle ?? V3.scripture).copyWith(height: 1.95),
        );
    final w = activeWord;
    final animate = w != null &&
        AppState.syncHighlight.value == 2 &&
        v - 1 == activeVerse;
    if (!animate) return text(1);
    return TweenAnimationBuilder<double>(
      key: ValueKey<String>('w$v-$w'),
      tween: Tween<double>(begin: 0, end: 1),
      duration: Motion.reduce(context) ? Duration.zero : Motion.word,
      curve: Motion.easeInOut,
      builder: (_, t, __) => text(t),
    );
  }

  /// مستطيل/إطار بكيرف حوالين الكلمة الحالية (ماركو ٢٥/١٢). بيشتغل بس في
  /// وضع «كلمة-كلمة» مع توقيتات حقيقية.
  Widget _maybeBoxed(int v, Widget text) {
    if (AppState.syncStyle.value != 1) return text;
    final w = activeWord;
    if (w == null || AppState.syncHighlight.value != 2) return text;
    if (v - 1 != activeVerse) return text;
    final tint = AppState.syncColor.value;
    if (tint == null) return text;
    final plain = tidyPunct(verses[v - 1]).split(' ').join(' ');
    final base = (verseStyle ?? V3.scripture).copyWith(height: 1.95);
    return V3WordBox(
      span: _verseSpan(v),
      text: plain,
      word: w,
      color: Color(tint),
      radius: kWordBoxRadius,
      fontSize: base.fontSize ?? 21,
      child: text,
    );
  }

  Widget _verseTile(BuildContext context, int v) {
    return V3Pressable(
      glass: false,
      radius: 8,
      onTap: onVerseTap == null ? null : () => onVerseTap!(v),
      onLongPress:
          onVerseLongPress == null ? null : () => onVerseLongPress!(v),
      builder: (pressed) => AnimatedContainer(
        key: verseKeys[v],
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
        decoration: BoxDecoration(
          color: _tileTint(v),
          borderRadius: BorderRadius.circular(12),
          // عند الضغط: نفس مادة كلود (حافة بيضا حادة) على البلاطة نفسها.
          border: Border.all(
            color: pressed
                ? V3.veil(0.82)
                : _tileBorder(v),
            width: pressed ? 1.2 : (selectedVerse == v ? 1.4 : 1.0),
          ),
        ),
        // الرقم في أول الآية على اليمين (زي المطبوع)، والنص بعدّه.
        // Row أضمن من WidgetSpan في الـbidi.
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(isolateDigits('$v'),
                  style: V3.ui(10.5, FontWeight.w700, V3.cyan)),
            ),
            const SizedBox(width: 6),
            Expanded(
              // نص قابل للتحديد والنسخ (ماركو ٢١/١٢). اختيار بالضغط
              // المطوّل بيفتح شريط الآية (تلوين/تفسير/نسخ/مشاركة).
              child: _maybeBoxed(v, _verseText(context, v)),
            ),
          ],
        ),
        ),
    );
  }

  List<List<int>> get _paras => v3Paragraphs(verses);

  int get _mode => mode >= 0 ? mode : (para ? 2 : (focus ? 1 : 0));

  /// كارت النص: كل الآيات، أو نافذة تركيز، أو نافذة فقرات.
  Widget _verseArea(BuildContext context) {
    if (_mode == 1) {
      // تركيز: الآية اللي بتتقرأ في النص + اللي قبلها واللي بعدها، والباقي مخفي.
      final total = verses.length;
      final active = activeVerse >= 0 ? (activeVerse + 1).clamp(1, total) : 1;
      final from = (active - 1).clamp(1, total);
      final to = (active + 1).clamp(1, total);
      // النص بيبدأ من فوق مش في نص الشاشة (ماركو ١٨/١٢: «شيل الفراغ اللي
      // فوق آية ١، النص يبدأ من أول مساحة القراية»). التوسيط بالتمرير بس
      // لما تكون الآية الشغالة بعيدة عن أول الأصحاح.
      return _AutoCenterList(
        activeVerse: activeVerse,
        keys: verseKeys,
        bottomPad: 8,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var v = from; v <= to; v++) _verseTile(context, v),
            ],
          ),
        ],
      );
    }
    if (_mode == 2) {
      final paras = _paras;
      var start = paraStart ?? 0;
      if (paraStart == null && activeVerse >= 0) {
        for (var i = 0; i < paras.length; i++) {
          if (paras[i].contains(activeVerse + 1)) {
            start = i;
            break;
          }
        }
      }
      start = start.clamp(0, paras.length - 1);
      final end = (start + 3).clamp(start + 1, paras.length);
      final win = [for (var i = start; i < end; i++) i];
      return Column(children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
              'فقرات ${isolateDigits('${start + 1}')}–${isolateDigits('${end}')} من ${isolateDigits('${paras.length}')}',
              style: V3.ui(11, FontWeight.w700, V3.ink3)),
        ),
        Expanded(
          child: GestureDetector(
            // السحب الأفقي بين الفقرات لسه شغال (ماركو طلبه يفضل).
            onHorizontalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (v < -180) onParaPage?.call((start + 1).clamp(0, paras.length - 1));
              if (v > 180) onParaPage?.call((start - 1).clamp(0, paras.length - 1));
            },
            child: Container(
              // الكارت بينتهي عند نفس مسافة [_bottomGap] قبل بانل الصوت.
              margin: EdgeInsets.zero,
              // مفيش كارت ولا ستارة وراء النص خالص (ماركو ٢٤/١٢):
              // نص الفقرة بيقعد على خلفية القراية نفسها.
              // ستارة بلون الكارت نفسه: آخر سطر في الكارت كامل، ومفيش سطر
              // مقطوع ولا متلاشي عند حافته السفلية (ماركو ٢٤/١٢).
              child: _CleanBottom(
                keys: verseKeys,
                gap: V3.h(10),
                // مفيش ستارة ولا تلاشي جوه كارت الفقرة خالص (ماركو ٢٤/١٢:
                // «شيلها خالص عشان أطرافها متأكلة ويكون واضح») — الكارت
                // نفسه بيقص النص بحد نضيف، والتغميق اللي وراه كفاية للقراية.
                mask: false,
                topMask: false,
                // السكرول يقف على بداية سطر: مفيش سطر بيتقص (ماركو ٢٤/١٢).
                snapLines: true,
                // لون الكارت بعد ما يتركّب على أرضية الشاشة (ستارة معتمة
                // بتخفي السطر المقطوع تمامًا، وبنفس لون الكارت فمفيش شريط).
                maskColor: Color.alphaBlend(
                    V3.veil(0.055), V3.pageSolid),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, anim) => SlideTransition(
                    position: Tween<Offset>(
                            begin: const Offset(0, 0.18), end: Offset.zero)
                        .animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: SingleChildScrollView(
                    key: ValueKey(start),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final p in win)
                            for (final v in paras[p]) _verseTile(context, v),
                        ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]);
    }
    if (para) {
      final paras = _paras;
      final page = paraPage.clamp(0, paras.length - 1);
      return Column(children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
              'فقرة ${isolateDigits('${page + 1}')} من ${isolateDigits('${paras.length}')}',
              style: V3.ui(11, FontWeight.w700, V3.ink3)),
        ),
        Expanded(
          child: PageView.builder(
            controller: paraCtl,
            itemCount: paras.length,
            onPageChanged: onParaPage,
            // الكارت بيملا المساحة الفاضية فوق شريط الصوت بالظبط، والنص بيسكرول
            // جوّاه — فمفيش سطر بيتقص ورا الشريط (ماركو ١٨/١٢).
            itemBuilder: (context, p) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              // لو في خلفية صورة: الكارت شفاف عشان النص يقرا على الصورة نفسها
              // زي الشاشة القديمة (BgBackdrop حوالين الـScaffold كله، من غير كارت).
              decoration: transparentBg
                  ? BoxDecoration(
                      color: V3.veil(0.03),
                      borderRadius: BorderRadius.circular(V3.rCard),
                      border: Border.all(
                          color: V3.veil(0.10)),
                    )
                  : V3.card(strong: true),
              clipBehavior: Clip.antiAlias,
              child: Stack(children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [for (final v in paras[p]) _verseTile(context, v)]),
                ),
                // تلاشي خفيف تحت الكارت: بيقول إن الفقرة بتكمل بالسحب جوّه الكارت.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: V3.h(26),
                  child: IgnorePointer(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x000A1B33), Color(0xFF0A1B33)],
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ]);
    }
    // مفيش كارت مدوّر حوالين النص في الوضع العادي (ماركو ٢٣/١٢): الكارت
    // بهوامشه كان بيسيب شرايط سودة فوقه وتحت. مساحة القراية بقت ملاّنة
    // المسافة بين البارات والمشغل، والنص على أرضية الشاشة نفسها.
    return Container(
      // مساحة أمان فوق أول سطر وتحت آخر سطر (ماركو ٢٣/١٢: «عايز جاب
      // أمان مش كل حاجة لازقة كظه في بعض»).
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      // مفيش إطار ولا تعبئة حوالين النص (ماركو ٢٥/١٢): الحد اللي كان بيبان
      // تحت النص اتشال، والنص بيقعد على أرضية القراية نفسها.
      decoration: null,
      // مفيش عنوان «السفر + الأصحاح» جوه مساحة القراية (ماركو ٢٣/١٢:
      // «شيل يوحنا ٨ اللي فوق») — الاسم والرقم ظاهرين في البار فوق،
      // فالنص بيبدأ على آية ١ على طول.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < verses.length; i++) _verseTile(context, i + 1),
        ],
      ),
    );
  }
}

/// قايمة الآيات في وضع «نص كامل»: بتثبّت الآية اللي بتتقرأ في منتصف الشاشة.
class _AutoCenterList extends StatefulWidget {
  final ScrollController? controller;
  final int activeVerse;
  final Map<int, GlobalKey> keys;
  final List<Widget> children;
  final double bottomPad;
  const _AutoCenterList({
    this.controller,
    required this.activeVerse,
    required this.keys,
    required this.children,
    required this.bottomPad,
  });

  @override
  State<_AutoCenterList> createState() => _AutoCenterListState();
}

class _AutoCenterListState extends State<_AutoCenterList> {
  @override
  void initState() {
    super.initState();
    if (widget.activeVerse >= 0) {
      // أول ما الشاشة تفتح: ننزل على طول من غير حركة.
      WidgetsBinding.instance.addPostFrameCallback((_) => _center(animate: false));
    }
  }

  @override
  void didUpdateWidget(covariant _AutoCenterList old) {
    super.didUpdateWidget(old);
    if (widget.activeVerse != old.activeVerse && widget.activeVerse >= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _center(animate: true));
    }
  }

  void _center({bool animate = true}) {
    if (!mounted || widget.activeVerse < 0) return;
    // المفاتيح مرقّمة بأرقام الآيات (من ١)، وactiveVerse فهرسه من ٠.
    final ctx = (widget.keys[widget.activeVerse + 1] ??
            widget.keys[widget.activeVerse])
        ?.currentContext;
    if (ctx == null) return;
    final box = ctx.findRenderObject();
    final sc = Scrollable.maybeOf(ctx);
    if (box is! RenderBox || sc == null) return;
    final pos = sc.position;
    final vp = RenderAbstractViewport.of(box);
    // الآية اللي ظاهرة كاملة من غير تمرير تفضل مكانها — الصفحة تبدأ من فوق
    // (ماركو ١٨/١٢: مفيش فراغ فوق آية ١، والنص يبدأ من أول مساحة القراية).
    final top = vp.getOffsetToReveal(box, 0).offset;
    if (top >= 0 && top + box.size.height <= pos.viewportDimension) {
      if (pos.pixels != 0) {
        if (animate) {
          pos.animateTo(0,
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic);
        } else {
          pos.jumpTo(0);
        }
      }
      return;
    }
    final target = vp
        .getOffsetToReveal(box, 0.5)
        .offset
        .clamp(0.0, pos.maxScrollExtent);
    if ((pos.pixels - target).abs() < 1) return;
    if (animate) {
      pos.animateTo(target,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic);
    } else {
      pos.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
        controller: widget.controller,
        padding: EdgeInsets.fromLTRB(18, 4, 18, widget.bottomPad),
        children: widget.children,
      );
}

/// فاصل «|» رفيع — نفس فاصل صف الأدوات بالظبط (ماركو ٢٣/١٢).
Widget _thinSep({double height = 18}) => Container(
    width: 0.8,
    height: V3.h(height),
    color: V3.veil(0.16));

/// تقسيم الأصحاح لفقرات: لحد ٥ آيات أو ~٧٠ كلمة للفقرة (نفس تقسيم الشاشة
/// القديمة). بترجع أرقام الآيات (من ١).
List<List<int>> v3Paragraphs(List<String> verses) {
  final out = <List<int>>[];
  var cur = <int>[];
  var words = 0;
  for (var i = 0; i < verses.length; i++) {
    cur.add(i + 1);
    words += verses[i].split(RegExp(r'\s+')).length;
    if (cur.length >= 5 || words >= 70) {
      out.add(cur);
      cur = <int>[];
      words = 0;
    }
  }
  if (cur.isNotEmpty) out.add(cur);
  return out.isEmpty ? [<int>[]] : out;
}

/// مساحة القراية العادية: النص بيتقص عند حد سطر كامل، مش في نص سطر
/// (ماركو ٢٣/١٢: «خلي اخر حاجة تتعرض الكلمة اللي فوق»). بنقيس آخر سطر
/// كامل من الـrender الحقيقي (RenderEditable) وبنحط ستارة بلون الأرضية
/// على الجزء اللي فاضل من السطر المقطوع، فآخر حاجة بتتعرض دايمًا سطر
/// كامل، وتحته مسافة ثابتة [gap] قبل بانل الصوت — نفس المستوى سواء
/// البانل مفتوح أو مطوي.
class _CleanBottom extends StatefulWidget {
  final Widget child;
  final Map<int, GlobalKey> keys;
  final double gap;
  final bool mask;

  /// ستارة فوق كمان: أول سطر ظاهر يبقى كامل زي آخر سطر (ماركو ٢٤/١٢).
  final bool topMask;

  /// السكرول بعد ما يقف بيتظبّط على بداية سطر كامل (ماركو ٢٤/١٢).
  final bool snapLines;

  /// لون الستارة: أرضية الشاشة في مساحة القراية، ولون الكارت جوه كارت
  /// الفقرات عشان الستارة ما تبانش كشريط غامق (ماركو ٢٤/١٢).
  final Color maskColor;
  const _CleanBottom({
    required this.child,
    required this.keys,
    required this.gap,
    required this.mask,
    this.topMask = false,
    this.snapLines = false,
    this.maskColor = V3.ground,
  });

  @override
  State<_CleanBottom> createState() => _CleanBottomState();
}

class _CleanBottomState extends State<_CleanBottom> {
  final GlobalKey _viewportKey = GlobalKey();
  /// مفتاح على المساحة الكاملة (من غير قص) — بنقيس منه الارتفاع المتاح،
  /// مش من مساحة النص، عشان القياس ما يعتمدش على نفسه.
  final GlobalKey _outerKey = GlobalKey();
  double _maskH = 0;
  /// مسافة الستارة من تحت الصندوق (بتتحسب من قياس البوكس نفسه،
  /// عشان طرفها السفلي يقع عند حد مساحة القراية بالظبط) — ماركو ٢٥/١٢.
  double _maskBottom = 0;
  double _topMaskH = 0;
  /// ارتفاع مساحة النص بعد ما نقصّه على عدد صحيح من السطور (ماركو ٢٥/١٢).
  double _lineH = 0;
  /// أطول ارتفاع شفناه للمساحة قبل القص — القياس بيتحسب عليه.
  double _avail = 0;
  bool _queued = false;

  @override
  void initState() {
    super.initState();
    _queue();
  }

  @override
  void didUpdateWidget(covariant _CleanBottom old) {
    super.didUpdateWidget(old);
    _queue();
  }

  bool _snapping = false;

  /// بعد ما السكرول يقف: نزحزحه لأقرب بداية سطر تحت الحد العلوي، فأول
  /// سطر ظاهر يبقى كامل ومفيش نص مقصوص (ماركو ٢٤/١٢).
  void _snapToLine() {
    if (_snapping || !widget.snapLines) return;
    final box = _viewportKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    var firstFull = double.infinity;
    ScrollPosition? pos;
    for (final k in widget.keys.values) {
      final vb = k.currentContext?.findRenderObject();
      if (vb is! RenderBox || !vb.hasSize) continue;
      final ed = _editableIn(vb);
      if (ed == null) continue;
      final plain = ed.text?.toPlainText() ?? '';
      if (plain.isEmpty) continue;
      final vctx = k.currentContext;
      if (vctx != null) pos ??= Scrollable.maybeOf(vctx)?.position;
      final lh = ed.preferredLineHeight;
      final lines = ed
          .getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: plain.length))
          .length;
      final textTop = ed.localToGlobal(Offset.zero).dy;
      for (var i = 1; i <= lines; i++) {
        final lineTop = textTop + (i - 1) * lh;
        if (lineTop >= top - 0.5 && lineTop < firstFull) firstFull = lineTop;
      }
    }
    if (pos == null || !firstFull.isFinite) return;
    // مساحة زيادة فوق السطر عشان التشكيل اللي بيطلع فوق صندوق السطر
    // ما يتقصش (ماركو ٢٤/١٢: «النص متأكل من فوق»).
    const diacriticRoom = 10.0;
    final delta = firstFull - top - diacriticRoom;
    if (delta.abs() < 1) return;
    final target = (pos.pixels + delta).clamp(0.0, pos.maxScrollExtent);
    if ((target - pos.pixels).abs() < 1) return;
    _snapping = true;
    pos
        .animateTo(target,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic)
        .whenComplete(() => _snapping = false);
  }

  void _queue() {
    if (_queued) return;
    _queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      _measure();
    });
  }

  static RenderEditable? _editableIn(RenderObject root) {
    RenderEditable? found;
    void visit(RenderObject o) {
      if (found != null) return;
      if (o is RenderEditable) {
        found = o;
        return;
      }
      o.visitChildren(visit);
    }

    visit(root);
    return found;
  }

  void _measure() {
    if (!mounted || !widget.mask) return;
    final box = _viewportKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
    var lastFull = double.negativeInfinity;
    var firstFull = double.infinity;
    var lh = 0.0;
    var inkRoom = 0.0;
    var topRoom = 0.0;
    for (final k in widget.keys.values) {
      final vb = k.currentContext?.findRenderObject();
      if (vb is! RenderBox || !vb.hasSize) continue;
      final vTop = vb.localToGlobal(Offset.zero).dy;
      final vBottom = vTop + vb.size.height;
      if (vBottom < top || vTop > bottom) continue;
      final ed = _editableIn(vb);
      if (ed == null) continue;
      final plain = ed.text?.toPlainText() ?? '';
      if (plain.isEmpty) continue;
      // حدود السطور = صندوق السطر (مش حدود الحبر): صناديق السطر مش
      // متداخلة، فحدها بيقطع بين سطر وسطر من غير ما يقطع حرف. علامات
      // التشكيل فوق الحروف بتطلع فوق صندوق سطرها، فالستارة بتبدأ من حد
      // الصندوق وبتغطيها.
      lh = ed.preferredLineHeight;
      // مساحة حبر التشكيل اللي بتطلع فوق/تحت صندوق السطر في أميري.
      final fs = ed.text?.style?.fontSize ?? 22;
      inkRoom = fs * 0.42;
      topRoom = fs * 0.62;
      final lines = ed
          .getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: plain.length))
          .length;
      final textTop = ed.localToGlobal(Offset.zero).dy;
      for (var i = 1; i <= lines; i++) {
        final lineBottom = textTop + i * lh;
        final lineTop = lineBottom - lh;
        if (lineBottom <= bottom + 0.5 && lineBottom > lastFull) {
          lastFull = lineBottom;
        }
        if (lineTop >= top - 0.5 && lineTop < firstFull) firstFull = lineTop;
      }
    }
    // الستارة بتبدأ ٤ بكسل فوق حد آخر سطر كامل: دي المسافة الفاضية
    // بين آخر حبر في السطر وبين أول حبر في السطر اللي بعده (مقيسة:
    // الحبر بيخلص ٤.٧ فوق الحد ويبدأ ١.٧ تحته)، فالتدرّج بيلاقي مكانه
    // من غير ما ياكل حبر السطر الأخير ولا يسيب حبر اللي بعده باين،
    // وبتتمد لتحت لحد ٤ بكسل بعد حد مساحة القراية (ماركو ٢٥/١٢).
    final maskBottomEdge = bottom + 4;
    final maskTopEdge = lastFull - 4;
    final h = lastFull.isFinite
        ? (maskBottomEdge - maskTopEdge).clamp(0.0, 400.0)
        : 0.0;
    // موضعها من تحت صندوق الستارة نفسها (مش من مساحة النص)، عشان
    // الطرف السفلي يقع عند maskBottomEdge بالظبط.
    final outer = _outerKey.currentContext?.findRenderObject();
    final outerBottom =
        outer is RenderBox && outer.hasSize
            ? outer.localToGlobal(Offset(0, outer.size.height)).dy
            : maskBottomEdge;
    final mb = (outerBottom - maskBottomEdge).clamp(0.0, 400.0);
    final th = widget.topMask && firstFull.isFinite
        ? ((firstFull - top) - topRoom).clamp(0.0, 400.0)
        : 0.0;

    // مساحة النص تنتهي بعد آخر حبر ظاهر وبعده جاب صغير، والباقي بيروح
    // في الجاب الآمن فوق المشغل (ماركو ٢٥/١٢).
    var lineH = 0.0;
    final natural = bottom - top;
    if (natural > _avail) _avail = natural;
    if (firstFull.isFinite && lh > 0 && _avail > 0) {
      final firstBottom = (firstFull + lh) - top;
      final n = ((_avail - firstBottom - inkRoom) / lh).floor();
      if (n >= 0 && firstBottom > 0) {
        final snapped = firstBottom + n * lh + inkRoom;
        if (snapped > 0 && snapped <= _avail + 0.5) lineH = snapped;
      }
    }
    if (debugClipLog) {
      // ignore: avoid_print
      print('CLIP top=$top bottom=$bottom lastFull=$lastFull firstFull=$firstFull '
          'lh=$lh avail=$_avail lineH=$lineH h=$h th=$th mb=$mb');
    }
    if ((h - _maskH).abs() > 0.5 ||
        (mb - _maskBottom).abs() > 0.5 ||
        (th - _topMaskH).abs() > 0.5 ||
        (lineH - _lineH).abs() > 0.5) {
      setState(() {
        _maskH = h;
        _maskBottom = mb;
        _topMaskH = th;
        _lineH = lineH;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      // قياس الارتفاع المتاح من المساحة الكاملة، مش من مساحة النص
      // (ماركو ٢٥/١٢).
      Positioned.fill(
        child: IgnorePointer(child: KeyedSubtree(key: _outerKey, child: const SizedBox.expand())),
      ),
      Positioned.fill(
        child: Padding(
          padding: EdgeInsets.only(
              top: widget.topMask ? widget.gap : 0, bottom: widget.gap),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              _queue();
              // بعد ما نشاط السكرول يخلص خالص — وإلا الـanimateTo بيتلغي
              // بالحركة اللي لسه بتقف.
              if (n is ScrollEndNotification) {
                WidgetsBinding.instance.addPostFrameCallback((_) => _snapToLine());
              }
              return false;
            },
            child: Align(
              alignment: Alignment.topCenter,
              child: KeyedSubtree(
                key: _viewportKey,
                child: _lineH > 0
                    ? SizedBox(height: _lineH, child: widget.child)
                    : widget.child,
              ),
            ),
          ),
        ),
      ),
      if (widget.mask && widget.topMask && _topMaskH > 0.5)
        Positioned(
          left: 0,
          right: 0,
          top: widget.gap - 4,
          height: _topMaskH + 4,
          child: IgnorePointer(child: ColoredBox(color: widget.maskColor)),
        ),
      if (widget.mask && _maskH > 0.5)
        Positioned(
          left: 0,
          right: 0,
          bottom: _maskBottom,
          height: _maskH,
          child: IgnorePointer(
            child: debugMaskRed
                // رندر تشخيصي بس: الستارة بلون صريح عشان يبان مداها.
                ? const ColoredBox(color: Color(0xFFFF0000))
                : Stack(children: [
                    // الجزء المعتم: من تحت شريط التدرّج لحد الحد السفلي.
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 6,
                      bottom: 0,
                      child: ColoredBox(color: widget.maskColor),
                    ),
                    // ٦ بكسل تدرّج فوقه عشان الحد مايبانش كخط حاد
                    // (ماركو ٢٥/١٢) — ١٤ كان بيسمح لحبر السطر اللي بعده
                    // يبان باهت من فوق.
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: 6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              widget.maskColor.withValues(alpha: 0),
                              widget.maskColor,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ]),
          ),
        ),
    ]);
  }
}


/// شريط أرقام الآيات (تجربة رندر ٢٥/١٢): أرقام آيات الإصحاح الحالي،
/// بتبدأ من الآية اللي إنت فيها، وبتتمرر لو الأرقام كتير (مزمور ١١٩)،
/// والسهمين بيزحزحوا ٨ أرقام.
class _VerseStrip extends StatefulWidget {
  const _VerseStrip({
    required this.verse,
    required this.count,
    required this.chip,
  });

  final int verse;
  final int count;
  final Widget Function(int n, bool on) chip;

  @override
  State<_VerseStrip> createState() => _VerseStripState();
}

class _VerseStripState extends State<_VerseStrip> {
  final ScrollController _c = ScrollController();
  final GlobalKey _activeKey = GlobalKey();
  static const double _pitch = 29;
  int _tries = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _center());
  }

  @override
  void didUpdateWidget(covariant _VerseStrip old) {
    super.didUpdateWidget(old);
    if (old.verse == widget.verse) return;
    _tries = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) => _center());
  }

  /// بيوسّط الآية الحالية في نص الشريط. بنستخدم ensureVisible على الشيب
  /// نفسه لأن حساب الأوفست يدوي كان بيطلع قبل ما العرض يتقيس.
  void _center() {
    final ctx = _activeKey.currentContext;
    if (ctx == null || !ctx.mounted) {
      if (_tries++ < 8) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _center());
      }
      return;
    }
    Scrollable.ensureVisible(ctx,
        alignment: 0.5, duration: const Duration(milliseconds: 1));
  }

  void _page(int dir) {
    if (!_c.hasClients) return;
    final t = (_c.offset + dir * _pitch * 8)
        .clamp(0.0, _c.position.maxScrollExtent);
    _c.animateTo(t,
        duration: const Duration(milliseconds: 220), curve: Curves.easeOutCubic);
  }

  Widget _arrow(IconData icon, VoidCallback? onTap) => V3Pressable(
        glass: false,
        radius: 8,
        onTap: onTap,
        builder: (pressed) => SizedBox(
          width: V3.h(24),
          height: V3.h(28),
          child: Icon(icon,
              size: V3.h(19),
              color: onTap == null
                  ? V3.ink.withValues(alpha: 0.25)
                  : pressed
                      ? V3.ink
                      : V3.cyan),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final atStart = !_c.hasClients || _c.offset <= 0.5;
        final atEnd = _c.hasClients &&
            _c.offset >= _c.position.maxScrollExtent - 0.5;
        return Row(children: [
          _arrow(Icons.chevron_right_rounded, atStart ? null : () => _page(-1)),
          Expanded(
            child: SingleChildScrollView(
              controller: _c,
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (var n = 1; n <= widget.count; n++) ...[
                  if (n > 1) _thinSep(height: 16),
                  Padding(
                    key: n == widget.verse ? _activeKey : null,
                    padding: const EdgeInsets.symmetric(horizontal: 1.6),
                    child: widget.chip(n, n == widget.verse),
                  ),
                ],
              ]),
            ),
          ),
          _arrow(Icons.chevron_left_rounded, atEnd ? null : () => _page(1)),
        ]);
      },
    );
  }
}
