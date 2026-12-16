import 'package:flutter/material.dart';

import '../app_state.dart';
import '../screens/bookmarks_screen.dart';
import 'about.dart';
import 'sheets.dart';
import 'v3/setup_page_v3.dart';
import 'statistics.dart';
import 'tokens.dart';
import 'widgets.dart';

/// الإعدادات باللغة الجديدة. كل صف هنا بيحرّك إعداد موجود فعلاً في AppState:
/// حجم الخط، الخلفية، طريقة عرض الأسفار — مفيش إعداد مخترع.
class SettingsNxScreen extends StatelessWidget {
  const SettingsNxScreen({super.key});

  /// أوضاع عرض الأسفار بالترتيب اللي بيتبدّل بيه الصف.
  static const List<String> _layouts = ['list', 'compact', 'grid', 'squares'];

  static String _nextLayout(String v) =>
      _layouts[(_layouts.indexOf(v) + 1) % _layouts.length];

  static String _layoutLabel(String v) => switch (v) {
    'compact' => 'قائمة مضغوطة',
    'grid' => 'شبكة',
    'squares' => 'مربعات',
    _ => 'قائمة',
  };

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: AppState.fontScale,
      builder: (context, scale, _) => ValueListenableBuilder<String>(
        valueListenable: AppState.booksLayout,
        builder: (context, layout, __) => ValueListenableBuilder<String>(
          valueListenable: AppState.bgId,
          builder: (context, bgId, ___) {
          final bg = AppState.baseBg();
          return NxScaffold(
            title: 'الإعدادات',
            showBack: true,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Nx.gutter, Nx.space16, Nx.gutter, Nx.space24),
              children: [
                const NxSectionLabel('القراءة'),
                const SizedBox(height: Nx.space12),
                NxGlassCard(
                  onTap: () => nxShowSettingsSheet(
                    context,
                    (_) => NxFontSheet(
                      // الحجم اللي الشيت بيفهمه نقط (١٤..٣٠)، والمحفوظ معامل
                      // (١.٤ = ١٤٠٪) — التحويل هنا، وإلا المعاينة تبقى ١.٤ نقطة.
                      size: (kNxFontBase * AppState.fontScale.value).clamp(14.0, 30.0),
                      weightStep: AppState.fontWeightStep.value,
                      family: AppState.fontFamily.value,
                      onSize: (v) => AppState.setFontScale(v / kNxFontBase),
                      onWeightStep: AppState.setFontWeightStep,
                      onFamily: AppState.setFontFamily,
                    ),
                  ),
                  padding: const EdgeInsets.all(Nx.cardPad),
                  child: Row(children: [
                    const Icon(Icons.format_size_rounded, size: 21, color: Nx.cyan),
                    const SizedBox(width: Nx.space12),
                    Expanded(child: Text('حجم الخط', style: Nx.h2.copyWith(fontSize: 15))),
                    Nx.digits('${Nx.ar((scale * 100).round())}٪', style: Nx.uiSmall.copyWith(color: Nx.cyan, fontWeight: FontWeight.w800)),
                  ]),
                ),
                const SizedBox(height: Nx.space8),
                NxGlassCard(
                  onTap: () => AppState.setBooksLayout(_nextLayout(layout)),
                  padding: const EdgeInsets.all(Nx.cardPad),
                  child: Row(children: [
                    const Icon(Icons.grid_view_rounded, size: 21, color: Nx.cyan),
                    const SizedBox(width: Nx.space12),
                    Expanded(child: Text('عرض الأسفار', style: Nx.h2.copyWith(fontSize: 15))),
                    Text(_layoutLabel(layout), style: Nx.uiSmall.copyWith(color: Nx.cyan, fontWeight: FontWeight.w700)),
                  ]),
                ),
                const SizedBox(height: Nx.space8),
                // أسماء الأسفار: كاملة أو مختصرة (كانت في شاشة الكتاب،
                // واتنقلت هنا لما أزرار العرض بقت أربع أوضاع).
                ValueListenableBuilder<String>(
                  valueListenable: AppState.bookNameStyle,
                  builder: (context, style, _) => NxGlassCard(
                    onTap: () => AppState.setBookNameStyle(
                        style == 'short' ? 'full' : 'short'),
                    padding: const EdgeInsets.all(Nx.cardPad),
                    child: Row(children: [
                      const Icon(Icons.text_fields_rounded, size: 21, color: Nx.cyan),
                      const SizedBox(width: Nx.space12),
                      Expanded(child: Text('أسماء الأسفار', style: Nx.h2.copyWith(fontSize: 15))),
                      Text(style == 'short' ? 'مختصرة' : 'كاملة',
                          style: Nx.uiSmall.copyWith(color: Nx.cyan, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
                const SizedBox(height: Nx.space8),
                NxGlassCard(
                  onTap: () => nxShowSettingsSheet(
                    context,
                    (_) => NxBackgroundSheet(
                      activeId: AppState.bgId.value,
                      onPick: AppState.setBg,
                    ),
                  ),
                  padding: const EdgeInsets.all(Nx.cardPad),
                  child: Row(children: [
                    const Icon(Icons.wallpaper_rounded, size: 21, color: Nx.cyan),
                    const SizedBox(width: Nx.space12),
                    Expanded(child: Text('الخلفية', style: Nx.h2.copyWith(fontSize: 15))),
                    Flexible(
                      child: Text(bg.label,
                          style: Nx.uiSmall.copyWith(color: Nx.cyan, fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                ),
                const SizedBox(height: Nx.space8),
                // إعداد القراءة: الشاشة الجديدة (v3) — خلفية وصوت محيط وقارئ
                // وحجم خط في صفحة واحدة، بنفس الشيتات بتاعة التطبيق.
                NxGlassCard(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const V3SetupPage()),
                  ),
                  padding: const EdgeInsets.all(Nx.cardPad),
                  child: Row(children: [
                    const Icon(Icons.play_circle_outline_rounded,
                        size: 21, color: Nx.cyan),
                    const SizedBox(width: Nx.space12),
                    Expanded(
                        child: Text('إعداد القراءة',
                            style: Nx.h2.copyWith(fontSize: 15))),
                    const Icon(Icons.chevron_left_rounded,
                        size: 20, color: Nx.ink45),
                  ]),
                ),
                const SizedBox(height: Nx.space20),
                const NxSectionLabel('التطبيق'),
                const SizedBox(height: Nx.space12),
                for (final row in const [
                  (Icons.bookmark_outline_rounded, 'العلامات'),
                  (Icons.insights_rounded, 'تقدّمي'),
                  (Icons.info_outline_rounded, 'عن التطبيق'),
                ]) ...[
                  NxGlassCard(
                    onTap: () {
                      final page = switch (row.$2) {
                        'العلامات' => const BookmarksScreen(),
                        'تقدّمي' => const NxStatisticsScreen(),
                        _ => const NxAboutScreen(),
                      };
                      Navigator.push(context,
                          MaterialPageRoute(builder: (_) => page));
                    },
                    padding: const EdgeInsets.all(Nx.cardPad),
                    child: Row(children: [
                      Icon(row.$1, size: 21, color: Nx.ink70),
                      const SizedBox(width: Nx.space12),
                      Expanded(child: Text(row.$2, style: Nx.h2.copyWith(fontSize: 15))),
                      const Icon(Icons.chevron_left_rounded, size: 20, color: Nx.ink45),
                    ]),
                  ),
                  const SizedBox(height: Nx.space8),
                ],
              ],
            ),
          );
        },
        ),
      ),
    );
  }
}
