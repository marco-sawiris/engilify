import 'package:flutter/material.dart';

import '../app_state.dart';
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
              padding: const EdgeInsets.fromLTRB(Nx.gutter, 16, Nx.gutter, 24),
              children: [
                const NxSectionLabel('القراءة'),
                const SizedBox(height: 12),
                NxGlassCard(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Row(children: [
                    const Icon(Icons.format_size_rounded, size: 21, color: Nx.cyan),
                    const SizedBox(width: 12),
                    Expanded(child: Text('حجم الخط', style: Nx.h2.copyWith(fontSize: 15))),
                    Nx.digits('${Nx.ar((scale * 100).round())}٪', style: Nx.uiSmall.copyWith(color: Nx.cyan, fontWeight: FontWeight.w800)),
                  ]),
                ),
                const SizedBox(height: 10),
                NxGlassCard(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Row(children: [
                    const Icon(Icons.grid_view_rounded, size: 21, color: Nx.cyan),
                    const SizedBox(width: 12),
                    Expanded(child: Text('عرض الأسفار', style: Nx.h2.copyWith(fontSize: 15))),
                    Text(layout == 'grid' ? 'شبكة' : 'قائمة', style: Nx.uiSmall.copyWith(color: Nx.cyan, fontWeight: FontWeight.w700)),
                  ]),
                ),
                const SizedBox(height: 10),
                NxGlassCard(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Row(children: [
                    const Icon(Icons.wallpaper_rounded, size: 21, color: Nx.cyan),
                    const SizedBox(width: 12),
                    Expanded(child: Text('الخلفية', style: Nx.h2.copyWith(fontSize: 15))),
                    Flexible(
                      child: Text(bg.label,
                          style: Nx.uiSmall.copyWith(color: Nx.cyan, fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                ),
                const SizedBox(height: 22),
                const NxSectionLabel('التطبيق'),
                const SizedBox(height: 12),
                for (final row in const [
                  (Icons.bookmark_outline_rounded, 'العلامات'),
                  (Icons.insights_rounded, 'تقدّمي'),
                  (Icons.info_outline_rounded, 'عن التطبيق'),
                ]) ...[
                  NxGlassCard(
                    onTap: () {},
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Row(children: [
                      Icon(row.$1, size: 21, color: Nx.ink70),
                      const SizedBox(width: 12),
                      Expanded(child: Text(row.$2, style: Nx.h2.copyWith(fontSize: 15))),
                      const Icon(Icons.chevron_left_rounded, size: 20, color: Nx.ink45),
                    ]),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
