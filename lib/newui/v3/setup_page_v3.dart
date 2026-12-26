import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../bible.dart';
import '../../screens/reader_screen.dart';
import '../../tracks.dart';
import '../sheets.dart';
import 'setup_v3.dart';
import 'v3.dart' show v3Route;

/// إعداد القراءة بالشكل الجديد، موصول بالحالة الحقيقية: الخلفية والصوت
/// المحيط وحجم الخط بيفتحوا نفس الشيتات بتاعة التطبيق (NxBackgroundSheet /
/// NxAmbientSheet / NxFontSheet) وبيحفظوا في AppState، والزر بيبدأ القراءة.
class V3SetupPage extends StatelessWidget {
  final Track? track;
  const V3SetupPage({super.key, this.track});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppState.bgId,
      builder: (context, bgId, _) => ValueListenableBuilder<String>(
        valueListenable: AppState.ambientId,
        builder: (context, ambientId, __) => ValueListenableBuilder<double>(
          valueListenable: AppState.fontScale,
          builder: (context, scale, ___) {
            final bg = AppState.bgById(bgId);
            final amb = AppState.ambientById(ambientId);
            final tr = track;
            return V3Setup(
              bgLabel: bg.label,
              bgAsset: bg.asset,
              bgIsVideo: bg.video != null,
              ambientLabel: amb?.label ?? 'بدون صوت',
              readerLabel: tr?.subtitle ?? '—',
              willReadLabel:
                  tr == null || tr.bookName == null
                  ? '—'
                  : '${tr.bookName} ${tr.chapter ?? 1}',
              fontPercent: (scale * 100).round(),
              onBack: () => Navigator.maybePop(context),
              onBg: () => nxShowSettingsSheet(
                context,
                (_) => NxBackgroundSheet(
                  activeId: AppState.bgId.value,
                  onPick: AppState.setBg,
                ),
              ),
              onAmbient: () => nxShowSettingsSheet(
                context,
                (_) => NxAmbientSheet(
                  activeId: AppState.ambientId.value,
                  onPick: AppState.setAmbient,
                ),
              ),
              onFont: () => nxShowSettingsSheet(
                context,
                (_) => NxFontSheet(
                  size: (kNxFontBase * AppState.fontScale.value).clamp(14.0, 30.0),
                  weightStep: AppState.fontWeightStep.value,
                  family: AppState.fontFamily.value,
                  onSize: (v) => AppState.setFontScale(v / kNxFontBase),
                  onWeightStep: AppState.setFontWeightStep,
                  onFamily: AppState.setFontFamily,
                ),
              ),
              onStart: () => _start(context),
            );
          },
        ),
      ),
    );
  }

  void _start(BuildContext context) {
    final bn = track?.bookName;
    final i = bn == null ? -1 : Bible.indexOfBook(bn);
    if (i < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('النص لهذا التسجيل لسه مش مضاف')),
      );
      return;
    }
    Navigator.pushReplacement(
      context,
      v3Route(context, ReaderScreen(
          bookIndex: i,
          chapter: track?.chapter ?? 1,
          track: track,
        ),
      ),
    );
  }
}
