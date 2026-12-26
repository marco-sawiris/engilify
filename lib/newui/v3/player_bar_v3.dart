import 'package:flutter/material.dart';

import '../../motion.dart';
import '../../glass_core/glass_press.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import 'reader_grid.dart';
import '../../tracks.dart' show kReaderOrder;
import 'v3.dart';

/// شريط الصوت المشترك بين قارئ الإنجيل وقارئ الأجبية — مكوّن واحد
/// الشاشتين بتستخدموه (ماركو ٢١/١٢: «مشغل الأجبية يبقى هو نفسه مشغل
/// الإنجيل بالظبط، نفس المكوّن»).
///
/// اللي بيتغيّر بين الشاشتين بيتبعت كباراميتر: قايمة الأصوات (الإنجيل
/// بس)، وأسهم الإصحاح/الآية (الإنجيل بس)، ولِيبل التنقّل («إصحاح» أو
/// «المزمور»)، وأزرار السرعة/النوم/الخيارات.
class V3PlayerBar extends StatelessWidget {
  /// للرندرات بس: نص أبيض جوه اللوحة عشان ماركو يختار (٢٤/١٢).
  static bool debugWhiteText = false;

  // البوكس فاتح بنص غامق في الثيم الفاتح (ماركو ٢٤/١٢: «رجّعها زي الأول»).
  static Color get _ink => debugWhiteText ? Colors.white : V3.ink;
  static Color get _ink2 => debugWhiteText ? Colors.white : V3.ink2;
  static Color get _ink3 => debugWhiteText ? Colors.white70 : V3.ink3;

  const V3PlayerBar({
    super.key,
    required this.playing,
    required this.onListen,
    required this.statusText,
    required this.progress,
    this.nowPos = '',
    this.totalPos = '',
    this.voices = const <String>[],
    this.voice,
    this.onVoice,
    this.voiceFallback = false,
    this.onSeek,
    this.onDownload,
    this.downloadProgress,
    this.offline = false,
    this.speedLabel,
    this.onSpeed,
    this.onSleep,
    this.onOptions,
    this.onList,
    this.onCollapse,
    this.multiplyGlass = false,
    this.showChapterVerse = false,
    this.statusCentered = false,
    this.prevCaption,
    this.nextCaption,
    this.prevLabel = 'السابق',
    this.nextLabel = 'التالي',
    this.hasPrev = true,
    this.hasNext = true,
    this.onPrev,
    this.onNext,
    this.onPrevVerse,
    this.onNextVerse,
  });

  final bool playing;
  final VoidCallback? onListen;

  /// النص اللي في أول الشريط («استمع لهذا الأصحاح» / «بيتقرأ: …»).
  final String statusText;

  /// العنوان في نص الشريط فوق السابق والاتنين، صغير، والوقت يفضل في الآخر
  /// (ماركو ٢٦/١٢ — صفحة الحكاية بس).
  final bool statusCentered;
  final double progress;
  final String nowPos;
  final String totalPos;

  /// أصوات القراءة (الإنجيل). فاضية = مفيش شريط أصوات.
  final List<String> voices;
  final String? voice;
  final ValueChanged<String>? onVoice;
  final bool voiceFallback;

  final ValueChanged<double>? onSeek;

  final VoidCallback? onDownload;
  final double? downloadProgress;
  final bool offline;

  /// أزرار زيادة في صف التقدم — بتظهر بس لو اتبعتت (الإنجيل).
  final String? speedLabel;
  final VoidCallback? onSpeed;
  final VoidCallback? onSleep;
  final VoidCallback? onOptions;

  /// زرار القايمة (الحكايات) — مش موجود في الأجبية/الكتاب، بيتبعت بس من
  /// صفحة قراية الحكاية.
  final VoidCallback? onList;

  /// سهم طي المشغل — null يعني مفيش طي (الأجبية).
  final VoidCallback? onCollapse;

  /// أزاز بضرب (multiply) بدل التعبئة البيضا (ماركو ٢٣/١٢).
  final bool multiplyGlass;

  /// أسهم الإصحاح والآية (الإنجيل بس؛ الأجبية مالهاش إصحاح).
  final bool showChapterVerse;

  /// اسم صغير فوق زرار السابق/التالي (صفحة الحكاية).
  final String? prevCaption;
  final String? nextCaption;

  final String prevLabel;
  final String nextLabel;
  final bool hasPrev;
  final bool hasNext;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final VoidCallback? onPrevVerse;
  final VoidCallback? onNextVerse;

  /// سطح مسطح لكل أزرار المشغل: مفيش زجاج ولا لمعة ولا حافة بيضا
  /// (ماركو ٢١/١٢). الحالة النشطة بتتعلّم بالسماوي بس.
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

