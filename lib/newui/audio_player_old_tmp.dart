import 'dart:ui';

import 'package:flutter/material.dart';

import 'tokens.dart';

/// مشغل الصوت: التخطيط زي صورة ماركو (اسم التسجيل يمين، الوقت شمال، شريط رفيع،
/// زرار تشغيل دايرة كبيرة في النص، وتحته 3 أزرار متساوية)، والمادة زجاج حقيقي
/// (blur للخلفية اللي وراه + حافة فاتحة من فوق + ظل خفيف).
class NxAudioPlayerOld extends StatelessWidget {
  final String title;
  final String position;
  final String duration;
  final double progress;
  final bool playing;
  final String speed;
  final VoidCallback? onPlayPause;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final VoidCallback? onSleep;
  final VoidCallback? onAmbient;
  final VoidCallback? onSpeed;

  const NxAudioPlayerOld({
    super.key,
    required this.title,
    this.position = '00:00',
    this.duration = '00:00',
    this.progress = 0,
    this.playing = false,
    this.speed = '١×',
    this.onPlayPause,
    this.onPrev,
    this.onNext,
    this.onSleep,
    this.onAmbient,
    this.onSpeed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Nx.gutter, 0, Nx.gutter, 8),
      child: _glass(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // اسم التسجيل فوق يمين، والوقت تحته شمال (زي الصورة)
          Align(
            alignment: Alignment.centerRight,
            child: Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontFamily: 'Cairo',
                    color: Nx.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    height: 1.2)),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(position,
                    style: const TextStyle(fontFamily: 'Cairo', color: Nx.ink, fontSize: 11, height: 1.0)),
                Text(' / ',
                    style: TextStyle(
                        fontFamily: 'Cairo', color: Nx.ink.withValues(alpha: 0.45), fontSize: 11, height: 1.0)),
                Text(duration,
                    style: const TextStyle(fontFamily: 'Cairo', color: Nx.ink70, fontSize: 11, height: 1.0)),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          _track(progress),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _circle(icon: Icons.skip_next_rounded, size: 44, onTap: onPrev, iconSize: 24),
            const SizedBox(width: 22),
            _circle(
              icon: playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 58,
              onTap: onPlayPause,
              iconSize: 32,
              accent: true,
            ),
            const SizedBox(width: 22),
            _circle(icon: Icons.skip_previous_rounded, size: 44, onTap: onNext, iconSize: 24),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _chip(Icons.bedtime_outlined, 'مؤقت النوم', onSleep)),
            const SizedBox(width: 8),
            Expanded(child: _chip(Icons.graphic_eq_rounded, 'الأصوات المحيطة', onAmbient)),
            const SizedBox(width: 8),
            Expanded(child: _chip(Icons.speed_rounded, 'سرعة التشغيل', onSpeed, trailing: speed)),
          ]),
        ]),
      ),
    );
  }

  /// شريط التقدم: رفيع، المتشغّل سماوي والباقي رمادي غامق.
  Widget _track(double v) => ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: SizedBox(
          height: 3,
          child: LinearProgressIndicator(
            value: v.clamp(0, 1),
            backgroundColor: const Color(0xFF1C2E4A),
            valueColor: const AlwaysStoppedAnimation(Nx.cyan),
          ),
        ),
      );

  Widget _chip(IconData icon, String label, VoidCallback? onTap, {String? trailing}) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: Colors.white.withValues(alpha: 0.05),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10), width: 0.8),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 17, color: Nx.cyan),
            const SizedBox(height: 3),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontFamily: 'Cairo', color: Nx.ink70, fontSize: 9.5, height: 1.0)),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 4),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(trailing,
                      style: const TextStyle(
                          fontFamily: 'Cairo', color: Nx.ink45, fontSize: 9.5, height: 1.0)),
                ),
              ],
            ]),
          ]),
        ),
      );

  /// زرار دايرة زجاج شفاف (مش دايرة مليانة).
  Widget _circle({
    required IconData icon,
    required double size,
    VoidCallback? onTap,
    double iconSize = 24,
    bool accent = false,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: const Color(0xFF02091A).withValues(alpha: 0.40),
                  blurRadius: 16,
                  offset: const Offset(0, 7)),
            ],
          ),
          child: ClipOval(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: accent ? 0.26 : 0.18),
                      Colors.white.withValues(alpha: accent ? 0.10 : 0.05),
                    ],
                  ),
                  border: Border.all(color: Colors.white.withValues(alpha: accent ? 0.34 : 0.22), width: 0.9),
                ),
                child: Icon(icon, size: iconSize, color: accent ? Nx.cyan : Nx.ink),
              ),
            ),
          ),
        ),
      );

  /// زجاج حقيقي: بلور للخلفية + حافة فاتحة من فوق + ظل خفيف.
  Widget _glass({required Widget child}) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Nx.rCard),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFF02091A).withValues(alpha: 0.45),
                blurRadius: 24,
                offset: const Offset(0, 10)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Nx.rCard),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Nx.rCard),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.14),
                    const Color(0xFF0A1F42).withValues(alpha: 0.58),
                    const Color(0xFF061733).withValues(alpha: 0.64),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.16), width: 0.8),
              ),
              child: Stack(children: [
                // حافة فاتحة رفيعة من فوق بس
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 1.2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.45),
                        Colors.white.withValues(alpha: 0.0),
                      ]),
                    ),
                  ),
                ),
                Padding(padding: const EdgeInsets.fromLTRB(14, 12, 14, 12), child: child),
              ]),
            ),
          ),
        ),
      );
}
