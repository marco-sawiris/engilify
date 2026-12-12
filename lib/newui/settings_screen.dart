import 'package:flutter/material.dart';

import '../app_state.dart';
import '../screens/bookmarks_screen.dart';
import 'about.dart';
import 'sheets.dart';
import 'statistics.dart';
import 'tokens.dart';
import 'widgets.dart';

/// الإعدادات باللغة الجديدة. كل صف هنا بيحرّك إعداد موجود فعلاً في AppState:
/// حجم الخط، الخلفية، طريقة عرض الأسفار — مفيش إعداد مخترع.
class SettingsNxScreen extends StatelessWidget {
  const SettingsNxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: AppState.fontScale,
      builder: (context, scale, _) => ValueListenableBuilder<String>(
        valueListenable: AppState.booksLayout,
        builder: (context, layout, __) {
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
                  onTap: () => showModalBottomSheet<void>(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (_) => NxFontSheet(
                      size: AppState.fontScale.value,
                      weightStep: AppState.fontWeightStep.value,
                      family: AppState.fontFamily.value,
                      onSize: AppState.setFontScale,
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
                  onTap: () => AppState.setBooksLayout(
                      layout == 'grid' ? 'list' : 'grid'),
                  padding: const EdgeInsets.all(Nx.cardPad),
                  child: Row(children: [
                    const Icon(Icons.grid_view_rounded, size: 21, color: Nx.cyan),
                    const SizedBox(width: Nx.space12),
                    Expanded(child: Text('عرض الأسفار', style: Nx.h2.copyWith(fontSize: 15))),
                    Text(layout == 'grid' ? 'شبكة' : 'قائمة', style: Nx.uiSmall.copyWith(color: Nx.cyan, fontWeight: FontWeight.w700)),
                  ]),
                ),
                const SizedBox(height: Nx.space8),
                NxGlassCard(
                  onTap: () => showModalBottomSheet<void>(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (_) => NxBackgroundSheet(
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
    );
  }
}
