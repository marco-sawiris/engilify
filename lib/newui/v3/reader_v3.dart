import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../highlights.dart' show kHighlightColors;
import '../../reader_images.dart';
import 'v3.dart';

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

  /// السحب على شريط التقدم.
  final ValueChanged<double>? onSeek;
  /// أصوات القراءة المتاحة للإصحاح (اسم القارئ لكل صوت).
  final List<String> voices;
  final String? voice;
  /// الصوت المختار مش متاح للإصحاح ده فبنشغّل صوت تاني.
  final bool voiceFallback;
  final ValueChanged<String>? onVoice;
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
    this.onSeek,
    this.voices = const [],
    this.voice,
    this.voiceFallback = false,
    this.onVoice,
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

  /// الآية المختارة بالضغط (رقمها من ١) — null يعني مفيش اختيار.
  final int? selectedVerse;
  final ValueChanged<int>? onVerseTap;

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

  /// ترتيب الأصوات: الاسم الأقصر الأول والأطول الأخير (ماركو ١٧/١٢).
  /// الترتيب من الاسم المعروض نفسه، والاسمين اللي بنفس الطول بيفضلوا بترتيبهم
  /// الأصلي عشان مايتنقلوش مع كل رسم. المختار بيتميّز باللون مش بالمكان.
  List<String> get _orderedVoices {
    final order = <String, int>{for (var i = 0; i < voices.length; i++) voices[i]: i};
    final list = [...voices];
    list.sort((a, b) {
      final byLen = a.length.compareTo(b.length);
      if (byLen != 0) return byLen;
      return (order[a] ?? 0).compareTo(order[b] ?? 0);
    });
    return list;
  }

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
                ? Colors.white.withValues(alpha: 0.12)
                : surface
                    ? Colors.white.withValues(alpha: 0.07)
                    : Colors.transparent,
        border: (surface || on)
            ? Border.all(
                color: on ? V3.cyan : Colors.white.withValues(alpha: 0.14),
                width: 1)
            : null,
      );

  Color _tileTint(int v) {
    if (selectedVerse == v) return V3.cyan.withValues(alpha: 0.16);
    if (allVersesActive) return V3.cyan.withValues(alpha: 0.10);
    final c = kHighlightColors[highlights[v]];
    if (c != null) return c.withValues(alpha: 0.30);
    if (v - 1 == activeVerse) return V3.cyan.withValues(alpha: 0.10);
    return Colors.transparent;
  }

  Color _tileBorder(int v) {
    if (selectedVerse == v) return V3.cyan.withValues(alpha: 0.85);
    // التلوين تعبئة بس من غير حافة — الحافة معناها «مختارة».
    final c = kHighlightColors[highlights[v]];
    if (c != null) return Colors.transparent;
    if (v - 1 == activeVerse) return V3.cyan.withValues(alpha: 0.45);
    return Colors.transparent;
  }

  /// رقم إصحاح في شريط الأصحاحات: مسطح تمامًا — مفيش زجاج ولا لمعة ولا
  /// حافة بيضا (ماركو ٢١/١٢). المختار بس سماوي.
  Widget _chapterChip(int n, bool on) => V3Pressable(
        radius: 17,
        onTap: onChapter == null ? null : () => onChapter!(n),
        builder: (pressed) => Container(
          width: V3.h(34),
          height: V3.h(34),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on
                ? V3.cyan.withValues(alpha: 0.12)
                : pressed
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.transparent,
          ),
          child: Text(isolateDigits('$n'),
              style: V3.ui(11.5, FontWeight.w700, on ? V3.cyan : V3.ink2)),
        ),
      );

  /// زرار صغير في شريط الآية: أيقونة ١٣ ونص ١١ في مساحة ضيقة.
  Widget _barBtn(String label, IconData icon, VoidCallback? onTap) => Expanded(
        child: V3Pressable(
          radius: 14,
          onTap: onTap,
          builder: (pressed) => V3GlassBox(
            height: V3.h(32),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: _flat(radius: 14, pressed: pressed),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 13, color: V3.ink),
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

  /// زرار في صف التنقل: أيقونة في دايرة صغيرة وليبل تحتها (إصحاح / آية).
  Widget _transportBtn(IconData icon, String label, VoidCallback? onTap) {
    final dim = onTap == null;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      V3Pressable(
        radius: 18,
        onTap: onTap,
        builder: (pressed) => V3GlassBox(
          width: 36,
          height: V3.h(36),
          decoration: _flat(radius: 18, pressed: pressed, surface: true),
          child: Icon(icon,
              size: 18,
              color: dim ? V3.ink3.withValues(alpha: 0.45) : V3.ink),
        ),
      ),
      const SizedBox(height: 3),
      Text(label,
          style: V3.ui(9,
              FontWeight.w700, dim ? V3.ink3.withValues(alpha: 0.45) : V3.ink2)),
    ]);
  }

  /// صف التنقل: إصحاح السابق · آية السابقة · ▶ · آية التالية · الإصحاح التالي.
  Widget _transport() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _transportBtn(Icons.chevron_left_rounded, 'إصحاح',
              hasPrevChapter ? onPrevChapter : null),
          _transportBtn(Icons.skip_next_rounded, 'آية', onPrevVerse),
          V3Pressable(
            radius: 24,
            onTap: onListen,
            builder: (pressed) => Container(
              width: V3.h(48),
              height: V3.h(48),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: playing
                    ? V3.cyan.withValues(alpha: 0.16)
                    : pressed
                        ? Colors.white.withValues(alpha: 0.12)
                        : Colors.white.withValues(alpha: 0.07),
                border: Border.all(
                    color: playing ? V3.cyan : Colors.white.withValues(alpha: 0.14),
                    width: 1),
              ),
              child: Icon(
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  size: V3.h(48) * 0.5,
                  color: playing ? V3.cyan : V3.ink),
            ),
          ),
          _transportBtn(Icons.skip_previous_rounded, 'آية', onNextVerse),
          _transportBtn(Icons.chevron_right_rounded, 'إصحاح',
              hasNextChapter ? onNextChapter : null),
        ],
      );

  Widget _miniChip(IconData icon, String label, VoidCallback? onTap,
          {Key? key}) =>
      V3Pressable(
        key: key,
        radius: 14,
        onTap: onTap,
        builder: (pressed) => V3GlassBox(
          height: V3.h(28),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: _flat(radius: 14, pressed: pressed, surface: true),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 13, color: V3.ink2),
            const SizedBox(width: 4),
            Text(label, style: V3.ui(10, FontWeight.w700, V3.ink2)),
          ]),
        ),
      );

  Widget _progressRow() {
    return Row(children: [
      Expanded(
        child: LayoutBuilder(
          builder: (context, box) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: onSeek == null
                ? null
                : (d) => onSeek!(
                    (d.localPosition.dx / box.maxWidth).clamp(0.0, 1.0)),
            child: SizedBox(
              height: V3.h(16),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    backgroundColor: const Color(0xFF12325A),
                    valueColor: const AlwaysStoppedAnimation(V3.cyan),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      if (onDownload != null) ...[
        const SizedBox(width: 6),
        V3Pressable(
          radius: 14,
          onTap: onDownload,
          builder: (pressed) {
            final dl = downloadProgress;
            return Container(
              height: V3.h(28),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: _flat(
                  radius: 14, on: offline, pressed: pressed, surface: true),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(
                    dl != null
                        ? Icons.downloading_rounded
                        : (offline
                            ? Icons.download_done_rounded
                            : Icons.download_rounded),
                    size: 14,
                    color: offline ? V3.cyan : V3.ink2),
                const SizedBox(width: 4),
                Text(
                    dl != null
                        ? '${(dl * 100).round()}%'
                        : (offline ? 'محمّل' : 'تحميل'),
                    style: V3.ui(10, FontWeight.w700,
                        offline ? V3.cyan : V3.ink2)),
              ]),
            );
          },
        ),
      ],
      const SizedBox(width: 6),
      _miniChip(Icons.speed_rounded, speedLabel, onSpeed, key: const ValueKey('player_speed')),
      const SizedBox(width: 6),
      _miniChip(Icons.bedtime_outlined, 'نوم', onSleep, key: const ValueKey('player_sleep')),
      const SizedBox(width: 6),
      V3Pressable(
        key: const ValueKey('player_options'),
        radius: 14,
        onTap: onOptions,
        builder: (pressed) => V3GlassBox(
          height: V3.h(28),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: _flat(radius: 14, pressed: pressed, surface: true),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.tune_rounded, size: 14, color: V3.ink2),
            const SizedBox(width: 4),
            Text('خيارات', style: V3.ui(10, FontWeight.w700, V3.ink2)),
          ]),
        ),
      ),
    ]);
  }

  /// شريط الصوت: ٢×٢ عشان الأربع قراء ما ياخدوش نص الشاشة.
  Widget _voiceGrid() {
    final list = _orderedVoices;
    return LayoutBuilder(
      builder: (context, box) {
        final w = (box.maxWidth - 8) / 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.start,
          children: [
            for (final v in list)
              SizedBox(
                width: w,
                child: V3Pressable(
                  onTap: onVoice == null ? null : () => onVoice!(v),
                  builder: (pressed) {
                    final sel = v == voice;
                    // المختار: نفس الزجاج الغامق بتاع الباقي، والفارق الوحيد
                    // إن الكارت أغمق شوية والنص أبيض بولد — مفيش سماوي ولا
                    // جلو ولا نص سماوي (ماركو ٢٠/١٢: «شيل الخرا ده»).
                    return V3GlassBox(
                      decoration: _flat(
                          radius: 15, pressed: pressed, surface: true, on: sel),
                      child: Container(
                      padding: const EdgeInsets.fromLTRB(6, 6, 10, 6),
                      decoration: BoxDecoration(
                        // التعبئة والإطار بقوا على السطح الخارجي (_flat)
                        // عشان الكارت يبان زرار (ماركو ٢١/١٢).
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(children: [
                        ReaderAvatar(name: v, size: 22),
                        const SizedBox(width: 6),
                        Expanded(
                          // اسم القارئ يبان كامل — بيتصغّر بدل ما يتقص
                          // («الكتاب المقدس الدرامي» كان بيطلع «…الدرا»).
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(v,
                                maxLines: 1,
                                style: V3.ui(
                                    11,
                                    sel ? FontWeight.w700 : FontWeight.w500,
                                    sel ? V3.cyan : V3.ink2)),
                          ),
                        ),
                      ]),
                    ),
                    );
                  },
                ),
              ),
          ],
        );
      },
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
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: Colors.white.withValues(alpha: 0.16), width: 1),
          ),
          child: Row(children: [
            V3Pressable(
              radius: 17,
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
                          ? Colors.white.withValues(alpha: 0.05)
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
                  voice == null ? 'استمع لهذا الأصحاح' : 'بصوت $voice',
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
              key: const ValueKey('player_expand'),
              radius: 14,
              onTap: () => onPlayerCollapsed?.call(false),
              builder: (pressed) => V3GlassBox(
                width: 30,
                height: V3.h(26),
                decoration: _flat(radius: 13, pressed: pressed, surface: true),
                child: Icon(Icons.keyboard_arrow_up_rounded,
                    size: 16, color: V3.ink2),
              ),
            ),
          ]),
        ),
      );

  /// المشغل المفتوح: شريط الصوت + صف التنقل + التقدم و«خيارات».
  Widget _player() {
    if (playerCollapsed) return _collapsedPlayer();
    return GestureDetector(
      onVerticalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v > 140) onPlayerCollapsed?.call(true);
      },
      // المشغل وحدة واحدة بإطار واضح (ماركو ٢١/١٢: «الإطار الخارجي للمشغل
      // يبقى محدد أوضح عشان ميتوهش في الخلفية»).
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: Colors.white.withValues(alpha: 0.16), width: 1),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            V3Pressable(
              key: const ValueKey('player_collapse'),
              radius: 14,
              onTap: () => onPlayerCollapsed?.call(true),
              builder: (pressed) => V3GlassBox(
                width: 30,
                height: V3.h(24),
                decoration: _flat(radius: 12, pressed: pressed, surface: true),
                child: Icon(Icons.keyboard_arrow_down_rounded,
                    size: 15, color: V3.ink2),
              ),
            ),
            const Spacer(),
            Text(
                playing
                    ? 'قيد التشغيل · \u2066$nowPos / $totalPos\u2069'
                    : 'استمع لهذا الأصحاح',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: V3.ui(10.5, FontWeight.w600, V3.ink2)),
          ]),
          if (voices.length > 1) ...[
            const SizedBox(height: 6),
            _voiceGrid(),
          ],
          if (voiceFallback)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text('الصوت ده مش متاح للإصحاح ده',
                    style: V3.ui(10, FontWeight.w500, V3.ink3)),
              ),
            ),
          const SizedBox(height: 8),
          _transport(),
          const SizedBox(height: 6),
          _progressRow(),
        ]),
      ),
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
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: onClearVerse,
                child: Stack(children: [
                Positioned.fill(
                  child: (_mode == 1 || _mode == 2)
                  ? Column(children: [
                      Padding(
                          padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(0)),
                          child: _header(context)),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(0), V3.h(18), V3.h(0)),
                          child: _verseArea(context),
                        ),
                      ),
                    ])
                  : _AutoCenterList(
                      controller: controller,
                      activeVerse: activeVerse,
                      keys: verseKeys,
                      bottomPad: voices.length > 1 ? 132 : 96,
                      children: [_header(context), _verseArea(context)],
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
                            V3.ground.withValues(alpha: 0),
                            V3.ground.withValues(alpha: 0.72),
                            V3.ground,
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

  /// هيدر الشاشة: رجوع/علامة، أدوات القراءة، وشريط الأصحاحات.
  /// في وضع التركيز الأدوات والشريط بيتخفوا والنص يبقى هو الشاشة.
  Widget _header(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
          const Spacer(),
          V3PillHead(
              title: book,
              sub: 'الأصحاح ${isolateDigits('$chapter')}',
              sound: true),
          const Spacer(),
          V3IconBtn(
              bookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              onTap: onBookmark,
              iconSize: 19,
              color: bookmarked ? V3.cyan : V3.ink2),
        ]),
        const SizedBox(height: 10),
        // أدوات القراءة وشريط الأصحاحات ظاهرين دايمًا — حتى في وضع التركيز.
        // (قبل كده كانوا بيختفوا، وماركو شافهم «اختفوا تمامًا» لأن الإعداد
        //  كان محفوظ من تجربة قديمة.)
        ...[
          // أدوات القراءة الخمسة ظاهرين مع بعض من غير سحب (ماركو ١٨/١٢):
          // أيقونة فوق وليبل تحتها، خمسة أعمدة بعرض الشاشة.
          Row(children: [
            for (final t in const [
              ('الحجم', Icons.format_size_rounded, 'tool_size'),
              ('الخط', Icons.text_fields_rounded, 'tool_font'),
              ('التفسير', Icons.menu_book_rounded, 'tool_comm'),
              ('الصوت', Icons.graphic_eq_rounded, 'tool_ambient'),
              ('الخلفية', Icons.wallpaper_rounded, 'tool_bg'),
            ])
              Expanded(
                child: V3Pressable(
                  key: ValueKey(t.$3),
                  onTap: switch (t.$3) {
                    'tool_size' => onSize ?? onFont,
                    'tool_font' => onFont,
                    'tool_comm' => onCommentary,
                    'tool_ambient' => onAmbient,
                    _ => onBackground,
                  },
                  radius: 14,
                  builder: (pressed) => V3GlassBox(
                    height: V3.h(44),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: _flat(radius: 14, pressed: pressed),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(t.$2, size: 15, color: V3.ink),
                        const SizedBox(height: 2),
                        Text(t.$1,
                            maxLines: 1,
                            style: V3.ui(8.5, FontWeight.w600, V3.ink2)),
                      ],
                    ),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 12),
          // شريط الأصحاحات بشكل كلود
          SizedBox(
            // ارتفاع الشريط يكفي الشيب (نص + بادنج) بعد التصغير.
            height: V3.h(42),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: chapters,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (_, i) => _chapterChip(i + 1, i + 1 == chapter),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  /// آية واحدة: رقمها على اليمين والنص بعدّه، بالتلوين والاختيار والآية
  /// اللي الصوت واقف عليها.
  Widget _verseTile(int v) {
    return V3Pressable(
      radius: 12,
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
              child: RichText(
                textDirection: TextDirection.rtl,
                // من غير justify: مفيش فراغات واسعة بين الكلمات.
                textAlign: TextAlign.start,
                text: TextSpan(
                  style: (verseStyle ?? V3.scripture).copyWith(height: 1.95),
                  text: tidyPunct(verses[v - 1]),
                ),
              ),
            ),
          ],
        ),
        ),
    );
  }

  List<List<int>> get _paras => v3Paragraphs(verses);

  int get _mode => mode >= 0 ? mode : (para ? 2 : (focus ? 1 : 0));

  /// تلاشي فوق وتحت: بيقول إن في نص مخفي بره النافذة.
  Widget _fadeEdge({required bool top}) => Positioned(
        left: 0,
        right: 0,
        top: top ? 0 : null,
        bottom: top ? null : 0,
        height: V3.h(28),
        child: IgnorePointer(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: top ? Alignment.topCenter : Alignment.bottomCenter,
                end: top ? Alignment.bottomCenter : Alignment.topCenter,
                colors: const [Color(0xFF0A1B33), Color(0x000A1B33)],
              ),
            ),
          ),
        ),
      );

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
              for (var v = from; v <= to; v++) _verseTile(v),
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
                AnimatedSwitcher(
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
                            for (final v in paras[p]) _verseTile(v),
                        ]),
                  ),
                ),
                _fadeEdge(top: false),
              ]),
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
                      children: [for (final v in paras[p]) _verseTile(v)]),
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
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 26),
      // نفس قاعدة الخلفية: النص بيقرا على الصورة نفسها زي الشاشة القديمة.
      decoration: transparentBg
          ? BoxDecoration(
              color: V3.veil(0.03),
              borderRadius: BorderRadius.circular(V3.rCard),
              border: Border.all(color: V3.veil(0.10)),
            )
          : V3.card(strong: true),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child:
                Text('$book $chapter', style: V3.ui(16, FontWeight.w800, V3.ink)),
          ),
          for (var i = 0; i < verses.length; i++) _verseTile(i + 1),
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