  /// زرار في صف التنقّل: أيقونة في دايرة صغيرة وليبل تحتها.
  /// زرار تنقّل: الأيقونة والاسم جنب بعض في نفس السطر (ماركو ٢٦/١٢).
  Widget _transportBtn(IconData icon, String label, VoidCallback? onTap,
      {String? caption, bool stacked = false}) {
    final dim = onTap == null;
    final ink = dim ? _ink3.withValues(alpha: 0.45) : _ink;
    final btn = V3Pressable(
      glass: false,
      radius: 10,
      onTap: onTap,
      builder: (pressed) => V3GlassBox(
        height: V3.h(52),
        decoration: _flat(radius: 10, pressed: pressed, surface: true),
        padding: EdgeInsets.symmetric(horizontal: V3.h(stacked ? 8 : 10)),
        child: stacked
            ? Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon,
                    size: 22,
                    color: dim
                        ? V3.ink3.withValues(alpha: 0.45)
                        : V3.cyan),
                const SizedBox(height: 1),
                Text(label, style: V3.ui(11, FontWeight.w700, ink)),
              ])
            : Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon,
                    size: 26,
                    color: dim
                        ? V3.ink3.withValues(alpha: 0.45)
                        : V3.cyan),
                const SizedBox(width: 6),
                Text(label, style: V3.ui(12, FontWeight.w700, ink)),
              ]),
      ),
    );
    if (caption == null || caption.isEmpty) return btn;
    // اسم الحكاية فوق كل زرار لوحده، بخط صغير (ماركو ٢٦/١٢).
    return Column(mainAxisSize: MainAxisSize.min, children: [
      ConstrainedBox(
        constraints: BoxConstraints(maxWidth: V3.h(96)),
        child: Text(caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: V3.ui(9.5, FontWeight.w600, _ink3)),
      ),
      const SizedBox(height: 3),
      btn,
    ]);
  }

  Widget _miniChip(IconData icon, String label, VoidCallback? onTap,
          {Key? key}) =>
      V3Pressable(
        glass: false,
        key: key,
        radius: 8,
        onTap: onTap,
        builder: (pressed) => V3GlassBox(
          height: V3.h(32),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: _flat(radius: 8, pressed: pressed, surface: true),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 13, color: V3.cyan),
            const SizedBox(width: 3),
            Text(label, style: V3.ui(10, FontWeight.w700, _ink)),
          ]),
        ),
      );

  /// شريط الأصوات: شبكة ٣ في السطر زي شبكة الفيديو (ماركو ٢٢/١٢)،
  /// الصورة فوق والاسم تحتها، وترتيب القراء ثابت زي ما ماركو عايزه.
  Widget _voiceGrid(BuildContext context) {
    final list = [...voices];
    list.sort((a, b) {
      final ia = kReaderOrder.indexOf(a);
      final ib = kReaderOrder.indexOf(b);
      if (ia == -1 && ib == -1) {
        return voices.indexOf(a).compareTo(voices.indexOf(b));
      }
      if (ia == -1) return 1;
      if (ib == -1) return -1;
      return ia.compareTo(ib);
    });
    return V3ReaderGrid(
      names: list,
      selected: voice,
      avatarSize: 24,
      tileHeight: 44,
      perRow: 2,
      onPick: (v) => onVoice?.call(v),
      // أيقونة تحميل واضحة تحت اسم القارئ الشغال بس، من غير كلمة
      // (ماركو ٢٣/١٢: «أيقونة تحميل واضحة بس — شيل كلمة تحميل»).
      // نسبة التحميل تفضل رقم جنبها وهي شغالة.
      footer: (name) {
        if (onDownload == null || name != voice) return null;
        final dl = downloadProgress;
        return Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(
              dl != null
                  ? Icons.downloading_rounded
                  : (offline
                      ? Icons.download_done_rounded
                      : Icons.download_rounded),
              size: 15,
              color: offline || dl != null ? V3.cyan : V3.ink2),
          if (dl != null) ...[
            const SizedBox(width: 3),
            Text('${(dl * 100).round()}%',
                style: V3.ui(9.5, FontWeight.w700, V3.cyan)),
          ],
        ]);
      },
    );
  }

  /// صف التنقّل: السابق · ▶ · التالي — وفي الإنجيل أسهم إصحاح/آية كمان.
  Widget _transport(BuildContext context) {
    final play = GlassPress(
      radius: V3.h(32),
      onTap: onListen,
      onDown: HapticFeedback.selectionClick,
      child: Container(
        width: V3.h(64),
        height: V3.h(64),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: playing
              ? V3.cyan.withValues(alpha: 0.16)
              : V3.veil(0.07),
          border: Border.all(
              color: playing ? V3.cyan : V3.veil(0.14),
              width: 1),
        ),
        child: AnimatedSwitcher(
          duration: Motion.reduce(context) ? Duration.zero : Motion.playPause,
          switchInCurve: Motion.ease,
          switchOutCurve: Motion.ease,
          transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: ScaleTransition(
                  scale: Tween<double>(begin: 0.92, end: 1).animate(a),
                  child: c)),
          child: Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              key: ValueKey(playing),
              size: V3.h(64) * 0.46,
              color: playing ? V3.cyan : V3.ink),
        ),
      ),
    );
    if (showChapterVerse) {
      // مجموعتين مترابطتين حوالين زرار التشغيل: تنقّل الإصحاح/الآية
      // بمسافة ٦ جوه المجموعة، و١٤ بين المجموعة والتشغيل (ماركو ٢١/١٢:
      // «قرّبهم في مجموعات مترابطة بدل ما هما موزعين على عرض الشاشة»).
      // الأزرار بتملا عرض البانل: أول زرار يبدأ مع حرف الكارت فوقه وآخر
      // زرار ينتهي معه، والفراغات بينهم متساوية (ماركو ٢٣/١٢: «البداية
      // والنهايات تكون واحدة»).
      // خمس أزرار مش بتدخل بعرض الشاشة لو الكلمة جنب الأيقونة، فالصف ده
      // بيرجع لشكل الأيقونة فوق الكلمة (أضيق)، والكلمة جنب الأيقونة تفضل
      // في صف الحكايات (٣ أزرار) زي ما ماركو طلب (٢٦/١٢).
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _transportBtn(Icons.chevron_left_rounded, prevLabel,
              hasPrev ? onPrev : null,
              caption: prevCaption, stacked: true),
          _transportBtn(Icons.skip_next_rounded, 'آية', onPrevVerse,
              stacked: true),
          play,
          _transportBtn(Icons.skip_previous_rounded, 'آية', onNextVerse,
              stacked: true),
          _transportBtn(Icons.chevron_right_rounded, nextLabel,
              hasNext ? onNext : null,
              caption: nextCaption, stacked: true),
        ],
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _transportBtn(Icons.chevron_left_rounded, prevLabel,
            hasPrev ? onPrev : null,
            caption: prevCaption),
        play,
        _transportBtn(Icons.chevron_right_rounded, nextLabel,
            hasNext ? onNext : null,
            caption: nextCaption),
      ],
    );
  }

  Widget _progressRow(BuildContext context) {
    // الصف الأخير زي صورة ماركو (٢٢/١٢): «نوم» على الشمال، الشريط في النص
    // بيمتد وياخد المساحة اللي في الوسط، و«1.0x» على اليمين.
    return Row(children: [
      if (onList != null) ...[
        _miniChip(Icons.list_rounded, 'الحكايات', onList,
            key: const ValueKey('player_list')),
        const SizedBox(width: 6),
      ],
      if (speedLabel != null) ...[
        _miniChip(Icons.speed_rounded, speedLabel!, onSpeed,
            key: const ValueKey('player_speed')),
        const SizedBox(width: 6),
      ],
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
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
                      valueColor: AlwaysStoppedAnimation(V3.cyan),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      if (onSleep != null) ...[
        const SizedBox(width: 6),
        _miniChip(Icons.bedtime_outlined, 'نوم', onSleep,
            key: const ValueKey('player_sleep')),
      ],
      // زرار «خيارات» اتشال من صف المشغل (ماركو ٢١/١٢): كل حاجة جواه
      // موجودة في البار اللي فوق (الخلفية/الصوت/التفسير/الخط/الحجم).
    ]);
  }

  /// السطح: تعبئة بيضا خفيفة (القديم) أو أزاز بضرب (ماركو ٢٣/١٢).
  Widget _panel(Widget body) {
    const pad = EdgeInsets.fromLTRB(10, 4, 10, 6);
    if (multiplyGlass) {
      return V3MultiplyGlass(
        radius: 18,
        child: Padding(padding: pad, child: body),
      );
    }
    return Container(
      padding: pad,
      decoration: BoxDecoration(
        color: V3.veil(0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: V3.veil(0.18), width: 1),
      ),
      child: body,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragEnd: onCollapse == null
          ? null
          : (d) {
              final v = d.primaryVelocity ?? 0;
              if (v > 140) onCollapse!();
            },
      // المشغل وحدة واحدة بإطار واضح (ماركو ٢١/١٢: «الإطار الخارجي للمشغل
      // يبقى محدد أوضح عشان ميتوهش في الخلفية»).
      child: Container(
        // البوكس يبدأ على طول تحت النص/البار من غير مسافة فوقه (ماركو ٢٢/١٢:
        // «خلي مساحة البوكس ارفع من كده بكتير»).
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        // الكروت فوق والتحكّم تحت: الزيادة في طول البوكس بتقع في النص
        // بينهم، مش فوق الكروت (ماركو ٢٢/١٢).
        // المجموعة كلها (العنوان + الكروت + التحكّم) بتتوسّط رأسيًا في البوكس
        // بدل ما تسيب فراغ في النص (ماركو ٢٢/١٢).
        child: _panel(Column(
            mainAxisSize: MainAxisSize.min,
            children: [
          // الجملة بتاخد عرض الصف كله (ماركو ٢٣/١٢): زرار الطي كان بياكل
          // نص العرض فالنص بيتقص. الزرار بقى في آخر الصف جانب الوقت، والسطر
          // بيمتد لسطرين بدل ما يتقص.
          Row(children: [
            const SizedBox(width: 6),
            Expanded(
              child: statusCentered
                  // العنوان في النص فوق السابق والاتنين، والوقت في الآخر.
                  ? Stack(
                      alignment: AlignmentDirectional.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 54),
                          child: Text(statusText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: V3.ui(9.5, FontWeight.w600, _ink3)),
                        ),
                        if (totalPos.isNotEmpty)
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Text('\u2066$nowPos / $totalPos\u2069',
                                style: V3.ui(10, FontWeight.w600, _ink2)),
                          ),
                      ],
                    )
                  : Text(statusText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: V3.ui(10.5, FontWeight.w600, _ink2)),
            ),
            if (!statusCentered && totalPos.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text('\u2066$nowPos / $totalPos\u2069',
                  style: V3.ui(10, FontWeight.w600, _ink2)),
            ],
            if (onCollapse != null) ...[
              const SizedBox(width: 4),
              V3Pressable(
                glass: false,
                key: const ValueKey('player_collapse'),
                radius: 8,
                onTap: onCollapse,
                builder: (pressed) => V3GlassBox(
                  width: 26,
                  height: V3.h(24),
                  decoration:
                      _flat(radius: 8, pressed: pressed, surface: true),
                  child: Icon(Icons.keyboard_arrow_down_rounded,
                      size: 15, color: V3.ink2),
                ),
              ),
            ],
          ]),
          if (voices.length > 1) ...[
            // الشبكة تبدأ أعلى تحت العنوان على طول (ماركو ٢٢/١٢).
            const SizedBox(height: 2),
            _voiceGrid(context),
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
          const SizedBox(height: 6),
          _transport(context),
          const SizedBox(height: 4),
          _progressRow(context),
        ])),
      ),
    );
  }
}

