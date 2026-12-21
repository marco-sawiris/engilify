import 'package:flutter/material.dart';

import '../../reader_images.dart' show ReaderAvatar;
import 'v3.dart';

/// شريط الصوت المشترك بين قارئ الإنجيل وقارئ الأجبية — مكوّن واحد
/// الشاشتين بتستخدموه (ماركو ٢١/١٢: «مشغل الأجبية يبقى هو نفسه مشغل
/// الإنجيل بالظبط، نفس المكوّن»).
///
/// اللي بيتغيّر بين الشاشتين بيتبعت كباراميتر: قايمة الأصوات (الإنجيل
/// بس)، وأسهم الإصحاح/الآية (الإنجيل بس)، ولِيبل التنقّل («إصحاح» أو
/// «المزمور»)، وأزرار السرعة/النوم/الخيارات.
class V3PlayerBar extends StatelessWidget {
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
    this.onCollapse,
    this.showChapterVerse = false,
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

  /// سهم طي المشغل — null يعني مفيش طي (الأجبية).
  final VoidCallback? onCollapse;

  /// أسهم الإصحاح والآية (الإنجيل بس؛ الأجبية مالهاش إصحاح).
  final bool showChapterVerse;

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

  /// زرار في صف التنقّل: أيقونة في دايرة صغيرة وليبل تحتها.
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
      const SizedBox(height: 1),
      Text(label,
          style: V3.ui(9,
              FontWeight.w700, dim ? V3.ink3.withValues(alpha: 0.45) : V3.ink2)),
    ]);
  }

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
            const SizedBox(width: 3),
            Text(label, style: V3.ui(10, FontWeight.w700, V3.ink2)),
          ]),
        ),
      );

  /// شريط الأصوات: ٢×٢ عشان الأربع قراء ما ياخدوش نص الشاشة.
  Widget _voiceGrid(BuildContext context) {
    final order = <String, int>{
      for (var i = 0; i < voices.length; i++) voices[i]: i
    };
    final list = [...voices];
    list.sort((a, b) {
      final byLen = a.length.compareTo(b.length);
      if (byLen != 0) return byLen;
      return (order[a] ?? 0).compareTo(order[b] ?? 0);
    });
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
                    return V3GlassBox(
                      decoration:
                          _flat(radius: 15, pressed: pressed, surface: true, on: sel),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(6, 6, 10, 6),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(children: [
                          ReaderAvatar(name: v, size: 22),
                          const SizedBox(width: 6),
                          // اسم القارئ ملزوق في صورته (ماركو ٢١/١٢: الأيقونة
                          // بعيدة عن نصها) — وبيتصغّر بدل ما يتقص لو طويل.
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(v,
                                    maxLines: 1,
                                    style: V3.ui(
                                        11,
                                        sel ? FontWeight.w700 : FontWeight.w500,
                                        sel ? V3.cyan : V3.ink2)),
                              ),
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

  /// صف التنقّل: السابق · ▶ · التالي — وفي الإنجيل أسهم إصحاح/آية كمان.
  Widget _transport(BuildContext context) {
    final play = V3Pressable(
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
        child: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            size: V3.h(48) * 0.5, color: playing ? V3.cyan : V3.ink),
      ),
    );
    if (showChapterVerse) {
      // مجموعتين مترابطتين حوالين زرار التشغيل: تنقّل الإصحاح/الآية
      // بمسافة ٦ جوه المجموعة، و١٤ بين المجموعة والتشغيل (ماركو ٢١/١٢:
      // «قرّبهم في مجموعات مترابطة بدل ما هما موزعين على عرض الشاشة»).
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _transportBtn(Icons.chevron_left_rounded, prevLabel,
              hasPrev ? onPrev : null),
          const SizedBox(width: 6),
          _transportBtn(Icons.skip_next_rounded, 'آية', onPrevVerse),
          const SizedBox(width: 14),
          play,
          const SizedBox(width: 14),
          _transportBtn(Icons.skip_previous_rounded, 'آية', onNextVerse),
          const SizedBox(width: 6),
          _transportBtn(Icons.chevron_right_rounded, nextLabel,
              hasNext ? onNext : null),
        ],
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _transportBtn(Icons.chevron_left_rounded, prevLabel,
            hasPrev ? onPrev : null),
        const SizedBox(width: 18),
        play,
        const SizedBox(width: 18),
        _transportBtn(Icons.chevron_right_rounded, nextLabel,
            hasNext ? onNext : null),
      ],
    );
  }

  Widget _progressRow(BuildContext context) {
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
        const SizedBox(width: 8),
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
      if (speedLabel != null) ...[
        const SizedBox(width: 6),
        _miniChip(Icons.speed_rounded, speedLabel!, onSpeed,
            key: const ValueKey('player_speed')),
      ],
      if (onSleep != null) ...[
        const SizedBox(width: 6),
        _miniChip(Icons.bedtime_outlined, 'نوم', onSleep,
            key: const ValueKey('player_sleep')),
      ],
      if (onOptions != null) ...[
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
      ],
    ]);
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
            if (onCollapse != null)
              V3Pressable(
                key: const ValueKey('player_collapse'),
                radius: 14,
                onTap: onCollapse,
                builder: (pressed) => V3GlassBox(
                  width: 30,
                  height: V3.h(24),
                  decoration:
                      _flat(radius: 12, pressed: pressed, surface: true),
                  child: Icon(Icons.keyboard_arrow_down_rounded,
                      size: 15, color: V3.ink2),
                ),
              ),
            if (onCollapse == null) const SizedBox(width: 6) else const Spacer(),
            Expanded(
              child: Text(statusText,
                  maxLines: totalPos.isEmpty ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: onCollapse == null ? TextAlign.start : TextAlign.end,
                  style: V3.ui(10.5, FontWeight.w600, V3.ink2)),
            ),
            if (totalPos.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text('\u2066$nowPos / $totalPos\u2069',
                  style: V3.ui(10, FontWeight.w600, V3.ink2)),
            ],
          ]),
          if (voices.length > 1) ...[
            const SizedBox(height: 6),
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
          const SizedBox(height: 8),
          _transport(context),
          const SizedBox(height: 6),
          _progressRow(context),
        ]),
      ),
    );
  }
}
