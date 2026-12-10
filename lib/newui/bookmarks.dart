import 'package:flutter/material.dart';

import 'empty.dart';
import 'ambient.dart';
import 'tokens.dart';
import 'widgets.dart';

/// شاشة العلامات بالشكل الجديد.
/// نفس وظائف الشاشة القديمة: كل علامة هي "سفر:إصحاح"، الضغط عليها يفتح الإصحاح،
/// وزر الإزالة بيشيل العلامة. الحالتين: فاضية ومليانة.
class NxBookmarksScreen extends StatelessWidget {
  final List<String> items;
  final String? bgLabel;
  final bool dark;
  final Widget? background;
  final void Function(String ref)? onOpen;
  final void Function(String ref)? onRemove;
  final VoidCallback? onOpenBible;

  const NxBookmarksScreen({
    super.key,
    required this.items,
    this.bgLabel,
    this.dark = false,
    this.background,
    this.onOpen,
    this.onRemove,
    this.onOpenBible,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Nx.navy,
      body: Stack(children: [
        if (background != null)
          Positioned.fill(child: background!)
        else ...[
          Positioned.fill(
              child: DecoratedBox(decoration: dark ? Nx.screenDarker : Nx.screen)),
          const Positioned.fill(child: NxAmbient()),
        ],
        SafeArea(
        bottom: false,
        child: Column(children: [
          NxTopBar(title: 'العلامات', showBack: true),
          Expanded(
            child: items.isEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(Nx.gutter, 24, Nx.gutter, 24),
                    child: Center(
                      child: NxEmptyState(
                        icon: Icons.bookmark_outline_rounded,
                        title: 'لسه مفيش علامات',
                        message:
                            'اضغط أيقونة العلامة أثناء القراءة عشان تحفظ الإصحاح وترجع له بسهولة.',
                        actionLabel: 'افتح الكتاب المقدس',
                        onAction: onOpenBible,
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(Nx.gutter, 12, Nx.gutter, 28),
                    children: [
                      NxGlassCard(
                        padding: const EdgeInsets.fromLTRB(17, 16, 17, 15),
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Row(children: [
                            Container(
                              width: 46,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Nx.cyan.withValues(alpha: 0.11),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: Nx.cyan.withValues(alpha: 0.24), width: 0.9),
                              ),
                              child: const Icon(Icons.bookmarks_rounded, color: Nx.cyan, size: 23),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('الإصحاحات المحفوظة',
                                        style: TextStyle(
                                            color: Nx.ink,
                                            fontFamily: 'Cairo',
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            decoration: TextDecoration.none)),
                                    const SizedBox(height: 3),
                                    Text('علاماتك للرجوع السريع أثناء القراءة',
                                        style: TextStyle(
                                            color: Nx.ink.withValues(alpha: 0.62),
                                            fontFamily: 'Cairo',
                                            fontSize: 11,
                                            decoration: TextDecoration.none)),
                                  ]),
                            ),
                            NxNumber(value: '${items.length}', color: Nx.cyan, size: 23),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const NxSectionLabel('كل العلامات'),
                      const SizedBox(height: 10),
                      for (final ref in items) ...[
                        _row(ref),
                        const SizedBox(height: 9),
                      ],
                    ],
                  ),
          ),
        ]),
      ),
      ]),
    );
  }

  Widget _row(String ref) {
    final parts = ref.split(':');
    final book = parts.first;
    final chapter = parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1;
    return NxGlassCard(
      radius: 19,
      padding: const EdgeInsets.fromLTRB(13, 12, 9, 12),
      onTap: onOpen == null ? null : () => onOpen!(ref),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(children: [
          Container(
            width: 43,
            height: 47,
            decoration: BoxDecoration(
              color: Nx.cyan.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: Nx.cyan.withValues(alpha: 0.22), width: 0.9),
            ),
            child: const Icon(Icons.menu_book_rounded, color: Nx.cyan, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(book,
                  style: const TextStyle(
                      color: Nx.ink,
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.none)),
              const SizedBox(height: 3),
              Text('الإصحاح $chapter',
                  style: TextStyle(
                      color: Nx.ink.withValues(alpha: 0.60),
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      decoration: TextDecoration.none)),
            ]),
          ),
          NxIconButton(
            icon: Icons.close_rounded,
            size: 15,
            onTap: onRemove == null ? null : () => onRemove!(ref),
          ),
        ]),
      ),
    );
  }
}

/// شريط تنويه صغير بيتحط تحت كل نسخة في صور المقارنة.
class NxCompareLabel extends StatelessWidget {
  const NxCompareLabel({super.key, required this.label, required this.hex});
  final String label;
  final String hex;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: Colors.black,
        child: SizedBox(
          height: 72,
          child: Center(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.none)),
              const SizedBox(width: 10),
              Text(hex,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                      color: Colors.white54,
                      fontFamily: 'Cairo',
                      fontSize: 10.5,
                      decoration: TextDecoration.none)),
            ]),
          ),
        ),
      );
}