/// المشغل مطوي: بار رفيع — تشغيل، العنوان، الوقت، وسهم يفتحه.
/// نفس المكوّن اللي قارئ الكتاب المقدس والأجبية وصفحة الحكاية بيستخدموه
/// (ماركو ٢٦/١٢: «نفس المكوّن، مش حل جديد كل مرة»).
class V3MiniPlayerBar extends StatelessWidget {
  final bool playing;
  final VoidCallback? onListen;
  final String title;
  final String nowPos;
  final String totalPos;
  final VoidCallback onExpand;

  const V3MiniPlayerBar({
    super.key,
    required this.playing,
    this.onListen,
    required this.title,
    this.nowPos = '',
    this.totalPos = '',
    required this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v < -140) onExpand();
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        decoration: BoxDecoration(
          color: V3.veil(0.05),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: V3.veil(0.16), width: 1),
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
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(title,
                  maxLines: 1,
                  style: V3.ui(11.5, FontWeight.w700, V3.ink)),
            ),
          ),
          Text(
              totalPos.isEmpty
                  ? '\u2066$nowPos\u2069'
                  : '\u2066$nowPos / $totalPos\u2069',
              style: V3.ui(10, FontWeight.w600, V3.ink2)),
          const SizedBox(width: 6),
          V3Pressable(
            glass: false,
            key: const ValueKey('player_expand'),
            radius: 8,
            onTap: onExpand,
            builder: (pressed) => V3GlassBox(
              width: 30,
              height: V3.h(26),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: pressed ? V3.veil(0.12) : V3.veil(0.05),
                border: Border.all(color: V3.veil(0.14), width: 1),
              ),
              child: Icon(Icons.keyboard_arrow_up_rounded,
                  size: 16, color: V3.ink2),
            ),
          ),
        ]),
      ),
    );
  }
}
