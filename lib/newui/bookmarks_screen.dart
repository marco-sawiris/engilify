import 'package:flutter/material.dart';

import '../app_state.dart';
import 'tokens.dart';
import 'widgets.dart';

/// العلامات باللغة الجديدة: نفس علامات AppState.bookmarks.
class BookmarksNxScreen extends StatelessWidget {
  const BookmarksNxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = List<String>.from(AppState.bookmarks.reversed);
    return NxScaffold(
      title: 'العلامات',
      subtitle: 'الإصحاحات المحفوظة',
      showBack: true,
      child: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(Nx.gutter),
                child: NxGlassCard(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.bookmark_border_rounded, size: 34, color: Nx.cyan),
                    const SizedBox(height: 14),
                    Text('لسه مفيش علامات', style: Nx.h2.copyWith(fontSize: 17)),
                    const SizedBox(height: 8),
                    Text(
                      'اضغط أيقونة العلامة أثناء القراءة عشان تحفظ الإصحاح وترجع له بسهولة.',
                      textAlign: TextAlign.center,
                      style: Nx.uiSmall.copyWith(fontSize: 12, height: 1.7),
                    ),
                  ]),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(Nx.gutter, 16, Nx.gutter, 24),
              children: [
                Row(children: [
                  const Text('كل العلامات', style: Nx.label),
                  const SizedBox(width: 10),
                  Expanded(child: Container(height: 1, color: Nx.hair)),
                  const SizedBox(width: 10),
                  Nx.digits(Nx.ar(items.length), style: Nx.uiSmall.copyWith(color: Nx.ink45, fontSize: 11)),
                ]),
                const SizedBox(height: 12),
                for (final ref in items) ...[
                  Builder(builder: (context) {
                    final parts = ref.split(':');
                    final chapter = parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1;
                    return NxGlassCard(
                      onTap: () {},
                      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                      child: Row(children: [
                        Icon(Icons.bookmark_rounded, size: 20, color: Nx.cyan),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(parts.first, style: Nx.h2.copyWith(fontSize: 15)),
                            const SizedBox(height: 2),
                            Row(children: [
                              Text('الإصحاح ', style: Nx.uiSmall),
                              Nx.digits(Nx.ar(chapter), style: Nx.uiSmall),
                            ]),
                          ]),
                        ),
                        const Icon(Icons.chevron_left_rounded, size: 20, color: Nx.ink45),
                      ]),
                    );
                  }),
                  const SizedBox(height: 10),
                ],
              ],
            ),
    );
  }
}
