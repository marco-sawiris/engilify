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
                    ? Center(
                        child: Text('مفيش علامات لسه — اضغط أيقونة العلامة وأنت بتقرأ',
                            style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 13)),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.all(appScreenGutter),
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
                                  IconButton(
                                    tooltip: 'إزالة العلامة',
                                    onPressed: () => setState(() => AppState.toggleBookmark(ref)),
                                    icon: Icon(Icons.close, size: 16, color: fg.withValues(alpha: 0.5)),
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
