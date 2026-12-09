import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../widgets.dart';
import 'reader_screen.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    final items = List<String>.from(AppState.bookmarks.reversed);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'العلامات', color: fg),
              Expanded(
                child: items.isEmpty
                    ? Padding(
                        padding: EdgeInsets.fromLTRB(appScreenGutter, 18, appScreenGutter, 28),
                        child: Center(
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    color: accentNow().withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: accentNow().withValues(alpha: 0.24)),
                                  ),
                                  child: Icon(Icons.bookmark_outline_rounded, color: accentNow(), size: 25),
                                ),
                                const SizedBox(height: 16),
                                Text('لسه مفيش علامات',
                                    style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 6),
                                Text('اضغط أيقونة العلامة أثناء القراءة عشان تحفظ الإصحاح وترجع له بسهولة.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: fg.withValues(alpha: 0.62), fontSize: 12.5, height: 1.7)),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(appScreenGutter, 12, appScreenGutter, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final ref = items[i];
                          final parts = ref.split(':');
                          final bookIndex = Bible.indexOfBook(parts.first);
                          final chapter = parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1;
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(22),
                              onTap: bookIndex < 0
                                  ? null
                                  : () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ReaderScreen(bookIndex: bookIndex, chapter: chapter),
                                        ),
                                      ),
                              child: GlassCard(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Icon(Icons.bookmark, color: accentNow(), size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text('${parts.first} $chapter',
                                        style: TextStyle(color: fg, fontSize: 14.5, fontWeight: FontWeight.w600)),
                                  ),
                                  GlassIconButton(
                                    icon: Icons.close_rounded,
                                    onTap: () => setState(() => AppState.toggleBookmark(ref)),
                                    size: 34,
                                    iconSize: 15,
                                    tooltip: 'إزالة العلامة',
                                  ),
                                ],
                              ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
